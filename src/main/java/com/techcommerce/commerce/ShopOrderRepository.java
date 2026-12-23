package com.techcommerce.commerce;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface ShopOrderRepository extends JpaRepository<ShopOrder, Long> {
    @EntityGraph(attributePaths = "items")
    List<ShopOrder> findAllByOrderByCreatedAtDescIdDesc();

    @EntityGraph(attributePaths = "items")
    List<ShopOrder> findByStoreIdOrderByCreatedAtDescIdDesc(Long storeId);

    @EntityGraph(attributePaths = "items")
    List<ShopOrder> findByUserIdOrderByCreatedAtDescIdDesc(Long userId);

    @EntityGraph(attributePaths = "items")
    Optional<ShopOrder> findByOrderCode(String orderCode);
    Optional<ShopOrder> findByIdempotencyKey(String idempotencyKey);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM ShopOrder o WHERE o.id = :id")
    Optional<ShopOrder> findByIdForUpdate(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM ShopOrder o WHERE o.orderCode = :orderCode")
    Optional<ShopOrder> findByOrderCodeForUpdate(@Param("orderCode") String orderCode);

    @Query("""
            SELECT o.id FROM ShopOrder o
            WHERE o.paymentStatus = 'UNPAID'
              AND o.status IN ('PENDING', 'READY_PICKUP', 'PREPARING')
              AND (
                    (o.paymentMethod = 'VNPAY' AND o.createdAt < :vnpayCutoff)
                 OR (o.paymentMethod = 'COD' AND o.fulfillmentType = 'PICKUP' AND o.createdAt < :pickupCutoff)
              )
            ORDER BY o.id ASC
            """)
    List<Long> findExpiredUnpaidOrderIds(
            @Param("vnpayCutoff") Instant vnpayCutoff,
            @Param("pickupCutoff") Instant pickupCutoff
    );
}
