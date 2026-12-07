package com.techcommerce.commerce;

import com.techcommerce.common.event.DomainEvents;
import com.techcommerce.common.mail.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import java.time.Instant;
import java.util.List;

/**
 * Lắng nghe sự kiện nhập kho lại (từ 0 lên > 0) sau khi giao dịch DB commit thành công
 * và gửi email bất đồng bộ tới toàn bộ khách hàng đã đăng ký "Báo tôi khi có hàng".
 */
@Component
public class StockAlertEventListener {

    private static final Logger log = LoggerFactory.getLogger(StockAlertEventListener.class);

    private final StockAlertRepository stockAlertRepository;
    private final EmailService emailService;
    private final String publicUrl;

    public StockAlertEventListener(
            StockAlertRepository stockAlertRepository,
            EmailService emailService,
            @Value("${app.public-url:http://localhost:8080}") String publicUrl
    ) {
        this.stockAlertRepository = stockAlertRepository;
        this.emailService = emailService;
        this.publicUrl = publicUrl != null && publicUrl.endsWith("/")
                ? publicUrl.substring(0, publicUrl.length() - 1)
                : (publicUrl == null ? "http://localhost:8080" : publicUrl);
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void onStockRestocked(DomainEvents.StockRestockedEvent event) {
        if (event == null || event.storeId() == null || event.variantId() == null || event.newQuantity() <= 0) {
            return;
        }
        Long productId = event.variantId();
        List<StockAlert> pending = stockAlertRepository
                .findByProductIdAndStoreIdAndNotifiedFalseOrderByCreatedAtAsc(productId, event.storeId());
        if (pending.isEmpty()) {
            return;
        }
        Instant now = Instant.now();
        for (StockAlert alert : pending) {
            try {
                String productUrl = publicUrl + "/products/" + alert.getProduct().getSlug();
                emailService.sendStockRestockedEmail(
                        alert.getEmail(),
                        alert.getProduct().getName(),
                        alert.getStore().getName() + " (" + alert.getStore().getCode() + ")",
                        productUrl
                );
                alert.setNotified(true);
                alert.setNotifiedAt(now);
                stockAlertRepository.save(alert);
            } catch (Exception ex) {
                log.warn("Failed processing stock alert {} for {}: {}", alert.getId(), alert.getEmail(), ex.getMessage());
            }
        }
    }
}
