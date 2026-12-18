/**
 * Payment module — payment initiation, gateway integration, webhooks, refunds.
 *
 * <p>Critical rule: never call the payment gateway while holding an open DB transaction.
 */
package com.aniket.quickkart.payment;
