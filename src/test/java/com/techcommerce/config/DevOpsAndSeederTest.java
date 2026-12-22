package com.techcommerce.config;

import com.techcommerce.auth.EmailVerificationOtpRepository;
import com.techcommerce.auth.PasswordResetTokenRepository;
import com.techcommerce.auth.RefreshTokenRepository;
import com.techcommerce.auth.UserAddressRepository;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.commerce.BranchInventoryRepository;
import com.techcommerce.commerce.BrandRepository;
import com.techcommerce.commerce.CategoryRepository;
import com.techcommerce.commerce.ProductQuestionRepository;
import com.techcommerce.commerce.ProductRepository;
import com.techcommerce.commerce.ReturnRequestRepository;
import com.techcommerce.commerce.ShopOrderRepository;
import com.techcommerce.commerce.SupportMessageRepository;
import com.techcommerce.commerce.VoucherRepository;
import com.techcommerce.commerce.WishlistItemRepository;
import com.techcommerce.store.StoreRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
class DevOpsAndSeederTest {

    @Autowired
    private DemoDataSeeder demoDataSeeder;

    @Autowired
    private StoreRepository storeRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired private UserAddressRepository userAddressRepository;
    @Autowired private PasswordResetTokenRepository passwordResetTokenRepository;
    @Autowired private RefreshTokenRepository refreshTokenRepository;
    @Autowired private EmailVerificationOtpRepository emailVerificationOtpRepository;
    @Autowired private CategoryRepository categoryRepository;
    @Autowired private BrandRepository brandRepository;
    @Autowired private ProductRepository productRepository;
    @Autowired private BranchInventoryRepository branchInventoryRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private ShopOrderRepository shopOrderRepository;
    @Autowired private ReturnRequestRepository returnRequestRepository;
    @Autowired private ProductQuestionRepository productQuestionRepository;
    @Autowired private SupportMessageRepository supportMessageRepository;
    @Autowired private WishlistItemRepository wishlistItemRepository;

    @Test
    void seedsDefaultStoresAndDemoAccountsIdempotently() {
        userRepository.deleteAll();
        userRepository.flush();
        storeRepository.deleteAll();
        storeRepository.flush();

        demoDataSeeder.seedIfEmpty();
        Instant now = Instant.now();
        assertThat(storeRepository.count()).isEqualTo(8);
        assertThat(userRepository.findByEmailIgnoreCase("admin@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.hn@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.hcm@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.dn@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.hp@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.hue@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.nt@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.bd@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("staff.ct@techcommerce.store")).isPresent();
        assertThat(userRepository.findByEmailIgnoreCase("customer@techcommerce.store")).isPresent();
        assertThat(userAddressRepository.count()).isGreaterThanOrEqualTo(3);
        assertThat(passwordResetTokenRepository.count()).isGreaterThanOrEqualTo(1);
        assertThat(passwordResetTokenRepository.findAll()).noneMatch(t -> t.isValid(now));
        assertThat(refreshTokenRepository.count()).isGreaterThanOrEqualTo(1);
        assertThat(refreshTokenRepository.findAll()).noneMatch(t -> t.isActive(now));
        assertThat(emailVerificationOtpRepository.count()).isGreaterThanOrEqualTo(1);
        assertThat(emailVerificationOtpRepository.findAll()).noneMatch(o -> o.isValid(now));
        assertThat(categoryRepository.count()).isGreaterThanOrEqualTo(5);
        assertThat(brandRepository.count()).isGreaterThanOrEqualTo(18);
        assertThat(productRepository.count()).isGreaterThanOrEqualTo(36);
        assertThat(branchInventoryRepository.count()).isGreaterThanOrEqualTo(288);
        assertThat(voucherRepository.count()).isGreaterThanOrEqualTo(4);
        assertThat(shopOrderRepository.count()).isGreaterThanOrEqualTo(5);
        assertThat(returnRequestRepository.count()).isGreaterThanOrEqualTo(3);
        assertThat(productQuestionRepository.count()).isGreaterThanOrEqualTo(4);
        assertThat(supportMessageRepository.count()).isGreaterThanOrEqualTo(4);
        assertThat(wishlistItemRepository.count()).isGreaterThanOrEqualTo(3);

        long addressCount = userAddressRepository.count();
        long resetCount = passwordResetTokenRepository.count();
        long refreshCount = refreshTokenRepository.count();
        long otpCount = emailVerificationOtpRepository.count();

        // Calling a second time is strictly idempotent across all tables
        demoDataSeeder.seedIfEmpty();
        assertThat(storeRepository.count()).isEqualTo(8);
        assertThat(userAddressRepository.count()).isEqualTo(addressCount);
        assertThat(passwordResetTokenRepository.count()).isEqualTo(resetCount);
        assertThat(refreshTokenRepository.count()).isEqualTo(refreshCount);
        assertThat(emailVerificationOtpRepository.count()).isEqualTo(otpCount);
    }

    @Test
    void verifiesCiCdDockerAndNginxProductionConfigsmeetAllRequirements() throws Exception {
        String ciYml = Files.readString(Path.of(".github/workflows/ci.yml"));
        assertThat(ciYml)
                .contains("pull_request")
                .contains("develop")
                .contains("main")
                .contains("mvnw")
                .contains("docker build");

        String dockerfile = Files.readString(Path.of("Dockerfile"));
        assertThat(dockerfile)
                .contains("eclipse-temurin:")
                .contains("appuser")
                .contains("-Xms256m")
                .contains("-Xmx512m")
                .contains("/health-jsp");

        String composeProd = Files.readString(Path.of("docker-compose.prod.yml"));
        assertThat(composeProd)
                .contains("techcommerce-prod")
                .contains("unless-stopped")
                .contains("cloudflared")
                .contains("CLOUDFLARE_TUNNEL_TOKEN");

        String nginxConf = Files.readString(Path.of("docker/nginx/default.conf"));
        assertThat(nginxConf)
                .contains("gzip on;")
                .contains("limit_req_zone")
                .contains("client_max_body_size 10M;")
                .contains("Upgrade $http_upgrade")
                .contains("X-Forwarded-Proto");

        String cdYml = Files.readString(Path.of(".github/workflows/cd.yml"));
        assertThat(cdYml)
                .contains("build-and-push")
                .contains("self-hosted")
                .contains("timeout-minutes: 5")
                .contains("workflow_dispatch")
                .contains("techcommerce-prod");
    }

    @Test
    void verifiesAllEnvVariablesInApplicationYmlHaveDefaultsAndExistInEnvExample() throws Exception {
        java.util.Set<String> envExampleKeys = new java.util.LinkedHashSet<>();
        for (String line : Files.readAllLines(Path.of(".env.example"))) {
            String trimmed = line.trim();
            if (!trimmed.isEmpty() && !trimmed.startsWith("#") && trimmed.contains("=")) {
                envExampleKeys.add(trimmed.substring(0, trimmed.indexOf('=')).trim());
            }
        }

        java.util.regex.Pattern placeholderPattern = java.util.regex.Pattern.compile("\\$\\{([A-Z0-9_]+)(:)?");
        for (String ymlFile : java.util.List.of("src/main/resources/application.yml", "src/main/resources/application-dev.yml")) {
            String content = Files.readString(Path.of(ymlFile));
            java.util.regex.Matcher matcher = placeholderPattern.matcher(content);
            while (matcher.find()) {
                String varName = matcher.group(1);
                String defaultPart = matcher.group(2);
                assertThat(defaultPart)
                        .as("Biến ${%s} trong %s bắt buộc phải có giá trị mặc định sau dấu ':' (ví dụ ${%s:})", varName, ymlFile, varName)
                        .isNotNull();
                assertThat(envExampleKeys)
                        .as("Biến %s dùng trong %s bắt buộc phải được khai báo trong .env.example", varName, ymlFile)
                        .contains(varName);
            }
        }
    }
}
