package com.techcommerce.commerce;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface BranchInventoryRepository extends JpaRepository<BranchInventory, Long> {
    List<BranchInventory> findByProductIdOrderByStoreIdAsc(Long productId);
    List<BranchInventory> findByStoreIdOrderByProductIdAsc(Long storeId);
    Optional<BranchInventory> findByStoreIdAndProductId(Long storeId, Long productId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT b FROM BranchInventory b WHERE b.store.id = :storeId AND b.product.id = :productId")
    Optional<BranchInventory> findByStoreIdAndProductIdForUpdate(@Param("storeId") Long storeId, @Param("productId") Long productId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE BranchInventory b SET b.quantity = b.quantity - :qty, b.updatedAt = :now " +
           "WHERE b.store.id = :storeId AND b.product.id = :productId AND (b.quantity - b.reservedQuantity) >= :qty")
    int decrementStockIfAvailable(@Param("storeId") Long storeId, @Param("productId") Long productId, @Param("qty") int qty, @Param("now") Instant now);
}
