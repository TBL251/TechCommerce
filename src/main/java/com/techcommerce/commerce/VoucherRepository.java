package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface VoucherRepository extends JpaRepository<Voucher, Long> {
    List<Voucher> findAllByOrderByIdDesc();
    Optional<Voucher> findByCodeIgnoreCase(String code);
}
