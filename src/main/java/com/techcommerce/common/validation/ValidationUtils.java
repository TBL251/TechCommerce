package com.techcommerce.common.validation;

import org.springframework.util.StringUtils;

import java.util.regex.Pattern;

public final class ValidationUtils {

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    );

    // Quy chuẩn số điện thoại di động / cố định Việt Nam: bắt đầu bằng 0, tổng 10 hoặc 11 chữ số
    private static final Pattern VN_PHONE_PATTERN = Pattern.compile("^0\\d{9,10}$");

    private ValidationUtils() {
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
}
