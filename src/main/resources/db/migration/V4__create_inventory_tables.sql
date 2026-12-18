-- ─────────────────────────────────────────────────────────────────────────
-- V4 : Inventory module tables
--      inventory, inventory_reservations, inventory_transactions
--
-- Key rules:
--   • available = on_hand_quantity - reserved_quantity  (derived, not stored)
--   • UNIQUE(store_id, sku_id) prevents duplicate rows
--   • version column enables optimistic-lock checking in JPA
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE inventory (
    id                  BIGINT  NOT NULL AUTO_INCREMENT,
    store_id            BIGINT  NOT NULL,
    sku_id              BIGINT  NOT NULL,   -- references product_variants.id
    on_hand_quantity    INT     NOT NULL DEFAULT 0,
    reserved_quantity   INT     NOT NULL DEFAULT 0,
    version             BIGINT  NOT NULL DEFAULT 0,
    updated_at          DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_inv_store_sku (store_id, sku_id),
    CONSTRAINT fk_inv_store   FOREIGN KEY (store_id) REFERENCES stores (id),
    CONSTRAINT fk_inv_sku     FOREIGN KEY (sku_id)   REFERENCES product_variants (id),
    CONSTRAINT chk_inv_on_hand       CHECK (on_hand_quantity >= 0),
    CONSTRAINT chk_inv_reserved      CHECK (reserved_quantity >= 0),
    CONSTRAINT chk_inv_res_lte_onhnd CHECK (reserved_quantity <= on_hand_quantity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Reservation statuses: ACTIVE → CONFIRMED | RELEASED | EXPIRED
CREATE TABLE inventory_reservations (
    id          BIGINT      NOT NULL AUTO_INCREMENT,
    order_id    BIGINT      NOT NULL,
    store_id    BIGINT      NOT NULL,
    sku_id      BIGINT      NOT NULL,
    quantity    INT         NOT NULL,
    status      VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',  -- ACTIVE|CONFIRMED|RELEASED|EXPIRED
    expires_at  DATETIME(6) NOT NULL,
    created_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_res_order_store_sku (order_id, store_id, sku_id),
    CONSTRAINT fk_ir_store FOREIGN KEY (store_id) REFERENCES stores (id),
    CONSTRAINT fk_ir_sku   FOREIGN KEY (sku_id)   REFERENCES product_variants (id),
    CONSTRAINT chk_ir_status CHECK (status IN ('ACTIVE','CONFIRMED','RELEASED','EXPIRED')),
    INDEX idx_ir_status_expires (status, expires_at)   -- for expiry job
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Audit log of every stock change (restocks, adjustments, etc.)
CREATE TABLE inventory_transactions (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    store_id        BIGINT          NOT NULL,
    sku_id          BIGINT          NOT NULL,
    transaction_type VARCHAR(30)    NOT NULL,  -- RESTOCK | ADJUSTMENT | SALE | RETURN
    quantity_delta  INT             NOT NULL,  -- positive = added, negative = removed
    reference_id    BIGINT,                    -- order_id or manual adjustment id
    note            VARCHAR(500),
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_it_store FOREIGN KEY (store_id) REFERENCES stores (id),
    CONSTRAINT fk_it_sku   FOREIGN KEY (sku_id)   REFERENCES product_variants (id),
    INDEX idx_it_store_sku (store_id, sku_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
