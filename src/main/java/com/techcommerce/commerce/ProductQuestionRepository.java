package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.util.List;

public interface ProductQuestionRepository extends JpaRepository<ProductQuestion, Long> {
    List<ProductQuestion> findByProductIdOrderByCreatedAtDesc(Long productId);

    @Query("SELECT q FROM ProductQuestion q JOIN FETCH q.product p JOIN FETCH p.category JOIN FETCH p.brand ORDER BY q.answered ASC, q.createdAt DESC")
    List<ProductQuestion> findAllByOrderByAnsweredAscCreatedAtDesc();
}
