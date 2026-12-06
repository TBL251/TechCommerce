package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface ShopOrderRepository extends JpaRepository<ShopOrder, Long> {
    List<ShopOrder> findAllByOrderByCreatedAtDescIdDesc();
    List<ShopOrder> findByUserIdOrderByCreatedAtDescIdDesc(Long userId);
    Optional<ShopOrder> findByOrderCode(String orderCode);
}
