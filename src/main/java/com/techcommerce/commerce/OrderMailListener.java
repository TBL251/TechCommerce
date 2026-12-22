package com.techcommerce.commerce;

import com.techcommerce.common.event.DomainEvents.OrderCreatedEvent;
import com.techcommerce.common.event.DomainEvents.ReturnRequestEvent;
import com.techcommerce.common.mail.EmailService;
import com.techcommerce.store.Store;
import com.techcommerce.store.StoreRepository;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.util.StringUtils;

/** Emails customers about new orders and returns, off the request thread and only after commit. */
@Component
public class OrderMailListener {

    private final ShopOrderRepository orderRepository;
    private final ReturnRequestRepository returnRequestRepository;
    private final StoreRepository storeRepository;
    private final EmailService emailService;

    public OrderMailListener(ShopOrderRepository orderRepository, ReturnRequestRepository returnRequestRepository,
                             StoreRepository storeRepository, EmailService emailService) {
        this.orderRepository = orderRepository;
        this.returnRequestRepository = returnRequestRepository;
        this.storeRepository = storeRepository;
        this.emailService = emailService;
    }

    @Async
    @TransactionalEventListener
    public void onOrderCreated(OrderCreatedEvent event) {
        if (!StringUtils.hasText(event.customerEmail())) return;
        orderRepository.findById(event.orderId())
                // VNPay orders get a receipt once they are paid (VnpayIpnController.receipt).
                .filter(o -> !"VNPAY".equalsIgnoreCase(o.getPaymentMethod()) || o.getTotalAmount() == 0)
                .ifPresent(o -> emailService.sendOrderConfirmationEmail(event.customerEmail(), o.getOrderCode(),
                        storeRepository.findById(o.getStoreId()).map(Store::getName).orElse(o.getStoreCode()),
                        o.getTotalFormatted(), "DELIVERY".equalsIgnoreCase(o.getFulfillmentType())));
    }

    @Async
    @TransactionalEventListener
    public void onReturnRequest(ReturnRequestEvent event) {
        if (!StringUtils.hasText(event.customerEmail())) return;
        returnRequestRepository.findById(event.returnRequestId())
                .ifPresent(r -> emailService.sendReturnStatusEmail(event.customerEmail(), r.getOrderCode(),
                        r.getStatusLabel(), r.getTechnicianNote()));
    }
}
