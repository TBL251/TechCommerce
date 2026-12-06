package com.techcommerce.common;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import java.nio.file.Files;
import java.nio.file.Path;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
class JspRenderingTest {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Test
    void healthJspFileContainsJakartaJstlOutTag() throws Exception {
        String content = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/health.jsp"));
        assertThat(content)
                .contains("uri=\"jakarta.tags.core\"")
                .contains("<c:out value=\"${appName}\"/>");
    }

    @Test
    void lucianAssetsAndDecoratorsPreserveMitHeadersAndThemeTokens() throws Exception {
        String tokens = Files.readString(Path.of("src/main/webapp/assets/css/lucian-tokens.css"));
        String css = Files.readString(Path.of("src/main/webapp/assets/css/lucian-components.css"));
        String js = Files.readString(Path.of("src/main/webapp/assets/js/lucian-components.js"));
        String web = Files.readString(Path.of("src/main/webapp/WEB-INF/decorators/web.jsp"));
        String admin = Files.readString(Path.of("src/main/webapp/WEB-INF/decorators/admin.jsp"));
        String auth = Files.readString(Path.of("src/main/webapp/WEB-INF/decorators/auth.jsp"));

        assertThat(tokens).contains("MIT License").contains("--ux-accent").contains("[data-theme=\"dark\"]");
        assertThat(css).contains("#447").contains("#429").contains("#039").contains("#406").contains("#036").contains("#072");
        assertThat(js).contains("TechCommerceLucian").contains("prefers-reduced-motion");
        assertThat(web).contains("lucian-components.css").contains("lucian-components.js").contains("u447").contains("u429");
        assertThat(admin).contains("lucian-components.css").contains("lucian-components.js").contains("u447");
        assertThat(auth).contains("lucian-components.css").contains("lucian-components.js").contains("u447");
    }

    @Test
    void flywayV1CreatesAllCoreTablesAndEnforcesStaffStoreConstraint() {
        Integer tableCount = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM information_schema.tables " +
                        "WHERE LOWER(table_schema) = 'public' AND LOWER(table_name) IN ('stores', 'users', 'password_reset_tokens', 'refresh_tokens', 'user_addresses')",
                Integer.class
        );
        assertThat(tableCount).isEqualTo(5);

        assertThatThrownBy(() -> jdbcTemplate.update(
                "INSERT INTO users (email, full_name, role, store_id) VALUES ('staff@techcommerce.store', 'Staff No Store', 'STAFF', NULL)"
        )).isInstanceOf(DataIntegrityViolationException.class);

        // chk_users_role rejects invalid role
        assertThatThrownBy(() -> jdbcTemplate.update(
                "INSERT INTO users (email, full_name, role) VALUES ('badrole@techcommerce.store', 'Bad Role', 'SUPERUSER')"
        )).isInstanceOf(DataIntegrityViolationException.class);

        // chk_users_provider rejects invalid auth_provider
        assertThatThrownBy(() -> jdbcTemplate.update(
                "INSERT INTO users (email, full_name, role, auth_provider) VALUES ('badprov@techcommerce.store', 'Bad Prov', 'CUSTOMER', 'GITHUB')"
        )).isInstanceOf(DataIntegrityViolationException.class);
    }
}
