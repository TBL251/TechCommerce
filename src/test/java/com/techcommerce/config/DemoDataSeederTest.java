package com.techcommerce.config;

import com.techcommerce.auth.EmailVerificationOtpRepository;
import com.techcommerce.auth.PasswordResetTokenRepository;
import com.techcommerce.auth.RefreshTokenRepository;
import com.techcommerce.auth.UserAddressRepository;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.commerce.CommerceDataSeeder;
import com.techcommerce.store.StoreRepository;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.password.PasswordEncoder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verifyNoInteractions;

class DemoDataSeederTest {

    @Test
    void identifiesLocalVsRemoteDatasourcesSafely() {
        assertThat(DemoDataSeeder.isNonLocalDatasource("jdbc:postgresql://localhost:5432/techcommerce")).isFalse();
        assertThat(DemoDataSeeder.isNonLocalDatasource("jdbc:postgresql://127.0.0.1:5432/techcommerce")).isFalse();
        assertThat(DemoDataSeeder.isNonLocalDatasource("jdbc:h2:mem:techcommerce_test")).isFalse();
        assertThat(DemoDataSeeder.isNonLocalDatasource("")).isFalse();
        assertThat(DemoDataSeeder.isNonLocalDatasource("jdbc:postgresql://remote-prod-db.example.com:5432/postgres")).isTrue();
    }

    @Test
    void doesNotSeedWhenSeedOnStartupIsFalse() {
        StoreRepository storeRepo = mock(StoreRepository.class);
        CommerceDataSeeder commerceSeeder = mock(CommerceDataSeeder.class);
        DemoDataSeeder seeder = new DemoDataSeeder(
                storeRepo,
                mock(UserRepository.class),
                mock(UserAddressRepository.class),
                mock(PasswordResetTokenRepository.class),
                mock(RefreshTokenRepository.class),
                mock(EmailVerificationOtpRepository.class),
                mock(PasswordEncoder.class),
                commerceSeeder,
                false,
                "jdbc:postgresql://remote-prod-db.example.com:5432/postgres"
        );

        seeder.run(null);

        verifyNoInteractions(storeRepo, commerceSeeder);
    }
}
