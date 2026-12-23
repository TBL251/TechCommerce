package com.techcommerce.commerce;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.text.NumberFormat;
import java.time.Instant;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Locale;

@Entity
@Table(name = "products")
public class Product {
    private static final ObjectMapper JSON = new ObjectMapper();

    public record SpecItem(String label, String value) {}
    public record SpecGroup(String group, List<SpecItem> items) {}
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 150)
    private String slug;

    @Column(nullable = false, unique = true, length = 64)
    private String sku;

    @Column(nullable = false, length = 200)
    private String name;

    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "brand_id", nullable = false)
    private Brand brand;

    @Column(nullable = false)
    private long price;

    @Column(name = "original_price", nullable = false)
    private long originalPrice;

    @Column(name = "badge_text", nullable = false, length = 60)
    private String badgeText = "Sẵn hàng 15'";

    @Column(name = "image_url", nullable = false, length = 700)
    private String imageUrl = "";

    @Column(name = "image_public_id", length = 200)
    private String imagePublicId;

    @Column(name = "gallery_urls", nullable = false, columnDefinition = "TEXT")
    private String galleryUrls = "";

    @Column(name = "spec_cpu", nullable = false, length = 180)
    private String specCpu = "";

    @Column(name = "spec_ram_storage", nullable = false, length = 180)
    private String specRamStorage = "";

    @Column(name = "spec_display", nullable = false, length = 180)
    private String specDisplay = "";

    @Column(name = "spec_extra", nullable = false, length = 180)
    private String specExtra = "";

    @Column(name = "specs_json", nullable = false, columnDefinition = "TEXT")
    private String specsJson = "[]";

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description = "";

    @Column(nullable = false, length = 10)
    private String rating = "0.0";

    @Column(name = "review_count", nullable = false)
    private int reviewCount;

    @Column(nullable = false)
    private boolean active = true;

    @Column(nullable = false)
    private boolean featured;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public String getPriceFormatted() { return formatVnd(price); }
    public String getOriginalPriceFormatted() { return formatVnd(originalPrice); }

    public int getDiscountPercent() {
        return getDiscountPercentFor(price);
    }

    public int getDiscountPercentFor(long salePrice) {
        if (originalPrice <= salePrice || originalPrice <= 0) {
            return 0;
        }
        return (int) Math.round(((double) (originalPrice - salePrice) / (double) originalPrice) * 100.0);
    }

    public List<String> getGalleryList() {
        if (galleryUrls == null || galleryUrls.isBlank()) {
            return imageUrl == null || imageUrl.isBlank() ? List.of() : List.of(imageUrl);
        }
        return Arrays.stream(galleryUrls.split("\\|")).map(String::trim).filter(s -> !s.isEmpty()).toList();
    }

    public static String formatVnd(long amount) {
        NumberFormat nf = NumberFormat.getInstance(Locale.forLanguageTag("vi-VN"));
        return nf.format(amount) + "₫";
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getSlug() { return slug; }
    public void setSlug(String slug) { this.slug = slug; }
    public String getSku() { return sku; }
    public void setSku(String sku) { this.sku = sku; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public Category getCategory() { return category; }
    public void setCategory(Category category) { this.category = category; }
    public Brand getBrand() { return brand; }
    public void setBrand(Brand brand) { this.brand = brand; }
    public long getPrice() { return price; }
    public void setPrice(long price) { this.price = price; }
    public long getOriginalPrice() { return originalPrice; }
    public void setOriginalPrice(long originalPrice) { this.originalPrice = originalPrice; }
    public String getBadgeText() { return badgeText; }
    public void setBadgeText(String badgeText) { this.badgeText = badgeText; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public String getImagePublicId() { return imagePublicId; }
    public void setImagePublicId(String imagePublicId) { this.imagePublicId = imagePublicId; }
    public String getGalleryUrls() { return galleryUrls; }
    public void setGalleryUrls(String galleryUrls) { this.galleryUrls = galleryUrls; }
    public String getSpecCpu() { return specCpu; }
    public void setSpecCpu(String specCpu) { this.specCpu = specCpu; }
    public String getSpecRamStorage() { return specRamStorage; }
    public void setSpecRamStorage(String specRamStorage) { this.specRamStorage = specRamStorage; }
    public String getSpecDisplay() { return specDisplay; }
    public void setSpecDisplay(String specDisplay) { this.specDisplay = specDisplay; }
    public List<SpecGroup> getDetailedSpecs() {
        if (specsJson == null || specsJson.isBlank()) {
            return Collections.emptyList();
        }
        try {
            List<SpecGroup> parsed = JSON.readValue(specsJson, new TypeReference<>() {});
            if (parsed == null) return Collections.emptyList();
            return parsed.stream()
                    .filter(g -> g != null && g.group() != null && g.items() != null && !g.items().isEmpty())
                    .toList();
        } catch (Exception ex) {
            return Collections.emptyList();
        }
    }

    public int getDetailedSpecCount() {
        return getDetailedSpecs().stream().mapToInt(g -> g.items().size()).sum();
    }

    public String getSpecExtra() { return specExtra; }
    public void setSpecExtra(String specExtra) { this.specExtra = specExtra; }
    public String getSpecsJson() { return specsJson; }
    public void setSpecsJson(String specsJson) { this.specsJson = specsJson; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getRating() { return rating; }
    public void setRating(String rating) { this.rating = rating; }
    public int getReviewCount() { return reviewCount; }
    public void setReviewCount(int reviewCount) { this.reviewCount = reviewCount; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
    public boolean isFeatured() { return featured; }
    public void setFeatured(boolean featured) { this.featured = featured; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
