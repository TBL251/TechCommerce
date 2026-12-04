package com.techcommerce.store;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface StoreInventoryRepository extends JpaRepository<StoreInventory, Long> {

    Optional<StoreInventory> findByStoreIdAndVariantId(Long storeId, Long variantId);

    List<StoreInventory> findByStoreIdOrderByVariantIdAsc(Long storeId);

    List<StoreInventory> findByVariantIdOrderByStoreIdAsc(Long variantId);

    @Query("SELECT COALESCE(SUM(si.quantity), 0) FROM StoreInventory si WHERE si.variant.id = :variantId AND si.store.active = true")
    int sumActiveStoresQuantityByVariantId(@Param("variantId") Long variantId);

    @Query("SELECT si FROM StoreInventory si WHERE si.variant.product.id = :productId AND si.store.active = true ORDER BY si.store.id ASC")
    List<StoreInventory> findByProductIdInActiveStores(@Param("productId") Long productId);
}
