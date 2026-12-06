package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByActiveTrueOrderByFeaturedDescIdAsc();
    List<Product> findAllByOrderByIdAsc();
    Optional<Product> findBySlug(String slug);
    Optional<Product> findBySku(String sku);
}
