package com.techcommerce.catalog;

import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.cache.annotation.Caching;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.math.BigDecimal;
import java.util.List;

@Service
public class ProductService {

    private final CategoryRepository categoryRepository;
    private final BrandRepository brandRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository variantRepository;
    private final CloudinaryService cloudinaryService;

    public ProductService(
            CategoryRepository categoryRepository,
            BrandRepository brandRepository,
            ProductRepository productRepository,
            ProductVariantRepository variantRepository,
            CloudinaryService cloudinaryService
    ) {
        this.categoryRepository = categoryRepository;
        this.brandRepository = brandRepository;
        this.productRepository = productRepository;
        this.variantRepository = variantRepository;
        this.cloudinaryService = cloudinaryService;
    }

    // ── Categories ────────────────────────────────────────────────────────────

    @Cacheable("activeCategories")
    @Transactional(readOnly = true)
    public List<Category> listActiveCategories() {
        return categoryRepository.findByActiveTrueOrderByNameAsc();
    }

    @Transactional(readOnly = true)
    public List<Category> listAllCategories() {
        return categoryRepository.findAll(Sort.by(Sort.Direction.ASC, "id"));
    }

    @CacheEvict(value = "activeCategories", allEntries = true)
    @Transactional
    public Category createCategory(String name, String slug, String description) {
        if (!StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Tên danh mục không được để trống.");
        }
        String normalizedSlug = StringUtils.hasText(slug)
                ? VietnameseTextUtils.slugify(slug)
                : VietnameseTextUtils.slugify(name);
        if (!StringUtils.hasText(normalizedSlug)) {
            throw new IllegalArgumentException("Slug danh mục không hợp lệ.");
        }
        if (categoryRepository.existsBySlug(normalizedSlug)) {
            throw new IllegalArgumentException("Slug danh mục đã tồn tại: " + normalizedSlug);
        }

        Category category = new Category();
        category.setName(name.trim());
        category.setSlug(normalizedSlug);
        category.setDescription(StringUtils.hasText(description) ? description.trim() : null);
        category.setActive(true);
        return categoryRepository.save(category);
    }

    @CacheEvict(value = "activeCategories", allEntries = true)
    @Transactional
    public Category updateCategory(Long id, String name, String slug, String description, boolean active) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy danh mục #" + id));
        if (!StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Tên danh mục không được để trống.");
        }
        String normalizedSlug = StringUtils.hasText(slug)
                ? VietnameseTextUtils.slugify(slug)
                : VietnameseTextUtils.slugify(name);
        categoryRepository.findBySlug(normalizedSlug)
                .filter(other -> !other.getId().equals(id))
                .ifPresent(other -> {
                    throw new IllegalArgumentException("Slug danh mục đã tồn tại: " + normalizedSlug);
                });

        category.setName(name.trim());
        category.setSlug(normalizedSlug);
        category.setDescription(StringUtils.hasText(description) ? description.trim() : null);
        category.setActive(active);
        return categoryRepository.save(category);
    }

    /**
     * Không cho phép xóa cứng danh mục đã có sản phẩm; chuyển sang ẩn (active = false).
     * Trả về true nếu xóa cứng thành công, false nếu chỉ chuyển sang ẩn.
     */
    @CacheEvict(value = "activeCategories", allEntries = true)
    @Transactional
    public boolean deleteOrDeactivateCategory(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy danh mục #" + id));
        long productCount = productRepository.countByCategoryId(id);
        if (productCount > 0) {
            category.setActive(false);
            categoryRepository.save(category);
            return false;
        }
        categoryRepository.delete(category);
        return true;
    }

    // ── Brands ────────────────────────────────────────────────────────────────

    @Cacheable("activeBrands")
    @Transactional(readOnly = true)
    public List<Brand> listActiveBrands() {
        return brandRepository.findByActiveTrueOrderByNameAsc();
    }

    @Transactional(readOnly = true)
    public List<Brand> listAllBrands() {
        return brandRepository.findAll(Sort.by(Sort.Direction.ASC, "id"));
    }

    @CacheEvict(value = "activeBrands", allEntries = true)
    @Transactional
    public Brand createBrand(String name, String slug, String logoUrl) {
        if (!StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Tên thương hiệu không được để trống.");
        }
        String normalizedSlug = StringUtils.hasText(slug)
                ? VietnameseTextUtils.slugify(slug)
                : VietnameseTextUtils.slugify(name);
        if (!StringUtils.hasText(normalizedSlug)) {
            throw new IllegalArgumentException("Slug thương hiệu không hợp lệ.");
        }
        if (brandRepository.existsBySlug(normalizedSlug)) {
            throw new IllegalArgumentException("Slug thương hiệu đã tồn tại: " + normalizedSlug);
        }

        Brand brand = new Brand();
        brand.setName(name.trim());
        brand.setSlug(normalizedSlug);
        brand.setLogoUrl(StringUtils.hasText(logoUrl) ? logoUrl.trim() : null);
        brand.setActive(true);
        return brandRepository.save(brand);
    }

    @CacheEvict(value = "activeBrands", allEntries = true)
    @Transactional
    public Brand updateBrand(Long id, String name, String slug, String logoUrl, boolean active) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy thương hiệu #" + id));
        if (!StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Tên thương hiệu không được để trống.");
        }
        String normalizedSlug = StringUtils.hasText(slug)
                ? VietnameseTextUtils.slugify(slug)
                : VietnameseTextUtils.slugify(name);
        brandRepository.findBySlug(normalizedSlug)
                .filter(other -> !other.getId().equals(id))
                .ifPresent(other -> {
                    throw new IllegalArgumentException("Slug thương hiệu đã tồn tại: " + normalizedSlug);
                });

        brand.setName(name.trim());
        brand.setSlug(normalizedSlug);
        brand.setLogoUrl(StringUtils.hasText(logoUrl) ? logoUrl.trim() : null);
        brand.setActive(active);
        return brandRepository.save(brand);
    }

    /**
     * Không cho phép xóa cứng thương hiệu đã có sản phẩm; chuyển sang ẩn (active = false).
     */
    @CacheEvict(value = "activeBrands", allEntries = true)
    @Transactional
    public boolean deleteOrDeactivateBrand(Long id) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy thương hiệu #" + id));
        long productCount = productRepository.countByBrandId(id);
        if (productCount > 0) {
            brand.setActive(false);
            brandRepository.save(brand);
            return false;
        }
        brandRepository.delete(brand);
        return true;
    }

    // ── Products & Variants ───────────────────────────────────────────────────

    @Transactional(readOnly = true)
    public List<Product> listAllProducts() {
        return productRepository.findAll(Sort.by(Sort.Direction.DESC, "id"));
    }

    @Transactional(readOnly = true)
    public Product getProductById(Long id) {
        return productRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm #" + id));
    }

    @Transactional(readOnly = true)
    public Product getActiveProductBySlug(String slug) {
        return productRepository.findBySlug(slug)
                .filter(Product::isActive)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sản phẩm: " + slug));
    }

    @Transactional(readOnly = true)
    public Page<Product> searchActiveProducts(String query, String categorySlug, String brandSlug, Pageable pageable) {
        String normQuery = VietnameseTextUtils.normalize(query);
        return productRepository.searchActiveProducts(normQuery, categorySlug, brandSlug, pageable);
    }

    @Transactional(readOnly = true)
    public List<Product> suggestProducts(String query, int limit) {
        String normQuery = VietnameseTextUtils.normalize(query);
        if (!StringUtils.hasText(normQuery)) {
            return List.of();
        }
        return productRepository.findSuggestions(normQuery, Pageable.ofSize(Math.max(1, limit)));
    }

    @Caching(evict = {
            @CacheEvict(value = "activeCategories", allEntries = true),
            @CacheEvict(value = "activeBrands", allEntries = true)
    })
    @Transactional
    public Product createProduct(
            Long categoryId,
            Long brandId,
            String name,
            String slug,
            String shortDescription,
            String description,
            String specsJson,
            boolean featured,
            MultipartFile thumbnailFile,
            String defaultSku,
            String defaultVariantName,
            String defaultColor,
            String defaultStorage,
            BigDecimal defaultPrice,
            BigDecimal defaultOriginalPrice
    ) {
        if (!StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Tên sản phẩm không được để trống.");
        }
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Danh mục không hợp lệ."));
        Brand brand = brandRepository.findById(brandId)
                .orElseThrow(() -> new IllegalArgumentException("Thương hiệu không hợp lệ."));

        String normalizedSlug = StringUtils.hasText(slug)
                ? VietnameseTextUtils.slugify(slug)
                : VietnameseTextUtils.slugify(name);
        if (!StringUtils.hasText(normalizedSlug)) {
            throw new IllegalArgumentException("Slug sản phẩm không hợp lệ.");
        }
        if (productRepository.existsBySlug(normalizedSlug)) {
            throw new IllegalArgumentException("Slug sản phẩm đã tồn tại: " + normalizedSlug);
        }

        Product product = new Product();
        product.setCategory(category);
        product.setBrand(brand);
        product.setName(name.trim());
        product.setSlug(normalizedSlug);
        product.setShortDescription(StringUtils.hasText(shortDescription) ? shortDescription.trim() : null);
        product.setDescription(StringUtils.hasText(description) ? description.trim() : null);
        product.setSpecsJson(normalizeSpecsJson(specsJson));
        product.setFeatured(featured);
        product.setActive(true);
        product.setSearchNorm(buildSearchNorm(name, brand.getName(), category.getName(), shortDescription));

        if (thumbnailFile != null && !thumbnailFile.isEmpty()) {
            CloudinaryService.UploadResult upload = cloudinaryService.uploadImage(thumbnailFile, "products");
            product.setThumbnailUrl(upload.url());
            product.setThumbnailPublicId(upload.publicId());
        }

        Product saved = productRepository.save(product);

        if (StringUtils.hasText(defaultSku) && defaultPrice != null) {
            addVariant(
                    saved.getId(),
                    defaultSku,
                    StringUtils.hasText(defaultVariantName) ? defaultVariantName : saved.getName(),
                    defaultColor,
                    defaultStorage,
                    defaultPrice,
                    defaultOriginalPrice,
                    null
            );
        }
        return productRepository.findById(saved.getId()).orElse(saved);
    }

    @Transactional
    public Product updateProduct(
            Long id,
            Long categoryId,
            Long brandId,
            String name,
            String slug,
            String shortDescription,
            String description,
            String specsJson,
            boolean featured,
            boolean active,
            MultipartFile thumbnailFile
    ) {
        Product product = getProductById(id);
        if (!StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Tên sản phẩm không được để trống.");
        }
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Danh mục không hợp lệ."));
        Brand brand = brandRepository.findById(brandId)
                .orElseThrow(() -> new IllegalArgumentException("Thương hiệu không hợp lệ."));

        String normalizedSlug = StringUtils.hasText(slug)
                ? VietnameseTextUtils.slugify(slug)
                : VietnameseTextUtils.slugify(name);
        productRepository.findBySlug(normalizedSlug)
                .filter(other -> !other.getId().equals(id))
                .ifPresent(other -> {
                    throw new IllegalArgumentException("Slug sản phẩm đã tồn tại: " + normalizedSlug);
                });

        product.setCategory(category);
        product.setBrand(brand);
        product.setName(name.trim());
        product.setSlug(normalizedSlug);
        product.setShortDescription(StringUtils.hasText(shortDescription) ? shortDescription.trim() : null);
        product.setDescription(StringUtils.hasText(description) ? description.trim() : null);
        product.setSpecsJson(normalizeSpecsJson(specsJson));
        product.setFeatured(featured);
        product.setActive(active);
        product.setSearchNorm(buildSearchNorm(name, brand.getName(), category.getName(), shortDescription));

        if (thumbnailFile != null && !thumbnailFile.isEmpty()) {
            String oldPublicId = product.getThumbnailPublicId();
            CloudinaryService.UploadResult upload = cloudinaryService.uploadImage(thumbnailFile, "products");
            product.setThumbnailUrl(upload.url());
            product.setThumbnailPublicId(upload.publicId());
            if (StringUtils.hasText(oldPublicId)) {
                cloudinaryService.deleteImage(oldPublicId);
            }
        }
        return productRepository.save(product);
    }

    @Transactional
    public Product toggleProductActive(Long id) {
        Product product = getProductById(id);
        product.setActive(!product.isActive());
        return productRepository.save(product);
    }

    @Transactional
    public ProductVariant addVariant(
            Long productId,
            String sku,
            String variantName,
            String color,
            String storage,
            BigDecimal price,
            BigDecimal originalPrice,
            MultipartFile imageFile
    ) {
        Product product = getProductById(productId);
        if (!StringUtils.hasText(sku)) {
            throw new IllegalArgumentException("Mã SKU không được để trống.");
        }
        if (!StringUtils.hasText(variantName)) {
            throw new IllegalArgumentException("Tên biến thể không được để trống.");
        }
        if (price == null || price.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá bán phải lớn hơn hoặc bằng 0.");
        }
        String normalizedSku = sku.trim().toUpperCase();
        if (variantRepository.existsBySku(normalizedSku)) {
            throw new IllegalArgumentException("Mã SKU đã tồn tại: " + normalizedSku);
        }

        ProductVariant variant = new ProductVariant();
        variant.setProduct(product);
        variant.setSku(normalizedSku);
        variant.setVariantName(variantName.trim());
        variant.setColor(StringUtils.hasText(color) ? color.trim() : null);
        variant.setStorage(StringUtils.hasText(storage) ? storage.trim() : null);
        variant.setPrice(price);
        variant.setOriginalPrice(originalPrice != null && originalPrice.compareTo(price) >= 0 ? originalPrice : null);
        variant.setActive(true);

        if (imageFile != null && !imageFile.isEmpty()) {
            CloudinaryService.UploadResult upload = cloudinaryService.uploadImage(imageFile, "variants");
            variant.setImageUrl(upload.url());
            variant.setImagePublicId(upload.publicId());
        } else {
            variant.setImageUrl(product.getThumbnailUrl());
        }

        ProductVariant saved = variantRepository.save(variant);
        product.getVariants().add(saved);
        return saved;
    }

    @Transactional
    public ProductVariant updateVariantPriceAndStatus(Long variantId, BigDecimal price, BigDecimal originalPrice, boolean active) {
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biến thể SKU #" + variantId));
        if (price == null || price.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá bán phải lớn hơn hoặc bằng 0.");
        }
        variant.setPrice(price);
        variant.setOriginalPrice(originalPrice != null && originalPrice.compareTo(price) >= 0 ? originalPrice : null);
        variant.setActive(active);
        return variantRepository.save(variant);
    }

    public static String buildSearchNorm(String name, String brandName, String categoryName, String shortDescription) {
        String combined = (name != null ? name : "") + " "
                + (brandName != null ? brandName : "") + " "
                + (categoryName != null ? categoryName : "") + " "
                + (shortDescription != null ? shortDescription : "");
        String norm = VietnameseTextUtils.normalize(combined);
        return norm.length() > 395 ? norm.substring(0, 395) : norm;
    }

    private static String normalizeSpecsJson(String specsJson) {
        if (!StringUtils.hasText(specsJson)) {
            return "{}";
        }
        return specsJson.trim();
    }
}
