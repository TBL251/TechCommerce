package com.techcommerce.commerce;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.PrePersist;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "orders")
public class ShopOrder {
    private static final DateTimeFormatter VN_FMT = DateTimeFormatter.ofPattern("HH:mm · dd/MM/yyyy").withZone(ZoneId.of("Asia/Ho_Chi_Minh"));

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_code", nullable = false, unique = true, length = 40)
    private String orderCode;

    @Column(name = "user_id")
    private Long userId;

    @Column(name = "store_id")
    private Long storeId;

    @Column(name = "store_code", nullable = false, length = 32)
    private String storeCode = "HN-01";

    @Column(name = "customer_name", nullable = false, length = 150)
    private String customerName;

    @Column(name = "customer_phone", nullable = false, length = 30)
    private String customerPhone;

    @Column(name = "customer_email", nullable = false, length = 180)
    private String customerEmail = "";

    @Column(name = "shipping_address", nullable = false, length = 255)
    private String shippingAddress = "";

    @Column(name = "fulfillment_type", nullable = false, length = 20)
    private String fulfillmentType = "PICKUP";

    @Column(name = "payment_method", nullable = false, length = 20)
    private String paymentMethod = "VNPAY";

    @Column(name = "payment_status", nullable = false, length = 20)
    private String paymentStatus = "PAID";

    @Column(nullable = false, length = 30)
    private String status = "PENDING";

    @Column(nullable = false)
    private long subtotal;

    @Column(name = "discount_amount", nullable = false)
    private long discountAmount;

    @Column(name = "voucher_code", length = 40)
    private String voucherCode;

    @Column(name = "total_amount", nullable = false)
    private long totalAmount;

    @Column(name = "serial_note", nullable = false, length = 120)
    private String serialNote = "";

    @Column(name = "stock_restored", nullable = false)
    private boolean stockRestored = false;

    @Column(name = "payment_txn_ref", length = 80)
    private String paymentTxnRef;

    @Column(name = "idempotency_key", unique = true, length = 100)
    private String idempotencyKey;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    private List<OrderItem> items = new ArrayList<>();

    public String getSubtotalFormatted() { return Product.formatVnd(subtotal); }
    public String getDiscountFormatted() { return Product.formatVnd(discountAmount); }
    public String getTotalFormatted() { return Product.formatVnd(totalAmount); }
    public String getCreatedAtFormatted() { return VN_FMT.format(createdAt); }

    @Column(name = "status_history_json", nullable = false, columnDefinition = "TEXT")
    private String statusHistoryJson = "[]";

    private static final ObjectMapper HISTORY = new ObjectMapper();

    public record Milestone(String status, String at) {
        @JsonIgnore
        public String getLabel() { return statusLabel(status); }
        @JsonIgnore
        public String getTime() { return at == null ? "Chưa có thời gian" : VN_FMT.format(Instant.parse(at)); }
    }

    public List<Milestone> getTimeline() {
        try {
            List<Milestone> steps = HISTORY.readValue(statusHistoryJson, new TypeReference<>() {});
            if (steps.isEmpty()) {
                // Older orders only have a reliable creation time.
                steps.add(new Milestone("CREATED", createdAt.toString()));
                steps.add(new Milestone(status, null));
            }
            return steps;
        } catch (JsonProcessingException ex) {
            throw new IllegalStateException("Không đọc được lịch sử đơn hàng", ex);
        }
    }

    @PrePersist
    void initialHistory() {
        writeHistory(List.of(new Milestone("CREATED", createdAt.toString()),
                new Milestone(status, createdAt.toString())));
    }

    private void writeHistory(List<Milestone> steps) {
        try {
            statusHistoryJson = HISTORY.writeValueAsString(steps);
        } catch (JsonProcessingException ex) {
            throw new IllegalStateException("Không ghi được lịch sử đơn hàng", ex);
        }
    }

    public String getStatusLabel() { return statusLabel(status); }

    private static String statusLabel(String status) {
        return switch (status) {
            case "CREATED" -> "Đã đặt đơn";
            case "PENDING" -> "Chờ xác nhận";
            case "PREPARING" -> "Đang chuẩn bị";
            case "READY_PICKUP" -> "Sẵn sàng tại quầy";
            case "SHIPPING" -> "Đang giao hàng";
            case "COMPLETED" -> "Hoàn tất";
            case "RETURN_REQUESTED" -> "Đang đổi trả";
            case "RETURNED" -> "Đã hoàn trả";
            case "CANCELLED" -> "Đã hủy";
            default -> status;
        };
    }

    public int getStepIndex() {
        return switch (status) {
            case "PENDING" -> 1;
            case "PREPARING", "READY_PICKUP" -> 2;
            case "SHIPPING" -> 3;
            case "COMPLETED", "RETURN_REQUESTED", "RETURNED" -> 4;
            default -> 1;
        };
    }

    public String getFulfillmentLabel() {
        return "PICKUP".equalsIgnoreCase(fulfillmentType) ? "Nhận tại quầy 15'" : "Giao tận nơi";
    }

    public String getPaymentLabel() {
        String method = "VNPAY".equalsIgnoreCase(paymentMethod) ? "VNPay QR" : "COD / Tại quầy";
        String state;
        if ("FAILED".equalsIgnoreCase(paymentStatus)) {
            state = "Đã hủy thanh toán";
        } else if ("PAID".equalsIgnoreCase(paymentStatus)) {
            state = "Đã thanh toán";
        } else if ("REFUNDED".equalsIgnoreCase(paymentStatus)) {
            state = "Đã hoàn tiền";
        } else if ("REFUND_PENDING".equalsIgnoreCase(paymentStatus)) {
            state = "Chờ hoàn tiền";
        } else if ("VNPAY".equalsIgnoreCase(paymentMethod)) {
            state = "Chờ thanh toán";
        } else {
            state = "Chưa thu tiền";
        }
        return method + " · " + state;
    }

    public String getFirstItemSummary() {
        if (items == null || items.isEmpty()) return "Đơn hàng công nghệ";
        OrderItem first = items.get(0);
        if (items.size() == 1) {
            String variant = first.getVariantLabel().isEmpty() ? "" : " (" + first.getVariantLabel() + ")";
            return first.getProductName() + variant + " × " + first.getQuantity();
        }
        return first.getProductName() + " và " + (items.size() - 1) + " sản phẩm khác";
    }

    public boolean isCustomerCancellable() {
        return ("PENDING".equals(status) || "READY_PICKUP".equals(status))
                && ("UNPAID".equals(paymentStatus) || totalAmount == 0);
    }

    public boolean isReturnEligible() {
        return "COMPLETED".equalsIgnoreCase(status)
                && !getCompletedAt().isBefore(Instant.now().minus(7, ChronoUnit.DAYS));
    }

    /** First hand-over time. Orders completed before status history existed fall back to the order date. */
    private Instant getCompletedAt() {
        return getTimeline().stream()
                .filter(m -> "COMPLETED".equalsIgnoreCase(m.status()) && m.at() != null)
                .findFirst().map(m -> Instant.parse(m.at())).orElse(createdAt);
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public Long getStoreId() { return storeId; }
    public void setStoreId(Long storeId) { this.storeId = storeId; }
    public String getStoreCode() { return storeCode; }
    public void setStoreCode(String storeCode) { this.storeCode = storeCode; }
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }
    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }
    public String getShippingAddress() { return shippingAddress; }
    public void setShippingAddress(String shippingAddress) { this.shippingAddress = shippingAddress; }
    public String getFulfillmentType() { return fulfillmentType; }
    public void setFulfillmentType(String fulfillmentType) { this.fulfillmentType = fulfillmentType; }
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }
    public String getStatus() { return status; }
    public void setStatus(String status) {
        if (id != null && !this.status.equals(status)) {
            List<Milestone> steps = getTimeline();
            steps.add(new Milestone(status, Instant.now().toString()));
            writeHistory(steps);
        }
        this.status = status;
    }
    public long getSubtotal() { return subtotal; }
    public void setSubtotal(long subtotal) { this.subtotal = subtotal; }
    public long getDiscountAmount() { return discountAmount; }
    public void setDiscountAmount(long discountAmount) { this.discountAmount = discountAmount; }
    public String getVoucherCode() { return voucherCode; }
    public void setVoucherCode(String voucherCode) { this.voucherCode = voucherCode; }
    public long getTotalAmount() { return totalAmount; }
    public void setTotalAmount(long totalAmount) { this.totalAmount = totalAmount; }
    public String getSerialNote() { return serialNote; }
    public void setSerialNote(String serialNote) { this.serialNote = serialNote; }
    public boolean isStockRestored() { return stockRestored; }
    public void setStockRestored(boolean stockRestored) { this.stockRestored = stockRestored; }
    public String getPaymentTxnRef() { return paymentTxnRef; }
    public void setPaymentTxnRef(String paymentTxnRef) { this.paymentTxnRef = paymentTxnRef; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public void setIdempotencyKey(String idempotencyKey) { this.idempotencyKey = idempotencyKey; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    public List<OrderItem> getItems() { return items; }
    public void setItems(List<OrderItem> items) { this.items = items; }
}
