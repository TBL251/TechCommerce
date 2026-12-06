package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface BranchInventoryRepository extends JpaRepository<BranchInventory, Long> {
    List<BranchInventory> findByProductIdOrderByStoreIdAsc(Long productId);
    List<BranchInventory> findByStoreIdOrderByProductIdAsc(Long storeId);
    Optional<BranchInventory> findByStoreIdAndProductId(Long storeId, Long productId);
}
