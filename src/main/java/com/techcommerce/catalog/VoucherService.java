package com.techcommerce.catalog;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.List;

@Service
public class VoucherService {

    public record VoucherPreviewResult(
            boolean valid,
            Long voucherId,
            String code,
            BigDecimal discountAmount,
            BigDecimal finalTotal,
            String message
    ) {}

    private final VoucherRepository voucherRepository;

    public VoucherService(VoucherRepository voucherRepository) {
        this.voucherRepository = voucherRepository;
    }

    @Transactional(readOnly = true)
    public List<Voucher> listAllVouchers() {
        return voucherRepository.findAll(Sort.by(Sort.Direction.DESC, "id"));
    }

    @Transactional
    public Voucher createVoucher(
            String code,
            String description,
            String discountType,
            BigDecimal discountValue,
            BigDecimal minOrderAmount,
            BigDecimal maxDiscountAmount,
            Long storeId,
            int usageLimit,
            Instant startsAt,
            Instant endsAt
    ) {
        if (!StringUtils.hasText(code)) {
            throw new IllegalArgumentException("Mã voucher không được để trống.");
        }
        if (!StringUtils.hasText(description)) {
            throw new IllegalArgumentException("Mô tả voucher không được để trống.");
        }
        String normalizedCode = code.trim().toUpperCase();
        if (voucherRepository.existsByCodeIgnoreCase(normalizedCode)) {
            throw new IllegalArgumentException("Mã voucher đã tồn tại: " + normalizedCode);
        }

        String normalizedType = normalizeDiscountType(discountType);
        validateDiscountAmounts(normalizedType, discountValue, minOrderAmount, usageLimit, startsAt, endsAt);

        Voucher voucher = new Voucher();
        voucher.setCode(normalizedCode);
        voucher.setDescription(description.trim());
        voucher.setDiscountType(normalizedType);
        voucher.setDiscountValue(discountValue);
        voucher.setMinOrderAmount(minOrderAmount != null ? minOrderAmount : BigDecimal.ZERO);
        voucher.setMaxDiscountAmount(maxDiscountAmount != null && maxDiscountAmount.compareTo(BigDecimal.ZERO) > 0 ? maxDiscountAmount : null);
        voucher.setStoreId(storeId);
        voucher.setUsageLimit(usageLimit);
        voucher.setUsedCount(0);
        voucher.setStartsAt(startsAt != null ? startsAt : Instant.now());
        voucher.setEndsAt(endsAt);
        voucher.setActive(true);
        return voucherRepository.save(voucher);
    }

    @Transactional
    public Voucher toggleVoucherActive(Long id) {
        Voucher voucher = voucherRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mã voucher #" + id));
        voucher.setActive(!voucher.isActive());
        return voucherRepository.save(voucher);
    }

    /**
     * Xem trước mức giảm giá cho giỏ hàng / thanh toán (không trừ lượt dùng).
     */
    @Transactional(readOnly = true)
    public VoucherPreviewResult previewDiscount(String code, Long storeId, BigDecimal orderSubtotal) {
        BigDecimal safeSubtotal = orderSubtotal != null && orderSubtotal.compareTo(BigDecimal.ZERO) > 0
                ? orderSubtotal
                : BigDecimal.ZERO;

        if (!StringUtils.hasText(code)) {
            return new VoucherPreviewResult(false, null, "", BigDecimal.ZERO, safeSubtotal, "Vui lòng nhập mã giảm giá.");
        }

        Voucher voucher = voucherRepository.findByCodeIgnoreCase(code.trim()).orElse(null);
        if (voucher == null || !voucher.isActive()) {
            return new VoucherPreviewResult(false, null, code.trim().toUpperCase(), BigDecimal.ZERO, safeSubtotal,
                    "Mã giảm giá không tồn tại hoặc đã ngừng áp dụng.");
        }

        Instant now = Instant.now();
        if (voucher.getStartsAt() != null && now.isBefore(voucher.getStartsAt())) {
            return new VoucherPreviewResult(false, voucher.getId(), voucher.getCode(), BigDecimal.ZERO, safeSubtotal,
                    "Mã giảm giá chưa đến thời gian có hiệu lực.");
        }
        if (voucher.getEndsAt() != null && now.isAfter(voucher.getEndsAt())) {
            return new VoucherPreviewResult(false, voucher.getId(), voucher.getCode(), BigDecimal.ZERO, safeSubtotal,
                    "Mã giảm giá đã hết hạn.");
        }
        if (voucher.getUsedCount() >= voucher.getUsageLimit()) {
            return new VoucherPreviewResult(false, voucher.getId(), voucher.getCode(), BigDecimal.ZERO, safeSubtotal,
                    "Mã giảm giá đã hết lượt sử dụng.");
        }
        if (voucher.getStoreId() != null && (storeId == null || !voucher.getStoreId().equals(storeId))) {
            return new VoucherPreviewResult(false, voucher.getId(), voucher.getCode(), BigDecimal.ZERO, safeSubtotal,
                    "Mã giảm giá này chỉ áp dụng tại chi nhánh được chỉ định.");
        }
        if (voucher.getMinOrderAmount() != null && safeSubtotal.compareTo(voucher.getMinOrderAmount()) < 0) {
            return new VoucherPreviewResult(false, voucher.getId(), voucher.getCode(), BigDecimal.ZERO, safeSubtotal,
                    "Đơn hàng chưa đạt giá trị tối thiểu để áp dụng mã giảm giá.");
        }

        BigDecimal discount = calculateDiscountAmount(voucher, safeSubtotal);
        BigDecimal finalTotal = safeSubtotal.subtract(discount).max(BigDecimal.ZERO);
        return new VoucherPreviewResult(true, voucher.getId(), voucher.getCode(), discount, finalTotal,
                "Áp dụng mã giảm giá " + voucher.getCode() + " thành công.");
    }

    /**
     * Xác thực điều kiện và trừ lượt sử dụng nguyên tử (atomic) khi đặt hàng.
     * Nếu hết lượt hoặc không thỏa điều kiện, ném IllegalArgumentException.
     */
    @Transactional
    public VoucherPreviewResult consumeVoucher(String code, Long storeId, BigDecimal orderSubtotal) {
        VoucherPreviewResult preview = previewDiscount(code, storeId, orderSubtotal);
        if (!preview.valid()) {
            throw new IllegalArgumentException(preview.message());
        }
        int updatedRows = voucherRepository.tryIncrementUsageAtomically(preview.voucherId());
        if (updatedRows == 0) {
            throw new IllegalArgumentException("Mã giảm giá đã hết lượt sử dụng.");
        }
        return preview;
    }

    /**
     * Hoàn lại 1 lượt sử dụng khi hủy đơn hàng.
     */
    @Transactional
    public void releaseVoucher(Long voucherId) {
        if (voucherId == null) {
            return;
        }
        voucherRepository.decrementUsageAtomically(voucherId);
    }

    public static BigDecimal calculateDiscountAmount(Voucher voucher, BigDecimal orderSubtotal) {
        if (voucher == null || orderSubtotal == null || orderSubtotal.compareTo(BigDecimal.ZERO) <= 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal discount;
        if ("PERCENT".equalsIgnoreCase(voucher.getDiscountType())) {
            discount = orderSubtotal
                    .multiply(voucher.getDiscountValue())
                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
            if (voucher.getMaxDiscountAmount() != null && discount.compareTo(voucher.getMaxDiscountAmount()) > 0) {
                discount = voucher.getMaxDiscountAmount();
            }
        } else {
            discount = voucher.getDiscountValue();
        }
        if (discount.compareTo(orderSubtotal) > 0) {
            discount = orderSubtotal;
        }
        return discount.max(BigDecimal.ZERO);
    }

    private static String normalizeDiscountType(String discountType) {
        if (!StringUtils.hasText(discountType)) {
            throw new IllegalArgumentException("Loại giảm giá không hợp lệ (PERCENT hoặc FIXED).");
        }
        String upper = discountType.trim().toUpperCase();
        if (!"PERCENT".equals(upper) && !"FIXED".equals(upper)) {
            throw new IllegalArgumentException("Loại giảm giá phải là PERCENT hoặc FIXED.");
        }
        return upper;
    }

    private static void validateDiscountAmounts(
            String discountType,
            BigDecimal discountValue,
            BigDecimal minOrderAmount,
            int usageLimit,
            Instant startsAt,
            Instant endsAt
    ) {
        if (discountValue == null || discountValue.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Giá trị giảm phải lớn hơn 0.");
        }
        if ("PERCENT".equals(discountType) && discountValue.compareTo(BigDecimal.valueOf(100)) > 0) {
            throw new IllegalArgumentException("Tỷ lệ giảm theo % không được vượt quá 100%.");
        }
        if (minOrderAmount != null && minOrderAmount.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá trị đơn tối thiểu không được âm.");
        }
        if (usageLimit <= 0) {
            throw new IllegalArgumentException("Giới hạn lượt dùng phải lớn hơn 0.");
        }
        if (endsAt == null) {
            throw new IllegalArgumentException("Thời điểm hết hạn voucher không được để trống.");
        }
        Instant effectiveStart = startsAt != null ? startsAt : Instant.now();
        if (!endsAt.isAfter(effectiveStart)) {
            throw new IllegalArgumentException("Thời điểm kết thúc phải sau thời điểm bắt đầu.");
        }
    }
}
