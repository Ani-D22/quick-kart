package com.aniket.quickkart.inventory.application;

import lombok.Builder;
import lombok.Value;

/**
 * Command object for reserving inventory.
 */
@Value
@Builder
public class ReserveInventoryCommand {
    Long orderId;
    Long storeId;
    Long skuId;
    int  quantity;
}
