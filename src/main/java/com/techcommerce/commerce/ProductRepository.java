package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProductRepository extends JpaRepository<Product, Long> {

    @Query("SELECT p FROM Product p JOIN FETCH p.category JOIN FETCH p.brand WHERE p.active = true ORDER BY p.featured DESC, p.id ASC")
    List<Product> findByActiveTrueOrderByFeaturedDescIdAsc();

    @Query("SELECT p FROM Product p JOIN FETCH p.category JOIN FETCH p.brand ORDER BY p.id ASC")
    List<Product> findAllByOrderByIdAsc();

    @Query("SELECT p FROM Product p JOIN FETCH p.category JOIN FETCH p.brand WHERE p.slug = :slug")
    Optional<Product> findBySlug(@Param("slug") String slug);

    Optional<Product> findBySku(String sku);
}
