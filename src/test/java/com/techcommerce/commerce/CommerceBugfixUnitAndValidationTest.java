package com.techcommerce.commerce;

import com.techcommerce.common.validation.ValidationUtils;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CommerceBugfixUnitAndValidationTest {

    @Test
    void voucherValidatesExpiryDateInVietnamZoneAndEnforcesDiscountBounds() {
        LocalDate today = LocalDate.now(Voucher.VN_ZONE);

        Voucher expiredYesterday = new Voucher();
        expiredYesterday.setCode("YESTERDAY");
        expiredYesterday.setDiscountType("FIXED");
        expiredYesterday.setDiscountValue(200_000L);
        expiredYesterday.setValidUntil(Voucher.formatExpiryDate(today.minusDays(1)));
        assertThat(expiredYesterday.isExpiredOn(today)).isTrue();
        assertThat(expiredYesterday.calculateDiscountOn(5_000_000L, today)).isZero();

        Voucher expiresToday = new Voucher();
        expiresToday.setCode("TODAY");
        expiresToday.setDiscountType("FIXED");
        expiresToday.setDiscountValue(200_000L);
        expiresToday.setValidUntil(Voucher.formatExpiryDate(today));
        assertThat(expiresToday.isExpiredOn(today)).isFalse();
        assertThat(expiresToday.calculateDiscountOn(5_000_000L, today)).isEqualTo(200_000L);

        Voucher fullPercent = new Voucher();
        fullPercent.setCode("FREE100");
        fullPercent.setDiscountType("PERCENT");
        fullPercent.setDiscountValue(100L);
        fullPercent.setMaxDiscount(0L);
        fullPercent.setValidUntil(Voucher.formatExpiryDate(today.plusDays(7)));
        assertThat(fullPercent.calculateDiscountOn(1_500_000L, today)).isEqualTo(1_500_000L);

        Voucher overPercent = new Voucher();
        overPercent.setCode("OVER101");
        overPercent.setDiscountType("PERCENT");
        overPercent.setDiscountValue(101L);
        overPercent.setValidUntil(Voucher.formatExpiryDate(today.plusDays(7)));
        assertThat(overPercent.calculateDiscountOn(1_500_000L, today)).isZero();

        Voucher zeroDiscount = new Voucher();
        zeroDiscount.setCode("ZERO");
        zeroDiscount.setDiscountType("PERCENT");
        zeroDiscount.setDiscountValue(0L);
        zeroDiscount.setValidUntil(Voucher.formatExpiryDate(today.plusDays(7)));
        assertThat(zeroDiscount.calculateDiscountOn(1_500_000L, today)).isZero();

        Voucher fixedExceedingSubtotal = new Voucher();
        fixedExceedingSubtotal.setCode("BIGFIXED");
        fixedExceedingSubtotal.setDiscountType("FIXED");
        fixedExceedingSubtotal.setDiscountValue(2_000_000L);
        fixedExceedingSubtotal.setMaxDiscount(2_000_000L);
        fixedExceedingSubtotal.setValidUntil(Voucher.formatExpiryDate(today.plusDays(7)));
        assertThat(fixedExceedingSubtotal.calculateDiscountOn(850_000L, today)).isEqualTo(850_000L);

        assertThatThrownBy(() -> Voucher.parseExpiryDate("31/02/2026"))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Voucher.parseExpiryDate("invalid-date"))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void csvEscapingNeutralizesSpreadsheetFormulasAndPreservesVietnameseText() {
        assertThat(CommerceService.escapeCsvField("=1+1")).isEqualTo("\"'=1+1\"");
        assertThat(CommerceService.escapeCsvField("+SUM(A1:A2)")).isEqualTo("\"'+SUM(A1:A2)\"");
        assertThat(CommerceService.escapeCsvField("-2+3")).isEqualTo("\"'-2+3\"");
        assertThat(CommerceService.escapeCsvField("@cmd")).isEqualTo("\"'@cmd\"");
        assertThat(CommerceService.escapeCsvField("\t=1+1")).isEqualTo("\"'\t=1+1\"");
        assertThat(CommerceService.escapeCsvField("\r=1+1")).isEqualTo("\"' =1+1\"");
        assertThat(CommerceService.escapeCsvField("  =HYPERLINK(\"http://x\")"))
                .isEqualTo("\"'  =HYPERLINK(\"\"http://x\"\")\"");
        assertThat(CommerceService.escapeCsvField("Nguyễn Văn Ánh, Quận 1 \"VIP\""))
                .isEqualTo("\"Nguyễn Văn Ánh, Quận 1 \"\"VIP\"\"\"");
    }

    @Test
    void validationUtilsChecksEmailsAndVietnamesePhoneNumbers() {
        assertThat(ValidationUtils.isValidEmail("khach.hang@techcommerce.store")).isTrue();
        assertThat(ValidationUtils.isValidEmail("not-an-email")).isFalse();
        assertThat(ValidationUtils.isValidEmail("missing-domain@")).isFalse();

        assertThat(ValidationUtils.isValidVietnamPhone("0901234567")).isTrue();
        assertThat(ValidationUtils.isValidVietnamPhone("024 3888 9999")).isTrue();
        assertThat(ValidationUtils.isValidVietnamPhone("abc-phone")).isFalse();
        assertThat(ValidationUtils.isValidVietnamPhone("09123")).isFalse();
        assertThat(ValidationUtils.isValidVietnamPhone("09123456789012")).isFalse();
        assertThat(ValidationUtils.isValidVietnamPhone("19006868")).isFalse();
    }

    @Test
    void vnpaySignatureVerifierValidatesHmacSha512AndDetectsFieldTampering() {
        String secret = "test-only-vnpay-hmac-sha512-secret-key-for-unit-tests";
        Map<String, String> params = new LinkedHashMap<>();
        params.put("vnp_Amount", "3449000000");
        params.put("vnp_ResponseCode", "00");
        params.put("vnp_TransactionStatus", "00");
        params.put("vnp_TxnRef", "TC-20261207-ABCD1234");

        String sig = VnpaySignatureVerifier.signFields(params, secret);
        params.put("vnp_SecureHash", sig);

        assertThat(VnpaySignatureVerifier.verify(params, secret)).isTrue();
        assertThat(VnpaySignatureVerifier.verify(params, "wrong-secret")).isFalse();

        Map<String, String> tampered = new LinkedHashMap<>(params);
        tampered.put("vnp_Amount", "10000");
        assertThat(VnpaySignatureVerifier.verify(tampered, secret)).isFalse();
    }
}
