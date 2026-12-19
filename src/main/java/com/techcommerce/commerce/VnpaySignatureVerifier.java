package com.techcommerce.commerce;

import org.springframework.util.StringUtils;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.HexFormat;
import java.util.Map;
import java.util.TreeMap;

/**
 * Xác thực chữ ký giao dịch VNPay theo chuẩn HMAC-SHA512 chính thức.
 */
public final class VnpaySignatureVerifier {

    private static final DateTimeFormatter VNP_TIME_FMT =
            DateTimeFormatter.ofPattern("yyyyMMddHHmmss").withZone(ZoneId.of("Asia/Ho_Chi_Minh"));

    private VnpaySignatureVerifier() {
    }

    /**
     * Chuẩn hóa IP khách hàng cho trường vnp_IpAddr (tối đa 45 ký tự, tách X-Forwarded-For, đổi IPv6 loopback).
     */
    public static String normalizeClientIp(String rawIp) {
        if (!StringUtils.hasText(rawIp)) {
            return "127.0.0.1";
        }
        String first = rawIp.split(",")[0].trim();
        if (!StringUtils.hasText(first) || "0:0:0:0:0:0:0:1".equals(first) || "::1".equals(first)) {
            return "127.0.0.1";
        }
        return first.length() <= 45 ? first : "127.0.0.1";
    }

    public static String buildPaymentUrl(
            String payUrl,
            String tmnCode,
            String hashSecret,
            String returnUrl,
            String orderCode,
            long amountVnd,
            String clientIp
    ) {
        return buildPaymentUrl(payUrl, tmnCode, hashSecret, returnUrl, orderCode, amountVnd, clientIp, 15);
    }

    public static String buildPaymentUrl(
            String payUrl,
            String tmnCode,
            String hashSecret,
            String returnUrl,
            String orderCode,
            long amountVnd,
            String clientIp,
            long expireMinutes
    ) {
        if (!StringUtils.hasText(payUrl) || !StringUtils.hasText(tmnCode)
                || !StringUtils.hasText(hashSecret) || !StringUtils.hasText(returnUrl)
                || !StringUtils.hasText(orderCode) || amountVnd <= 0) {
            throw new IllegalArgumentException("Thiếu cấu hình cổng thanh toán VNPay hoặc thông tin đơn hàng không hợp lệ.");
        }
        Instant now = Instant.now();
        long safeExpireMinutes = Math.max(1L, expireMinutes);
        TreeMap<String, String> params = new TreeMap<>();
        params.put("vnp_Version", "2.1.0");
        params.put("vnp_Command", "pay");
        params.put("vnp_TmnCode", tmnCode.trim());
        params.put("vnp_Amount", String.valueOf(amountVnd * 100L));
        params.put("vnp_CurrCode", "VND");
        params.put("vnp_TxnRef", orderCode.trim());
        params.put("vnp_OrderInfo", "Thanh toan don hang " + orderCode.trim());
        params.put("vnp_OrderType", "other");
        params.put("vnp_Locale", "vn");
        params.put("vnp_ReturnUrl", returnUrl.trim());
        params.put("vnp_IpAddr", normalizeClientIp(clientIp));
        params.put("vnp_CreateDate", VNP_TIME_FMT.format(now));
        params.put("vnp_ExpireDate", VNP_TIME_FMT.format(now.plus(safeExpireMinutes, ChronoUnit.MINUTES)));

        String secureHash = signFields(params, hashSecret);
        StringBuilder query = new StringBuilder();
        for (Map.Entry<String, String> entry : params.entrySet()) {
            if (query.length() > 0) {
                query.append('&');
            }
            query.append(URLEncoder.encode(entry.getKey(), StandardCharsets.US_ASCII))
                    .append('=')
                    .append(URLEncoder.encode(entry.getValue(), StandardCharsets.US_ASCII));
        }
        query.append("&vnp_SecureHash=").append(secureHash);
        return payUrl.trim() + (payUrl.contains("?") ? "&" : "?") + query;
    }

    public static String signFields(Map<String, String> params, String hashSecret) {
        if (!StringUtils.hasText(hashSecret) || params == null || params.isEmpty()) {
            throw new IllegalArgumentException("Thiếu cấu hình khóa bí mật VNPay hoặc dữ liệu giao dịch.");
        }
        TreeMap<String, String> sorted = new TreeMap<>();
        for (Map.Entry<String, String> entry : params.entrySet()) {
            String key = entry.getKey();
            String val = entry.getValue();
            if (key != null && key.startsWith("vnp_")
                    && !"vnp_SecureHash".equalsIgnoreCase(key)
                    && !"vnp_SecureHashType".equalsIgnoreCase(key)
                    && StringUtils.hasText(val)) {
                sorted.put(key, val);
            }
        }
        if (sorted.isEmpty()) {
            throw new IllegalArgumentException("Không có trường dữ liệu vnp_ hợp lệ để ký.");
        }
        StringBuilder hashData = new StringBuilder();
        boolean first = true;
        for (Map.Entry<String, String> entry : sorted.entrySet()) {
            if (!first) {
                hashData.append('&');
            }
            first = false;
            hashData.append(URLEncoder.encode(entry.getKey(), StandardCharsets.US_ASCII))
                    .append('=')
                    .append(URLEncoder.encode(entry.getValue(), StandardCharsets.US_ASCII));
        }
        return hmacSha512Hex(hashSecret.trim(), hashData.toString());
    }

    public static boolean verify(Map<String, String> params, String hashSecret) {
        if (!StringUtils.hasText(hashSecret) || params == null) {
            return false;
        }
        String providedHash = params.get("vnp_SecureHash");
        if (!StringUtils.hasText(providedHash)) {
            return false;
        }
        try {
            String computed = signFields(params, hashSecret);
            return MessageDigest.isEqual(
                    computed.toLowerCase().getBytes(StandardCharsets.UTF_8),
                    providedHash.trim().toLowerCase().getBytes(StandardCharsets.UTF_8)
            );
        } catch (IllegalArgumentException ex) {
            return false;
        }
    }

    private static String hmacSha512Hex(String key, String data) {
        try {
            Mac hmac = Mac.getInstance("HmacSHA512");
            SecretKeySpec secretKey = new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA512");
            hmac.init(secretKey);
            byte[] raw = hmac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(raw);
        } catch (Exception ex) {
            throw new IllegalStateException("Không thể khởi tạo thuật toán HmacSHA512", ex);
        }
    }
}
