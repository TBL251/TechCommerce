package com.techcommerce.commerce;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "vouchers")
public class Voucher {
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
    private String validUntil = "31/12/2026";

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public long calculateDiscount(long subtotal) {
        if (!active || usedCount >= usageLimit || subtotal < minOrderAmount) {
            return 0;
        }
        if ("PERCENT".equalsIgnoreCase(discountType)) {
            long pct = Math.round(subtotal * (discountValue / 100.0));
            return maxDiscount > 0 ? Math.min(pct, maxDiscount) : pct;
        }
        return Math.min(discountValue, subtotal);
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
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
