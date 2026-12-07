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
        String login = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/auth/login.jsp"));
        String forgot = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/auth/forgot-password.jsp"));
        String productList = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/product/list.jsp"));
        String productDetail = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/product/detail.jsp"));
        String cart = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/cart/index.jsp"));
        String checkout = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/order/checkout.jsp"));
        String err404 = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/error/404.jsp"));
        String err500 = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/error/500.jsp"));
        String dashboard = Files.readString(Path.of("src/main/webapp/WEB-INF/jsp/admin/dashboard.jsp"));

        assertThat(tokens).contains("MIT License").contains("--ux-accent").contains("[data-theme=\"dark\"]");
        assertThat(css)
                .contains("#447").contains("#429").contains("#039").contains("#406")
                .contains("#036").contains("#072").contains("#403").contains("#401")
                .contains("#405").contains("#433").contains("#008").contains("#022")
                .contains("#004").contains("#438").contains("#450").contains("#436")
                .contains("#018").contains("#443").contains("#444").contains("#089")
                .contains("#090").contains("#092").contains("#440").contains("#095");
        assertThat(js)
                .contains("TechCommerceLucian").contains("prefers-reduced-motion")
                .contains("initSoftActions").contains("FormData(form, submitter)")
                .contains("'/auth/'").contains("'/checkout'")
                .contains("#403").contains("#401").contains("#405").contains("#433")
                .contains("#008").contains("#022").contains("#004").contains("#438")
                .contains("#450").contains("#436").contains("#018").contains("#443")
                .contains("#444").contains("#089").contains("#090").contains("#440").contains("#095");
        assertThat(web).contains("lucian-components.css").contains("lucian-components.js").contains("u447").contains("u429").contains("u450").contains("u436");
        assertThat(admin).contains("lucian-components.css").contains("lucian-components.js").contains("u447").contains("u436");
        assertThat(auth).contains("lucian-components.css").contains("lucian-components.js").contains("u447");
        assertThat(login).contains("#403").contains("#401").contains("u403").contains("u401");
        assertThat(forgot).contains("#405").contains("u405");
        assertThat(productList).contains("#433").contains("#092").contains("u433").contains("u092");
        assertThat(productDetail).contains("#008").contains("#022").contains("u008").contains("u022");
        assertThat(cart).contains("#444").contains("#440").contains("#018").contains("#008");
        assertThat(checkout).contains("#444").contains("#443").contains("#438");
        assertThat(err404).contains("#089").contains("u089");
        assertThat(err500).contains("#090").contains("u090");
        assertThat(dashboard).contains("#004").contains("#095").contains("u004").contains("u095");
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
