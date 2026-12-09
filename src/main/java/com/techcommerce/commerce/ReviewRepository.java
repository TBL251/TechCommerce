package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ReviewRepository extends JpaRepository<Review, Long> {

    boolean existsByUserIdAndProductIdAndOrderId(Long userId, Long productId, Long orderId);

    List<Review> findByProductIdOrderByCreatedAtDescIdDesc(Long productId);
}
