package com.techcommerce.config;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class WebSocketConfigTest {

    @Test
    void resolveAllowedOriginsNeverUsesWildcardAndIncludesPublicHostAndWww() {
        String[] prodOrigins = WebSocketConfig.resolveAllowedOrigins("https://techcommerce.store");
        assertThat(prodOrigins)
                .doesNotContain("*")
                .contains("https://techcommerce.store", "https://www.techcommerce.store", "http://localhost:*", "http://127.0.0.1:*");

        String[] localOrigins = WebSocketConfig.resolveAllowedOrigins("http://localhost:8080");
        assertThat(localOrigins)
                .doesNotContain("*")
                .doesNotContain("http://www.localhost:8080")
                .contains("http://localhost:8080", "http://localhost:*", "http://127.0.0.1:*");
    }
}
