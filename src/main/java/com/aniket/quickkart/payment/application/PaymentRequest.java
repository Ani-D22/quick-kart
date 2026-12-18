package com.aniket.quickkart.payment.application;

import lombok.Builder;
import lombok.Value;
import java.math.BigDecimal;

@Value @Builder
public class PaymentRequest {
    Long      orderId;
    BigDecimal amount;
    String    currency;
    String    idempotencyKey;
    String    paymentMethod;
}
