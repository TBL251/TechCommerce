package com.techcommerce.commerce;

import com.techcommerce.auth.JwtAuthenticationFilter;
import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.UserRepository;
import jakarta.persistence.EntityManagerFactory;
import org.hibernate.SessionFactory;
import org.hibernate.stat.Statistics;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.cache.CacheManager;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;

import java.util.List;
import java.util.Map;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verifyNoInteractions;

@SpringBootTest
@ActiveProfiles("test")
@TestPropertySource(properties = {
        "spring.jpa.properties.hibernate.generate_statistics=true",
        "app.seed-demo-data=true"
})
class PerformanceOptimizationTest {

    @Autowired
    private EntityManagerFactory entityManagerFactory;

    @Autowired
    private ShopOrderRepository shopOrderRepository;

    @Autowired
    private CommerceService commerceService;

    @Autowired
    private CacheManager cacheManager;

    private Statistics stats() {
        Statistics s = entityManagerFactory.unwrap(SessionFactory.class).getStatistics();
        s.setStatisticsEnabled(true);
        s.clear();
        return s;
    }

    @Test
    void ordersQueryLoadsItemsInSingleStatementWithoutNPlusOne() {
        Statistics s = stats();
        List<ShopOrder> orders = shopOrderRepository.findAllByOrderByCreatedAtDescIdDesc();
        assertThat(orders).isNotEmpty();
        orders.forEach(o -> assertThat(o.getItems()).isNotNull());
        assertThat(s.getPrepareStatementCount()).isEqualTo(1);
    }

    @Test
    void stockSummaryAndVariantBatchRunSingleQueries() {
        List<Product> products = commerceService.listActiveProducts();
        assertThat(products).isNotEmpty();
        List<Long> productIds = products.stream().limit(12).map(Product::getId).toList();

        Statistics s = stats();
        Map<Long, Integer> stockMap = commerceService.getStockByProduct(null);
        assertThat(stockMap).isNotEmpty();
        assertThat(s.getPrepareStatementCount()).isEqualTo(1);

        s.clear();
        Set<Long> variantProductIds = commerceService.findProductIdsWithActiveVariants(productIds);
        assertThat(variantProductIds).isNotNull();
        assertThat(s.getPrepareStatementCount()).isEqualTo(1);
    }

    @Test
    void storesAndActiveProductsAreCachedAcrossReads() {
        if (cacheManager.getCache("stores") != null) cacheManager.getCache("stores").clear();
        if (cacheManager.getCache("activeProducts") != null) cacheManager.getCache("activeProducts").clear();

        commerceService.listActiveStores();
        commerceService.listActiveProducts();

        Statistics s = stats();
        assertThat(commerceService.listActiveStores()).isNotEmpty();
        assertThat(commerceService.listActiveProducts()).isNotEmpty();
        assertThat(s.getPrepareStatementCount()).isZero();
    }

    @Test
    void jwtFilterSkipsStaticAssets() throws Exception {
        JwtService jwtService = mock(JwtService.class);
        UserRepository userRepository = mock(UserRepository.class);
        JwtAuthenticationFilter filter = new JwtAuthenticationFilter(jwtService, userRepository);

        MockHttpServletRequest req = new MockHttpServletRequest("GET", "/assets/css/main.css");
        MockHttpServletResponse res = new MockHttpServletResponse();
        filter.doFilter(req, res, new MockFilterChain());

        verifyNoInteractions(jwtService, userRepository);
    }
}
