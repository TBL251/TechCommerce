package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ProductVariantRepository extends JpaRepository<ProductVariant, Long> {
    List<ProductVariant> findByProductIdOrderByPriceAscIdAsc(Long productId);
    List<ProductVariant> findByProductIdAndActiveTrueOrderByPriceAscIdAsc(Long productId);
    List<ProductVariant> findAllByOrderByProductIdAscPriceAscIdAsc();
    Optional<ProductVariant> findBySkuIgnoreCase(String sku);
    long countByProductId(Long productId);
}
