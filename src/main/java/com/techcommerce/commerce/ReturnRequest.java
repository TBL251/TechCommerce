package com.techcommerce.commerce;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;

@Entity
@Table(name = "return_requests")
public class ReturnRequest {
    private static final DateTimeFormatter VN_FMT = DateTimeFormatter.ofPattern("HH:mm · dd/MM/yyyy").withZone(ZoneId.of("Asia/Ho_Chi_Minh"));

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "return_code", nullable = false, unique = true, length = 40)
    private String returnCode;

    @Column(name = "order_id")
    private Long orderId;

    @Column(name = "order_code", nullable = false, length = 40)
    private String orderCode;

    @Column(name = "store_id")
    private Long storeId;

    @Column(name = "store_code", nullable = false, length = 32)
    private String storeCode = "HN-01";

    @Column(name = "customer_name", nullable = false, length = 150)
    private String customerName;

    @Column(name = "product_name", nullable = false, length = 200)
    private String productName;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String reason = "";

    @Column(name = "refund_amount", nullable = false)
    private long refundAmount;

    @Column(nullable = false, length = 20)
    private String status = "PENDING";

    @Column(name = "technician_note", nullable = false, columnDefinition = "TEXT")
    private String technicianNote = "";

    @Column(name = "restock_item", nullable = false)
    private boolean restockItem;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public String getRefundAmountFormatted() { return Product.formatVnd(refundAmount); }
    public String getCreatedAtFormatted() { return VN_FMT.format(createdAt); }

    public String getStatusLabel() {
        return switch (status) {
            case "PENDING" -> "Chờ thẩm định";
            case "APPROVED" -> "Đã duyệt đổi mới";
            case "RESTOCKED" -> "Đã nhập lại kho";
            case "REJECTED" -> "Từ chối";
            default -> status;
        };
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getReturnCode() { return returnCode; }
    public void setReturnCode(String returnCode) { this.returnCode = returnCode; }
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }
    public Long getStoreId() { return storeId; }
    public void setStoreId(Long storeId) { this.storeId = storeId; }
    public String getStoreCode() { return storeCode; }
    public void setStoreCode(String storeCode) { this.storeCode = storeCode; }
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    public long getRefundAmount() { return refundAmount; }
    public void setRefundAmount(long refundAmount) { this.refundAmount = refundAmount; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getTechnicianNote() { return technicianNote; }
    public void setTechnicianNote(String technicianNote) { this.technicianNote = technicianNote; }
    public boolean isRestockItem() { return restockItem; }
    public void setRestockItem(boolean restockItem) { this.restockItem = restockItem; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
