package com.aniket.quickkart.inventory.application;

/**
 * Public API of the Inventory module.
 *
 * <p>All other modules (especially Order) must use this interface.
 * They must NOT access inventory repositories directly.
 */
public interface InventoryReservationService {

    /**
     * Atomically reserve stock for a single SKU within an order.
     * Uses a conditional SQL UPDATE — not a read-then-write approach.
     *
     * @param command the reservation command (orderId, storeId, skuId, quantity)
     * @return result containing the reservation ID and outcome
     */
    ReservationResult reserve(ReserveInventoryCommand command);

    /**
     * Release a reservation on payment failure or order cancellation.
     * Reduces reserved_quantity and marks the reservation RELEASED.
     *
     * @param reservationId the ID of the reservation to release
     */
    void release(Long reservationId);

    /**
     * Confirm a reservation on payment success.
     * Reduces on_hand_quantity and reserved_quantity, marks reservation CONFIRMED.
     *
     * @param reservationId the ID of the reservation to confirm
     */
    void confirm(Long reservationId);
}
