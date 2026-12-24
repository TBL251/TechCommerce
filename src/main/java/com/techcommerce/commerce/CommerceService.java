package com.techcommerce.commerce;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.common.event.DomainEvents;
import com.techcommerce.common.event.DomainEvents.OrderCreatedEvent;
import com.techcommerce.common.event.DomainEvents.OrderStatusChangedEvent;
import com.techcommerce.common.event.DomainEvents.ReturnRequestEvent;
import com.techcommerce.common.media.CloudinaryService;
import com.techcommerce.common.validation.ValidationUtils;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.util.WebUtils;

import java.time.DayOfWeek;
import java.time.ZoneId;
import java.util.Arrays;
import java.util.stream.Collectors;
import java.time.Instant;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;

@Service
public class CommerceService {

    public static final String SESSION_CART = "TC_CART_MAP";
    public static final String SESSION_SAVED = "TC_SAVED_SET";
    public static final String SESSION_COMPARE = "TC_COMPARE_SET";
    public static final String SESSION_GUEST_WISHLIST = "TC_WISHLIST_SET";
    public static final String SESSION_VOUCHER = "TC_VOUCHER_CODE";
    public static final String SESSION_CHECKOUT_TOKENS = "TC_CHECKOUT_TOKENS";
    public static final String CAPTURED_GUEST_STATE_ATTR = "TC_CAPTURED_GUEST_STATE";

    private static final Pattern ORDER_CODE_PATTERN = Pattern.compile("^TC-\\d{8}-[A-Z0-9]{3,12}$");

    private static final Map<String, Set<String>> ALLOWED_ORDER_TRANSITIONS = Map.of(
            "PENDING", Set.of("PREPARING", "READY_PICKUP", "SHIPPING", "CANCELLED"),
            "PREPARING", Set.of("READY_PICKUP", "SHIPPING", "COMPLETED", "CANCELLED"),
            "READY_PICKUP", Set.of("COMPLETED", "CANCELLED"),
            "SHIPPING", Set.of("COMPLETED", "CANCELLED"),
            "COMPLETED", Set.of(),
            "RETURN_REQUESTED", Set.of(),
            "RETURNED", Set.of(),
            "CANCELLED", Set.of()
    );

    public record GuestSessionSnapshot(
            Map<CartKey, Integer> cart,
            Set<CartKey> saved,
            Set<Long> compare,
            Set<Long> guestWishlist,
            String voucherCode
    ) {}

    public record CartLine(Product product, ProductVariant variant, int quantity, int branchStock) {
        public CartKey key() { return new CartKey(product.getId(), getVariantId()); }
        public Long getVariantId() { return variant != null ? variant.getId() : null; }
        public String getVariantLabel() { return variant != null ? variant.getVariantLabel() : ""; }
        public String getSku() { return variant != null ? variant.getSku() : product.getSku(); }
        public long getUnitPrice() { return variant != null ? variant.getPrice() : product.getPrice(); }
        public String getUnitPriceFormatted() { return Product.formatVnd(getUnitPrice()); }
        public String getImageUrl() {
            return variant != null && StringUtils.hasText(variant.getImageUrl()) ? variant.getImageUrl() : product.getImageUrl();
        }
        public long lineTotal() { return getUnitPrice() * quantity; }
        public String getLineTotalFormatted() { return Product.formatVnd(lineTotal()); }
    }

    public record TopProductStat(String productName, long revenue, int units) {
        public String getRevenueFormatted() { return Product.formatVnd(revenue); }
    }

    /** Paid revenue per day of this week, week of this month and month of this year (Vietnam time), plus previous totals. */
    public record RevenueSeries(
            LocalDate today, long[] week, long[] month, long[] year, long previousWeek, long previousMonth, long previousYear
    ) {
        static RevenueSeries of(List<ShopOrder> orders, LocalDate today) {
            LocalDate monday = today.with(DayOfWeek.MONDAY);
            LocalDate firstOfMonth = today.withDayOfMonth(1);
            long[] week = new long[7];
            long[] month = new long[(today.lengthOfMonth() + 6) / 7];
            long[] year = new long[12];
            long previousWeek = 0, previousMonth = 0, previousYear = 0;
            for (ShopOrder o : orders) {
                LocalDate day = LocalDate.ofInstant(o.getCreatedAt(), VIETNAM);
                long amount = o.getTotalAmount();
                LocalDate orderMonday = day.with(DayOfWeek.MONDAY);
                LocalDate orderMonth = day.withDayOfMonth(1);
                if (orderMonday.equals(monday)) week[day.getDayOfWeek().getValue() - 1] += amount;
                else if (orderMonday.equals(monday.minusWeeks(1))) previousWeek += amount;
                if (orderMonth.equals(firstOfMonth)) month[(day.getDayOfMonth() - 1) / 7] += amount;
                else if (orderMonth.equals(firstOfMonth.minusMonths(1))) previousMonth += amount;
                if (day.getYear() == today.getYear()) year[day.getMonthValue() - 1] += amount;
                else if (day.getYear() == today.getYear() - 1) previousYear += amount;
            }
            return new RevenueSeries(today, week, month, year, previousWeek, previousMonth, previousYear);
        }
        public String getWeekCsv() { return csv(week); }
        public String getMonthCsv() { return csv(month); }
        public String getYearCsv() { return csv(year); }
        private static String csv(long[] values) {
            return Arrays.stream(values).mapToObj(Long::toString).collect(Collectors.joining(","));
        }
    }

    private static final long MAX_PRICE = 10_000_000_000L;
    private static final int MAX_STOCK = 100_000;
    private static final ZoneId VIETNAM = ZoneId.of("Asia/Ho_Chi_Minh");

    public record DashboardStats(
            long netRevenue, int completedOrders, int pendingOrders, int pendingReturns,
            int lowStockCount, List<TopProductStat> topProducts, RevenueSeries series
    ) {
        public String getNetRevenueFormatted() { return Product.formatVnd(netRevenue); }
    }

    public record BranchRevenueStat(String storeCode, int totalOrders, int completedOrders, long revenue, int sharePercent) {
        public String getRevenueFormatted() { return Product.formatVnd(revenue); }
    }

    public record ChannelBreakdownStat(String label, int orderCount, long revenue, int sharePercent) {
        public String getRevenueFormatted() { return Product.formatVnd(revenue); }
    }

    public record StatusBreakdownStat(String code, String label, int count, long amount) {
        public String getAmountFormatted() { return Product.formatVnd(amount); }
    }

    public record LowStockAlertStat(Long storeId, String sku, String productName, String storeCode, int quantity, int reserved, int available) {}

    public record DashboardBundle(DashboardStats stats, DashboardReport report) {}

    public record DashboardReport(
            int totalOrders,
            int paidOrders,
            int cancelledOrders,
            int totalUnitsSold,
            long avgOrderValue,
            long totalDiscountGiven,
            int completionRatePercent,
            List<BranchRevenueStat> branchStats,
            List<ChannelBreakdownStat> paymentBreakdown,
            List<ChannelBreakdownStat> fulfillmentBreakdown,
            List<StatusBreakdownStat> statusBreakdown,
            List<LowStockAlertStat> lowStockAlerts,
            List<ShopOrder> recentOrders
    ) {
        public String getAvgOrderValueFormatted() { return Product.formatVnd(avgOrderValue); }
        public String getTotalDiscountFormatted() { return Product.formatVnd(totalDiscountGiven); }
    }

    public record SupportThreadSummary(
            String threadCode,
            Long storeId,
            String storeCode,
            String customerName,
            String productRef
    ) {}

    public record VnpayReturnResult(
            boolean validSignature,
            boolean paymentSuccess,
            boolean alreadyProcessed,
            String message,
            ShopOrder order
    ) {}

    private static final Logger log = LoggerFactory.getLogger(CommerceService.class);
    private static final ObjectMapper JSON_MAPPER = new ObjectMapper();
    private static final Set<String> AUTO_CANCELLABLE_STATUSES = Set.of("PENDING", "READY_PICKUP", "PREPARING");

    private final CategoryRepository categoryRepository;
    private final BrandRepository brandRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository variantRepository;
    private final StockAlertRepository stockAlertRepository;
    private final BranchInventoryRepository inventoryRepository;
    private final VoucherRepository voucherRepository;
    private final ShopOrderRepository orderRepository;
    private final ReturnRequestRepository returnRequestRepository;
    private final ProductQuestionRepository questionRepository;
    private final SupportMessageRepository supportMessageRepository;
    private final WishlistItemRepository wishlistItemRepository;
    private final StoreRepository storeRepository;
    private final CloudinaryService cloudinaryService;
    private final ApplicationEventPublisher eventPublisher;
    private final String vnpayTmnCode;
    private final String vnpayHashSecret;
    private final String vnpayPayUrl;
    private final String vnpayReturnUrl;
    private final long vnpayExpireMinutes;
    private final long pickupHoldExpireHours;

    @Autowired(required = false)
    private SimpMessagingTemplate messagingTemplate;

    @Autowired
    public CommerceService(
            CategoryRepository categoryRepository,
            BrandRepository brandRepository,
            ProductRepository productRepository,
            ProductVariantRepository variantRepository,
            StockAlertRepository stockAlertRepository,
            BranchInventoryRepository inventoryRepository,
            VoucherRepository voucherRepository,
            ShopOrderRepository orderRepository,
            ReturnRequestRepository returnRequestRepository,
            ProductQuestionRepository questionRepository,
            SupportMessageRepository supportMessageRepository,
            WishlistItemRepository wishlistItemRepository,
            StoreRepository storeRepository,
            CloudinaryService cloudinaryService,
            ApplicationEventPublisher eventPublisher,
            @Value("${app.vnpay.tmn-code:}") String vnpayTmnCode,
            @Value("${app.vnpay.hash-secret:}") String vnpayHashSecret,
            @Value("${app.vnpay.pay-url:https://sandbox.vnpayment.vn/paymentv2/vpcpay.html}") String vnpayPayUrl,
            @Value("${app.vnpay.return-url:http://localhost:8080/payments/vnpay/return}") String vnpayReturnUrl,
            @Value("${app.order.vnpay-expire-minutes:15}") long vnpayExpireMinutes,
            @Value("${app.order.pickup-hold-expire-hours:24}") long pickupHoldExpireHours
    ) {
        this.categoryRepository = categoryRepository;
        this.brandRepository = brandRepository;
        this.productRepository = productRepository;
        this.variantRepository = variantRepository;
        this.stockAlertRepository = stockAlertRepository;
        this.inventoryRepository = inventoryRepository;
        this.voucherRepository = voucherRepository;
        this.orderRepository = orderRepository;
        this.returnRequestRepository = returnRequestRepository;
        this.questionRepository = questionRepository;
        this.supportMessageRepository = supportMessageRepository;
        this.wishlistItemRepository = wishlistItemRepository;
        this.storeRepository = storeRepository;
        this.cloudinaryService = cloudinaryService;
        this.eventPublisher = eventPublisher;
        this.vnpayTmnCode = vnpayTmnCode;
        this.vnpayHashSecret = vnpayHashSecret;
        this.vnpayPayUrl = vnpayPayUrl;
        this.vnpayReturnUrl = vnpayReturnUrl;
        this.vnpayExpireMinutes = Math.max(1L, vnpayExpireMinutes);
        this.pickupHoldExpireHours = Math.max(1L, pickupHoldExpireHours);
    }

    // --- Role & Branch Scope Enforcement (BUG-02) ---

    public Long resolveScopedStoreId(UserPrincipal actor, Long requestedStoreId) {
        if (actor == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập.");
        }
        if ("ADMIN".equals(actor.role())) {
            return requestedStoreId;
        }
        if ("STAFF".equals(actor.role())) {
            if (actor.storeId() == null) {
                throw new AccessDeniedException("Nhân viên chưa được phân công chi nhánh.");
            }
            if (requestedStoreId != null && !actor.storeId().equals(requestedStoreId)) {
                throw new AccessDeniedException("Bạn không có quyền truy cập dữ liệu của chi nhánh khác.");
            }
            return actor.storeId();
        }
        throw new AccessDeniedException("Tài khoản không có quyền quản trị.");
    }

    public void assertBranchAccess(UserPrincipal actor, Long targetStoreId) {
        if (actor == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập.");
        }
        if ("ADMIN".equals(actor.role())) {
            return;
        }
        if ("STAFF".equals(actor.role()) && actor.storeId() != null && actor.storeId().equals(targetStoreId)) {
            return;
        }
        throw new AccessDeniedException("Bạn không có quyền thao tác trên chi nhánh này.");
    }

    @Cacheable("stores")
    public List<Store> listActiveStores() {
        return storeRepository.findByActiveTrueOrderByIdAsc();
    }

    public List<Store> listManageableStores(UserPrincipal actor) {
        Long scoped = resolveScopedStoreId(actor, null);
        if (scoped == null) {
            return storeRepository.findByActiveTrueOrderByIdAsc();
        }
        return storeRepository.findById(scoped).map(List::of).orElse(List.of());
    }

    // --- Catalog & Inventory Queries ---

    @Cacheable("categories")
    public List<Category> listCategories() { return categoryRepository.findAllByOrderByDisplayOrderAscIdAsc(); }

    @Cacheable("brands")
    public List<Brand> listBrands() { return brandRepository.findAllByOrderByNameAsc(); }

    public List<Brand> listBrandsForCategory(String categorySlug) {
        return listBrandsForCategory(categorySlug, listActiveProducts());
    }

    public List<Brand> listBrandsForCategory(String categorySlug, List<Product> activeProducts) {
        Map<Long, Brand> unique = new LinkedHashMap<>();
        for (Product p : activeProducts) {
            if (!StringUtils.hasText(categorySlug)
                    || p.getCategory().getSlug().equalsIgnoreCase(categorySlug)
                    || p.getCategory().getName().equalsIgnoreCase(categorySlug)) {
                unique.putIfAbsent(p.getBrand().getId(), p.getBrand());
            }
        }
        return unique.values().stream()
                .sorted(Comparator.comparing(Brand::getName, String.CASE_INSENSITIVE_ORDER))
                .toList();
    }

    public CategoryFilterCatalog.CategoryFilterProfile getFilterProfile(String categorySlug) {
        return CategoryFilterCatalog.profileFor(categorySlug);
    }

    @Cacheable("activeProducts")
    public List<Product> listActiveProducts() { return productRepository.findByActiveTrueOrderByFeaturedDescIdAsc(); }
    public List<Product> listAllProducts() { return productRepository.findAllByOrderByIdAsc(); }

    public List<Product> listFeaturedProducts() {
        return selectFeaturedProducts(listActiveProducts());
    }

    public List<Product> selectFeaturedProducts(List<Product> active) {
        List<Product> featured = active.stream().filter(Product::isFeatured).limit(4).toList();
        return featured.isEmpty() ? active.stream().limit(4).toList() : featured;
    }

    public List<Product> listRecentProducts() {
        return selectRecentProducts(listActiveProducts());
    }

    public List<Product> selectRecentProducts(List<Product> active) {
        List<Product> tail = active.stream().filter(p -> !p.isFeatured()).limit(4).toList();
        return tail.isEmpty() ? active.stream().limit(4).toList() : tail;
    }

    public Map<Long, Integer> getStockByProduct(Long storeId) {
        Map<Long, Integer> map = new LinkedHashMap<>();
        List<Object[]> rows = storeId != null
                ? inventoryRepository.sumAvailableStockByStore(storeId)
                : inventoryRepository.sumAvailableStockAllStores();
        for (Object[] row : rows) {
            Long productId = ((Number) row[0]).longValue();
            int available = row[1] == null ? 0 : Math.max(0, ((Number) row[1]).intValue());
            map.put(productId, available);
        }
        return map;
    }

    public List<Product> filterProducts(
            String q, String categorySlug, String brandSlug, String priceRange,
            boolean inStockOnly, String sort, Long storeId
    ) {
        Map<Long, Integer> stockMap = inStockOnly ? getStockByProduct(storeId) : Map.of();
        return filterProductsWithStock(q, categorySlug, brandSlug, priceRange, inStockOnly, sort, stockMap);
    }

    public List<Product> filterProductsWithStock(
            String q, String categorySlug, String brandSlug, String priceRange,
            boolean inStockOnly, String sort, Map<Long, Integer> stockMap
    ) {
        List<String> brands = StringUtils.hasText(brandSlug) ? List.of(brandSlug) : List.of();
        return filterProductsWithStock(q, categorySlug, brands, priceRange, null, null, inStockOnly, false, List.of(), sort, stockMap);
    }

    public List<Product> filterProductsWithStock(
            String q, String categorySlug, List<String> brandSlugs, String priceRange,
            Long minPrice, Long maxPrice, boolean inStockOnly, boolean onSaleOnly,
            List<String> specs, String sort, Map<Long, Integer> stockMap
    ) {
        return filterProductsWithStock(listActiveProducts(), q, categorySlug, brandSlugs, priceRange,
                minPrice, maxPrice, inStockOnly, onSaleOnly, specs, sort, stockMap);
    }

    public List<Product> filterProductsWithStock(
            List<Product> activeProducts, String q, String categorySlug, List<String> brandSlugs, String priceRange,
            Long minPrice, Long maxPrice, boolean inStockOnly, boolean onSaleOnly,
            List<String> specs, String sort, Map<Long, Integer> stockMap
    ) {
        // Accent-insensitive: every word must appear somewhere. A keyword without letters or digits matches nothing.
        List<String> words = StringUtils.hasText(q) ? List.of(ValidationUtils.slugify(q).split("-")) : List.of();
        List<String> normalizedBrands = brandSlugs == null ? List.of()
                : brandSlugs.stream().filter(StringUtils::hasText).map(String::trim).toList();
        CategoryFilterCatalog.CategoryFilterProfile filterProfile = CategoryFilterCatalog.profileFor(categorySlug);
        Long resolvedMin = minPrice != null && minPrice >= 0 ? minPrice : null;
        Long resolvedMax = maxPrice != null && maxPrice >= 0 ? maxPrice : null;
        if (resolvedMin != null && resolvedMax != null && resolvedMin > resolvedMax) {
            long tmp = resolvedMin;
            resolvedMin = resolvedMax;
            resolvedMax = tmp;
        }
        final Long finalMin = resolvedMin;
        final Long finalMax = resolvedMax;
        Map<Long, Integer> resolvedStock = stockMap != null ? stockMap : Map.of();

        List<Product> result = new ArrayList<>(activeProducts.stream()
                .filter(p -> !StringUtils.hasText(categorySlug)
                        || p.getCategory().getSlug().equalsIgnoreCase(categorySlug)
                        || p.getCategory().getName().equalsIgnoreCase(categorySlug))
                .filter(p -> normalizedBrands.isEmpty() || normalizedBrands.stream().anyMatch(b ->
                        p.getBrand().getSlug().equalsIgnoreCase(b) || p.getBrand().getName().equalsIgnoreCase(b)))
                .filter(p -> (finalMin != null || finalMax != null)
                        ? matchesCustomPrice(p.getPrice(), finalMin, finalMax)
                        : CategoryFilterCatalog.matchesPriceBucket(p.getPrice(), categorySlug, priceRange))
                .filter(p -> !inStockOnly || resolvedStock.getOrDefault(p.getId(), 0) > 0)
                .filter(p -> !onSaleOnly || p.getDiscountPercent() > 0)
                .filter(p -> CategoryFilterCatalog.matchesFilterKeys(p, filterProfile, specs))
                .filter(p -> words.isEmpty() || matchesAllWords(p, words))
                .toList());

        if ("price_asc".equalsIgnoreCase(sort)) {
            result.sort(Comparator.comparingLong(Product::getPrice));
        } else if ("price_desc".equalsIgnoreCase(sort)) {
            result.sort(Comparator.comparingLong(Product::getPrice).reversed());
        } else if ("discount_desc".equalsIgnoreCase(sort)) {
            result.sort(Comparator.comparingInt(Product::getDiscountPercent).reversed()
                    .thenComparingLong(Product::getPrice));
        } else if ("newest".equalsIgnoreCase(sort)) {
            result.sort(Comparator.comparing(Product::getCreatedAt, Comparator.nullsLast(Comparator.naturalOrder())).reversed()
                    .thenComparing(Comparator.comparingLong(Product::getId).reversed()));
        }
        return result;
    }

    private static boolean matchesAllWords(Product p, List<String> words) {
        String text = ValidationUtils.slugify(String.join(" ", p.getName(), p.getSku(), p.getCategory().getName(),
                p.getBrand().getName(), p.getDescription()));
        return words.stream().allMatch(w -> !w.isEmpty() && text.contains(w));
    }

    private static boolean matchesCustomPrice(long price, Long minPrice, Long maxPrice) {
        if (minPrice != null && price < minPrice) return false;
        if (maxPrice != null && price > maxPrice) return false;
        return true;
    }

    public Optional<Product> findActiveProduct(Long productId) {
        return productRepository.findById(productId).filter(Product::isActive);
    }

    public Optional<Product> findProductBySlug(String slug) {
        if (!StringUtils.hasText(slug)) {
            return Optional.empty();
        }
        return productRepository.findBySlug(slug.trim()).filter(Product::isActive);
    }

    public List<BranchInventory> getProductBranchStocks(Long productId) {
        return inventoryRepository.findByProductIdOrderByStoreIdAsc(productId);
    }

    public List<ProductQuestion> getProductQuestions(Long productId) {
        return questionRepository.findByProductIdOrderByCreatedAtDesc(productId);
    }

    // --- Product Variants, Recently Viewed & Stock Alerts (TV2) ---

    public List<ProductVariant> listAllProductVariants() {
        return variantRepository.findAllByOrderByProductIdAscPriceAscIdAsc();
    }

    public List<ProductVariant> listProductVariants(Long productId) {
        return variantRepository.findByProductIdOrderByPriceAscIdAsc(productId);
    }

    public List<ProductVariant> listActiveProductVariants(Long productId) {
        return variantRepository.findByProductIdAndActiveTrueOrderByPriceAscIdAsc(productId);
    }

    public Set<Long> findProductIdsWithActiveVariants(java.util.Collection<Long> productIds) {
        if (productIds == null || productIds.isEmpty()) {
            return Set.of();
        }
        return variantRepository.findActiveProductIdsWithVariants(productIds);
    }

    public Map<Long, String> findFirstActiveVariantSkuByProduct(java.util.Collection<Long> productIds) {
        if (productIds == null || productIds.isEmpty()) {
            return Map.of();
        }
        Map<Long, String> firstSku = new LinkedHashMap<>();
        for (Object[] row : variantRepository.findActiveVariantSkusByProductIds(productIds)) {
            Long productId = ((Number) row[0]).longValue();
            String sku = (String) row[1];
            firstSku.putIfAbsent(productId, sku);
        }
        return firstSku;
    }

    public List<Product> getRecentlyViewedProducts(List<Long> productIds, Long excludeProductId) {
        if (productIds == null || productIds.isEmpty()) {
            return List.of();
        }
        Map<Long, Product> activeById = new LinkedHashMap<>();
        for (Product p : productRepository.findAllById(productIds)) {
            if (p.isActive()) {
                activeById.put(p.getId(), p);
            }
        }
        List<Product> ordered = new ArrayList<>();
        for (Long id : productIds) {
            if (id == null || Objects.equals(id, excludeProductId)) {
                continue;
            }
            Product found = activeById.get(id);
            if (found != null) {
                ordered.add(found);
                if (ordered.size() >= 6) {
                    break;
                }
            }
        }
        return ordered;
    }

    @Transactional
    public boolean subscribeStockAlert(String productSlug, Long storeId, String rawEmail, UserPrincipal currentUser) {
        Product product = findProductBySlug(productSlug)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm đang kinh doanh."));
        if (storeId == null) {
            throw new IllegalArgumentException("Vui lòng chọn chi nhánh muốn nhận thông báo khi có hàng.");
        }
        Store store = storeRepository.findById(storeId)
                .filter(Store::isActive)
                .orElseThrow(() -> new IllegalArgumentException("Chi nhánh không tồn tại hoặc đã ngừng hoạt động."));

        String email = StringUtils.hasText(rawEmail)
                ? rawEmail.trim()
                : (currentUser != null && StringUtils.hasText(currentUser.email()) ? currentUser.email().trim() : "");
        if (!ValidationUtils.isValidEmail(email)) {
            throw new IllegalArgumentException("Vui lòng nhập địa chỉ email hợp lệ để nhận thông báo có hàng.");
        }

        Optional<BranchInventory> invOpt = inventoryRepository.findByStoreIdAndProductId(store.getId(), product.getId());
        if (invOpt.isPresent() && invOpt.get().getAvailable() > 0) {
            throw new IllegalArgumentException("Sản phẩm hiện đang còn hàng tại chi nhánh " + store.getCode() + ", bạn có thể đặt mua ngay.");
        }

        if (stockAlertRepository.existsByProductIdAndStoreIdAndEmailIgnoreCaseAndNotifiedFalse(
                product.getId(), store.getId(), email)) {
            return false;
        }

        StockAlert alert = new StockAlert();
        alert.setProduct(product);
        alert.setStore(store);
        alert.setUserId(currentUser != null ? currentUser.id() : null);
        alert.setEmail(email);
        alert.setNotified(false);
        stockAlertRepository.save(alert);
        return true;
    }

    // --- Session Cart, Save-for-later, Compare, Wishlist (BUG-08: Empty by Default) ---

    @SuppressWarnings("unchecked")
    private Map<CartKey, Integer> getOrInitCart(HttpSession session) {
        Map<CartKey, Integer> cart = (Map<CartKey, Integer>) session.getAttribute(SESSION_CART);
        if (cart == null) {
            cart = new LinkedHashMap<>();
            session.setAttribute(SESSION_CART, cart);
        }
        return cart;
    }

    @SuppressWarnings("unchecked")
    private Set<CartKey> getOrInitSaved(HttpSession session) {
        Set<CartKey> saved = (Set<CartKey>) session.getAttribute(SESSION_SAVED);
        if (saved == null) {
            saved = new LinkedHashSet<>();
            session.setAttribute(SESSION_SAVED, saved);
        }
        return saved;
    }

    /** Resolves a cart key to what is on sale now; empty when the product or the chosen variant is gone. */
    private Optional<CartLine> resolveLine(CartKey key, int quantity, int stock) {
        if (key == null || key.productId() == null) return Optional.empty();
        Optional<Product> product = productRepository.findById(key.productId()).filter(Product::isActive);
        if (product.isEmpty()) return Optional.empty();
        if (key.variantId() == null) return Optional.of(new CartLine(product.get(), null, quantity, stock));
        return variantRepository.findById(key.variantId())
                .filter(v -> v.isActive() && v.getProduct().getId().equals(key.productId()))
                .map(v -> new CartLine(product.get(), v, quantity, stock));
    }

    @SuppressWarnings("unchecked")
    private Set<Long> getOrInitSet(HttpSession session, String key) {
        Set<Long> set = (Set<Long>) session.getAttribute(key);
        if (set == null) {
            set = new LinkedHashSet<>();
            session.setAttribute(key, set);
        }
        return set;
    }

    public int getCartCount(HttpSession session) {
        if (session == null) return 0;
        @SuppressWarnings("unchecked")
        Map<CartKey, Integer> cart = (Map<CartKey, Integer>) session.getAttribute(SESSION_CART);
        if (cart == null) return 0;
        return cart.values().stream().mapToInt(Integer::intValue).sum();
    }

    public List<CartLine> getCartLines(HttpSession session, Long storeId) {
        Map<CartKey, Integer> cart = getOrInitCart(session);
        if (cart.isEmpty()) {
            return List.of();
        }
        Map<Long, Integer> stockMap = getStockByProduct(storeId);
        List<CartLine> lines = new ArrayList<>();
        for (Map.Entry<CartKey, Integer> e : cart.entrySet()) {
            resolveLine(e.getKey(), Math.max(1, e.getValue()), stockMap.getOrDefault(e.getKey().productId(), 0))
                    .ifPresent(lines::add);
        }
        return lines;
    }

    /** Drops lines that are no longer on sale and returns their names, so the customer can be told. */
    public List<String> pruneCart(HttpSession session) {
        List<String> removed = new ArrayList<>();
        getOrInitCart(session).keySet().removeIf(key -> {
            if (resolveLine(key, 1, 0).isPresent()) return false;
            removed.add(productRepository.findById(key.productId()).map(Product::getName).orElse("Sản phẩm đã xóa"));
            return true;
        });
        return removed;
    }

    public List<CartLine> getSavedForLater(HttpSession session) {
        List<CartLine> list = new ArrayList<>();
        for (CartKey key : getOrInitSaved(session)) resolveLine(key, 1, 0).ifPresent(list::add);
        return list;
    }

    public boolean addToCart(HttpSession session, Long productId, int delta) {
        return addToCart(session, productId, null, delta);
    }

    public boolean addToCart(HttpSession session, Long productId, Long variantId, int delta) {
        CartKey key = new CartKey(productId, variantId);
        if (delta <= 0 || resolveLine(key, 1, 0).isEmpty()) return false;
        Map<CartKey, Integer> cart = getOrInitCart(session);
        cart.put(key, (int) Math.min(20L, (long) cart.getOrDefault(key, 0) + delta));
        getOrInitSaved(session).remove(key);
        return true;
    }

    public void updateCartQty(HttpSession session, Long productId, Long variantId, int qty) {
        CartKey key = new CartKey(productId, variantId);
        Map<CartKey, Integer> cart = getOrInitCart(session);
        if (qty <= 0) {
            cart.remove(key);
        } else if (resolveLine(key, 1, 0).isPresent()) {
            cart.put(key, Math.min(20, qty));
        }
        revalidateSessionVoucher(session);
    }

    public void removeFromCart(HttpSession session, Long productId, Long variantId) {
        getOrInitCart(session).remove(new CartKey(productId, variantId));
        revalidateSessionVoucher(session);
    }

    public void saveCartItemForLater(HttpSession session, Long productId, Long variantId) {
        CartKey key = new CartKey(productId, variantId);
        getOrInitCart(session).remove(key);
        if (resolveLine(key, 1, 0).isPresent()) {
            getOrInitSaved(session).add(key);
        }
        revalidateSessionVoucher(session);
    }

    /** Category vouchers count only the matching lines, both for the discount and the minimum order value. */
    public long calculateDiscount(Voucher voucher, List<CartLine> lines) {
        return voucher.calculateDiscount(lines.stream()
                .filter(l -> voucher.coversCategory(l.product().getCategory().getSlug()))
                .mapToLong(CartLine::lineTotal).sum());
    }

    private void revalidateSessionVoucher(HttpSession session) {
        String code = getAppliedVoucherCode(session);
        if (!StringUtils.hasText(code)) {
            return;
        }
        List<CartLine> lines = getCartLines(session, null);
        boolean stillValid = voucherRepository.findByCodeIgnoreCase(code.trim())
                .filter(v -> calculateDiscount(v, lines) > 0)
                .isPresent();
        if (!stillValid) {
            session.removeAttribute(SESSION_VOUCHER);
        }
    }

    public String getAppliedVoucherCode(HttpSession session) {
        Object code = session.getAttribute(SESSION_VOUCHER);
        return code instanceof String s ? s : "";
    }

    public Optional<Voucher> previewAppliedVoucher(HttpSession session, List<CartLine> lines) {
        String code = getAppliedVoucherCode(session);
        if (!StringUtils.hasText(code)) {
            return Optional.empty();
        }
        Optional<Voucher> valid = voucherRepository.findByCodeIgnoreCase(code.trim())
                .filter(v -> calculateDiscount(v, lines) > 0);
        if (valid.isEmpty()) {
            session.removeAttribute(SESSION_VOUCHER);
        }
        return valid;
    }

    public Optional<Voucher> applyVoucherToSession(HttpSession session, String code, List<CartLine> lines) {
        if (!StringUtils.hasText(code)) {
            session.removeAttribute(SESSION_VOUCHER);
            return Optional.empty();
        }
        Optional<Voucher> opt = voucherRepository.findByCodeIgnoreCase(code.trim());
        if (opt.isPresent() && calculateDiscount(opt.get(), lines) > 0) {
            session.setAttribute(SESSION_VOUCHER, opt.get().getCode());
            return opt;
        }
        session.removeAttribute(SESSION_VOUCHER);
        return Optional.empty();
    }

    public record CompareSpecRow(String label, List<String> values) {}
    public record CompareSpecGroup(String group, List<CompareSpecRow> rows) {}

    public List<Product> getCompareProducts(HttpSession session) {
        Set<Long> set = getOrInitSet(session, SESSION_COMPARE);
        List<Product> list = new ArrayList<>();
        Long expectedCategoryId = null;
        java.util.Iterator<Long> it = set.iterator();
        while (it.hasNext()) {
            Long id = it.next();
            Optional<Product> found = productRepository.findById(id).filter(Product::isActive);
            if (found.isEmpty()) {
                it.remove();
                continue;
            }
            Product p = found.get();
            Long catId = p.getCategory() != null ? p.getCategory().getId() : null;
            if (expectedCategoryId == null) {
                expectedCategoryId = catId;
            } else if (!Objects.equals(expectedCategoryId, catId)) {
                // Keep compare list strictly same-category even if an older session had mixed items.
                it.remove();
                continue;
            }
            list.add(p);
        }
        return list;
    }

    public enum ToggleResult { ADDED, REMOVED, FULL, NOT_FOUND, CATEGORY_MISMATCH }

    public ToggleResult toggleCompare(HttpSession session, Long productId) {
        Set<Long> set = getOrInitSet(session, SESSION_COMPARE);
        if (set.remove(productId)) return ToggleResult.REMOVED;
        Optional<Product> targetOpt = findActiveProduct(productId);
        if (targetOpt.isEmpty()) return ToggleResult.NOT_FOUND;
        // Products no longer sold are hidden from the page, so they must not use up a slot.
        set.removeIf(id -> findActiveProduct(id).isEmpty());
        Product target = targetOpt.get();
        Long targetCategoryId = target.getCategory() != null ? target.getCategory().getId() : null;
        for (Long existingId : set) {
            Optional<Product> existingOpt = findActiveProduct(existingId);
            if (existingOpt.isPresent()) {
                Long existingCategoryId = existingOpt.get().getCategory() != null
                        ? existingOpt.get().getCategory().getId() : null;
                if (!Objects.equals(existingCategoryId, targetCategoryId)) {
                    return ToggleResult.CATEGORY_MISMATCH;
                }
                break;
            }
        }
        if (set.size() >= 4) return ToggleResult.FULL;
        set.add(productId);
        return ToggleResult.ADDED;
    }

    public List<Product> listSameCategoryCompareCandidates(List<Product> compareItems) {
        if (compareItems == null || compareItems.isEmpty() || compareItems.get(0).getCategory() == null) {
            return List.of();
        }
        Long categoryId = compareItems.get(0).getCategory().getId();
        Set<Long> comparedIds = compareItems.stream().map(Product::getId).collect(Collectors.toSet());
        return listActiveProducts().stream()
                .filter(p -> p.getCategory() != null && Objects.equals(categoryId, p.getCategory().getId()))
                .filter(p -> !comparedIds.contains(p.getId()))
                .toList();
    }

    public List<CompareSpecGroup> buildCompareSpecGroups(List<Product> compareItems) {
        if (compareItems == null || compareItems.isEmpty()) {
            return List.of();
        }
        List<Map<String, String>> valuesByProduct = new ArrayList<>(compareItems.size());
        List<List<Product.SpecGroup>> specsByProduct = new ArrayList<>(compareItems.size());
        for (Product product : compareItems) {
            List<Product.SpecGroup> groups = product.getDetailedSpecs();
            specsByProduct.add(groups);
            Map<String, String> flat = new LinkedHashMap<>();
            for (Product.SpecGroup sg : groups) {
                for (Product.SpecItem si : sg.items()) {
                    if (si == null || !StringUtils.hasText(si.label())) continue;
                    String key = si.label().trim().toLowerCase(Locale.ROOT);
                    flat.putIfAbsent(key, StringUtils.hasText(si.value()) ? si.value().trim() : "—");
                }
            }
            valuesByProduct.add(flat);
        }

        Map<String, String> groupDisplayNames = new LinkedHashMap<>();
        Map<String, List<CompareSpecRow>> rowsByGroupKey = new LinkedHashMap<>();
        Set<String> seenLabelKeys = new LinkedHashSet<>();

        for (List<Product.SpecGroup> groups : specsByProduct) {
            for (Product.SpecGroup sg : groups) {
                String groupLabel = sg.group().trim();
                String groupKey = groupLabel.toLowerCase(Locale.ROOT);
                for (Product.SpecItem si : sg.items()) {
                    if (si == null || !StringUtils.hasText(si.label())) continue;
                    String labelText = si.label().trim();
                    String labelKey = labelText.toLowerCase(Locale.ROOT);
                    if (!seenLabelKeys.add(labelKey)) continue;

                    groupDisplayNames.putIfAbsent(groupKey, groupLabel);
                    List<String> rowValues = new ArrayList<>(compareItems.size());
                    for (Map<String, String> productSpecs : valuesByProduct) {
                        rowValues.add(productSpecs.getOrDefault(labelKey, "—"));
                    }
                    rowsByGroupKey.computeIfAbsent(groupKey, k -> new ArrayList<>())
                            .add(new CompareSpecRow(labelText, rowValues));
                }
            }
        }

        List<CompareSpecGroup> result = new ArrayList<>(rowsByGroupKey.size());
        for (Map.Entry<String, List<CompareSpecRow>> entry : rowsByGroupKey.entrySet()) {
            if (!entry.getValue().isEmpty()) {
                result.add(new CompareSpecGroup(groupDisplayNames.get(entry.getKey()), entry.getValue()));
            }
        }
        return result;
    }

    public boolean isWishlisted(HttpSession session, UserPrincipal user, Long productId) {
        return user != null && user.id() != null
                ? wishlistItemRepository.findByUserIdAndProductId(user.id(), productId).isPresent()
                : getOrInitSet(session, SESSION_GUEST_WISHLIST).contains(productId);
    }

    /** Saved likes of all accounts, plus the current guest's own, which lives only in the session. */
    public long countWishlisted(HttpSession session, UserPrincipal user, Long productId) {
        boolean guestLike = (user == null || user.id() == null) && isWishlisted(session, user, productId);
        return wishlistItemRepository.countByProductId(productId) + (guestLike ? 1 : 0);
    }

    @Transactional(readOnly = true)
    public List<Product> getWishlistProducts(HttpSession session, UserPrincipal user) {
        if (user != null && user.id() != null) {
            return wishlistItemRepository.findByUserIdOrderByCreatedAtDesc(user.id())
                    .stream().map(WishlistItem::getProduct).filter(Product::isActive).toList();
        }
        Set<Long> guest = getOrInitSet(session, SESSION_GUEST_WISHLIST);
        List<Product> list = new ArrayList<>();
        for (Long id : guest) productRepository.findById(id).filter(Product::isActive).ifPresent(list::add);
        return list;
    }

    @Transactional
    public ToggleResult toggleWishlist(HttpSession session, UserPrincipal user, Long productId) {
        Optional<Product> pOpt = productRepository.findById(productId).filter(Product::isActive);
        if (pOpt.isEmpty()) return ToggleResult.NOT_FOUND;
        if (user != null && user.id() != null) {
            Optional<WishlistItem> existing = wishlistItemRepository.findByUserIdAndProductId(user.id(), productId);
            if (existing.isPresent()) {
                wishlistItemRepository.delete(existing.get());
                return ToggleResult.REMOVED;
            }
            WishlistItem w = new WishlistItem();
            w.setUserId(user.id());
            w.setProduct(pOpt.get());
            wishlistItemRepository.save(w);
            return ToggleResult.ADDED;
        }
        Set<Long> guest = getOrInitSet(session, SESSION_GUEST_WISHLIST);
        if (guest.contains(productId)) {
            guest.remove(productId);
            return ToggleResult.REMOVED;
        }
        guest.add(productId);
        return ToggleResult.ADDED;
    }

    // --- Real Checkout, Stock Locking, Atomic Voucher & VNPay Verification ---

    public String issueCheckoutToken(HttpSession session) {
        synchronized (WebUtils.getSessionMutex(session)) {
            @SuppressWarnings("unchecked")
            Set<String> tokens = (Set<String>) session.getAttribute(SESSION_CHECKOUT_TOKENS);
            if (tokens == null) {
                tokens = new LinkedHashSet<>();
                session.setAttribute(SESSION_CHECKOUT_TOKENS, tokens);
            }
            while (tokens.size() >= 16) {
                String oldest = tokens.iterator().next();
                tokens.remove(oldest);
            }
            String token = UUID.randomUUID().toString();
            tokens.add(token);
            return token;
        }
    }

    @Transactional
    public ShopOrder placeOrder(
            HttpSession session, UserPrincipal user, Long storeId,
            String customerName, String customerPhone, String customerEmail,
            String shippingAddress, String fulfillmentType, String paymentMethod, String voucherCodeInput
    ) {
        return placeOrder(session, user, storeId, customerName, customerPhone, customerEmail,
                shippingAddress, fulfillmentType, paymentMethod, voucherCodeInput, null);
    }

    @Transactional
    public ShopOrder placeOrder(
            HttpSession session, UserPrincipal user, Long storeId,
            String customerName, String customerPhone, String customerEmail,
            String shippingAddress, String fulfillmentType, String paymentMethod,
            String voucherCodeInput, String checkoutToken
    ) {
        if (user == null || user.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để đặt hàng.");
        }
        synchronized (WebUtils.getSessionMutex(session)) {
            String trimmedToken = StringUtils.hasText(checkoutToken) ? checkoutToken.trim() : null;
            String idemKey = null;
            if (trimmedToken != null) {
                if (trimmedToken.length() > 64) {
                    throw new IllegalArgumentException("Mã phiên đặt hàng không hợp lệ.");
                }
                idemKey = user.id() + ":" + trimmedToken;
                Optional<ShopOrder> existing = orderRepository.findByIdempotencyKey(idemKey);
                if (existing.isPresent()) {
                    return existing.get();
                }
                @SuppressWarnings("unchecked")
                Set<String> issuedTokens = (Set<String>) session.getAttribute(SESSION_CHECKOUT_TOKENS);
                if (issuedTokens == null || !issuedTokens.contains(trimmedToken)) {
                    throw new IllegalArgumentException("Phiên đặt hàng đã hết hiệu lực hoặc đã được xử lý.");
                }
            }

            List<String> removed = pruneCart(session);
            if (!removed.isEmpty()) {
                throw new IllegalArgumentException("Đã gỡ khỏi giỏ vì ngừng bán: " + String.join(", ", removed)
                        + ". Vui lòng kiểm tra lại đơn hàng.");
            }
            List<CartLine> rawLines = getCartLines(session, storeId);
            if (rawLines.isEmpty()) {
                throw new IllegalArgumentException("Giỏ hàng đang trống.");
            }
            if (!StringUtils.hasText(customerName)) {
                throw new IllegalArgumentException("Vui lòng nhập họ tên người nhận hàng.");
            }
            String cleanCustomerName = ValidationUtils.requireMaxLength(customerName, 150, "Họ tên người nhận");
            if (!ValidationUtils.isValidVietnamPhone(customerPhone)) {
                throw new IllegalArgumentException("Số điện thoại người nhận không hợp lệ (gồm 10-11 chữ số bắt đầu bằng 0).");
            }
            String cleanPhone = ValidationUtils.normalizePhone(customerPhone);
            String resolvedEmail = StringUtils.hasText(customerEmail)
                    ? customerEmail.trim()
                    : (StringUtils.hasText(user.email()) ? user.email().trim() : "");
            if (StringUtils.hasText(resolvedEmail) && !ValidationUtils.isValidEmail(resolvedEmail)) {
                throw new IllegalArgumentException("Địa chỉ email nhận thông báo đơn hàng không hợp lệ.");
            }

            String normPayment = "COD".equalsIgnoreCase(paymentMethod) ? "COD" : "VNPAY";
            String normFulfillment = "DELIVERY".equalsIgnoreCase(fulfillmentType) ? "DELIVERY" : "PICKUP";
            if ("DELIVERY".equals(normFulfillment) && !StringUtils.hasText(shippingAddress)) {
                throw new IllegalArgumentException("Vui lòng nhập địa chỉ giao hàng tận nơi.");
            }
            String cleanShippingAddr = "DELIVERY".equals(normFulfillment)
                    ? ValidationUtils.requireMaxLength(shippingAddress, 255, "Địa chỉ giao hàng")
                    : "";

            Store store = (storeId != null
                    ? storeRepository.findById(storeId).filter(Store::isActive)
                    : storeRepository.findByActiveTrueOrderByIdAsc().stream().findFirst())
                    .orElseThrow(() -> new IllegalArgumentException(
                            "Chi nhánh không tồn tại hoặc đã đóng cửa. Vui lòng chọn chi nhánh khác."));

            // Sort lines by product ID to prevent deadlocks when updating multiple BranchInventory rows
            List<CartLine> lines = new ArrayList<>(rawLines);
            lines.sort(Comparator.comparingLong(l -> l.product().getId()));

            long subtotal = 0L;
            for (CartLine line : lines) {
                Product prod = productRepository.findById(line.product().getId())
                        .filter(Product::isActive)
                        .orElseThrow(() -> new IllegalArgumentException("Sản phẩm " + line.product().getName() + " hiện đã ngừng kinh doanh."));
                if (line.quantity() <= 0) {
                    throw new IllegalArgumentException("Số lượng đặt hàng không hợp lệ.");
                }
                if (inventoryRepository.findByStoreIdAndProductId(store.getId(), prod.getId()).isEmpty()) {
                    throw new IllegalArgumentException("Chi nhánh " + store.getCode() + " chưa phân bổ tồn kho cho sản phẩm " + prod.getName() + ".");
                }
                int deducted = inventoryRepository.decrementStockIfAvailable(store.getId(), prod.getId(), line.quantity(), Instant.now());
                if (deducted == 0) {
                    int remaining = inventoryRepository.findByStoreIdAndProductId(store.getId(), prod.getId())
                            .map(BranchInventory::getAvailable)
                            .orElse(0);
                    throw new IllegalArgumentException("Sản phẩm " + prod.getName() + " tại chi nhánh " + store.getCode()
                            + " chỉ còn " + remaining + " máy khả dụng.");
                }
                subtotal += line.lineTotal();
            }

            boolean explicitVoucherSubmitted = StringUtils.hasText(voucherCodeInput);
            String activeVoucher = explicitVoucherSubmitted ? voucherCodeInput.trim() : getAppliedVoucherCode(session);
            long discount = 0L;
            String appliedCode = null;
            if (StringUtils.hasText(activeVoucher)) {
                Optional<Voucher> vOpt = voucherRepository.findByCodeIgnoreCase(activeVoucher);
                if (vOpt.isEmpty()) {
                    if (explicitVoucherSubmitted) {
                        throw new IllegalArgumentException("Mã giảm giá không tồn tại.");
                    }
                    session.removeAttribute(SESSION_VOUCHER);
                } else {
                    Voucher v = vOpt.get();
                    String conditionError = v.conditionError(normPayment, normFulfillment, store);
                    if (conditionError != null) {
                        throw new IllegalArgumentException(conditionError + " Hãy đổi lựa chọn hoặc gỡ mã ở giỏ hàng.");
                    }
                    long calc = calculateDiscount(v, lines);
                    if (calc <= 0) {
                        if (explicitVoucherSubmitted) {
                            throw new IllegalArgumentException("Mã giảm giá không hợp lệ, đã hết hạn hoặc chưa đủ giá trị sản phẩm tối thiểu.");
                        }
                        session.removeAttribute(SESSION_VOUCHER);
                    } else {
                        int updated = voucherRepository.incrementUsageIfAvailable(v.getId());
                        if (updated == 0) {
                            if (explicitVoucherSubmitted) {
                                throw new IllegalArgumentException("Mã giảm giá " + v.getCode() + " vừa hết lượt sử dụng.");
                            }
                            session.removeAttribute(SESSION_VOUCHER);
                        } else {
                            discount = calc;
                            appliedCode = v.getCode();
                        }
                    }
                }
            }

            String datePart = DateTimeFormatter.ofPattern("yyyyMMdd").format(LocalDate.now(Voucher.VN_ZONE));
            String randPart = UUID.randomUUID().toString().replace("-", "").substring(0, 8).toUpperCase(Locale.ROOT);
            ShopOrder order = new ShopOrder();
            order.setOrderCode("TC-" + datePart + "-" + randPart);
            order.setIdempotencyKey(idemKey);
            order.setUserId(user.id());
            order.setStoreId(store.getId());
            order.setStoreCode(store.getCode());
            order.setCustomerName(cleanCustomerName);
            order.setCustomerPhone(cleanPhone);
            order.setCustomerEmail(resolvedEmail);
            order.setFulfillmentType(normFulfillment);
            String pickupAddr = "Nhận tại quầy " + store.getCode() + " · " + store.getAddress();
            order.setShippingAddress("PICKUP".equals(normFulfillment)
                    ? (pickupAddr.length() > 255 ? pickupAddr.substring(0, 255) : pickupAddr)
                    : cleanShippingAddr);
            order.setPaymentMethod(normPayment);
            order.setPaymentStatus("UNPAID");
            order.setStatus("PICKUP".equals(normFulfillment) ? "READY_PICKUP" : "PENDING");
            order.setSubtotal(subtotal);
            order.setDiscountAmount(discount);
            order.setVoucherCode(appliedCode);
            order.setTotalAmount(Math.max(0L, subtotal - discount));
            if (order.getTotalAmount() == 0L) {
                order.setPaymentStatus("PAID"); // nothing to collect, and VNPay rejects a zero amount
            }

            for (CartLine line : lines) {
                OrderItem item = new OrderItem();
                item.setOrder(order);
                item.setProductId(line.product().getId());
                item.setVariantId(line.getVariantId());
                item.setVariantLabel(line.getVariantLabel());
                item.setSku(line.getSku());
                item.setProductName(line.product().getName());
                item.setImageUrl(line.getImageUrl());
                item.setUnitPrice(line.getUnitPrice());
                item.setQuantity(line.quantity());
                order.getItems().add(item);
            }

            ShopOrder saved = orderRepository.saveAndFlush(order);
            session.setAttribute(SESSION_CART, new LinkedHashMap<CartKey, Integer>());
            session.removeAttribute(SESSION_VOUCHER);
            if (trimmedToken != null) {
                @SuppressWarnings("unchecked")
                Set<String> issuedTokens = (Set<String>) session.getAttribute(SESSION_CHECKOUT_TOKENS);
                if (issuedTokens != null) {
                    issuedTokens.remove(trimmedToken);
                }
            }
            if (eventPublisher != null) {
                eventPublisher.publishEvent(new OrderCreatedEvent(
                        saved.getId(), saved.getOrderCode(), saved.getStoreId(), saved.getUserId(), saved.getCustomerEmail()
                ));
            }
            return saved;
        }
    }

    private ShopOrder requireOwner(Optional<ShopOrder> found, UserPrincipal user) {
        if (user == null || user.id() == null) throw new AccessDeniedException("Vui lòng đăng nhập.");
        return found.filter(order -> user.id().equals(order.getUserId()))
                .orElseThrow(() -> new AccessDeniedException("Bạn không có quyền truy cập đơn hàng này."));
    }

    @Transactional
    public void cancelMyOrder(Long id, UserPrincipal user) {
        ShopOrder order = requireOwner(orderRepository.findByIdForUpdate(id), user);
        if (!order.isCustomerCancellable()) {
            throw new IllegalArgumentException("Chỉ có thể hủy đơn chờ xác nhận hoặc chờ nhận tại quầy và chưa thanh toán.");
        }
        String previousStatus = order.getStatus();
        restoreOrderStockAndVoucherOnce(order);
        order.setStatus("CANCELLED");
        order.setPaymentStatus("FAILED");
        orderRepository.save(order);
        eventPublisher.publishEvent(new OrderStatusChangedEvent(id, order.getOrderCode(),
                order.getStoreId(), user.id(), previousStatus, "CANCELLED"));
    }

    @Transactional(readOnly = true)
    public String reorder(Long id, UserPrincipal user, Long storeId, HttpSession session) {
        ShopOrder order = requireOwner(orderRepository.findById(id), user);
        if (storeId != null && storeRepository.findById(storeId).filter(Store::isActive).isEmpty()) {
            throw new IllegalArgumentException("Chi nhánh đã chọn không còn hoạt động. Hãy chọn chi nhánh khác.");
        }
        Map<Long, Integer> stockByProduct = getStockByProduct(storeId); // null means every branch
        Map<CartKey, Integer> cart = getOrInitCart(session);
        List<String> limited = new ArrayList<>();
        int added = 0;
        for (OrderItem item : order.getItems()) {
            Long productId = item.getProductId();
            if (item.getVariantId() == null && productId != null
                    && (StringUtils.hasText(item.getVariantLabel()) || !listActiveProductVariants(productId).isEmpty())) {
                limited.add(item.getProductName() + " (hãy chọn lại phiên bản)");
                continue;
            }
            int available = stockByProduct.getOrDefault(productId, 0);
            // Variants share the product's stock, so every line of this product counts.
            int inCart = cart.entrySet().stream().filter(e -> e.getKey().productId().equals(productId))
                    .mapToInt(Map.Entry::getValue).sum();
            int room = Math.min(20 - cart.getOrDefault(new CartKey(productId, item.getVariantId()), 0), available - inCart);
            int qty = Math.min(room, item.getQuantity());
            if (qty <= 0 || !addToCart(session, productId, item.getVariantId(), qty)) {
                limited.add(item.getProductName() + (available == 0 ? " (hết hàng)" : " (không thể thêm)"));
                continue;
            }
            added += qty;
            if (qty < item.getQuantity()) limited.add(item.getProductName() + " (chỉ thêm " + qty + ")");
        }
        String result = "Đã thêm " + added + " sản phẩm vào giỏ.";
        if (!limited.isEmpty()) result += " " + String.join(", ", limited);
        if (added == 0) throw new IllegalArgumentException(result);
        return result;
    }

    @Transactional(readOnly = true)
    public List<ShopOrder> listCustomerOrders(UserPrincipal user) {
        if (user == null || user.id() == null) {
            return List.of();
        }
        return orderRepository.findByUserIdOrderByCreatedAtDescIdDesc(user.id());
    }

    @Transactional(readOnly = true)
    public Optional<ShopOrder> getAuthorizedOrderByCode(String code, UserPrincipal actor) {
        if (actor == null || actor.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để xem đơn hàng.");
        }
        if (!StringUtils.hasText(code)) {
            return Optional.empty();
        }
        String trimmed = code.trim();
        if (!ORDER_CODE_PATTERN.matcher(trimmed).matches()) {
            return Optional.empty();
        }
        Optional<ShopOrder> opt = orderRepository.findByOrderCode(trimmed);
        if (opt.isEmpty()) {
            return Optional.empty();
        }
        ShopOrder order = opt.get();
        if ("ADMIN".equals(actor.role())) {
            return Optional.of(order);
        }
        if (order.getUserId() != null && order.getUserId().equals(actor.id())) {
            return Optional.of(order);
        }
        throw new AccessDeniedException("Bạn không có quyền truy cập đơn hàng này.");
    }

    public boolean isVnpayPaymentPending(ShopOrder order) {
        return order != null
                && "VNPAY".equalsIgnoreCase(order.getPaymentMethod())
                && "UNPAID".equalsIgnoreCase(order.getPaymentStatus())
                && !"CANCELLED".equalsIgnoreCase(order.getStatus())
                && !"RETURNED".equalsIgnoreCase(order.getStatus());
    }

    public Optional<String> buildVnpayUrlForOrder(ShopOrder order, String clientIp) {
        if (!isVnpayPaymentPending(order)
                || order.getTotalAmount() <= 0
                || !StringUtils.hasText(vnpayTmnCode)
                || !StringUtils.hasText(vnpayHashSecret)
                || !StringUtils.hasText(vnpayPayUrl)
                || !StringUtils.hasText(vnpayReturnUrl)) {
            return Optional.empty();
        }
        return Optional.of(VnpaySignatureVerifier.buildPaymentUrl(
                vnpayPayUrl,
                vnpayTmnCode,
                vnpayHashSecret,
                vnpayReturnUrl,
                order.getOrderCode(),
                order.getTotalAmount(),
                clientIp,
                vnpayExpireMinutes
        ));
    }

    public record PaymentConfirmed(String email, String code, String total) {}

    private void confirmVnpay(ShopOrder order, Map<String, String> params) {
        order.setPaymentStatus("PAID");
        order.setPaymentTxnRef(params.getOrDefault("vnp_TransactionNo", order.getOrderCode()));
        orderRepository.save(order);
        if (eventPublisher != null && StringUtils.hasText(order.getCustomerEmail())) {
            eventPublisher.publishEvent(new PaymentConfirmed(
                    order.getCustomerEmail(), order.getOrderCode(), order.getTotalFormatted()));
        }
    }

    private static boolean isVnpaySuccess(Map<String, String> params) {
        String response = params.get("vnp_ResponseCode");
        return "00".equals(response) && "00".equals(params.getOrDefault("vnp_TransactionStatus", response));
    }

    /** Money arrived for an order that was already cancelled: keep the transaction and queue a manual refund. */
    private boolean recordLateVnpayPayment(ShopOrder order, Map<String, String> params) {
        if (!"CANCELLED".equalsIgnoreCase(order.getStatus())
                || !Set.of("UNPAID", "FAILED").contains(order.getPaymentStatus())
                || !isVnpaySuccess(params)) {
            return false;
        }
        order.setPaymentTxnRef(params.getOrDefault("vnp_TransactionNo", order.getOrderCode()));
        requireRefund(order);
        orderRepository.save(order);
        return true;
    }

    private void requireRefund(ShopOrder order) {
        order.setPaymentStatus("REFUND_PENDING");
        if (eventPublisher != null) {
            eventPublisher.publishEvent(new DomainEvents.RefundRequiredEvent(
                    order.getId(), order.getOrderCode(), order.getStoreId(), order.getTotalFormatted()));
        }
    }

    @Transactional
    public ShopOrder markRefunded(UserPrincipal actor, Long orderId) {
        if (actor == null || !"ADMIN".equals(actor.role())) {
            throw new AccessDeniedException("Chỉ quản trị viên được xác nhận đã hoàn tiền.");
        }
        ShopOrder order = orderRepository.findByIdForUpdate(orderId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đơn hàng."));
        if (!"REFUND_PENDING".equals(order.getPaymentStatus())) {
            throw new IllegalArgumentException("Đơn hàng này không chờ hoàn tiền.");
        }
        order.setPaymentStatus("REFUNDED");
        return orderRepository.save(order);
    }

    @Transactional
    public String processVnpayIpn(Map<String, String> params) {
        if (!VnpaySignatureVerifier.verify(params, vnpayHashSecret)
                || !StringUtils.hasText(vnpayTmnCode)
                || !vnpayTmnCode.trim().equals(params.get("vnp_TmnCode"))) return "97";
        String ref = params.getOrDefault("vnp_TxnRef", "");
        if (!ORDER_CODE_PATTERN.matcher(ref).matches()) return "01";
        ShopOrder order = orderRepository.findByOrderCodeForUpdate(ref).orElse(null);
        if (order == null || !"VNPAY".equals(order.getPaymentMethod())) return "01";
        if (!Long.toString(Math.multiplyExact(order.getTotalAmount(), 100L))
                .equals(params.get("vnp_Amount"))) return "04";
        if (recordLateVnpayPayment(order, params)) return "00";
        if (!isVnpayPaymentPending(order)) return "02";
        String response = params.getOrDefault("vnp_ResponseCode", "");
        String status = params.getOrDefault("vnp_TransactionStatus", "");
        if (!response.matches("[0-9]{2}") || !status.matches("[0-9]{2}")) return "99";
        // A failed attempt remains retryable until the existing expiry job releases stock.
        if ("00".equals(response) && "00".equals(status)) {
            confirmVnpay(order, params);
        }
        return "00";
    }

    @Transactional
    public VnpayReturnResult processVnpayReturn(Map<String, String> params, UserPrincipal currentUser) {
        if (params == null || params.isEmpty()) {
            return new VnpayReturnResult(false, false, false, "Thiếu thông tin phản hồi từ cổng thanh toán VNPay.", null);
        }
        if (!StringUtils.hasText(vnpayHashSecret)) {
            return new VnpayReturnResult(false, false, false, "Cổng thanh toán VNPay chưa được cấu hình khóa xác thực.", null);
        }
        if (!VnpaySignatureVerifier.verify(params, vnpayHashSecret)
                || (params.containsKey("vnp_TmnCode") && !vnpayTmnCode.trim().equals(params.get("vnp_TmnCode")))) {
            return new VnpayReturnResult(false, false, false, "Chữ ký bảo mật VNPay không hợp lệ.", null);
        }
        String txnRef = params.get("vnp_TxnRef");
        if (!StringUtils.hasText(txnRef) || !ORDER_CODE_PATTERN.matcher(txnRef.trim()).matches()) {
            return new VnpayReturnResult(false, false, false, "Mã tham chiếu đơn hàng VNPay không hợp lệ.", null);
        }
        Optional<ShopOrder> opt = orderRepository.findByOrderCodeForUpdate(txnRef.trim());
        if (opt.isEmpty()) {
            return new VnpayReturnResult(false, false, false, "Không tìm thấy đơn hàng tương ứng với giao dịch VNPay.", null);
        }
        ShopOrder order = opt.get();

        if (currentUser != null && !"ADMIN".equals(currentUser.role())
                && order.getUserId() != null && !order.getUserId().equals(currentUser.id())) {
            throw new AccessDeniedException("Bạn không có quyền truy cập giao dịch của tài khoản khác.");
        }

        if (!"VNPAY".equalsIgnoreCase(order.getPaymentMethod())) {
            return new VnpayReturnResult(false, false, false, "Đơn hàng COD không áp dụng callback thanh toán VNPay.", null);
        }

        String rawAmount = params.get("vnp_Amount");
        long expectedVnpAmount = order.getTotalAmount() * 100L;
        long actualVnpAmount;
        try {
            actualVnpAmount = Long.parseLong(rawAmount != null ? rawAmount.trim() : "-1");
        } catch (NumberFormatException ex) {
            return new VnpayReturnResult(false, false, false, "Giá trị thanh toán VNPay không hợp lệ.", null);
        }
        if (actualVnpAmount != expectedVnpAmount) {
            return new VnpayReturnResult(false, false, false, "Số tiền thanh toán không khớp với giá trị đơn hàng.", null);
        }

        ShopOrder visibleOrder = canViewOrderOnReturn(order, currentUser) ? order : null;

        if (recordLateVnpayPayment(order, params) || (isVnpaySuccess(params)
                && Set.of("REFUND_PENDING", "REFUNDED").contains(order.getPaymentStatus()))) {
            return new VnpayReturnResult(true, false, true,
                    "Đơn hàng đã bị hủy trước khi thanh toán hoàn tất. TechCommerce đã ghi nhận giao dịch và sẽ hoàn tiền cho bạn.",
                    visibleOrder);
        }
        if ("CANCELLED".equalsIgnoreCase(order.getStatus())) {
            return new VnpayReturnResult(false, false, false, "Đơn hàng đã bị hủy, không thể ghi nhận thanh toán.", null);
        }

        if ("PAID".equalsIgnoreCase(order.getPaymentStatus())) {
            return new VnpayReturnResult(true, true, true, "Đơn hàng đã được xác nhận thanh toán trước đó.", visibleOrder);
        }

        String respCode = params.get("vnp_ResponseCode");
        String txStatus = params.getOrDefault("vnp_TransactionStatus", respCode);
        if ("00".equals(respCode) && "00".equals(txStatus)) {
            if (!isVnpayPaymentPending(order)) {
                return new VnpayReturnResult(false, false, false, "Đơn không còn chờ thanh toán.", visibleOrder);
            }
            confirmVnpay(order, params);
            return new VnpayReturnResult(true, true, false, "Thanh toán VNPay thành công.", visibleOrder);
        }
        return new VnpayReturnResult(true, false, false, "Giao dịch VNPay không thành công hoặc đã bị hủy.", visibleOrder);
    }

    private boolean canViewOrderOnReturn(ShopOrder order, UserPrincipal currentUser) {
        if (currentUser == null || currentUser.id() == null) {
            return false;
        }
        if ("ADMIN".equals(currentUser.role())) {
            return true;
        }
        return order.getUserId() != null && order.getUserId().equals(currentUser.id());
    }

    // --- Return Requests (BUG-03 & BUG-04) ---

    @Transactional
    public ReturnRequest createReturnRequest(Long orderId, UserPrincipal actor, String reason) {
        if (actor == null || actor.id() == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập để gửi yêu cầu đổi trả.");
        }
        if (orderId == null) {
            throw new IllegalArgumentException("Mã đơn hàng không hợp lệ.");
        }
        if (!StringUtils.hasText(reason)) {
            throw new IllegalArgumentException("Vui lòng nhập lý do đổi trả.");
        }
        String cleanReason = ValidationUtils.requireMaxLength(reason, 1000, "Lý do đổi trả");

        ShopOrder order = orderRepository.findByIdForUpdate(orderId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đơn hàng."));

        if ("ADMIN".equals(actor.role())) {
            // ADMIN allowed
        } else if ("STAFF".equals(actor.role())) {
            boolean ownsOrder = Objects.equals(order.getUserId(), actor.id());
            boolean sameBranch = actor.storeId() != null && actor.storeId().equals(order.getStoreId());
            if (!ownsOrder && !sameBranch) {
                throw new AccessDeniedException("Nhân viên không được phép tạo yêu cầu đổi trả cho đơn hàng của chi nhánh khác.");
            }
        } else {
            if (order.getUserId() == null || !order.getUserId().equals(actor.id())) {
                throw new AccessDeniedException("Bạn không có quyền gửi yêu cầu đổi trả cho đơn hàng của người khác.");
            }
        }

        if (returnRequestRepository.existsByOrderIdAndStatusIn(order.getId(), List.of("PENDING", "APPROVED", "RESTOCKED"))) {
            throw new IllegalArgumentException("Đơn hàng này đã có yêu cầu đổi trả đang xử lý.");
        }
        if (!"COMPLETED".equalsIgnoreCase(order.getStatus())) {
            throw new IllegalArgumentException("Chỉ đơn hàng đã hoàn tất bàn giao mới đủ điều kiện đổi trả.");
        }
        if (!order.isReturnEligible()) {
            throw new IllegalArgumentException("Đơn hàng đã vượt quá thời hạn đổi trả 7 ngày.");
        }

        String code = "RT-2026-" + UUID.randomUUID().toString().replace("-", "").substring(0, 6).toUpperCase(Locale.ROOT);
        ReturnRequest req = new ReturnRequest();
        req.setReturnCode(code);
        req.setOrderId(order.getId());
        req.setOrderCode(order.getOrderCode());
        req.setStoreId(order.getStoreId());
        req.setStoreCode(order.getStoreCode());
        req.setCustomerName(order.getCustomerName());
        req.setProductName(order.getFirstItemSummary());
        req.setReason(cleanReason);
        req.setRefundAmount("PAID".equalsIgnoreCase(order.getPaymentStatus()) ? order.getTotalAmount() : 0L);
        req.setStatus("PENDING");
        req.setTechnicianNote("Chờ tiếp nhận kiểm định tại chi nhánh " + order.getStoreCode());
        order.setStatus("RETURN_REQUESTED");
        orderRepository.save(order);
        ReturnRequest savedReq = returnRequestRepository.save(req);
        if (eventPublisher != null) {
            eventPublisher.publishEvent(new ReturnRequestEvent(
                    savedReq.getId(), order.getId(), order.getOrderCode(), order.getStoreId(),
                    order.getUserId(), order.getCustomerEmail(), "REQUESTED"
            ));
        }
        return savedReq;
    }

    @Transactional
    public void askProductQuestion(String slug, String customerName, String question) {
        if (!StringUtils.hasText(question)) throw new IllegalArgumentException("Vui lòng nhập nội dung câu hỏi.");
        String cleanQuestion = ValidationUtils.requireMaxLength(question, 2000, "Nội dung câu hỏi");
        String cleanAuthor = StringUtils.hasText(customerName)
                ? ValidationUtils.requireMaxLength(customerName, 150, "Tên người hỏi")
                : "Khách hàng";
        Product p = productRepository.findBySlug(slug != null ? slug.trim() : "")
                .filter(Product::isActive)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm."));
        ProductQuestion pq = new ProductQuestion();
        pq.setProduct(p);
        pq.setCustomerName(cleanAuthor);
        pq.setQuestion(cleanQuestion);
        pq.setAnswered(false);
        questionRepository.save(pq);
    }

    // --- Admin & Staff Operations (Scoped by Branch + Safe CSV + State Machine) ---

    @Transactional(readOnly = true)
    public DashboardBundle computeDashboardBundle(UserPrincipal actor) {
        Long scopedStoreId = resolveScopedStoreId(actor, null);
        List<ShopOrder> allOrders = scopedStoreId != null
                ? orderRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : orderRepository.findAllByOrderByCreatedAtDescIdDesc();
        List<ReturnRequest> allReturns = scopedStoreId != null
                ? returnRequestRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : returnRequestRepository.findAllByOrderByCreatedAtDescIdDesc();
        List<BranchInventory> allInventories = scopedStoreId != null
                ? inventoryRepository.findByStoreIdOrderByProductIdAsc(scopedStoreId)
                : inventoryRepository.findAllWithStoreAndProduct();
        return new DashboardBundle(
                buildDashboardStats(allOrders, allReturns, allInventories),
                buildDashboardReport(allOrders, allInventories)
        );
    }

    @Transactional(readOnly = true)
    public DashboardStats computeDashboardStats(UserPrincipal actor) {
        Long scopedStoreId = resolveScopedStoreId(actor, null);
        List<ShopOrder> allOrders = scopedStoreId != null
                ? orderRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : orderRepository.findAllByOrderByCreatedAtDescIdDesc();
        List<ReturnRequest> allReturns = scopedStoreId != null
                ? returnRequestRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : returnRequestRepository.findAllByOrderByCreatedAtDescIdDesc();
        List<BranchInventory> allInventories = scopedStoreId != null
                ? inventoryRepository.findByStoreIdOrderByProductIdAsc(scopedStoreId)
                : inventoryRepository.findAllWithStoreAndProduct();
        return buildDashboardStats(allOrders, allReturns, allInventories);
    }

    private DashboardStats buildDashboardStats(List<ShopOrder> allOrders, List<ReturnRequest> allReturns, List<BranchInventory> allInventories) {

        List<ShopOrder> revenueOrders = allOrders.stream()
                .filter(o -> !"CANCELLED".equalsIgnoreCase(o.getStatus())
                        && !"RETURNED".equalsIgnoreCase(o.getStatus())
                        && "PAID".equalsIgnoreCase(o.getPaymentStatus()))
                .toList();
        long revenue = revenueOrders.stream().mapToLong(ShopOrder::getTotalAmount).sum();
        int completed = (int) allOrders.stream().filter(o -> "COMPLETED".equalsIgnoreCase(o.getStatus())).count();
        int pending = (int) allOrders.stream()
                .filter(o -> List.of("PENDING", "PREPARING", "READY_PICKUP", "SHIPPING").contains(o.getStatus())).count();
        int pendingReturns = (int) allReturns.stream()
                .filter(r -> "PENDING".equalsIgnoreCase(r.getStatus())).count();
        int lowStock = (int) allInventories.stream().filter(i -> i.getAvailable() <= 5).count();

        Map<String, long[]> agg = new LinkedHashMap<>();
        for (ShopOrder o : revenueOrders) {
            for (OrderItem it : o.getItems()) {
                agg.computeIfAbsent(it.getProductName(), k -> new long[]{0L, 0L});
                agg.get(it.getProductName())[0] += it.getUnitPrice() * it.getQuantity();
                agg.get(it.getProductName())[1] += it.getQuantity();
            }
        }
        List<TopProductStat> top = agg.entrySet().stream()
                .map(e -> new TopProductStat(e.getKey(), e.getValue()[0], (int) e.getValue()[1]))
                .sorted(Comparator.comparingLong(TopProductStat::revenue).reversed())
                .limit(5).toList();

        return new DashboardStats(revenue, completed, pending, pendingReturns, lowStock, top,
                RevenueSeries.of(revenueOrders, LocalDate.now(VIETNAM)));
    }

    @Transactional(readOnly = true)
    public DashboardReport computeDashboardReport(UserPrincipal actor) {
        Long scopedStoreId = resolveScopedStoreId(actor, null);
        List<ShopOrder> allOrders = scopedStoreId != null
                ? orderRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : orderRepository.findAllByOrderByCreatedAtDescIdDesc();
        List<BranchInventory> allInventories = scopedStoreId != null
                ? inventoryRepository.findByStoreIdOrderByProductIdAsc(scopedStoreId)
                : inventoryRepository.findAllWithStoreAndProduct();
        return buildDashboardReport(allOrders, allInventories);
    }

    private DashboardReport buildDashboardReport(List<ShopOrder> allOrders, List<BranchInventory> allInventories) {

        List<ShopOrder> revenueOrders = allOrders.stream()
                .filter(o -> !"CANCELLED".equalsIgnoreCase(o.getStatus())
                        && !"RETURNED".equalsIgnoreCase(o.getStatus())
                        && "PAID".equalsIgnoreCase(o.getPaymentStatus()))
                .toList();

        long totalRevenue = revenueOrders.stream().mapToLong(ShopOrder::getTotalAmount).sum();
        int totalOrders = allOrders.size();
        int paidOrders = revenueOrders.size();
        int completed = (int) allOrders.stream().filter(o -> "COMPLETED".equalsIgnoreCase(o.getStatus())).count();
        int cancelled = (int) allOrders.stream().filter(o -> "CANCELLED".equalsIgnoreCase(o.getStatus())).count();
        int totalUnitsSold = revenueOrders.stream()
                .flatMap(o -> o.getItems().stream())
                .mapToInt(OrderItem::getQuantity)
                .sum();
        long avgOrderValue = paidOrders > 0 ? Math.round((double) totalRevenue / paidOrders) : 0L;
        long totalDiscount = revenueOrders.stream().mapToLong(ShopOrder::getDiscountAmount).sum();
        int completionRate = totalOrders > 0 ? (int) Math.round(completed * 100.0 / totalOrders) : 0;

        // 1. Branch revenue breakdown
        Map<String, long[]> branchMap = new LinkedHashMap<>();
        for (ShopOrder o : allOrders) {
            String sc = StringUtils.hasText(o.getStoreCode()) ? o.getStoreCode() : "N/A";
            long[] acc = branchMap.computeIfAbsent(sc, k -> new long[]{0L, 0L, 0L});
            acc[0]++;
            if ("COMPLETED".equalsIgnoreCase(o.getStatus())) acc[1]++;
            if (!"CANCELLED".equalsIgnoreCase(o.getStatus()) && !"RETURNED".equalsIgnoreCase(o.getStatus()) && "PAID".equalsIgnoreCase(o.getPaymentStatus())) {
                acc[2] += o.getTotalAmount();
            }
        }
        List<BranchRevenueStat> branchStats = branchMap.entrySet().stream()
                .map(e -> {
                    long rev = e.getValue()[2];
                    int pct = totalRevenue > 0 ? (int) Math.round(rev * 100.0 / totalRevenue) : 0;
                    return new BranchRevenueStat(e.getKey(), (int) e.getValue()[0], (int) e.getValue()[1], rev, pct);
                })
                .sorted(Comparator.comparingLong(BranchRevenueStat::revenue).reversed()
                        .thenComparing(Comparator.comparingInt(BranchRevenueStat::totalOrders).reversed()))
                .toList();

        // 2. Payment method breakdown (revenue orders)
        long vnpayRev = 0L, codRev = 0L;
        int vnpayCount = 0, codCount = 0;
        long pickupRev = 0L, deliveryRev = 0L;
        int pickupCount = 0, deliveryCount = 0;
        for (ShopOrder o : revenueOrders) {
            if ("VNPAY".equalsIgnoreCase(o.getPaymentMethod())) {
                vnpayCount++;
                vnpayRev += o.getTotalAmount();
            } else {
                codCount++;
                codRev += o.getTotalAmount();
            }
            if ("PICKUP".equalsIgnoreCase(o.getFulfillmentType())) {
                pickupCount++;
                pickupRev += o.getTotalAmount();
            } else {
                deliveryCount++;
                deliveryRev += o.getTotalAmount();
            }
        }
        List<ChannelBreakdownStat> paymentBreakdown = List.of(
                new ChannelBreakdownStat("VNPay (Trực tuyến)", vnpayCount, vnpayRev,
                        totalRevenue > 0 ? (int) Math.round(vnpayRev * 100.0 / totalRevenue) : 0),
                new ChannelBreakdownStat("Tiền mặt (COD)", codCount, codRev,
                        totalRevenue > 0 ? (int) Math.round(codRev * 100.0 / totalRevenue) : 0)
        );
        List<ChannelBreakdownStat> fulfillmentBreakdown = List.of(
                new ChannelBreakdownStat("Nhận tại quầy (15')", pickupCount, pickupRev,
                        totalRevenue > 0 ? (int) Math.round(pickupRev * 100.0 / totalRevenue) : 0),
                new ChannelBreakdownStat("Giao tận nơi", deliveryCount, deliveryRev,
                        totalRevenue > 0 ? (int) Math.round(deliveryRev * 100.0 / totalRevenue) : 0)
        );

        // 3. Order status breakdown
        List<String[]> statusDefs = List.of(
                new String[]{"PENDING", "Chờ xác nhận"},
                new String[]{"PREPARING", "Đang chuẩn bị"},
                new String[]{"READY_PICKUP", "Sẵn sàng tại quầy"},
                new String[]{"SHIPPING", "Đang giao hàng"},
                new String[]{"COMPLETED", "Hoàn tất"},
                new String[]{"CANCELLED", "Đã hủy"},
                new String[]{"RETURNED", "Đã đổi trả"}
        );
        List<StatusBreakdownStat> statusBreakdown = new ArrayList<>();
        for (String[] def : statusDefs) {
            int cnt = 0;
            long amt = 0L;
            for (ShopOrder o : allOrders) {
                if (def[0].equalsIgnoreCase(o.getStatus())) {
                    cnt++;
                    amt += o.getTotalAmount();
                }
            }
            statusBreakdown.add(new StatusBreakdownStat(def[0], def[1], cnt, amt));
        }

        // 4. Low stock alerts (available <= 5, top 8 most urgent)
        List<LowStockAlertStat> lowStockAlerts = allInventories.stream()
                .filter(i -> i.getAvailable() <= 5)
                .sorted(Comparator.comparingInt(BranchInventory::getAvailable)
                        .thenComparing(i -> i.getStore().getCode()))
                .limit(8)
                .map(i -> new LowStockAlertStat(
                        i.getStore().getId(),
                        i.getProduct().getSku(),
                        i.getProduct().getName(),
                        i.getStore().getCode(),
                        i.getQuantity(),
                        i.getReservedQuantity(),
                        i.getAvailable()))
                .toList();

        List<ShopOrder> recentOrders = allOrders.stream().limit(6).toList();

        return new DashboardReport(
                totalOrders, paidOrders, cancelled, totalUnitsSold, avgOrderValue, totalDiscount, completionRate,
                branchStats, paymentBreakdown, fulfillmentBreakdown, statusBreakdown, lowStockAlerts, recentOrders
        );
    }

    @Transactional(readOnly = true)
    public String buildRevenueCsv(UserPrincipal actor, Long requestedStoreId) {
        Long scopedStoreId = resolveScopedStoreId(actor, requestedStoreId);
        List<ShopOrder> orders = scopedStoreId != null
                ? orderRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : orderRepository.findAllByOrderByCreatedAtDescIdDesc();

        StringBuilder sb = new StringBuilder("\uFEFFOrderCode,Store,Customer,Fulfillment,Payment,PaymentStatus,Status,TotalVND,CreatedAt\n");
        for (ShopOrder o : orders) {
            sb.append(escapeCsvField(o.getOrderCode())).append(',')
              .append(escapeCsvField(o.getStoreCode())).append(',')
              .append(escapeCsvField(o.getCustomerName())).append(',')
              .append(escapeCsvField(o.getFulfillmentType())).append(',')
              .append(escapeCsvField(o.getPaymentMethod())).append(',')
              .append(escapeCsvField(o.getPaymentStatus())).append(',')
              .append(escapeCsvField(o.getStatus())).append(',')
              .append(o.getTotalAmount()).append(',')
              .append(escapeCsvField(o.getCreatedAtFormatted())).append('\n');
        }
        return sb.toString();
    }

    public static String escapeCsvField(String raw) {
        if (raw == null) {
            return "\"\"";
        }
        String sanitized = raw;
        String stripped = raw.stripLeading();
        if (!stripped.isEmpty()) {
            char first = stripped.charAt(0);
            if (first == '=' || first == '+' || first == '-' || first == '@') {
                sanitized = "'" + sanitized;
            }
        }
        if (!sanitized.isEmpty()) {
            char c0 = sanitized.charAt(0);
            if (c0 == '\t' || c0 == '\r' || c0 == '\n') {
                sanitized = "'" + sanitized;
            }
        }
        sanitized = sanitized.replace("\r\n", " ").replace('\r', ' ').replace('\n', ' ');
        return "\"" + sanitized.replace("\"", "\"\"") + "\"";
    }

    @Transactional
    @CacheEvict(value = "stores", allEntries = true)
    public Store saveStore(String code, String name, String city, String address, String phone, String openingHours) {
        return saveStore(code, name, city, address, phone, openingHours, null, null);
    }

    @Transactional
    @CacheEvict(value = "stores", allEntries = true)
    public Store saveStore(
            String code, String name, String city, String address, String phone, String openingHours,
            String imageUrl, MultipartFile imageFile
    ) {
        if (!StringUtils.hasText(code) || !StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Mã chi nhánh và tên showroom không được để trống.");
        }
        String normCode = ValidationUtils.requireMaxLength(code, 32, "Mã chi nhánh").toUpperCase(Locale.ROOT);
        if (!ValidationUtils.isValidStoreCode(normCode)) {
            throw new IllegalArgumentException("Mã chi nhánh chỉ gồm chữ cái, chữ số, gạch ngang hoặc gạch dưới (2-32 ký tự).");
        }
        String cleanName = ValidationUtils.requireMaxLength(name, 150, "Tên showroom");
        String cleanCity = StringUtils.hasText(city)
                ? ValidationUtils.requireMaxLength(city, 100, "Tỉnh / Thành phố")
                : "Hà Nội";
        String cleanAddress = StringUtils.hasText(address)
                ? ValidationUtils.requireMaxLength(address, 255, "Địa chỉ showroom")
                : "Đang cập nhật";
        String cleanPhone = "19006868";
        if (StringUtils.hasText(phone)) {
            if (!ValidationUtils.isValidStorePhone(phone)) {
                throw new IllegalArgumentException("Số điện thoại chi nhánh không hợp lệ (gồm 10-11 chữ số bắt đầu bằng 0 hoặc tổng đài 1800/1900).");
            }
            cleanPhone = ValidationUtils.normalizePhone(phone);
        }
        String cleanHours = StringUtils.hasText(openingHours)
                ? ValidationUtils.requireMaxLength(openingHours, 100, "Giờ mở cửa")
                : "08:30 - 21:30";

        Store s = storeRepository.findByCode(normCode).orElseGet(Store::new);
        String oldPublicId = s.getImagePublicId();

        if (imageFile != null && !imageFile.isEmpty()) {
            CloudinaryService.UploadResult uploaded = cloudinaryService.uploadImage(imageFile, "techcommerce/stores");
            s.setImageUrl(uploaded.url());
            s.setImagePublicId(uploaded.publicId());
        } else if (StringUtils.hasText(imageUrl)) {
            if (!ValidationUtils.isSafeImageUrl(imageUrl)) {
                throw new IllegalArgumentException("Đường dẫn ảnh chi nhánh không hợp lệ.");
            }
            s.setImageUrl(imageUrl.trim());
        }

        s.setCode(normCode);
        s.setName(cleanName);
        s.setCity(cleanCity);
        s.setAddress(cleanAddress);
        s.setPhone(cleanPhone);
        s.setOpeningHours(cleanHours);
        s.setActive(true);
        Store saved = storeRepository.save(s);

        if (StringUtils.hasText(oldPublicId) && !oldPublicId.equals(saved.getImagePublicId())) {
            cloudinaryService.deleteByPublicId(oldPublicId);
        }

        for (Product p : productRepository.findAll()) {
            if (inventoryRepository.findByStoreIdAndProductId(saved.getId(), p.getId()).isEmpty()) {
                BranchInventory inv = new BranchInventory();
                inv.setStore(saved);
                inv.setProduct(p);
                inv.setQuantity(0);
                inventoryRepository.save(inv);
            }
        }
        return saved;
    }

    @Transactional
    @CacheEvict(value = "stores", allEntries = true)
    public Store toggleStore(Long storeId) {
        Store s = storeRepository.findById(storeId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh."));
        s.setActive(!s.isActive());
        return storeRepository.save(s);
    }

    @Transactional
    public Product createProduct(String sku, String name, Long categoryId, Long brandId, long price, String imageUrl, String specCpu) {
        return createProduct(sku, name, categoryId, brandId, price, imageUrl, specCpu, null);
    }

    @Transactional
    public Product createProduct(
            String sku, String name, Long categoryId, Long brandId, long price,
            String imageUrl, String specCpu, MultipartFile imageFile
    ) {
        return createProduct(sku, name, categoryId, brandId, price, imageUrl, specCpu, imageFile, null);
    }

    @Transactional
    @CacheEvict(value = "activeProducts", allEntries = true)
    public Product createProduct(
            String sku, String name, Long categoryId, Long brandId, long price,
            String imageUrl, String specCpu, MultipartFile imageFile, String specsJson
    ) {
        if (!StringUtils.hasText(sku) || !StringUtils.hasText(name) || price <= 0) {
            throw new IllegalArgumentException("Vui lòng nhập đầy đủ SKU, tên sản phẩm và giá bán hợp lệ.");
        }
        requireSanePrice(price);
        String cleanSku = ValidationUtils.requireMaxLength(sku, 64, "Mã SKU").toUpperCase(Locale.ROOT);
        String cleanName = ValidationUtils.requireMaxLength(name, 200, "Tên sản phẩm");
        String cleanSpecCpu = StringUtils.hasText(specCpu)
                ? ValidationUtils.requireMaxLength(specCpu, 180, "Thông số cấu hình")
                : "Cấu hình tiêu chuẩn chính hãng";
        String resolvedImageUrl = CommerceDataSeeder.HERO_IMAGE_URL;
        String resolvedPublicId = null;
        if (imageFile != null && !imageFile.isEmpty()) {
            CloudinaryService.UploadResult uploaded = cloudinaryService.uploadImage(imageFile, "techcommerce/products");
            resolvedImageUrl = uploaded.url();
            resolvedPublicId = uploaded.publicId();
        } else if (StringUtils.hasText(imageUrl)) {
            if (!ValidationUtils.isSafeImageUrl(imageUrl)) {
                throw new IllegalArgumentException("Đường dẫn ảnh sản phẩm không hợp lệ (chỉ chấp nhận URL http/https hoặc đường dẫn nội bộ '/...').");
            }
            resolvedImageUrl = imageUrl.trim();
        }
        if (productRepository.findBySku(cleanSku).isPresent()) {
            throw new IllegalArgumentException("Mã SKU " + cleanSku + " đã tồn tại.");
        }
        Category cat = categoryRepository.findById(categoryId).orElseThrow(() -> new IllegalArgumentException("Danh mục không hợp lệ."));
        Brand brand = brandRepository.findById(brandId).orElseThrow(() -> new IllegalArgumentException("Thương hiệu không hợp lệ."));
        String nameSlug = ValidationUtils.slugify(cleanName);
        String skuSlug = ValidationUtils.slugify(cleanSku).replace("-", "");
        if (nameSlug.isEmpty() || skuSlug.isEmpty()) {
            throw new IllegalArgumentException("Tên sản phẩm và mã SKU phải chứa ít nhất một chữ cái hoặc chữ số.");
        }
        if (nameSlug.length() > 80) {
            nameSlug = nameSlug.substring(0, 80).replaceAll("-+$", "");
        }
        String slug = nameSlug + "-" + skuSlug;

        Product p = new Product();
        p.setSku(cleanSku);
        p.setSlug(slug);
        p.setName(cleanName);
        p.setCategory(cat);
        p.setBrand(brand);
        p.setPrice(price);
        p.setOriginalPrice(Math.round(price * 1.08));
        p.setImageUrl(resolvedImageUrl);
        p.setImagePublicId(resolvedPublicId);
        p.setSpecCpu(cleanSpecCpu);
        p.setSpecsJson(normalizeProductSpecsJson(specsJson));
        p.setActive(true);
        Product saved = productRepository.save(p);

        for (Store st : storeRepository.findAll()) {
            BranchInventory inv = new BranchInventory();
            inv.setStore(st);
            inv.setProduct(saved);
            inv.setQuantity(0);
            inventoryRepository.save(inv);
        }
        return saved;
    }

    @Transactional
    @CacheEvict(value = "activeProducts", allEntries = true)
    public Product updateProductSpecs(Long productId, String specsJson) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm."));
        product.setSpecsJson(normalizeProductSpecsJson(specsJson));
        return productRepository.save(product);
    }

    @Transactional
    public ProductVariant createProductVariant(
            Long productId, String sku, String color, String storage, long price,
            String specsJson, String imageUrl, MultipartFile imageFile
    ) {
        if (productId == null || !StringUtils.hasText(sku) || price <= 0) {
            throw new IllegalArgumentException("Vui lòng chọn sản phẩm, nhập mã SKU biến thể và giá bán lớn hơn 0.");
        }
        requireSanePrice(price);
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm gốc."));
        String cleanSku = ValidationUtils.requireMaxLength(sku, 64, "Mã SKU biến thể").toUpperCase(Locale.ROOT);
        if (variantRepository.findBySkuIgnoreCase(cleanSku).isPresent()) {
            throw new IllegalArgumentException("Mã SKU biến thể " + cleanSku + " đã tồn tại.");
        }
        String cleanColor = StringUtils.hasText(color)
                ? ValidationUtils.requireMaxLength(color, 60, "Màu sắc")
                : "Tiêu chuẩn";
        String cleanStorage = StringUtils.hasText(storage)
                ? ValidationUtils.requireMaxLength(storage, 60, "Phiên bản / Dung lượng")
                : "Tiêu chuẩn";
        String normalizedSpecs = normalizeSpecsJson(specsJson);

        String resolvedUrl = product.getImageUrl();
        String resolvedPublicId = null;
        if (imageFile != null && !imageFile.isEmpty()) {
            CloudinaryService.UploadResult uploaded = cloudinaryService.uploadImage(imageFile, "techcommerce/variants");
            resolvedUrl = uploaded.url();
            resolvedPublicId = uploaded.publicId();
        } else if (StringUtils.hasText(imageUrl)) {
            if (!ValidationUtils.isSafeImageUrl(imageUrl)) {
                throw new IllegalArgumentException("Đường dẫn ảnh biến thể không hợp lệ.");
            }
            resolvedUrl = imageUrl.trim();
        }

        ProductVariant variant = new ProductVariant();
        variant.setProduct(product);
        variant.setSku(cleanSku);
        variant.setColor(cleanColor);
        variant.setStorage(cleanStorage);
        variant.setPrice(price);
        variant.setSpecsJson(normalizedSpecs);
        variant.setImageUrl(resolvedUrl);
        variant.setImagePublicId(resolvedPublicId);
        variant.setActive(true);
        return variantRepository.save(variant);
    }

    @Transactional
    public ProductVariant toggleProductVariant(Long variantId) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biến thể sản phẩm."));
        variant.setActive(!variant.isActive());
        return variantRepository.save(variant);
    }

    @Transactional
    public void deleteProductVariant(Long variantId) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biến thể sản phẩm."));
        String publicId = variant.getImagePublicId();
        variantRepository.delete(variant);
        if (StringUtils.hasText(publicId)) {
            cloudinaryService.deleteByPublicId(publicId);
        }
    }

    private static String normalizeSpecsJson(String specsJson) {
        if (!StringUtils.hasText(specsJson)) {
            return "{}";
        }
        String trimmed = specsJson.trim();
        try {
            JsonNode node = JSON_MAPPER.readTree(trimmed);
            if (!node.isObject()) {
                throw new IllegalArgumentException("Thông số kỹ thuật JSON phải là một JSON object (ví dụ {\"ram\":\"16GB\",\"ssd\":\"512GB\"}).");
            }
            return JSON_MAPPER.writeValueAsString(node);
        } catch (IllegalArgumentException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new IllegalArgumentException("Thông số kỹ thuật JSON không đúng cú pháp (ví dụ {\"ram\":\"16GB\",\"ssd\":\"512GB\"}).");
        }
    }

    private static String normalizeProductSpecsJson(String specsJson) {
        if (!StringUtils.hasText(specsJson)) {
            return "[]";
        }
        String trimmed = specsJson.trim();
        try {
            JsonNode root = JSON_MAPPER.readTree(trimmed);
            if (!root.isArray()) {
                throw new IllegalArgumentException("Thông số kỹ thuật chi tiết phải là một JSON array theo nhóm ([{\"group\":\"Màn hình\",\"items\":[{\"label\":\"Kích thước\",\"value\":\"14.2 inches\"}]}]).");
            }
            for (JsonNode groupNode : root) {
                if (!groupNode.isObject() || !StringUtils.hasText(groupNode.path("group").asText(""))) {
                    throw new IllegalArgumentException("Mỗi nhóm thông số cần có trường \"group\" không rỗng.");
                }
                JsonNode items = groupNode.path("items");
                if (!items.isArray() || items.isEmpty()) {
                    throw new IllegalArgumentException("Nhóm \"" + groupNode.path("group").asText() + "\" cần có mảng \"items\" chứa ít nhất 1 mục.");
                }
                for (JsonNode item : items) {
                    if (!item.isObject()
                            || !StringUtils.hasText(item.path("label").asText(""))
                            || !StringUtils.hasText(item.path("value").asText(""))) {
                        throw new IllegalArgumentException("Mỗi dòng thông số cần có đủ \"label\" và \"value\" không rỗng.");
                    }
                }
            }
            return JSON_MAPPER.writeValueAsString(root);
        } catch (IllegalArgumentException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new IllegalArgumentException("Thông số kỹ thuật chi tiết JSON không đúng cú pháp.");
        }
    }

    @Transactional
    @CacheEvict(value = "activeProducts", allEntries = true)
    public Product toggleProduct(Long productId) {
        Product p = productRepository.findById(productId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm."));
        p.setActive(!p.isActive());
        return productRepository.save(p);
    }

    @Transactional
    @CacheEvict(value = "categories", allEntries = true)
    public Category createCategory(String name, String subtitle, String icon) {
        if (!StringUtils.hasText(name)) throw new IllegalArgumentException("Tên danh mục không được trống.");
        String cleanName = ValidationUtils.requireMaxLength(name, 120, "Tên danh mục");
        if (categoryRepository.existsByNameIgnoreCase(cleanName)) {
            throw new IllegalArgumentException("Danh mục " + cleanName + " đã tồn tại.");
        }
        String cleanSubtitle = StringUtils.hasText(subtitle)
                ? ValidationUtils.requireMaxLength(subtitle, 180, "Mô tả danh mục")
                : "Thiết bị chính hãng";
        String cleanIcon = StringUtils.hasText(icon)
                ? ValidationUtils.requireMaxLength(icon, 60, "Biểu tượng danh mục")
                : "devices";
        String slug = ValidationUtils.slugify(cleanName);
        if (slug.isEmpty()) {
            throw new IllegalArgumentException("Tên danh mục phải chứa ít nhất một chữ cái hoặc chữ số.");
        }
        if (slug.length() > 70) {
            slug = slug.substring(0, 70).replaceAll("-+$", "");
        }
        if (categoryRepository.findBySlug(slug).isPresent()) slug = slug + "-" + System.currentTimeMillis() % 1000;
        Category c = new Category();
        c.setName(cleanName);
        c.setSlug(slug);
        c.setSubtitle(cleanSubtitle);
        c.setIcon(cleanIcon);
        c.setDisplayOrder((int) categoryRepository.count() + 1);
        return categoryRepository.save(c);
    }

    @Transactional
    @CacheEvict(value = "brands", allEntries = true)
    public Brand createBrand(String name, String description) {
        if (!StringUtils.hasText(name)) throw new IllegalArgumentException("Tên thương hiệu không được trống.");
        String cleanName = ValidationUtils.requireMaxLength(name, 120, "Tên thương hiệu");
        if (brandRepository.existsByNameIgnoreCase(cleanName)) {
            throw new IllegalArgumentException("Thương hiệu " + cleanName + " đã tồn tại.");
        }
        String cleanDesc = StringUtils.hasText(description)
                ? ValidationUtils.requireMaxLength(description, 255, "Mô tả thương hiệu")
                : "Đại lý ủy quyền chính hãng";
        String slug = ValidationUtils.slugify(cleanName);
        if (slug.isEmpty()) {
            throw new IllegalArgumentException("Tên thương hiệu phải chứa ít nhất một chữ cái hoặc chữ số.");
        }
        if (slug.length() > 70) {
            slug = slug.substring(0, 70).replaceAll("-+$", "");
        }
        if (brandRepository.findBySlug(slug).isPresent()) slug = slug + "-" + System.currentTimeMillis() % 1000;
        Brand b = new Brand();
        b.setName(cleanName);
        b.setSlug(slug);
        b.setDescription(cleanDesc);
        return brandRepository.save(b);
    }

    @Transactional(readOnly = true)
    public List<BranchInventory> listBranchInventories(UserPrincipal actor, Long requestedStoreId) {
        Long scopedStoreId = resolveScopedStoreId(actor, requestedStoreId);
        return scopedStoreId != null
                ? inventoryRepository.findByStoreIdOrderByProductIdAsc(scopedStoreId)
                : inventoryRepository.findAllWithStoreAndProduct();
    }

    @Transactional
    public BranchInventory adjustInventory(UserPrincipal actor, Long inventoryId, int delta, Integer exactQty) {
        BranchInventory existing = inventoryRepository.findById(inventoryId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bản ghi tồn kho."));
        assertBranchAccess(actor, existing.getStore().getId());

        BranchInventory inv = inventoryRepository.findByStoreIdAndProductIdForUpdate(
                        existing.getStore().getId(), existing.getProduct().getId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bản ghi tồn kho."));

        int prevAvailable = inv.getAvailable();
        long next = exactQty != null ? exactQty : (long) inv.getQuantity() + delta;
        if (next > MAX_STOCK) {
            throw new IllegalArgumentException("Tồn kho mỗi sản phẩm tại một chi nhánh tối đa " + MAX_STOCK + " máy.");
        }
        if (next < inv.getReservedQuantity()) {
            throw new IllegalArgumentException("Tồn kho không thể nhỏ hơn số lượng đang giữ đơn (" + inv.getReservedQuantity() + ").");
        }
        inv.setQuantity((int) Math.max(0, next));
        inv.setUpdatedAt(Instant.now());
        BranchInventory saved = inventoryRepository.save(inv);
        if (prevAvailable <= 0 && saved.getAvailable() > 0) {
            eventPublisher.publishEvent(new DomainEvents.StockRestockedEvent(
                    saved.getStore().getId(),
                    saved.getProduct().getId(),
                    saved.getAvailable()
            ));
        }
        return saved;
    }

    public List<Voucher> listVouchers() { return voucherRepository.findAllByOrderByIdDesc(); }

    public List<Voucher> listCustomerAvailableVouchers() {
        LocalDate today = LocalDate.now(Voucher.VN_ZONE);
        return voucherRepository.findAllByOrderByIdDesc().stream()
                .filter(v -> v.isActive() && !v.isExhausted() && !v.isExpiredOn(today))
                .toList();
    }

    @Transactional
    public Voucher createVoucher(
            String code, String description, String discountType,
            long discountValue, long minOrder, int usageLimit, String validUntil
    ) {
        return createVoucher(code, description, discountType, discountValue, minOrder, usageLimit, validUntil, null, null, null);
    }


    @Transactional
    public Voucher createVoucher(
            String code, String description, String discountType,
            long discountValue, long minOrder, int usageLimit, String validUntil,
            String paymentMethod, String fulfillmentType, List<String> categorySlugs
    ) {
        return createVoucher(code, description, discountType, discountValue, minOrder, usageLimit, validUntil,
                paymentMethod, fulfillmentType, categorySlugs, null, null);
    }

    @Transactional
    public Voucher createVoucher(
            String code, String description, String discountType,
            long discountValue, long minOrder, int usageLimit, String validUntil,
            String paymentMethod, String fulfillmentType, List<String> categorySlugs,
            String region, String storeCode
    ) {
        String cleanPayment = oneOf(paymentMethod, Set.of("VNPAY", "COD"), "Cách thanh toán");
        String cleanFulfillment = oneOf(fulfillmentType, Set.of("PICKUP", "DELIVERY"), "Hình thức nhận hàng");
        String cleanRegion = oneOf(StringUtils.hasText(region) ? region.trim().toUpperCase(Locale.ROOT) : null,
                Set.of("NORTH", "CENTRAL", "SOUTH"), "Khu vực áp dụng");
        String cleanStoreCode = null;
        if (StringUtils.hasText(storeCode)) {
            String normalizedCode = storeCode.trim().toUpperCase(Locale.ROOT);
            Store matchedStore = storeRepository.findByCode(normalizedCode)
                    .orElseThrow(() -> new IllegalArgumentException("Chi nhánh áp dụng không tồn tại."));
            cleanStoreCode = matchedStore.getCode();
        }
        for (String slug : categorySlugs == null ? List.<String>of() : categorySlugs) {
            if (categoryRepository.findBySlug(slug).isEmpty()) {
                throw new IllegalArgumentException("Danh mục áp dụng không hợp lệ.");
            }
        }
        String cleanCategories = categorySlugs == null || categorySlugs.isEmpty() ? null
                : ValidationUtils.requireMaxLength(String.join(",", categorySlugs), 500, "Danh sách danh mục");
        if (!StringUtils.hasText(code)) {
            throw new IllegalArgumentException("Vui lòng nhập mã giảm giá.");
        }
        if (discountValue <= 0) {
            throw new IllegalArgumentException("Giá trị giảm phải lớn hơn 0.");
        }
        if (minOrder < 0) {
            throw new IllegalArgumentException("Giá trị đơn tối thiểu không được âm.");
        }
        if (usageLimit <= 0) {
            throw new IllegalArgumentException("Giới hạn lượt sử dụng phải từ 1 trở lên.");
        }

        String normType = "PERCENT".equalsIgnoreCase(discountType) ? "PERCENT" : "FIXED";
        if ("PERCENT".equals(normType) && discountValue > 100) {
            throw new IllegalArgumentException("Mức giảm theo phần trăm phải nằm trong khoảng từ 1% đến 100%.");
        }

        LocalDate today = LocalDate.now(Voucher.VN_ZONE);
        LocalDate expiryDate = StringUtils.hasText(validUntil)
                ? Voucher.parseExpiryDate(validUntil)
                : today.plusMonths(6);
        if (expiryDate.isBefore(today)) {
            throw new IllegalArgumentException("Ngày hết hạn voucher không được nằm trong quá khứ.");
        }

        String clean = ValidationUtils.requireMaxLength(code, 40, "Mã giảm giá").toUpperCase(Locale.ROOT);
        String cleanDesc = StringUtils.hasText(description)
                ? ValidationUtils.requireMaxLength(description, 255, "Mô tả mã giảm giá")
                : "Ưu đãi đơn hàng TechCommerce";
        if (voucherRepository.findByCodeIgnoreCase(clean).isPresent()) {
            throw new IllegalArgumentException("Mã " + clean + " đã tồn tại.");
        }

        Voucher v = new Voucher();
        v.setCode(clean);
        v.setDescription(cleanDesc);
        v.setDiscountType(normType);
        v.setDiscountValue(discountValue);
        v.setMaxDiscount("PERCENT".equals(normType) ? (discountValue == 100 ? 0L : 1_000_000L) : discountValue);
        v.setMinOrderAmount(minOrder);
        v.setUsageLimit(usageLimit);
        v.setValidUntil(Voucher.formatExpiryDate(expiryDate));
        v.setPaymentMethod(cleanPayment);
        v.setFulfillmentType(cleanFulfillment);
        v.setCategorySlugs(cleanCategories);
        v.setRegion(cleanRegion);
        v.setStoreCode(cleanStoreCode);
        v.setActive(true);
        return voucherRepository.save(v);
    }

    private static void requireSanePrice(long price) {
        if (price > MAX_PRICE) {
            throw new IllegalArgumentException("Giá bán không được vượt quá " + Product.formatVnd(MAX_PRICE) + ".");
        }
    }

    private static String oneOf(String value, Set<String> allowed, String label) {
        if (!StringUtils.hasText(value)) return null;
        if (!allowed.contains(value)) throw new IllegalArgumentException(label + " không hợp lệ.");
        return value;
    }

    @Transactional
    public Voucher toggleVoucher(Long id) {
        Voucher v = voucherRepository.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mã giảm giá."));
        v.setActive(!v.isActive());
        return voucherRepository.save(v);
    }

    @Transactional(readOnly = true)
    public List<ShopOrder> listManageableOrders(UserPrincipal actor) {
        Long scopedStoreId = resolveScopedStoreId(actor, null);
        return scopedStoreId != null
                ? orderRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : orderRepository.findAllByOrderByCreatedAtDescIdDesc();
    }

    @Transactional(readOnly = true)
    public ShopOrder selectManageableOrder(UserPrincipal actor, List<ShopOrder> scopedOrders, Long selectedId) {
        if (selectedId == null) {
            return scopedOrders.isEmpty() ? null : scopedOrders.get(0);
        }
        Optional<ShopOrder> foundOpt = orderRepository.findById(selectedId);
        if (foundOpt.isEmpty()) {
            return null;
        }
        ShopOrder found = foundOpt.get();
        assertBranchAccess(actor, found.getStoreId());
        return found;
    }

    @Transactional
    public ShopOrder updateOrderStatus(UserPrincipal actor, Long orderId, String nextStatus, String serialNote) {
        return updateOrderStatus(actor, orderId, nextStatus, serialNote, false);
    }

    @Transactional
    public ShopOrder updateOrderStatus(
            UserPrincipal actor, Long orderId, String nextStatus, String serialNote, boolean confirmCodPaid
    ) {
        if (!StringUtils.hasText(nextStatus)) {
            throw new IllegalArgumentException("Vui lòng chọn trạng thái đơn hàng.");
        }
        ShopOrder o = orderRepository.findByIdForUpdate(orderId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đơn hàng."));
        assertBranchAccess(actor, o.getStoreId());

        String target = nextStatus.trim().toUpperCase(Locale.ROOT);
        if (!ALLOWED_ORDER_TRANSITIONS.containsKey(target)) {
            throw new IllegalArgumentException("Trạng thái đơn hàng không hợp lệ: " + target);
        }
        if (confirmCodPaid) {
            if (!"COD".equalsIgnoreCase(o.getPaymentMethod())) {
                throw new IllegalArgumentException("Chỉ đơn hàng COD mới áp dụng xác nhận đã thu tiền mặt.");
            }
            if (!"COMPLETED".equals(target)) {
                throw new IllegalArgumentException("Chỉ được xác nhận đã thu tiền COD khi hoàn tất bàn giao đơn hàng.");
            }
        }

        String cleanSerialNote = serialNote != null
                ? ValidationUtils.requireMaxLength(serialNote, 120, "Số Serial / IMEI")
                : null;
        String current = o.getStatus() != null ? o.getStatus().toUpperCase(Locale.ROOT) : "PENDING";
        if (target.equals(current)) {
            if ("COMPLETED".equals(current) && confirmCodPaid && !"PAID".equalsIgnoreCase(o.getPaymentStatus())) {
                o.setPaymentStatus("PAID");
                if (cleanSerialNote != null) {
                    o.setSerialNote(cleanSerialNote);
                }
                return orderRepository.save(o);
            }
            if ("CANCELLED".equals(current) || "COMPLETED".equals(current)
                    || "RETURN_REQUESTED".equals(current) || "RETURNED".equals(current)) {
                throw new IllegalArgumentException("Đơn hàng đã ở trạng thái kết thúc (" + o.getStatusLabel() + ").");
            }
            if (cleanSerialNote != null) {
                o.setSerialNote(cleanSerialNote);
            }
            return orderRepository.save(o);
        }

        Set<String> allowedTargets = ALLOWED_ORDER_TRANSITIONS.getOrDefault(current, Set.of());
        if (!allowedTargets.contains(target)) {
            throw new IllegalArgumentException("Không thể chuyển trạng thái đơn hàng từ " + current + " sang " + target + ".");
        }

        boolean paid = "PAID".equalsIgnoreCase(o.getPaymentStatus());
        if (!paid && "VNPAY".equalsIgnoreCase(o.getPaymentMethod()) && Set.of("SHIPPING", "COMPLETED").contains(target)) {
            throw new IllegalArgumentException("Đơn VNPay chưa thanh toán, không thể giao hàng hoặc hoàn tất.");
        }
        if (!paid && !confirmCodPaid && "COMPLETED".equals(target)) {
            throw new IllegalArgumentException("Vui lòng xác nhận đã thu đủ tiền trước khi hoàn tất đơn COD.");
        }

        if ("CANCELLED".equals(target)) {
            restoreOrderStockAndVoucherOnce(o);
            if (paid && o.getTotalAmount() > 0) {
                requireRefund(o);
            }
        }

        if ("COMPLETED".equals(target) && confirmCodPaid) {
            o.setPaymentStatus("PAID");
        }

        o.setStatus(target);
        if (cleanSerialNote != null) {
            o.setSerialNote(cleanSerialNote);
        }
        ShopOrder updated = orderRepository.save(o);
        if (eventPublisher != null) {
            eventPublisher.publishEvent(new OrderStatusChangedEvent(
                    updated.getId(), updated.getOrderCode(), updated.getStoreId(), updated.getUserId(), current, target
            ));
        }
        return updated;
    }

    @Scheduled(
            fixedDelayString = "${app.order.expire-check-ms:60000}",
            initialDelayString = "${app.order.expire-initial-delay-ms:60000}"
    )
    @Transactional
    public int cancelExpiredUnpaidOrders() {
        return cancelExpiredUnpaidOrders(Instant.now());
    }

    @Transactional
    public int cancelExpiredUnpaidOrders(Instant now) {
        Instant refNow = now != null ? now : Instant.now();
        Instant vnpayCutoff = refNow.minus(vnpayExpireMinutes, ChronoUnit.MINUTES);
        Instant pickupCutoff = refNow.minus(pickupHoldExpireHours, ChronoUnit.HOURS);

        List<Long> candidateIds = orderRepository.findExpiredUnpaidOrderIds(vnpayCutoff, pickupCutoff);
        int cancelledCount = 0;
        for (Long orderId : candidateIds) {
            Optional<ShopOrder> lockedOpt = orderRepository.findByIdForUpdate(orderId);
            if (lockedOpt.isEmpty()) {
                continue;
            }
            ShopOrder o = lockedOpt.get();
            String status = o.getStatus() != null ? o.getStatus().toUpperCase(Locale.ROOT) : "";
            if (!"UNPAID".equalsIgnoreCase(o.getPaymentStatus()) || !AUTO_CANCELLABLE_STATUSES.contains(status)) {
                continue;
            }
            Instant createdAt = o.getCreatedAt();
            if (createdAt == null) {
                continue;
            }
            boolean expiredVnpay = "VNPAY".equalsIgnoreCase(o.getPaymentMethod()) && createdAt.isBefore(vnpayCutoff);
            boolean expiredPickupHold = "COD".equalsIgnoreCase(o.getPaymentMethod())
                    && "PICKUP".equalsIgnoreCase(o.getFulfillmentType())
                    && createdAt.isBefore(pickupCutoff);
            if (!expiredVnpay && !expiredPickupHold) {
                continue;
            }
            restoreOrderStockAndVoucherOnce(o);
            o.setStatus("CANCELLED");
            o.setPaymentStatus("FAILED");
            if (!StringUtils.hasText(o.getSerialNote())) {
                o.setSerialNote(expiredVnpay
                        ? "Tự động hủy do quá hạn thanh toán VNPay (" + vnpayExpireMinutes + " phút)"
                        : "Tự động hủy do quá hạn giữ máy tại quầy (" + pickupHoldExpireHours + " giờ)");
            }
            orderRepository.save(o);
            cancelledCount++;
        }
        if (cancelledCount > 0) {
            log.info("Auto-cancelled {} expired unpaid order(s) and restored inventory/vouchers.", cancelledCount);
        }
        return cancelledCount;
    }

    private void restoreOrderStockAndVoucherOnce(ShopOrder o) {
        if (o.isStockRestored()) {
            return;
        }
        o.setStockRestored(true);
        if (o.getStoreId() != null && o.getItems() != null) {
            List<OrderItem> sortedItems = new ArrayList<>(o.getItems());
            sortedItems.sort(Comparator.comparing(OrderItem::getProductId, Comparator.nullsLast(Long::compareTo)));
            Instant now = Instant.now();
            for (OrderItem item : sortedItems) {
                if (item.getProductId() != null) {
                    inventoryRepository.findByStoreIdAndProductIdForUpdate(o.getStoreId(), item.getProductId())
                            .ifPresent(inv -> {
                                inv.setQuantity(inv.getQuantity() + item.getQuantity());
                                inv.setUpdatedAt(now);
                                inventoryRepository.save(inv);
                            });
                }
            }
        }
        if (StringUtils.hasText(o.getVoucherCode())) {
            voucherRepository.decrementUsageIfPositive(o.getVoucherCode());
        }
    }

    @Transactional(readOnly = true)
    public List<ReturnRequest> listManageableReturns(UserPrincipal actor) {
        Long scopedStoreId = resolveScopedStoreId(actor, null);
        return scopedStoreId != null
                ? returnRequestRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : returnRequestRepository.findAllByOrderByCreatedAtDescIdDesc();
    }

    @Transactional(readOnly = true)
    public ReturnRequest selectManageableReturn(UserPrincipal actor, List<ReturnRequest> scopedReturns, Long selectedId) {
        if (selectedId == null) {
            return scopedReturns.isEmpty() ? null : scopedReturns.get(0);
        }
        Optional<ReturnRequest> foundOpt = returnRequestRepository.findById(selectedId);
        if (foundOpt.isEmpty()) {
            return null;
        }
        ReturnRequest found = foundOpt.get();
        assertBranchAccess(actor, found.getStoreId());
        return found;
    }

    @Transactional
    public ReturnRequest decideReturn(UserPrincipal actor, Long returnId, String decision, String technicianNote, boolean restock) {
        if (!StringUtils.hasText(decision)) {
            throw new IllegalArgumentException("Vui lòng chọn quyết định thẩm định (Duyệt hoặc Từ chối).");
        }
        String normDecision = decision.trim().toUpperCase(Locale.ROOT);
        if (!"APPROVED".equals(normDecision) && !"REJECTED".equals(normDecision)) {
            throw new IllegalArgumentException("Quyết định thẩm định không hợp lệ: " + decision);
        }

        ReturnRequest r = returnRequestRepository.findByIdForUpdate(returnId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy yêu cầu đổi trả."));
        assertBranchAccess(actor, r.getStoreId());

        String currentStatus = r.getStatus() != null ? r.getStatus().toUpperCase(Locale.ROOT) : "PENDING";

        Optional<ShopOrder> parentOrderOpt = r.getOrderId() != null
                ? orderRepository.findByIdForUpdate(r.getOrderId())
                : Optional.empty();

        if ("REJECTED".equals(normDecision)) {
            if (restock) {
                throw new IllegalArgumentException("Không thể cộng lại tồn kho cho yêu cầu đổi trả bị từ chối.");
            }
            if (!"PENDING".equals(currentStatus)) {
                throw new IllegalArgumentException("Phiếu đổi trả đã được xử lý trước đó (" + r.getStatusLabel() + ").");
            }
            r.setStatus("REJECTED");
            if (StringUtils.hasText(technicianNote)) {
                r.setTechnicianNote(technicianNote.trim());
            }
            parentOrderOpt.ifPresent(ord -> {
                if ("RETURN_REQUESTED".equalsIgnoreCase(ord.getStatus())) {
                    ord.setStatus("COMPLETED");
                    orderRepository.save(ord);
                }
            });
            ReturnRequest rejected = returnRequestRepository.save(r);
            if (eventPublisher != null) {
                Long ownerId = parentOrderOpt.map(ShopOrder::getUserId).orElse(null);
                String ownerEmail = parentOrderOpt.map(ShopOrder::getCustomerEmail).orElse("");
                eventPublisher.publishEvent(new ReturnRequestEvent(
                        rejected.getId(), rejected.getOrderId(), rejected.getOrderCode(), rejected.getStoreId(),
                        ownerId, ownerEmail, rejected.getStatus()
                ));
            }
            return rejected;
        }

        // normDecision == APPROVED
        if ("REJECTED".equals(currentStatus)) {
            throw new IllegalArgumentException("Không thể duyệt lại phiếu đổi trả đã từ chối.");
        }
        if ("RESTOCKED".equals(currentStatus) || (restock && r.isRestockItem())) {
            throw new IllegalArgumentException("Phiếu đổi trả này đã được nhập lại kho trước đó.");
        }
        if ("APPROVED".equals(currentStatus) && !restock) {
            throw new IllegalArgumentException("Phiếu đổi trả này đã được duyệt trước đó.");
        }

        r.setStatus(restock ? "RESTOCKED" : "APPROVED");
        if (StringUtils.hasText(technicianNote)) {
            r.setTechnicianNote(technicianNote.trim());
        }
        parentOrderOpt.ifPresent(ord -> {
            ord.setStatus("RETURNED");
            if ("PAID".equalsIgnoreCase(ord.getPaymentStatus())) {
                ord.setPaymentStatus("REFUNDED");
            }
            if (restock && !r.isRestockItem() && !ord.isStockRestored()) {
                r.setRestockItem(true);
                ord.setStockRestored(true);
                Long targetStoreId = r.getStoreId() != null ? r.getStoreId() : ord.getStoreId();
                if (targetStoreId != null && ord.getItems() != null) {
                    List<OrderItem> sortedItems = new ArrayList<>(ord.getItems());
                    sortedItems.sort(Comparator.comparing(OrderItem::getProductId, Comparator.nullsLast(Long::compareTo)));
                    Instant now = Instant.now();
                    for (OrderItem item : sortedItems) {
                        if (item.getProductId() != null) {
                            inventoryRepository.findByStoreIdAndProductIdForUpdate(targetStoreId, item.getProductId())
                                    .ifPresent(inv -> {
                                        inv.setQuantity(inv.getQuantity() + item.getQuantity());
                                        inv.setUpdatedAt(now);
                                        inventoryRepository.save(inv);
                                    });
                        }
                    }
                }
            }
            orderRepository.save(ord);
        });
        if (restock && !r.isRestockItem()) {
            r.setRestockItem(true);
        }
        ReturnRequest decided = returnRequestRepository.save(r);
        if (eventPublisher != null) {
            Long ownerId = parentOrderOpt.map(ShopOrder::getUserId).orElse(null);
            String ownerEmail = parentOrderOpt.map(ShopOrder::getCustomerEmail).orElse("");
            eventPublisher.publishEvent(new ReturnRequestEvent(
                    decided.getId(), decided.getOrderId(), decided.getOrderCode(), decided.getStoreId(),
                    ownerId, ownerEmail, decided.getStatus()
            ));
        }
        return decided;
    }

    // --- Support Chat & Product Q&A (BUG-02 & BUG-18) ---

    @Transactional(readOnly = true)
    public List<ProductQuestion> listAllQuestions() {
        return questionRepository.findAllByOrderByAnsweredAscCreatedAtDesc();
    }

    @Transactional
    public void answerQuestion(UserPrincipal actor, Long questionId, String answer) {
        if (actor == null || (!"ADMIN".equals(actor.role()) && !"STAFF".equals(actor.role()))) {
            throw new AccessDeniedException("Không có quyền phản hồi hỏi đáp kỹ thuật.");
        }
        if (!StringUtils.hasText(answer)) {
            throw new IllegalArgumentException("Vui lòng nhập nội dung trả lời.");
        }
        ProductQuestion pq = questionRepository.findById(questionId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy câu hỏi."));
        pq.setAnswer(answer.trim());
        pq.setAnswered(true);
        questionRepository.save(pq);
    }

    @Transactional
    public void deleteQuestion(UserPrincipal actor, Long questionId) {
        if (actor == null || !"ADMIN".equals(actor.role())) {
            throw new AccessDeniedException("Chỉ quản trị viên mới có quyền xóa câu hỏi Q&A.");
        }
        ProductQuestion pq = questionRepository.findById(questionId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy câu hỏi."));
        questionRepository.delete(pq);
    }

    @Transactional(readOnly = true)
    public List<SupportMessage> listManageableSupportMessages(UserPrincipal actor) {
        Long scopedStoreId = resolveScopedStoreId(actor, null);
        return scopedStoreId != null
                ? supportMessageRepository.findByStoreIdOrderByCreatedAtDescIdDesc(scopedStoreId)
                : supportMessageRepository.findAllByOrderByCreatedAtDescIdDesc();
    }

    @Transactional(readOnly = true)
    public List<SupportThreadSummary> listManageableSupportThreads(UserPrincipal actor) {
        return buildSupportThreads(listManageableSupportMessages(actor));
    }

    public List<SupportThreadSummary> buildSupportThreads(List<SupportMessage> messages) {
        Map<String, SupportThreadSummary> byCode = new LinkedHashMap<>();
        for (SupportMessage m : messages) {
            SupportThreadSummary existing = byCode.get(m.getThreadCode());
            // Prefer CUSTOMER message metadata for accurate customerName
            if (existing == null || "CUSTOMER".equalsIgnoreCase(m.getSenderRole())) {
                byCode.put(m.getThreadCode(), new SupportThreadSummary(
                        m.getThreadCode(),
                        m.getStoreId(),
                        m.getStoreCode(),
                        m.getCustomerName(),
                        m.getProductRef()
                ));
            }
        }
        return List.copyOf(byCode.values());
    }

    @Transactional
    public void replySupportThread(UserPrincipal actor, String threadCode, String message) {
        if (!StringUtils.hasText(threadCode)) {
            throw new IllegalArgumentException("Vui lòng chọn hội thoại cần phản hồi.");
        }
        if (!StringUtils.hasText(message)) {
            throw new IllegalArgumentException("Nội dung tin nhắn không được trống.");
        }

        List<SupportMessage> threadMsgs = supportMessageRepository.findByThreadCodeOrderByCreatedAtAscIdAsc(threadCode.trim());
        if (threadMsgs.isEmpty()) {
            throw new IllegalArgumentException("Không tìm thấy hội thoại " + threadCode.trim() + " trong hệ thống.");
        }

        SupportMessage anchor = threadMsgs.stream()
                .filter(m -> "CUSTOMER".equalsIgnoreCase(m.getSenderRole()))
                .findFirst()
                .orElse(threadMsgs.get(0));

        assertBranchAccess(actor, anchor.getStoreId());

        SupportMessage reply = new SupportMessage();
        reply.setThreadCode(anchor.getThreadCode());
        reply.setStoreId(anchor.getStoreId());
        reply.setStoreCode(anchor.getStoreCode());
        reply.setCustomerUserId(anchor.getCustomerUserId());
        reply.setCustomerName(anchor.getCustomerName());
        reply.setProductRef(anchor.getProductRef());
        reply.setSenderRole("STAFF");
        reply.setMessage(message.trim());
        reply.setRead(true);
        SupportMessage savedReply = supportMessageRepository.save(reply);
        if (messagingTemplate != null) {
            var payload = com.techcommerce.realtime.RealtimeChatService.ChatMessagePayload.from(savedReply);
            messagingTemplate.convertAndSend("/topic/chat/thread/" + savedReply.getThreadCode(), payload);
            if (savedReply.getStoreId() != null) {
                messagingTemplate.convertAndSend("/topic/store/" + savedReply.getStoreId() + "/chat", payload);
            }
        }
    }
}
