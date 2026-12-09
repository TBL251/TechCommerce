package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface StockAlertRepository extends JpaRepository<StockAlert, Long> {
    List<StockAlert> findByProductIdAndStoreIdAndNotifiedFalseOrderByCreatedAtAsc(Long productId, Long storeId);
    boolean existsByProductIdAndStoreIdAndEmailIgnoreCaseAndNotifiedFalse(Long productId, Long storeId, String email);
    List<StockAlert> findByProductIdAndStoreIdOrderByCreatedAtDesc(Long productId, Long storeId);
}
