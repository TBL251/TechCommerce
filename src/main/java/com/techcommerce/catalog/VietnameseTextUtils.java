package com.techcommerce.catalog;

import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;

public final class VietnameseTextUtils {

    private static final Pattern DIACRITICS = Pattern.compile("\\p{InCombiningDiacriticalMarks}+");
    private static final Pattern NON_ALPHANUM = Pattern.compile("[^a-z0-9]+");

    private VietnameseTextUtils() {
    }

    /**
     * Chuẩn hóa chuỗi tiếng Việt về dạng chữ thường không dấu (dùng cho tìm kiếm không dấu tương thích cả PostgreSQL lẫn H2).
     */
    public static String normalize(String input) {
        if (input == null || input.isBlank()) {
            return "";
        }
        String nfd = Normalizer.normalize(input.trim(), Normalizer.Form.NFD);
        String withoutMarks = DIACRITICS.matcher(nfd).replaceAll("")
                .replace('đ', 'd')
                .replace('Đ', 'D')
                .toLowerCase(Locale.ROOT);
        return withoutMarks.replaceAll("\\s+", " ").trim();
    }

    public static String slugify(String input) {
        String norm = normalize(input);
        String slug = NON_ALPHANUM.matcher(norm).replaceAll("-");
        slug = slug.replaceAll("^-+|-+$", "");
        return slug.isEmpty() ? "item-" + System.currentTimeMillis() : slug;
    }
}
