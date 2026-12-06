package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface VoucherRepository extends JpaRepository<Voucher, Long> {
    List<Voucher> findAllByOrderByIdDesc();
    Optional<Voucher> findByCodeIgnoreCase(String code);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE Voucher v SET v.usedCount = v.usedCount + 1 WHERE v.id = :id AND v.active = true AND v.usedCount < v.usageLimit")
    int incrementUsageIfAvailable(@Param("id") Long id);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE Voucher v SET v.usedCount = v.usedCount - 1 WHERE UPPER(v.code) = UPPER(:code) AND v.usedCount > 0")
    int decrementUsageIfPositive(@Param("code") String code);
}
