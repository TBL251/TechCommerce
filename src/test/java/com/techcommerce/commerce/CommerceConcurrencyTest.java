package com.techcommerce.commerce;

import com.techcommerce.auth.User;
import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.auth.UserRepository;
import com.techcommerce.auth.UserService;
import com.techcommerce.config.DemoDataSeeder;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class CommerceConcurrencyTest {

    @Autowired private DemoDataSeeder demoDataSeeder;
    @Autowired private CommerceService commerceService;
    @Autowired private UserService userService;
    @Autowired private UserRepository userRepository;
    @Autowired private StoreRepository storeRepository;
    @Autowired private ProductRepository productRepository;
    @Autowired private BranchInventoryRepository inventoryRepository;
    @Autowired private VoucherRepository voucherRepository;
    @Autowired private ShopOrderRepository orderRepository;
    @Autowired private ReturnRequestRepository returnRequestRepository;
    @Autowired private PasswordEncoder passwordEncoder;

    private Store hnStore;
    private User admin1;
    private User customer;
    private final List<Long> createdOrderIds = new ArrayList<>();
    private final List<Long> createdVoucherIds = new ArrayList<>();
    private final List<Long> createdUserIds = new ArrayList<>();

    @BeforeEach
    void setUp() {
        demoDataSeeder.seedIfEmpty();
        hnStore = storeRepository.findByCode("HN-01").orElseThrow();
        admin1 = userRepository.findByEmailIgnoreCase("admin@techcommerce.store").orElseThrow();
        admin1.setEnabled(true);
        admin1 = userRepository.saveAndFlush(admin1);
        customer = userRepository.findByEmailIgnoreCase("customer@techcommerce.store").orElseThrow();
    }

    @AfterEach
    void cleanUpCreatedRecords() {
        for (Long oid : createdOrderIds) {
            returnRequestRepository.findAll().stream()
                    .filter(r -> oid.equals(r.getOrderId()))
                    .forEach(returnRequestRepository::delete);
            orderRepository.findById(oid).ifPresent(orderRepository::delete);
        }
        createdOrderIds.clear();
        for (Long vid : createdVoucherIds) {
            voucherRepository.findById(vid).ifPresent(voucherRepository::delete);
        }
        createdVoucherIds.clear();
        for (Long uid : createdUserIds) {
            userRepository.findById(uid).ifPresent(userRepository::delete);
        }
        createdUserIds.clear();
        admin1.setEnabled(true);
        userRepository.saveAndFlush(admin1);
    }

    @Test
    void concurrentCheckoutForLastUnitInStockAllowsExactlyOneWinner() throws Exception {
        Product ssd = productRepository.findBySlug("samsung-t7-shield-1tb").orElseThrow();
        BranchInventory inv = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), ssd.getId()).orElseThrow();
        int originalQty = inv.getQuantity();
        inv.setQuantity(1);
        inv.setReservedQuantity(0);
        inventoryRepository.saveAndFlush(inv);

        try {
            int threads = 4;
            CountDownLatch ready = new CountDownLatch(threads);
            CountDownLatch start = new CountDownLatch(1);
            ExecutorService pool = Executors.newFixedThreadPool(threads);
            AtomicInteger successes = new AtomicInteger(0);
            AtomicInteger failures = new AtomicInteger(0);

            List<Future<?>> futures = new ArrayList<>();
            for (int i = 0; i < threads; i++) {
                final int idx = i;
                futures.add(pool.submit(() -> {
                    MockHttpSession session = new MockHttpSession();
                    commerceService.addToCart(session, ssd.getId(), 1);
                    UserPrincipal principal = UserPrincipal.from(customer);
                    ready.countDown();
                    try {
                        start.await(5, TimeUnit.SECONDS);
                        ShopOrder ord = commerceService.placeOrder(
                                session, principal, hnStore.getId(),
                                "Buyer " + idx, "090123456" + idx, customer.getEmail(),
                                "", "PICKUP", "COD", null
                        );
                        synchronized (createdOrderIds) {
                            createdOrderIds.add(ord.getId());
                        }
                        successes.incrementAndGet();
                    } catch (Exception ex) {
                        failures.incrementAndGet();
                    }
                }));
            }
            ready.await(5, TimeUnit.SECONDS);
            start.countDown();
            for (Future<?> f : futures) f.get(10, TimeUnit.SECONDS);
            pool.shutdownNow();

            assertThat(successes.get()).isEqualTo(1);
            assertThat(failures.get()).isEqualTo(threads - 1);
            assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), ssd.getId()).orElseThrow().getQuantity()).isZero();
        } finally {
            BranchInventory restore = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), ssd.getId()).orElseThrow();
            restore.setQuantity(originalQty);
            inventoryRepository.saveAndFlush(restore);
        }
    }

    @Test
    void concurrentCheckoutWithSingleUseVoucherAllowsAtMostOneRedemption() throws Exception {
        Product mouse = productRepository.findBySlug("logitech-mx-master-3s").orElseThrow();
        Voucher singleVoucher = commerceService.createVoucher(
                "CONC_ONCE_1", "Single use concurrency test", "FIXED", 200_000L, 1_000_000L, 1, "31/12/2027"
        );
        createdVoucherIds.add(singleVoucher.getId());

        int threads = 5;
        CountDownLatch ready = new CountDownLatch(threads);
        CountDownLatch start = new CountDownLatch(1);
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        AtomicInteger winners = new AtomicInteger(0);

        List<Future<?>> futures = new ArrayList<>();
        for (int i = 0; i < threads; i++) {
            final int idx = i;
            futures.add(pool.submit(() -> {
                MockHttpSession session = new MockHttpSession();
                commerceService.addToCart(session, mouse.getId(), 1);
                UserPrincipal principal = UserPrincipal.from(customer);
                ready.countDown();
                try {
                    start.await(5, TimeUnit.SECONDS);
                    ShopOrder ord = commerceService.placeOrder(
                            session, principal, hnStore.getId(),
                            "Voucher Buyer " + idx, "090988877" + idx, customer.getEmail(),
                            "", "PICKUP", "COD", "CONC_ONCE_1"
                    );
                    synchronized (createdOrderIds) {
                        createdOrderIds.add(ord.getId());
                    }
                    if (ord.getDiscountAmount() > 0) {
                        winners.incrementAndGet();
                    }
                } catch (Exception ignored) {
                }
            }));
        }
        ready.await(5, TimeUnit.SECONDS);
        start.countDown();
        for (Future<?> f : futures) f.get(10, TimeUnit.SECONDS);
        pool.shutdownNow();

        assertThat(winners.get()).isEqualTo(1);
        assertThat(voucherRepository.findById(singleVoucher.getId()).orElseThrow().getUsedCount()).isEqualTo(1);
    }

    @Test
    void concurrentCancelAndConcurrentReturnRequestsRemainConsistent() throws Exception {
        Product kb = productRepository.findBySlug("keychron-k2-pro-qmk").orElseThrow();
        int stockStart = inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), kb.getId()).orElseThrow().getQuantity();

        // 1. Place 1 order and fire 3 concurrent CANCELLED calls -> stock restored ONLY ONCE!
        MockHttpSession session = new MockHttpSession();
        commerceService.addToCart(session, kb.getId(), 2);
        ShopOrder activeOrder = commerceService.placeOrder(
                session, UserPrincipal.from(customer), hnStore.getId(),
                "Cancel Race", "0901112233", customer.getEmail(), "", "PICKUP", "COD", null
        );
        createdOrderIds.add(activeOrder.getId());
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), kb.getId()).orElseThrow().getQuantity())
                .isEqualTo(stockStart - 2);

        runConcurrently(3, () -> {
            commerceService.updateOrderStatus(UserPrincipal.from(admin1), activeOrder.getId(), "CANCELLED", "Concurrent cancel");
            return null;
        });
        assertThat(inventoryRepository.findByStoreIdAndProductId(hnStore.getId(), kb.getId()).orElseThrow().getQuantity())
                .isEqualTo(stockStart);

        // 2. Create a COMPLETED order and fire 3 concurrent createReturnRequest calls -> ONLY 1 ReturnRequest created!
        ShopOrder completedOrder = new ShopOrder();
        completedOrder.setOrderCode("TC-20261207-CONCRET");
        completedOrder.setUserId(customer.getId());
        completedOrder.setStoreId(hnStore.getId());
        completedOrder.setStoreCode(hnStore.getCode());
        completedOrder.setCustomerName(customer.getFullName());
        completedOrder.setCustomerPhone("0901112233");
        completedOrder.setStatus("COMPLETED");
        completedOrder.setTotalAmount(kb.getPrice());
        completedOrder.setCreatedAt(Instant.now().minus(1, ChronoUnit.DAYS));
        completedOrder = orderRepository.saveAndFlush(completedOrder);
        Long compOrderId = completedOrder.getId();
        createdOrderIds.add(compOrderId);

        AtomicInteger createdReturns = runConcurrently(3, () -> {
            commerceService.createReturnRequest(compOrderId, UserPrincipal.from(customer), "Concurrent return test");
            return true;
        });
        assertThat(createdReturns.get()).isEqualTo(1);
    }

    @Test
    void concurrentMutualAdminDisablePreservesAtLeastOneActiveAdmin() throws Exception {
        User admin2 = new User();
        admin2.setEmail("concurrent.admin2@techcommerce.store");
        admin2.setFullName("Concurrent Admin 2");
        admin2.setPasswordHash(passwordEncoder.encode("Password123!"));
        admin2.setRole("ADMIN");
        admin2.setEnabled(true);
        admin2 = userRepository.saveAndFlush(admin2);
        Long admin2Id = admin2.getId();
        createdUserIds.add(admin2Id);

        CountDownLatch ready = new CountDownLatch(2);
        CountDownLatch start = new CountDownLatch(1);
        ExecutorService pool = Executors.newFixedThreadPool(2);

        Future<?> f1 = pool.submit(() -> {
            ready.countDown();
            try {
                start.await(5, TimeUnit.SECONDS);
                userService.toggleUserEnabled(admin1.getId(), admin2Id);
            } catch (Exception ignored) {}
        });
        Future<?> f2 = pool.submit(() -> {
            ready.countDown();
            try {
                start.await(5, TimeUnit.SECONDS);
                userService.toggleUserEnabled(admin2Id, admin1.getId());
            } catch (Exception ignored) {}
        });

        ready.await(5, TimeUnit.SECONDS);
        start.countDown();
        f1.get(10, TimeUnit.SECONDS);
        f2.get(10, TimeUnit.SECONDS);
        pool.shutdownNow();

        long remainingActiveAdmins = userRepository.findAll().stream()
                .filter(u -> "ADMIN".equals(u.getRole()) && u.isEnabled())
                .count();
        assertThat(remainingActiveAdmins).isGreaterThanOrEqualTo(1L);
    }

    private AtomicInteger runConcurrently(int threads, Callable<Object> task) throws Exception {
        CountDownLatch ready = new CountDownLatch(threads);
        CountDownLatch start = new CountDownLatch(1);
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        AtomicInteger okCount = new AtomicInteger(0);
        List<Future<?>> futures = new ArrayList<>();
        for (int i = 0; i < threads; i++) {
            futures.add(pool.submit(() -> {
                ready.countDown();
                try {
                    start.await(5, TimeUnit.SECONDS);
                    task.call();
                    okCount.incrementAndGet();
                } catch (Exception ignored) {}
            }));
        }
        ready.await(5, TimeUnit.SECONDS);
        start.countDown();
        for (Future<?> f : futures) f.get(10, TimeUnit.SECONDS);
        pool.shutdownNow();
        return okCount;
    }
}
