package com.aniket.quickkart.payment.application;

import lombok.Builder;
import lombok.Value;

@Value @Builder
public class PaymentVerificationResult {
    boolean confirmed;
    String  status;        // SUCCESS | FAILED | PENDING
    String  failureReason;
}
