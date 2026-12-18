package com.aniket.quickkart.payment.application;

import lombok.Builder;
import lombok.Value;

@Value @Builder
public class RefundResult {
    boolean success;
    String  gatewayRefundId;
    String  failureReason;
}
