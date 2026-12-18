/**
 * Inventory module — stock levels, concurrency-safe reservations, audit transactions.
 *
 * <p>Critical rule: reservations use conditional SQL UPDATE (never read-then-write).
 * This module exposes {@code InventoryReservationService} as its public API surface.
 * Other modules must NOT access inventory repositories directly.
 */
package com.aniket.quickkart.inventory;
