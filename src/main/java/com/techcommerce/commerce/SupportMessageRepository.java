package com.techcommerce.commerce;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface SupportMessageRepository extends JpaRepository<SupportMessage, Long> {
    List<SupportMessage> findAllByOrderByCreatedAtDescIdDesc();
    List<SupportMessage> findByStoreIdOrderByCreatedAtDescIdDesc(Long storeId);
    List<SupportMessage> findByThreadCodeOrderByCreatedAtAscIdAsc(String threadCode);
    List<SupportMessage> findByCustomerUserIdAndStoreIdOrderByCreatedAtAscIdAsc(Long customerUserId, Long storeId);
}
