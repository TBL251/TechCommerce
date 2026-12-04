package com.techcommerce.store;

import com.techcommerce.catalog.ProductVariant;
import com.techcommerce.catalog.ProductVariantRepository;
import com.techcommerce.common.event.DomainEvents;
import com.techcommerce.common.mail.EmailService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.util.List;

@Service
public class StockAlertService {

    private final StockAlertRepository stockAlertRepository;
    private final StoreRepository storeRepository;
    private final ProductVariantRepository variantRepository;
    private final EmailService emailService;
    private final String baseUrl;

    public StockAlertService(
            StockAlertRepository stockAlertRepository,
            StoreRepository storeRepository,
            ProductVariantRepository variantRepository,
            EmailService emailService,
            @Value("${app.base-url:http://localhost:8080}") String baseUrl
    ) {
        this.stockAlertRepository = stockAlertRepository;
        this.storeRepository = storeRepository;
        this.variantRepository = variantRepository;
        this.emailService = emailService;
        this.baseUrl = baseUrl;
    }

    @Transactional
    public StockAlert registerAlert(String email, Long storeId, Long variantId) {
        if (!StringUtils.hasText(email) || !email.contains("@")) {
            throw new IllegalArgumentException("Địa chỉ email nhận thông báo không hợp lệ.");
        }
        String normalizedEmail = email.trim().toLowerCase();
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh #" + storeId));
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biến thể SKU #" + variantId));

        return stockAlertRepository
                .findByEmailIgnoreCaseAndStoreIdAndVariantIdAndNotifiedAtIsNull(normalizedEmail, storeId, variantId)
                .orElseGet(() -> {
                    StockAlert alert = new StockAlert();
                    alert.setEmail(normalizedEmail);
                    alert.setStore(store);
                    alert.setVariant(variant);
                    return stockAlertRepository.save(alert);
                });
    }

    /**
     * Lắng nghe sự kiện StockRestockedEvent (khi tồn kho chi nhánh chuyển từ 0 lên > 0)
     * và gửi email đúng 1 lần cho các khách đã đăng ký, sau đó cập nhật notified_at.
     */
    @EventListener
    @Transactional
    public void onStockRestocked(DomainEvents.StockRestockedEvent event) {
        if (event == null || event.newQuantity() <= 0) {
            return;
        }
        List<StockAlert> pendingAlerts = stockAlertRepository
                .findByStoreIdAndVariantIdAndNotifiedAtIsNull(event.storeId(), event.variantId());
        if (pendingAlerts.isEmpty()) {
            return;
        }

        Instant now = Instant.now();
        for (StockAlert alert : pendingAlerts) {
            ProductVariant variant = alert.getVariant();
            Store store = alert.getStore();
            String productName = variant.getProduct() != null
                    ? variant.getProduct().getName() + " (" + variant.getVariantName() + ")"
                    : variant.getVariantName();
            String slug = variant.getProduct() != null ? variant.getProduct().getSlug() : "";
            String productUrl = baseUrl + "/products/" + slug;

            emailService.sendStockRestockedEmail(alert.getEmail(), productName, store.getName(), productUrl);
            alert.setNotifiedAt(now);
            stockAlertRepository.save(alert);
        }
    }
}
