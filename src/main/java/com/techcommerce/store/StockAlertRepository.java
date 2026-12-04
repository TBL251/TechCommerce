package com.techcommerce.store;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface StockAlertRepository extends JpaRepository<StockAlert, Long> {

    List<StockAlert> findByStoreIdAndVariantIdAndNotifiedAtIsNull(Long storeId, Long variantId);

    Optional<StockAlert> findByEmailIgnoreCaseAndStoreIdAndVariantIdAndNotifiedAtIsNull(
            String email, Long storeId, Long variantId
    );
}
