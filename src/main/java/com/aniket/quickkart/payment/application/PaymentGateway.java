package com.aniket.quickkart.payment.application;

/**
 * Pluggable payment gateway abstraction.
 *
 * <p>The initial implementation is {@code SimulatedPaymentGateway}.
 * Swap it for RazorpayPaymentGateway or StripePaymentGateway later
 * without changing any order/checkout business logic.
 *
 * <p>Critical rule: never call these methods while holding an open DB transaction.
 */
public interface PaymentGateway {

    /**
     * Initiate a payment with the external gateway.
     *
     * @param request payment details
     * @return result containing the gateway payment ID and redirect/UPI URL
     */
    PaymentInitiationResult initiatePayment(PaymentRequest request);

    /**
     * Verify the status of an existing payment (e.g. after callback).
     *
     * @param request verification details including the gateway payment ID
     * @return result with the authoritative payment status
     */
    PaymentVerificationResult verifyPayment(PaymentVerificationRequest request);

    /**
     * Initiate a refund for a previously successful payment.
     *
     * @param request refund details
     * @return result with the gateway refund ID and status
     */
    RefundResult refund(RefundRequest request);
}
