package com.techcommerce.config;

import com.techcommerce.auth.EmailVerificationOtp;
import com.techcommerce.auth.EmailVerificationOtpRepository;
import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.PasswordResetToken;
import com.techcommerce.auth.PasswordResetTokenRepository;
import com.techcommerce.auth.RefreshToken;
import com.techcommerce.auth.RefreshTokenRepository;
import com.techcommerce.auth.User;
import com.techcommerce.auth.UserAddress;
import com.techcommerce.auth.UserAddressRepository;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.commerce.CommerceDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;

@Component
public class DemoDataSeeder implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DemoDataSeeder.class);

    private final StoreRepository storeRepository;
    private final UserRepository userRepository;
    private final UserAddressRepository userAddressRepository;
    private final PasswordResetTokenRepository passwordResetTokenRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final EmailVerificationOtpRepository emailVerificationOtpRepository;
    private final PasswordEncoder passwordEncoder;
    private final CommerceDataSeeder commerceDataSeeder;
    private final boolean seedOnStartup;
    private final String datasourceUrl;

    public DemoDataSeeder(
            StoreRepository storeRepository,
            UserRepository userRepository,
            UserAddressRepository userAddressRepository,
            PasswordResetTokenRepository passwordResetTokenRepository,
            RefreshTokenRepository refreshTokenRepository,
            EmailVerificationOtpRepository emailVerificationOtpRepository,
            PasswordEncoder passwordEncoder,
            CommerceDataSeeder commerceDataSeeder,
            @Value("${app.seed-demo-data:false}") boolean seedOnStartup,
            @Value("${spring.datasource.url:}") String datasourceUrl
    ) {
        this.storeRepository = storeRepository;
        this.userRepository = userRepository;
        this.userAddressRepository = userAddressRepository;
        this.passwordResetTokenRepository = passwordResetTokenRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.emailVerificationOtpRepository = emailVerificationOtpRepository;
        this.passwordEncoder = passwordEncoder;
        this.commerceDataSeeder = commerceDataSeeder;
        this.seedOnStartup = seedOnStartup;
        this.datasourceUrl = datasourceUrl != null ? datasourceUrl : "";
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (seedOnStartup) {
            if (isNonLocalDatasource(datasourceUrl)) {
                log.error("[CANH BAO BAO MAT DB] spring.datasource.url dang tro toi co so du lieu tu xa trong khi app.seed-demo-data=true! Hay dung PostgreSQL local trong docker-compose.yml.");
            }
            checkLocalEnvFileSync();
            seedIfEmpty();
        }
    }

    static boolean isNonLocalDatasource(String url) {
        if (url == null || url.isBlank()) {
            return false;
        }
        String lower = url.toLowerCase();
        return !lower.contains("localhost") && !lower.contains("127.0.0.1") && !lower.contains("jdbc:h2:");
    }

    private void checkLocalEnvFileSync() {
        try {
            java.nio.file.Path examplePath = java.nio.file.Path.of(".env.example");
            java.nio.file.Path envPath = java.nio.file.Path.of(".env");
            if (!java.nio.file.Files.exists(examplePath)) {
                return;
            }
            if (!java.nio.file.Files.exists(envPath)) {
                log.warn("[CANH BAO .env] Chua tìm thấy file .env trên máy cá nhân. Hãy sao chép từ .env.example sang .env!");
                return;
            }
            java.util.Set<String> exampleKeys = parseEnvKeys(examplePath);
            java.util.Set<String> localKeys = parseEnvKeys(envPath);
            exampleKeys.removeAll(localKeys);
            if (!exampleKeys.isEmpty()) {
                log.warn("[CANH BAO .env] File .env của bạn đang thiếu {} biến mới so với .env.example: {}. Hãy bổ sung vào .env!",
                        exampleKeys.size(), exampleKeys);
            }
        } catch (Exception ignored) {
            // Không chặn khởi động ứng dụng nếu không đọc được file
        }
    }

    private static java.util.Set<String> parseEnvKeys(java.nio.file.Path path) throws java.io.IOException {
        java.util.Set<String> keys = new java.util.LinkedHashSet<>();
        for (String line : java.nio.file.Files.readAllLines(path)) {
            String trimmed = line.trim();
            if (!trimmed.isEmpty() && !trimmed.startsWith("#") && trimmed.contains("=")) {
                keys.add(trimmed.substring(0, trimmed.indexOf('=')).trim());
            }
        }
        return keys;
    }

    @Transactional
    public void seedIfEmpty() {
        Store hn = ensureStore("HN-01", "TechCommerce Hà Nội", "120 Cầu Giấy, Quận Cầu Giấy", "Hà Nội", "02438889999");
        Store hcm = ensureStore("HCM-01", "TechCommerce TP.HCM", "245 Nguyễn Thị Minh Khai, Quận 1", "TP.HCM", "02838889999");
        Store dn = ensureStore("DN-01", "TechCommerce Đà Nẵng", "88 Nguyễn Văn Linh, Quận Hải Châu", "Đà Nẵng", "02363888999");
        Store hp = ensureStore("HP-01", "TechCommerce Hải Phòng", "45 Lạch Tray, Quận Ngô Quyền", "Hải Phòng", "02253888999");
        Store hue = ensureStore("HUE-01", "TechCommerce Huế", "26 Hùng Vương, TP. Huế", "Thừa Thiên Huế", "02343888999");
        Store nt = ensureStore("NT-01", "TechCommerce Nha Trang", "102 Lê Thánh Tôn, TP. Nha Trang", "Khánh Hòa", "02583888999");
        Store bd = ensureStore("BD-01", "TechCommerce Bình Dương", "210 Đại lộ Bình Dương, Thủ Dầu Một", "Bình Dương", "02743888999");
        Store ct = ensureStore("CT-01", "TechCommerce Cần Thơ", "88 Đường 30/4, Quận Ninh Kiều", "Cần Thơ", "02923888999");

        String defaultHash = passwordEncoder.encode("Password123!");
        ensureUser("admin@techcommerce.store", "Quản Trị Tổng", "0901000001", defaultHash, "ADMIN", null);
        User staffHn = ensureUser("staff.hn@techcommerce.store", "Quản Lý Chi Nhánh Hà Nội", "0901000002", defaultHash, "STAFF", hn.getId());
        ensureUser("staff.hcm@techcommerce.store", "Quản Lý Chi Nhánh TP.HCM", "0901000003", defaultHash, "STAFF", hcm.getId());
        ensureUser("staff.dn@techcommerce.store", "Quản Lý Chi Nhánh Đà Nẵng", "0901000005", defaultHash, "STAFF", dn.getId());
        ensureUser("staff.hp@techcommerce.store", "Quản Lý Chi Nhánh Hải Phòng", "0901000006", defaultHash, "STAFF", hp.getId());
        ensureUser("staff.hue@techcommerce.store", "Quản Lý Chi Nhánh Huế", "0901000007", defaultHash, "STAFF", hue.getId());
        ensureUser("staff.nt@techcommerce.store", "Quản Lý Chi Nhánh Nha Trang", "0901000008", defaultHash, "STAFF", nt.getId());
        ensureUser("staff.bd@techcommerce.store", "Quản Lý Chi Nhánh Bình Dương", "0901000009", defaultHash, "STAFF", bd.getId());
        ensureUser("staff.ct@techcommerce.store", "Quản Lý Chi Nhánh Cần Thơ", "0901000010", defaultHash, "STAFF", ct.getId());
        User customer = ensureUser("customer@techcommerce.store", "Khách Hàng Mẫu", "0901000004", defaultHash, "CUSTOMER", null);

        seedUserAddresses(customer, staffHn);
        seedHistoricalAuthRecords(customer, defaultHash);
        commerceDataSeeder.seedIfEmpty();
        log.info("Ensured 8 demo stores (HN-01, HCM-01, DN-01, HP-01, HUE-01, NT-01, BD-01, CT-01), branch managers, and catalog data are seeded.");
    }

    private void seedUserAddresses(User customer, User staffHn) {
        if (customer != null && userAddressRepository.findByUserIdOrderByDefaultAddressDescIdDesc(customer.getId()).isEmpty()) {
            UserAddress home = new UserAddress();
            home.setUserId(customer.getId());
            home.setRecipientName("Khách Hàng Mẫu");
            home.setPhone("0901000004");
            home.setAddressLine("120 Cầu Giấy, Phường Quan Hoa, Quận Cầu Giấy");
            home.setCity("Hà Nội");
            home.setDefaultAddress(true);
            userAddressRepository.save(home);

            UserAddress office = new UserAddress();
            office.setUserId(customer.getId());
            office.setRecipientName("Khách Hàng Mẫu (Văn phòng)");
            office.setPhone("0901000004");
            office.setAddressLine("245 Nguyễn Thị Minh Khai, Phường Nguyễn Cư Trinh, Quận 1");
            office.setCity("TP.HCM");
            office.setDefaultAddress(false);
            userAddressRepository.save(office);
        }
        if (staffHn != null && userAddressRepository.findByUserIdOrderByDefaultAddressDescIdDesc(staffHn.getId()).isEmpty()) {
            UserAddress staffAddr = new UserAddress();
            staffAddr.setUserId(staffHn.getId());
            staffAddr.setRecipientName("Nhân Viên Chi Nhánh Hà Nội");
            staffAddr.setPhone("0901000002");
            staffAddr.setAddressLine("120 Cầu Giấy, Quận Cầu Giấy");
            staffAddr.setCity("Hà Nội");
            staffAddr.setDefaultAddress(true);
            userAddressRepository.save(staffAddr);
        }
    }

    // Seed only already-used/revoked/verified historical rows so no live auth tokens or OTPs are exposed.
    private void seedHistoricalAuthRecords(User customer, String defaultHash) {
        Instant now = Instant.now();
        if (customer != null && passwordResetTokenRepository.count() == 0) {
            PasswordResetToken prt = new PasswordResetToken();
            prt.setUserId(customer.getId());
            prt.setTokenHash(JwtService.sha256Hex("techcommerce-seed-used-password-reset-history-v1"));
            prt.setCreatedAt(now.minus(2, ChronoUnit.DAYS));
            prt.setExpiresAt(now.minus(2, ChronoUnit.DAYS).plus(15, ChronoUnit.MINUTES));
            prt.setUsedAt(now.minus(2, ChronoUnit.DAYS).plus(3, ChronoUnit.MINUTES));
            passwordResetTokenRepository.save(prt);
        }
        if (customer != null && refreshTokenRepository.count() == 0) {
            RefreshToken rt = new RefreshToken();
            rt.setUserId(customer.getId());
            rt.setTokenHash(JwtService.sha256Hex("techcommerce-seed-revoked-refresh-token-history-v1"));
            rt.setCreatedAt(now.minus(3, ChronoUnit.DAYS));
            rt.setExpiresAt(now.minus(1, ChronoUnit.DAYS));
            rt.setRevokedAt(now.minus(2, ChronoUnit.DAYS));
            refreshTokenRepository.save(rt);
        }
        if (emailVerificationOtpRepository.count() == 0) {
            EmailVerificationOtp otp = new EmailVerificationOtp();
            otp.setEmail("customer@techcommerce.store");
            otp.setOtpHash(JwtService.sha256Hex("techcommerce-seed-verified-otp-history-v1"));
            otp.setFullName("Khách Hàng Mẫu");
            otp.setPhone("0901000004");
            otp.setPasswordHash(defaultHash);
            otp.setAttempts(1);
            otp.setExpiresAt(now.minus(7, ChronoUnit.DAYS).plus(10, ChronoUnit.MINUTES));
            otp.setVerifiedAt(now.minus(7, ChronoUnit.DAYS).plus(2, ChronoUnit.MINUTES));
            emailVerificationOtpRepository.save(otp);
        }
    }

    private Store ensureStore(String code, String name, String address, String city, String phone) {
        return storeRepository.findByCode(code).orElseGet(() -> {
            Store st = new Store();
            st.setCode(code);
            st.setName(name);
            st.setAddress(address);
            st.setCity(city);
            st.setPhone(phone);
            st.setOpeningHours("08:00 - 21:30");
            st.setActive(true);
            return storeRepository.save(st);
        });
    }

    private User ensureUser(String email, String fullName, String phone, String passwordHash, String role, Long storeId) {
        return userRepository.findByEmailIgnoreCase(email).orElseGet(() -> {
            User u = new User();
            u.setEmail(email);
            u.setFullName(fullName);
            u.setPhone(phone);
            u.setPasswordHash(passwordHash);
            u.setRole(role);
            u.setStoreId(storeId);
            u.setAuthProvider("LOCAL");
            u.setEnabled(true);
            return userRepository.save(u);
        });
    }
}
