package com.techcommerce.commerce;

import com.techcommerce.store.Store;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.ResolverStyle;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "vouchers")
public class Voucher {

    public static final ZoneId VN_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter DMY_STRICT = DateTimeFormatter.ofPattern("dd/MM/uuuu")
            .withResolverStyle(ResolverStyle.STRICT);
    private static final DateTimeFormatter ISO_STRICT = DateTimeFormatter.ofPattern("uuuu-MM-dd")
            .withResolverStyle(ResolverStyle.STRICT);

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 40)
    private String code;

    @Column(nullable = false, length = 255)
    private String description = "";

    @Column(name = "discount_type", nullable = false, length = 20)
    private String discountType = "FIXED"; // FIXED or PERCENT

    @Column(name = "discount_value", nullable = false)
    private long discountValue;

    @Column(name = "max_discount", nullable = false)
    private long maxDiscount;

    @Column(name = "min_order_amount", nullable = false)
    private long minOrderAmount;

    @Column(name = "usage_limit", nullable = false)
    private int usageLimit = 100;

    @Column(name = "used_count", nullable = false)
    private int usedCount;

    @Column(name = "valid_until", nullable = false, length = 40)
    private String validUntil = "31/12/2027";

    @Column(nullable = false)
    private boolean active = true;

    // Conditions below: null means no restriction.
    @Column(name = "payment_method", length = 20)
    private String paymentMethod;

    @Column(name = "fulfillment_type", length = 20)
    private String fulfillmentType;

    /** Comma-separated category slugs. */
    @Column(name = "category_slugs", length = 500)
    private String categorySlugs;

    @Column(name = "region", length = 20)
    private String region;

    @Column(name = "store_code", length = 32)
    private String storeCode;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public static LocalDate parseExpiryDate(String raw) {
        if (!StringUtils.hasText(raw)) {
            throw new IllegalArgumentException("Vui lòng nhập hạn sử dụng voucher (dd/MM/yyyy).");
        }
        String trimmed = raw.trim();
        try {
            if (trimmed.contains("/")) {
                return LocalDate.parse(trimmed, DMY_STRICT);
            }
            return LocalDate.parse(trimmed, ISO_STRICT);
        } catch (DateTimeParseException ex) {
            throw new IllegalArgumentException("Ngày hết hạn không hợp lệ (định dạng chuẩn dd/MM/yyyy).");
        }
    }

    public static String formatExpiryDate(LocalDate date) {
        return DMY_STRICT.format(date);
    }

    public boolean isExpired() {
        return isExpiredOn(LocalDate.now(VN_ZONE));
    }

    public boolean isExpiredOn(LocalDate referenceDate) {
        try {
            LocalDate expiry = parseExpiryDate(this.validUntil);
            return referenceDate.isAfter(expiry);
        } catch (IllegalArgumentException ex) {
            return true;
        }
    }

    public boolean isValidForSubtotal(long subtotal) {
        return isValidForSubtotalOn(subtotal, LocalDate.now(VN_ZONE));
    }

    public boolean isValidForSubtotalOn(long subtotal, LocalDate referenceDate) {
        if (!active || isExhausted() || isExpiredOn(referenceDate) || discountValue <= 0 || subtotal <= 0 || subtotal < minOrderAmount) {
            return false;
        }
        if ("PERCENT".equalsIgnoreCase(discountType) && discountValue > 100) {
            return false;
        }
        return true;
    }

    public long calculateDiscount(long subtotal) {
        return calculateDiscountOn(subtotal, LocalDate.now(VN_ZONE));
    }

    public long calculateDiscountOn(long subtotal, LocalDate referenceDate) {
        if (!isValidForSubtotalOn(subtotal, referenceDate)) {
            return 0;
        }
        if ("PERCENT".equalsIgnoreCase(discountType)) {
            long pct = Math.round(subtotal * (discountValue / 100.0));
            long capped = maxDiscount > 0 ? Math.min(pct, maxDiscount) : pct;
            return Math.min(capped, subtotal);
        }
        long cappedFixed = maxDiscount > 0 ? Math.min(discountValue, maxDiscount) : discountValue;
        return Math.min(cappedFixed, subtotal);
    }

    public boolean coversCategory(String slug) {
        return categorySlugs == null || List.of(categorySlugs.split(",")).contains(slug);
    }

    /** Explains why this voucher cannot be used with the chosen payment and delivery, or null when it can. */
    public String conditionError(String chosenPayment, String chosenFulfillment) {
        return conditionError(chosenPayment, chosenFulfillment, null);
    }

    /** Explains why this voucher cannot be used with the chosen payment, delivery, and store, or null when it can. */
    public String conditionError(String chosenPayment, String chosenFulfillment, Store chosenStore) {
        if (paymentMethod != null && !paymentMethod.equals(chosenPayment)) {
            return "Mã " + code + " chỉ áp dụng khi thanh toán " + paymentLabel() + ".";
        }
        if (fulfillmentType != null && !fulfillmentType.equals(chosenFulfillment)) {
            return "Mã " + code + " chỉ áp dụng khi " + fulfillmentLabel() + ".";
        }
        if (region != null && chosenStore != null && !region.equalsIgnoreCase(chosenStore.getRegionKey())) {
            return "Mã " + code + " chỉ áp dụng cho chi nhánh khu vực " + regionLabel() + ".";
        }
        if (storeCode != null && chosenStore != null && !storeCode.equalsIgnoreCase(chosenStore.getCode())) {
            return "Mã " + code + " chỉ áp dụng tại chi nhánh " + storeCode + ".";
        }
        return null;
    }

    public String getConditionLabel() {
        List<String> parts = new ArrayList<>();
        if (paymentMethod != null) parts.add("thanh toán " + paymentLabel());
        if (fulfillmentType != null) parts.add(fulfillmentLabel());
        if (region != null) parts.add("khu vực " + regionLabel());
        if (storeCode != null) parts.add("chi nhánh " + storeCode);
        if (categorySlugs != null) parts.add("sản phẩm thuộc danh mục của ưu đãi");
        return parts.isEmpty() ? "" : "Điều kiện: " + String.join(", ", parts) + ".";
    }

    private String paymentLabel() { return "VNPAY".equals(paymentMethod) ? "VNPay" : "tiền mặt (COD)"; }
    private String fulfillmentLabel() { return "PICKUP".equals(fulfillmentType) ? "nhận tại quầy" : "giao tận nơi"; }
    private String regionLabel() {
        if ("NORTH".equalsIgnoreCase(region)) return "Miền Bắc";
        if ("CENTRAL".equalsIgnoreCase(region)) return "Miền Trung";
        if ("SOUTH".equalsIgnoreCase(region)) return "Miền Nam";
        return region == null ? "" : region;
    }

    public String getDiscountLabel() {
        if ("PERCENT".equalsIgnoreCase(discountType)) {
            return "-" + discountValue + "%" + (maxDiscount > 0 ? " (tối đa " + Product.formatVnd(maxDiscount) + ")" : "");
        }
        return "-" + Product.formatVnd(discountValue);
    }

    public String getMinOrderFormatted() { return Product.formatVnd(minOrderAmount); }
    public boolean isExhausted() { return usedCount >= usageLimit; }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getDiscountType() { return discountType; }
    public void setDiscountType(String discountType) { this.discountType = discountType; }
    public long getDiscountValue() { return discountValue; }
    public void setDiscountValue(long discountValue) { this.discountValue = discountValue; }
    public long getMaxDiscount() { return maxDiscount; }
    public void setMaxDiscount(long maxDiscount) { this.maxDiscount = maxDiscount; }
    public long getMinOrderAmount() { return minOrderAmount; }
    public void setMinOrderAmount(long minOrderAmount) { this.minOrderAmount = minOrderAmount; }
    public int getUsageLimit() { return usageLimit; }
    public void setUsageLimit(int usageLimit) { this.usageLimit = usageLimit; }
    public int getUsedCount() { return usedCount; }
    public void setUsedCount(int usedCount) { this.usedCount = usedCount; }
    public String getValidUntil() { return validUntil; }
    public void setValidUntil(String validUntil) { this.validUntil = validUntil; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
    public String getFulfillmentType() { return fulfillmentType; }
    public void setFulfillmentType(String fulfillmentType) { this.fulfillmentType = fulfillmentType; }
    public String getCategorySlugs() { return categorySlugs; }
    public void setCategorySlugs(String categorySlugs) { this.categorySlugs = categorySlugs; }
    public String getRegion() { return region; }
    public void setRegion(String region) { this.region = region; }
    public String getStoreCode() { return storeCode; }
    public void setStoreCode(String storeCode) { this.storeCode = storeCode; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
