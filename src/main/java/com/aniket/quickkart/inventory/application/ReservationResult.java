package com.aniket.quickkart.inventory.application;

import lombok.Builder;
import lombok.Value;

/**
 * Result of an inventory reservation attempt.
 */
@Value
@Builder
public class ReservationResult {
    boolean success;
    Long    reservationId;   // null if unsuccessful
    String  failureReason;   // null if successful
}
