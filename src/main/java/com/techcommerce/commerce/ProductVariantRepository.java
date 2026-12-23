package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;

public interface ProductVariantRepository extends JpaRepository<ProductVariant, Long> {
    List<ProductVariant> findByProductIdOrderByPriceAscIdAsc(Long productId);
    @Query("SELECT v FROM ProductVariant v JOIN FETCH v.product p JOIN FETCH p.category JOIN FETCH p.brand WHERE v.product.id = :productId AND v.active = true ORDER BY v.price ASC, v.id ASC")
    List<ProductVariant> findByProductIdAndActiveTrueOrderByPriceAscIdAsc(@Param("productId") Long productId);

    @Query("SELECT v FROM ProductVariant v JOIN FETCH v.product p JOIN FETCH p.category JOIN FETCH p.brand ORDER BY v.product.id ASC, v.price ASC, v.id ASC")
    List<ProductVariant> findAllByOrderByProductIdAscPriceAscIdAsc();

    @Query("SELECT DISTINCT v.product.id FROM ProductVariant v WHERE v.active = true AND v.product.id IN :productIds")
    Set<Long> findActiveProductIdsWithVariants(@Param("productIds") Collection<Long> productIds);

    @Query("SELECT v.product.id, v.sku FROM ProductVariant v WHERE v.active = true AND v.product.id IN :productIds ORDER BY v.product.id ASC, v.price ASC, v.id ASC")
    List<Object[]> findActiveVariantSkusByProductIds(@Param("productIds") Collection<Long> productIds);

    Optional<ProductVariant> findBySkuIgnoreCase(String sku);
    long countByProductId(Long productId);
}
