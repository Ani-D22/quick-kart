package com.aniket.quickkart.payment.application;

import lombok.Builder;
import lombok.Value;

@Value @Builder
public class PaymentInitiationResult {
    boolean success;
    String  gatewayPaymentId;
    String  redirectUrl;
    String  failureReason;
}
