package com.techcommerce.commerce;

import com.techcommerce.common.mail.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
public class VnpayIpnController {
    private static final Logger log = LoggerFactory.getLogger(VnpayIpnController.class);
    private final CommerceService commerce;
    private final EmailService mail;

    public VnpayIpnController(CommerceService commerce, EmailService mail) {
        this.commerce = commerce;
        this.mail = mail;
    }

    @GetMapping("/api/payments/vnpay/ipn")
    public Map<String, String> ipn(@RequestParam MultiValueMap<String, String> params) {
        String code;
        try {
            code = params.values().stream().anyMatch(values -> values.size() != 1)
                    ? "97" : commerce.processVnpayIpn(params.toSingleValueMap());
        } catch (RuntimeException ex) {
            log.error("VNPay IPN transaction failed", ex);
            code = "99";
        }
        String message = switch (code) {
            case "00" -> "Confirm Success";
            case "01" -> "Order not found";
            case "02" -> "Order already confirmed";
            case "04" -> "Invalid amount";
            case "97" -> "Invalid signature";
            default -> "Unknown error";
        };
        return Map.of("RspCode", code, "Message", message);
    }

    @TransactionalEventListener
    public void receipt(CommerceService.PaymentConfirmed payment) {
        mail.dispatchHtmlAsync(payment.email(), "Đã nhận thanh toán " + payment.code(),
                "<p>TechCommerce đã nhận " + payment.total() + " cho đơn " + payment.code() + " qua VNPay.</p>");
    }
}
