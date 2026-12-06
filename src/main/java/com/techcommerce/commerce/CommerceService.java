package com.techcommerce.commerce;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Service
public class CommerceService {

    private static final String SESSION_CART = "TC_CART_MAP";
    private static final String SESSION_SAVED = "TC_SAVED_SET";
    private static final String SESSION_COMPARE = "TC_COMPARE_SET";
    private static final String SESSION_GUEST_WISHLIST = "TC_WISHLIST_SET";
    private static final String SESSION_VOUCHER = "TC_VOUCHER_CODE";

    public record CartLine(Product product, int quantity, long lineTotal, int branchStock) {
        public String getLineTotalFormatted() { return Product.formatVnd(lineTotal); }
    }

    public record TopProductStat(String productName, long revenue, int units) {
        public String getRevenueFormatted() { return Product.formatVnd(revenue); }
    }

    public record DashboardStats(
            long netRevenue, int completedOrders, int pendingOrders, int pendingReturns,
            int lowStockCount, List<TopProductStat> topProducts
    ) {
        public String getNetRevenueFormatted() { return Product.formatVnd(netRevenue); }
    }

    private final CategoryRepository categoryRepository;
    private final BrandRepository brandRepository;
    private final ProductRepository productRepository;
    private final BranchInventoryRepository inventoryRepository;
    private final VoucherRepository voucherRepository;
    private final ShopOrderRepository orderRepository;
    private final ReturnRequestRepository returnRequestRepository;
    private final ProductQuestionRepository questionRepository;
    private final SupportMessageRepository supportMessageRepository;
    private final WishlistItemRepository wishlistItemRepository;
    private final StoreRepository storeRepository;

    public CommerceService(
            CategoryRepository categoryRepository,
            BrandRepository brandRepository,
            ProductRepository productRepository,
            BranchInventoryRepository inventoryRepository,
            VoucherRepository voucherRepository,
            ShopOrderRepository orderRepository,
            ReturnRequestRepository returnRequestRepository,
            ProductQuestionRepository questionRepository,
            SupportMessageRepository supportMessageRepository,
            WishlistItemRepository wishlistItemRepository,
            StoreRepository storeRepository
    ) {
        this.categoryRepository = categoryRepository;
        this.brandRepository = brandRepository;
        this.productRepository = productRepository;
        this.inventoryRepository = inventoryRepository;
        this.voucherRepository = voucherRepository;
        this.orderRepository = orderRepository;
        this.returnRequestRepository = returnRequestRepository;
        this.questionRepository = questionRepository;
        this.supportMessageRepository = supportMessageRepository;
        this.wishlistItemRepository = wishlistItemRepository;
        this.storeRepository = storeRepository;
    }

    // --- Catalog & Inventory Queries ---

    public List<Category> listCategories() { return categoryRepository.findAllByOrderByDisplayOrderAscIdAsc(); }
    public List<Brand> listBrands() { return brandRepository.findAllByOrderByNameAsc(); }
    public List<Product> listActiveProducts() { return productRepository.findByActiveTrueOrderByFeaturedDescIdAsc(); }
    public List<Product> listAllProducts() { return productRepository.findAllByOrderByIdAsc(); }

    public List<Product> listFeaturedProducts() {
        List<Product> active = listActiveProducts();
        List<Product> featured = active.stream().filter(Product::isFeatured).limit(4).toList();
        return featured.isEmpty() ? active.stream().limit(4).toList() : featured;
    }

    public List<Product> listRecentProducts() {
        List<Product> active = listActiveProducts();
        List<Product> tail = active.stream().filter(p -> !p.isFeatured()).limit(4).toList();
        return tail.isEmpty() ? active.stream().limit(4).toList() : tail;
    }

    public Map<Long, Integer> getStockByProduct(Long storeId) {
        Map<Long, Integer> map = new LinkedHashMap<>();
        List<BranchInventory> rows = storeId != null
                ? inventoryRepository.findByStoreIdOrderByProductIdAsc(storeId)
                : inventoryRepository.findAll();
        for (BranchInventory row : rows) {
            map.merge(row.getProduct().getId(), row.getAvailable(), Integer::sum);
        }
        return map;
    }

    public List<Product> filterProducts(
            String q, String categorySlug, String brandSlug, String priceRange,
            boolean inStockOnly, String sort, Long storeId
    ) {
        String kw = StringUtils.hasText(q) ? q.trim().toLowerCase(Locale.ROOT) : "";
        Map<Long, Integer> stockMap = getStockByProduct(storeId);

        List<Product> result = new ArrayList<>(listActiveProducts().stream()
                .filter(p -> !StringUtils.hasText(categorySlug)
                        || p.getCategory().getSlug().equalsIgnoreCase(categorySlug)
                        || p.getCategory().getName().equalsIgnoreCase(categorySlug))
                .filter(p -> !StringUtils.hasText(brandSlug)
                        || p.getBrand().getSlug().equalsIgnoreCase(brandSlug)
                        || p.getBrand().getName().equalsIgnoreCase(brandSlug))
                .filter(p -> matchesPriceRange(p.getPrice(), priceRange))
                .filter(p -> !inStockOnly || stockMap.getOrDefault(p.getId(), 0) > 0)
                .filter(p -> kw.isEmpty()
                        || p.getName().toLowerCase(Locale.ROOT).contains(kw)
                        || p.getSku().toLowerCase(Locale.ROOT).contains(kw)
                        || p.getCategory().getName().toLowerCase(Locale.ROOT).contains(kw)
                        || p.getBrand().getName().toLowerCase(Locale.ROOT).contains(kw))
                .toList());

        if ("price_asc".equalsIgnoreCase(sort)) {
            result.sort(Comparator.comparingLong(Product::getPrice));
        } else if ("price_desc".equalsIgnoreCase(sort)) {
            result.sort(Comparator.comparingLong(Product::getPrice).reversed());
        }
        return result;
    }

    private boolean matchesPriceRange(long price, String range) {
        if (!StringUtils.hasText(range)) return true;
        return switch (range) {
            case "under15" -> price < 15_000_000L;
            case "15to30" -> price >= 15_000_000L && price <= 30_000_000L;
            case "over30" -> price > 30_000_000L;
            default -> true;
        };
    }

    public Optional<Product> findProductBySlug(String slug) {
        if (!StringUtils.hasText(slug)) {
            return listActiveProducts().stream().findFirst();
        }
        return productRepository.findBySlug(slug).or(() -> listActiveProducts().stream().findFirst());
    }

    public List<BranchInventory> getProductBranchStocks(Long productId) {
        return inventoryRepository.findByProductIdOrderByStoreIdAsc(productId);
    }

    public List<ProductQuestion> getProductQuestions(Long productId) {
        return questionRepository.findByProductIdOrderByCreatedAtDesc(productId);
    }

    // --- Session Cart, Save-for-later, Compare, Wishlist ---

    @SuppressWarnings("unchecked")
    private Map<Long, Integer> getOrInitCart(HttpSession session) {
        Map<Long, Integer> cart = (Map<Long, Integer>) session.getAttribute(SESSION_CART);
        if (cart == null) {
            Map<Long, Integer> freshCart = new LinkedHashMap<>();
            List<Product> seeded = listActiveProducts();
            if (seeded.size() >= 2) {
                freshCart.put(seeded.get(0).getId(), 1);
                seeded.stream().filter(p -> "logitech-mx-master-3s".equals(p.getSlug())).findFirst()
                        .ifPresent(m -> freshCart.put(m.getId(), 1));
            }
            session.setAttribute(SESSION_CART, freshCart);
            return freshCart;
        }
        return cart;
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
        Map<Long, Integer> cart = (Map<Long, Integer>) session.getAttribute(SESSION_CART);
        if (cart == null) return 0;
        return cart.values().stream().mapToInt(Integer::intValue).sum();
    }

    public List<CartLine> getCartLines(HttpSession session, Long storeId) {
        Map<Long, Integer> cart = getOrInitCart(session);
        Map<Long, Integer> stockMap = getStockByProduct(storeId);
        List<CartLine> lines = new ArrayList<>();
        for (Map.Entry<Long, Integer> e : cart.entrySet()) {
            productRepository.findById(e.getKey()).ifPresent(p -> {
                int qty = Math.max(1, e.getValue());
                lines.add(new CartLine(p, qty, p.getPrice() * qty, stockMap.getOrDefault(p.getId(), 0)));
            });
        }
        return lines;
    }

    public List<Product> getSavedForLater(HttpSession session) {
        Set<Long> saved = getOrInitSet(session, SESSION_SAVED);
        if (saved.isEmpty()) {
            productRepository.findBySlug("keychron-k2-pro-qmk").ifPresent(p -> saved.add(p.getId()));
        }
        List<Product> list = new ArrayList<>();
        for (Long id : saved) productRepository.findById(id).ifPresent(list::add);
        return list;
    }

    public void addToCart(HttpSession session, Long productId, int delta) {
        if (productId == null || productRepository.findById(productId).isEmpty()) return;
        Map<Long, Integer> cart = getOrInitCart(session);
        int next = Math.max(1, Math.min(20, cart.getOrDefault(productId, 0) + Math.max(1, delta)));
        cart.put(productId, next);
        getOrInitSet(session, SESSION_SAVED).remove(productId);
    }

    public void updateCartQty(HttpSession session, Long productId, int qty) {
        Map<Long, Integer> cart = getOrInitCart(session);
        if (qty <= 0) cart.remove(productId);
        else cart.put(productId, Math.min(20, qty));
    }

    public void removeFromCart(HttpSession session, Long productId) {
        getOrInitCart(session).remove(productId);
    }

    public void saveCartItemForLater(HttpSession session, Long productId) {
        getOrInitCart(session).remove(productId);
        if (productRepository.findById(productId).isPresent()) {
            getOrInitSet(session, SESSION_SAVED).add(productId);
        }
    }

    public String getAppliedVoucherCode(HttpSession session) {
        Object code = session.getAttribute(SESSION_VOUCHER);
        return code instanceof String s ? s : "";
    }

    public Optional<Voucher> applyVoucherToSession(HttpSession session, String code, long subtotal) {
        if (!StringUtils.hasText(code)) {
            session.removeAttribute(SESSION_VOUCHER);
            return Optional.empty();
        }
        Optional<Voucher> opt = voucherRepository.findByCodeIgnoreCase(code.trim());
        if (opt.isPresent() && opt.get().calculateDiscount(subtotal) > 0) {
            session.setAttribute(SESSION_VOUCHER, opt.get().getCode());
            return opt;
        }
        session.removeAttribute(SESSION_VOUCHER);
        return Optional.empty();
    }

    public List<Product> getCompareProducts(HttpSession session) {
        Set<Long> set = getOrInitSet(session, SESSION_COMPARE);
        if (set.isEmpty()) {
            listActiveProducts().stream().limit(3).forEach(p -> set.add(p.getId()));
        }
        List<Product> list = new ArrayList<>();
        for (Long id : set) productRepository.findById(id).ifPresent(list::add);
        return list;
    }

    public void toggleCompare(HttpSession session, Long productId) {
        Set<Long> set = getOrInitSet(session, SESSION_COMPARE);
        if (set.contains(productId)) {
            set.remove(productId);
        } else if (set.size() < 4 && productRepository.findById(productId).isPresent()) {
            set.add(productId);
        }
    }

    @Transactional
    public List<Product> getWishlistProducts(HttpSession session, UserPrincipal user) {
        if (user != null) {
            return wishlistItemRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                    .stream().map(WishlistItem::getProduct).toList();
        }
        Set<Long> guest = getOrInitSet(session, SESSION_GUEST_WISHLIST);
        if (guest.isEmpty()) {
            listActiveProducts().stream().limit(3).forEach(p -> guest.add(p.getId()));
        }
        List<Product> list = new ArrayList<>();
        for (Long id : guest) productRepository.findById(id).ifPresent(list::add);
        return list;
    }

    @Transactional
    public boolean toggleWishlist(HttpSession session, UserPrincipal user, Long productId) {
        Optional<Product> pOpt = productRepository.findById(productId);
        if (pOpt.isEmpty()) return false;
        if (user != null) {
            Optional<WishlistItem> existing = wishlistItemRepository.findByUserIdAndProductId(user.getId(), productId);
            if (existing.isPresent()) {
                wishlistItemRepository.delete(existing.get());
                return false;
            }
            WishlistItem w = new WishlistItem();
            w.setUserId(user.getId());
            w.setProduct(pOpt.get());
            wishlistItemRepository.save(w);
            return true;
        }
        Set<Long> guest = getOrInitSet(session, SESSION_GUEST_WISHLIST);
        if (guest.contains(productId)) {
            guest.remove(productId);
            return false;
        }
        guest.add(productId);
        return true;
    }

    // --- Real Checkout & Customer Orders ---

    @Transactional
    public ShopOrder placeOrder(
            HttpSession session, UserPrincipal user, Long storeId,
            String customerName, String customerPhone, String customerEmail,
            String shippingAddress, String fulfillmentType, String paymentMethod, String voucherCodeInput
    ) {
        List<CartLine> lines = getCartLines(session, storeId);
        if (lines.isEmpty()) {
            throw new IllegalArgumentException("Giỏ hàng đang trống.");
        }
        Store store = (storeId != null ? storeRepository.findById(storeId) : Optional.<Store>empty())
                .or(() -> storeRepository.findByActiveTrueOrderByIdAsc().stream().findFirst())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh phục vụ."));

        long subtotal = lines.stream().mapToLong(CartLine::lineTotal).sum();
        String activeVoucher = StringUtils.hasText(voucherCodeInput) ? voucherCodeInput.trim() : getAppliedVoucherCode(session);
        long discount = 0;
        String appliedCode = null;
        if (StringUtils.hasText(activeVoucher)) {
            Optional<Voucher> vOpt = voucherRepository.findByCodeIgnoreCase(activeVoucher);
            if (vOpt.isPresent()) {
                Voucher v = vOpt.get();
                long calc = v.calculateDiscount(subtotal);
                if (calc > 0) {
                    discount = calc;
                    appliedCode = v.getCode();
                    v.setUsedCount(v.getUsedCount() + 1);
                    voucherRepository.save(v);
                }
            }
        }

        String datePart = DateTimeFormatter.ofPattern("yyyyMMdd").format(LocalDate.now(ZoneId.of("Asia/Ho_Chi_Minh")));
        String randPart = UUID.randomUUID().toString().substring(0, 4).toUpperCase(Locale.ROOT);
        ShopOrder order = new ShopOrder();
        order.setOrderCode("TC-" + datePart + "-" + randPart);
        order.setUserId(user != null ? user.getId() : null);
        order.setStoreId(store.getId());
        order.setStoreCode(store.getCode());
        order.setCustomerName(StringUtils.hasText(customerName) ? customerName.trim() : (user != null ? user.getFullName() : "Khách hàng"));
        order.setCustomerPhone(StringUtils.hasText(customerPhone) ? customerPhone.trim() : "0901000004");
        order.setCustomerEmail(StringUtils.hasText(customerEmail) ? customerEmail.trim() : (user != null ? user.getEmail() : ""));
        order.setFulfillmentType("DELIVERY".equalsIgnoreCase(fulfillmentType) ? "DELIVERY" : "PICKUP");
        order.setShippingAddress("PICKUP".equals(order.getFulfillmentType())
                ? "Nhận tại quầy " + store.getCode() + " · " + store.getAddress()
                : (StringUtils.hasText(shippingAddress) ? shippingAddress.trim() : "Giao nội thành " + store.getCity()));
        order.setPaymentMethod("COD".equalsIgnoreCase(paymentMethod) ? "COD" : "VNPAY");
        order.setPaymentStatus("VNPAY".equals(order.getPaymentMethod()) ? "PAID" : "UNPAID");
        order.setStatus("PICKUP".equals(order.getFulfillmentType()) ? "READY_PICKUP" : "PENDING");
        order.setSubtotal(subtotal);
        order.setDiscountAmount(discount);
        order.setVoucherCode(appliedCode);
        order.setTotalAmount(Math.max(0, subtotal - discount));

        for (CartLine line : lines) {
            OrderItem item = new OrderItem();
            item.setOrder(order);
            item.setProductId(line.product().getId());
            item.setSku(line.product().getSku());
            item.setProductName(line.product().getName());
            item.setImageUrl(line.product().getImageUrl());
            item.setUnitPrice(line.product().getPrice());
            item.setQuantity(line.quantity());
            order.getItems().add(item);

            // Deduct branch stock cleanly
            inventoryRepository.findByStoreIdAndProductId(store.getId(), line.product().getId()).ifPresent(inv -> {
                inv.setQuantity(Math.max(0, inv.getQuantity() - line.quantity()));
                inv.setUpdatedAt(Instant.now());
                inventoryRepository.save(inv);
            });
        }

        ShopOrder saved = orderRepository.save(order);
        // Clear session cart & voucher after successful checkout
        session.setAttribute(SESSION_CART, new LinkedHashMap<Long, Integer>());
        session.removeAttribute(SESSION_VOUCHER);
        return saved;
    }

    public List<ShopOrder> listCustomerOrders(UserPrincipal user) {
        if (user == null) return List.of();
        List<ShopOrder> own = orderRepository.findByUserIdOrderByCreatedAtDescIdDesc(user.getId());
        if (!own.isEmpty()) return own;
        return "ADMIN".equals(user.getRole()) || "STAFF".equals(user.getRole())
                ? orderRepository.findAllByOrderByCreatedAtDescIdDesc()
                : List.of();
    }

    public Optional<ShopOrder> findOrderByCode(String code) {
        if (!StringUtils.hasText(code)) {
            return orderRepository.findAllByOrderByCreatedAtDescIdDesc().stream().findFirst();
        }
        return orderRepository.findByOrderCode(code.trim())
                .or(() -> orderRepository.findAllByOrderByCreatedAtDescIdDesc().stream().findFirst());
    }

    @Transactional
    public ReturnRequest createReturnRequest(Long orderId, UserPrincipal user, String reason) {
        ShopOrder order = orderRepository.findById(orderId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đơn hàng."));
        String code = "RT-2026-" + UUID.randomUUID().toString().substring(0, 4).toUpperCase(Locale.ROOT);
        ReturnRequest req = new ReturnRequest();
        req.setReturnCode(code);
        req.setOrderId(order.getId());
        req.setOrderCode(order.getOrderCode());
        req.setStoreId(order.getStoreId());
        req.setStoreCode(order.getStoreCode());
        req.setCustomerName(user != null ? user.getFullName() : order.getCustomerName());
        req.setProductName(order.getFirstItemSummary());
        req.setReason(StringUtils.hasText(reason) ? reason.trim() : "Yêu cầu đổi trả trong 7 ngày");
        req.setRefundAmount(order.getTotalAmount());
        req.setStatus("PENDING");
        req.setTechnicianNote("Chờ tiếp nhận kiểm định tại chi nhánh " + order.getStoreCode());
        order.setStatus("RETURN_REQUESTED");
        orderRepository.save(order);
        return returnRequestRepository.save(req);
    }

    @Transactional
    public void askProductQuestion(String slug, String customerName, String question) {
        if (!StringUtils.hasText(question)) throw new IllegalArgumentException("Vui lòng nhập nội dung câu hỏi.");
        Product p = productRepository.findBySlug(slug)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm."));
        ProductQuestion pq = new ProductQuestion();
        pq.setProduct(p);
        pq.setCustomerName(StringUtils.hasText(customerName) ? customerName.trim() : "Khách hàng");
        pq.setQuestion(question.trim());
        pq.setAnswered(false);
        questionRepository.save(pq);
    }

    // --- Admin & Staff Operations ---

    public DashboardStats computeDashboardStats() {
        List<ShopOrder> allOrders = orderRepository.findAllByOrderByCreatedAtDescIdDesc();
        long revenue = allOrders.stream()
                .filter(o -> !"CANCELLED".equalsIgnoreCase(o.getStatus()))
                .mapToLong(ShopOrder::getTotalAmount).sum();
        int completed = (int) allOrders.stream().filter(o -> "COMPLETED".equalsIgnoreCase(o.getStatus())).count();
        int pending = (int) allOrders.stream()
                .filter(o -> List.of("PENDING", "PREPARING", "READY_PICKUP", "SHIPPING").contains(o.getStatus())).count();
        int pendingReturns = (int) returnRequestRepository.findAllByOrderByCreatedAtDescIdDesc().stream()
                .filter(r -> "PENDING".equalsIgnoreCase(r.getStatus())).count();
        int lowStock = (int) inventoryRepository.findAll().stream().filter(i -> i.getAvailable() <= 5).count();

        Map<String, long[]> agg = new LinkedHashMap<>();
        for (ShopOrder o : allOrders) {
            if ("CANCELLED".equalsIgnoreCase(o.getStatus())) continue;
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

        return new DashboardStats(revenue, completed, pending, pendingReturns, lowStock, top);
    }

    public String buildRevenueCsv() {
        StringBuilder sb = new StringBuilder("OrderCode,Store,Customer,Fulfillment,Payment,Status,TotalVND,CreatedAt\n");
        for (ShopOrder o : orderRepository.findAllByOrderByCreatedAtDescIdDesc()) {
            sb.append(o.getOrderCode()).append(',')
              .append(o.getStoreCode()).append(',')
              .append('"').append(o.getCustomerName().replace("\"", "'")).append('"').append(',')
              .append(o.getFulfillmentType()).append(',')
              .append(o.getPaymentMethod()).append(',')
              .append(o.getStatus()).append(',')
              .append(o.getTotalAmount()).append(',')
              .append(o.getCreatedAtFormatted()).append('\n');
        }
        return sb.toString();
    }

    @Transactional
    public Store saveStore(String code, String name, String city, String address, String phone, String openingHours) {
        if (!StringUtils.hasText(code) || !StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Mã chi nhánh và tên showroom không được để trống.");
        }
        String normCode = code.trim().toUpperCase(Locale.ROOT);
        Store s = storeRepository.findByCode(normCode).orElseGet(Store::new);
        s.setCode(normCode);
        s.setName(name.trim());
        s.setCity(StringUtils.hasText(city) ? city.trim() : "Hà Nội");
        s.setAddress(StringUtils.hasText(address) ? address.trim() : "Đang cập nhật");
        s.setPhone(StringUtils.hasText(phone) ? phone.trim() : "19006868");
        s.setOpeningHours(StringUtils.hasText(openingHours) ? openingHours.trim() : "08:30 - 21:30");
        s.setActive(true);
        Store saved = storeRepository.save(s);

        // Initialize 0-stock inventory rows for all existing products in this store
        for (Product p : productRepository.findAll()) {
            if (inventoryRepository.findByStoreIdAndProductId(saved.getId(), p.getId()).isEmpty()) {
                BranchInventory inv = new BranchInventory();
                inv.setStore(saved);
                inv.setProduct(p);
                inv.setQuantity(5);
                inventoryRepository.save(inv);
            }
        }
        return saved;
    }

    @Transactional
    public Store toggleStore(Long storeId) {
        Store s = storeRepository.findById(storeId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh."));
        s.setActive(!s.isActive());
        return storeRepository.save(s);
    }

    @Transactional
    public Product createProduct(String sku, String name, Long categoryId, Long brandId, long price, String imageUrl, String specCpu) {
        if (!StringUtils.hasText(sku) || !StringUtils.hasText(name) || price <= 0) {
            throw new IllegalArgumentException("Vui lòng nhập đầy đủ SKU, tên sản phẩm và giá bán hợp lệ.");
        }
        String cleanSku = sku.trim().toUpperCase(Locale.ROOT);
        if (productRepository.findBySku(cleanSku).isPresent()) {
            throw new IllegalArgumentException("Mã SKU " + cleanSku + " đã tồn tại.");
        }
        Category cat = categoryRepository.findById(categoryId).orElseThrow(() -> new IllegalArgumentException("Danh mục không hợp lệ."));
        Brand brand = brandRepository.findById(brandId).orElseThrow(() -> new IllegalArgumentException("Thương hiệu không hợp lệ."));
        String slug = name.trim().toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "")
                + "-" + cleanSku.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", "");

        Product p = new Product();
        p.setSku(cleanSku);
        p.setSlug(slug);
        p.setName(name.trim());
        p.setCategory(cat);
        p.setBrand(brand);
        p.setPrice(price);
        p.setOriginalPrice(Math.round(price * 1.08));
        p.setImageUrl(StringUtils.hasText(imageUrl) ? imageUrl.trim() : CommerceDataSeeder.HERO_IMAGE_URL);
        p.setSpecCpu(StringUtils.hasText(specCpu) ? specCpu.trim() : "Cấu hình tiêu chuẩn chính hãng");
        p.setActive(true);
        Product saved = productRepository.save(p);

        for (Store st : storeRepository.findAll()) {
            BranchInventory inv = new BranchInventory();
            inv.setStore(st);
            inv.setProduct(saved);
            inv.setQuantity(10);
            inventoryRepository.save(inv);
        }
        return saved;
    }

    @Transactional
    public Product toggleProduct(Long productId) {
        Product p = productRepository.findById(productId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm."));
        p.setActive(!p.isActive());
        return productRepository.save(p);
    }

    @Transactional
    public Category createCategory(String name, String subtitle, String icon) {
        if (!StringUtils.hasText(name)) throw new IllegalArgumentException("Tên danh mục không được trống.");
        String slug = name.trim().toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", "-");
        if (categoryRepository.findBySlug(slug).isPresent()) slug = slug + "-" + System.currentTimeMillis() % 1000;
        Category c = new Category();
        c.setName(name.trim());
        c.setSlug(slug);
        c.setSubtitle(StringUtils.hasText(subtitle) ? subtitle.trim() : "Thiết bị chính hãng");
        c.setIcon(StringUtils.hasText(icon) ? icon.trim() : "devices");
        c.setDisplayOrder((int) categoryRepository.count() + 1);
        return categoryRepository.save(c);
    }

    @Transactional
    public Brand createBrand(String name, String description) {
        if (!StringUtils.hasText(name)) throw new IllegalArgumentException("Tên thương hiệu không được trống.");
        String slug = name.trim().toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", "-");
        if (brandRepository.findBySlug(slug).isPresent()) slug = slug + "-" + System.currentTimeMillis() % 1000;
        Brand b = new Brand();
        b.setName(name.trim());
        b.setSlug(slug);
        b.setDescription(StringUtils.hasText(description) ? description.trim() : "Đại lý ủy quyền chính hãng");
        return brandRepository.save(b);
    }

    public List<BranchInventory> listBranchInventories(Long storeId) {
        return storeId != null
                ? inventoryRepository.findByStoreIdOrderByProductIdAsc(storeId)
                : inventoryRepository.findAll();
    }

    @Transactional
    public BranchInventory adjustInventory(Long inventoryId, int delta, Integer exactQty) {
        BranchInventory inv = inventoryRepository.findById(inventoryId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy bản ghi tồn kho."));
        int next = exactQty != null ? Math.max(0, exactQty) : Math.max(0, inv.getQuantity() + delta);
        inv.setQuantity(next);
        inv.setUpdatedAt(Instant.now());
        return inventoryRepository.save(inv);
    }

    public List<Voucher> listVouchers() { return voucherRepository.findAllByOrderByIdDesc(); }

    @Transactional
    public Voucher createVoucher(String code, String description, String discountType, long discountValue, long minOrder, int usageLimit, String validUntil) {
        if (!StringUtils.hasText(code) || discountValue <= 0) {
            throw new IllegalArgumentException("Vui lòng nhập mã giảm giá và mức giảm hợp lệ.");
        }
        String clean = code.trim().toUpperCase(Locale.ROOT);
        if (voucherRepository.findByCodeIgnoreCase(clean).isPresent()) {
            throw new IllegalArgumentException("Mã " + clean + " đã tồn tại.");
        }
        Voucher v = new Voucher();
        v.setCode(clean);
        v.setDescription(StringUtils.hasText(description) ? description.trim() : "Ưu đãi đơn hàng TechCommerce");
        v.setDiscountType("PERCENT".equalsIgnoreCase(discountType) ? "PERCENT" : "FIXED");
        v.setDiscountValue(discountValue);
        v.setMaxDiscount("PERCENT".equals(v.getDiscountType()) ? 1_000_000L : discountValue);
        v.setMinOrderAmount(Math.max(0, minOrder));
        v.setUsageLimit(Math.max(1, usageLimit));
        v.setValidUntil(StringUtils.hasText(validUntil) ? validUntil.trim() : "31/12/2026");
        v.setActive(true);
        return voucherRepository.save(v);
    }

    @Transactional
    public Voucher toggleVoucher(Long id) {
        Voucher v = voucherRepository.findById(id).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mã giảm giá."));
        v.setActive(!v.isActive());
        return voucherRepository.save(v);
    }

    public List<ShopOrder> listAllOrders() { return orderRepository.findAllByOrderByCreatedAtDescIdDesc(); }

    @Transactional
    public ShopOrder updateOrderStatus(Long orderId, String nextStatus, String serialNote) {
        ShopOrder o = orderRepository.findById(orderId).orElseThrow(() -> new IllegalArgumentException("Không tìm thấy đơn hàng."));
        if (StringUtils.hasText(nextStatus)) o.setStatus(nextStatus.trim().toUpperCase(Locale.ROOT));
        if ("COMPLETED".equals(o.getStatus())) o.setPaymentStatus("PAID");
        if (serialNote != null) o.setSerialNote(serialNote.trim());
        return orderRepository.save(o);
    }

    public List<ReturnRequest> listReturnRequests() { return returnRequestRepository.findAllByOrderByCreatedAtDescIdDesc(); }

    @Transactional
    public ReturnRequest decideReturn(Long returnId, String decision, String technicianNote, boolean restock) {
        ReturnRequest r = returnRequestRepository.findById(returnId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy yêu cầu đổi trả."));
        String targetStatus = restock ? "RESTOCKED" : decision.trim().toUpperCase(Locale.ROOT);
        r.setStatus(targetStatus);
        if (StringUtils.hasText(technicianNote)) r.setTechnicianNote(technicianNote.trim());
        if (restock && !r.isRestockItem()) {
            r.setRestockItem(true);
            if (r.getOrderId() != null && r.getStoreId() != null) {
                orderRepository.findById(r.getOrderId()).ifPresent(ord -> {
                    for (OrderItem item : ord.getItems()) {
                        if (item.getProductId() != null) {
                            inventoryRepository.findByStoreIdAndProductId(r.getStoreId(), item.getProductId()).ifPresent(inv -> {
                                inv.setQuantity(inv.getQuantity() + item.getQuantity());
                                inv.setUpdatedAt(Instant.now());
                                inventoryRepository.save(inv);
                            });
                        }
                    }
                });
            }
        }
        return returnRequestRepository.save(r);
    }

    public List<ProductQuestion> listAllQuestions() { return questionRepository.findAllByOrderByAnsweredAscCreatedAtDesc(); }

    @Transactional
    public void answerQuestion(Long questionId, String answer) {
        if (!StringUtils.hasText(answer)) throw new IllegalArgumentException("Vui lòng nhập nội dung trả lời.");
        ProductQuestion pq = questionRepository.findById(questionId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy câu hỏi."));
        pq.setAnswer(answer.trim());
        pq.setAnswered(true);
        questionRepository.save(pq);
    }

    public List<SupportMessage> listAllSupportMessages() { return supportMessageRepository.findAllByOrderByCreatedAtDescIdDesc(); }

    @Transactional
    public void replySupportThread(String threadCode, String storeCode, String customerName, String productRef, String message) {
        if (!StringUtils.hasText(message)) throw new IllegalArgumentException("Nội dung tin nhắn không được trống.");
        SupportMessage m = new SupportMessage();
        m.setThreadCode(StringUtils.hasText(threadCode) ? threadCode.trim() : "CH-101");
        m.setStoreCode(StringUtils.hasText(storeCode) ? storeCode.trim() : "HN-01");
        m.setCustomerName(StringUtils.hasText(customerName) ? customerName.trim() : "Khách hàng");
        m.setProductRef(StringUtils.hasText(productRef) ? productRef.trim() : "Tư vấn chung");
        m.setSenderRole("STAFF");
        m.setMessage(message.trim());
        m.setRead(true);
        supportMessageRepository.save(m);
    }
}
