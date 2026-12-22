package com.techcommerce.realtime;

import com.techcommerce.common.event.DomainEvents.OrderCreatedEvent;
import com.techcommerce.common.event.DomainEvents.RefundRequiredEvent;
import com.techcommerce.common.event.DomainEvents.OrderStatusChangedEvent;
import com.techcommerce.common.event.DomainEvents.ReturnRequestEvent;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

@Component
public class OrderNotificationListener {

    private final NotificationService notificationService;

    public OrderNotificationListener(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    public void onOrderCreated(OrderCreatedEvent event) {
        String title = "Đơn hàng mới #" + event.orderCode();
        String message = "Khách hàng vừa đặt đơn #" + event.orderCode() + " tại chi nhánh.";
        String link = "/admin/orders?selectedId=" + event.orderId();
        notificationService.notifyStoreStaffAndAdmins(event.storeId(), "ORDER_CREATED", title, message, link);

        if (event.userId() != null) {
            notificationService.notifyUser(
                    event.userId(),
                    event.storeId(),
                    "ORDER_CREATED",
                    "Đặt hàng thành công #" + event.orderCode(),
                    "Đơn hàng #" + event.orderCode() + " của bạn đã được tiếp nhận.",
                    "/orders"
            );
        }
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    public void onOrderStatusChanged(OrderStatusChangedEvent event) {
        if (event.userId() == null) {
            return;
        }
        String title = "Cập nhật đơn #" + event.orderCode();
        String message = "Trạng thái đơn #" + event.orderCode() + " đã chuyển sang " + formatOrderStatus(event.newStatus()) + ".";
        notificationService.notifyUser(event.userId(), event.storeId(), "ORDER_STATUS_CHANGED", title, message, "/orders");
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    public void onReturnRequest(ReturnRequestEvent event) {
        if ("REQUESTED".equalsIgnoreCase(event.status()) || "PENDING".equalsIgnoreCase(event.status())) {
            String title = "Yêu cầu đổi trả #" + event.orderCode();
            String message = "Khách hàng vừa gửi yêu cầu đổi trả 7 ngày cho đơn #" + event.orderCode() + ".";
            String link = "/admin/returns?selectedId=" + event.returnRequestId();
            notificationService.notifyStoreStaffAndAdmins(event.storeId(), "RETURN_REQUESTED", title, message, link);
        } else if (event.userId() != null) {
            String title = "Kết quả đổi trả #" + event.orderCode();
            String message = "Yêu cầu đổi trả đơn #" + event.orderCode() + " đã được cập nhật: " + formatReturnStatus(event.status()) + ".";
            notificationService.notifyUser(event.userId(), event.storeId(), "RETURN_UPDATED", title, message, "/orders");
        }
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    public void onRefundRequired(RefundRequiredEvent event) {
        notificationService.notifyStoreStaffAndAdmins(
                event.storeId(), "REFUND_REQUIRED",
                "Cần hoàn tiền đơn #" + event.orderCode(),
                "Đơn đã hủy nhưng khách đã thanh toán " + event.amountFormatted() + ". Hãy hoàn tiền trên cổng VNPay.",
                "/admin/orders?selectedId=" + event.orderId());
    }

    private String formatOrderStatus(String status) {
        if (status == null) return "";
        return switch (status.toUpperCase()) {
            case "PENDING" -> "Chờ xác nhận";
            case "PREPARING" -> "Đang chuẩn bị";
            case "READY_PICKUP" -> "Sẵn sàng tại quầy";
            case "SHIPPING" -> "Đang giao hàng";
            case "COMPLETED" -> "Hoàn tất";
            case "CANCELLED" -> "Đã hủy";
            case "RETURN_REQUESTED" -> "Đang đổi trả";
            case "RETURNED" -> "Đã hoàn trả";
            default -> status;
        };
    }

    private String formatReturnStatus(String status) {
        if (status == null) return "";
        return switch (status.toUpperCase()) {
            case "APPROVED" -> "Đã duyệt đổi trả";
            case "RESTOCKED" -> "Đã duyệt & hoàn kho";
            case "REJECTED" -> "Từ chối đổi trả";
            default -> status;
        };
    }
}
