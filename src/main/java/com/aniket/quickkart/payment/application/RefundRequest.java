package com.aniket.quickkart.payment.application;

import lombok.Builder;
import lombok.Value;
import java.math.BigDecimal;

@Value @Builder
public class RefundRequest {
    Long       paymentId;
    Long       orderId;
    BigDecimal amount;
    String     reason;
}
