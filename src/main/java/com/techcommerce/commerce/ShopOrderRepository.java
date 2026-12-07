package com.techcommerce.commerce;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ShopOrderRepository extends JpaRepository<ShopOrder, Long> {
    List<ShopOrder> findAllByOrderByCreatedAtDescIdDesc();
    List<ShopOrder> findByStoreIdOrderByCreatedAtDescIdDesc(Long storeId);
    List<ShopOrder> findByUserIdOrderByCreatedAtDescIdDesc(Long userId);
    Optional<ShopOrder> findByOrderCode(String orderCode);
    Optional<ShopOrder> findByIdempotencyKey(String idempotencyKey);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM ShopOrder o WHERE o.id = :id")
    Optional<ShopOrder> findByIdForUpdate(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM ShopOrder o WHERE o.orderCode = :orderCode")
    Optional<ShopOrder> findByOrderCodeForUpdate(@Param("orderCode") String orderCode);
}
