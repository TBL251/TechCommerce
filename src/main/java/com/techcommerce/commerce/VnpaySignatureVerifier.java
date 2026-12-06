package com.techcommerce.commerce;

import org.springframework.util.StringUtils;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.Map;
import java.util.TreeMap;

/**
 * Xác thực chữ ký giao dịch VNPay theo chuẩn HMAC-SHA512 chính thức.
 */
public final class VnpaySignatureVerifier {

    private VnpaySignatureVerifier() {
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
