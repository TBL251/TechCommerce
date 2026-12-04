package com.techcommerce.catalog;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface VoucherRepository extends JpaRepository<Voucher, Long> {

    Optional<Voucher> findByCodeIgnoreCase(String code);

    boolean existsByCodeIgnoreCase(String code);

    /**
     * Trừ lượt sử dụng nguyên tử (atomic) để chống vượt quá usage_limit khi nhiều giao dịch đồng thời.
     */
    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query("""
            UPDATE Voucher v
            SET v.usedCount = v.usedCount + 1
            WHERE v.id = :id
              AND v.active = true
              AND v.usedCount < v.usageLimit
            """)
    int tryIncrementUsageAtomically(@Param("id") Long id);

    /**
     * Hoàn lại 1 lượt sử dụng khi đơn hàng bị hủy.
     */
    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query("""
            UPDATE Voucher v
            SET v.usedCount = v.usedCount - 1
            WHERE v.id = :id
              AND v.usedCount > 0
            """)
    int decrementUsageAtomically(@Param("id") Long id);
}
