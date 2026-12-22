package com.techcommerce.common.validation;

import org.springframework.util.StringUtils;

import java.net.URI;
import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;

public final class ValidationUtils {

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    );

    // Quy chuẩn số điện thoại di động / cố định Việt Nam: bắt đầu bằng 0, tổng 10 hoặc 11 chữ số
    private static final Pattern VN_PHONE_PATTERN = Pattern.compile("^0\\d{9,10}$");

    // Tổng đài chăm sóc khách hàng chi nhánh (1800xxxx / 1900xxxx) hoặc số điện thoại tiêu chuẩn
    private static final Pattern STORE_HOTLINE_PATTERN = Pattern.compile("^1[89]00\\d{4,6}$");

    private static final Pattern STORE_CODE_PATTERN = Pattern.compile("^[A-Z0-9][A-Z0-9_-]{1,31}$");

    public static final String PASSWORD_RULE = "Mật khẩu phải từ 8 ký tự trở lên và không được toàn dấu cách.";

    private ValidationUtils() {
    }

    public static boolean isValidPassword(String password) {
        return StringUtils.hasText(password) && password.length() >= 8;
    }

    public static boolean isValidEmail(String email) {
        if (!StringUtils.hasText(email)) {
            return false;
        }
        String trimmed = email.trim();
        return trimmed.length() <= 180 && EMAIL_PATTERN.matcher(trimmed).matches();
    }

    public static String normalizePhone(String phone) {
        if (!StringUtils.hasText(phone)) {
            return "";
        }
        return phone.trim().replaceAll("[\\s.-]", "");
    }

    public static boolean isValidVietnamPhone(String phone) {
        String normalized = normalizePhone(phone);
        return VN_PHONE_PATTERN.matcher(normalized).matches();
    }

    public static boolean isValidStorePhone(String phone) {
        String normalized = normalizePhone(phone);
        return normalized.length() <= 20
                && (VN_PHONE_PATTERN.matcher(normalized).matches()
                || STORE_HOTLINE_PATTERN.matcher(normalized).matches());
    }

    public static boolean isValidStoreCode(String code) {
        if (!StringUtils.hasText(code)) {
            return false;
        }
        return STORE_CODE_PATTERN.matcher(code.trim().toUpperCase(Locale.ROOT)).matches();
    }

    public static boolean isSafeImageUrl(String url) {
        if (!StringUtils.hasText(url)) {
            return false;
        }
        String trimmed = url.trim();
        if (trimmed.length() > 700) {
            return false;
        }
        for (int i = 0; i < trimmed.length(); i++) {
            char c = trimmed.charAt(i);
            if (c <= 0x20 || c == '<' || c == '>' || c == '"' || c == '\'' || c == '\\') {
                return false;
            }
        }
        if (trimmed.startsWith("/")) {
            return !trimmed.startsWith("//");
        }
        try {
            URI uri = URI.create(trimmed);
            String scheme = uri.getScheme();
            return ("https".equalsIgnoreCase(scheme) || "http".equalsIgnoreCase(scheme))
                    && StringUtils.hasText(uri.getHost());
        } catch (IllegalArgumentException ex) {
            return false;
        }
    }

    public static String slugify(String raw) {
        if (!StringUtils.hasText(raw)) {
            return "";
        }
        String replaced = raw.trim()
                .replace('đ', 'd')
                .replace('Đ', 'd');
        String normalized = Normalizer.normalize(replaced, Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "");
        return normalized.toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-+|-+$", "");
    }

    public static String requireMaxLength(String value, int maxLen, String fieldLabel) {
        if (value == null) {
            return "";
        }
        String trimmed = value.trim();
        if (trimmed.length() > maxLen) {
            throw new IllegalArgumentException(fieldLabel + " không được vượt quá " + maxLen + " ký tự.");
        }
        return trimmed;
    }
}
