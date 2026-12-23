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

    @Query("SELECT b FROM BranchInventory b JOIN FETCH b.store JOIN FETCH b.product p JOIN FETCH p.category JOIN FETCH p.brand WHERE b.product.id = :productId ORDER BY b.store.id ASC")
    List<BranchInventory> findByProductIdOrderByStoreIdAsc(@Param("productId") Long productId);

    @Query("SELECT b FROM BranchInventory b JOIN FETCH b.store JOIN FETCH b.product p JOIN FETCH p.category JOIN FETCH p.brand WHERE b.store.id = :storeId ORDER BY b.product.id ASC")
    List<BranchInventory> findByStoreIdOrderByProductIdAsc(@Param("storeId") Long storeId);

    @Query("SELECT b FROM BranchInventory b JOIN FETCH b.store JOIN FETCH b.product p JOIN FETCH p.category JOIN FETCH p.brand ORDER BY b.store.id ASC, b.product.id ASC")
    List<BranchInventory> findAllWithStoreAndProduct();

    @Query("SELECT b.product.id, SUM(CASE WHEN b.quantity > b.reservedQuantity THEN (b.quantity - b.reservedQuantity) ELSE 0 END) " +
           "FROM BranchInventory b GROUP BY b.product.id")
    List<Object[]> sumAvailableStockAllStores();

    @Query("SELECT b.product.id, SUM(CASE WHEN b.quantity > b.reservedQuantity THEN (b.quantity - b.reservedQuantity) ELSE 0 END) " +
           "FROM BranchInventory b WHERE b.store.id = :storeId GROUP BY b.product.id")
    List<Object[]> sumAvailableStockByStore(@Param("storeId") Long storeId);

    Optional<BranchInventory> findByStoreIdAndProductId(Long storeId, Long productId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT b FROM BranchInventory b WHERE b.store.id = :storeId AND b.product.id = :productId")
    Optional<BranchInventory> findByStoreIdAndProductIdForUpdate(@Param("storeId") Long storeId, @Param("productId") Long productId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE BranchInventory b SET b.quantity = b.quantity - :qty, b.updatedAt = :now " +
           "WHERE b.store.id = :storeId AND b.product.id = :productId AND (b.quantity - b.reservedQuantity) >= :qty")
    int decrementStockIfAvailable(@Param("storeId") Long storeId, @Param("productId") Long productId, @Param("qty") int qty, @Param("now") Instant now);
}
