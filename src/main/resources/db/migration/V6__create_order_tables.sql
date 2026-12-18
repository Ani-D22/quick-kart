-- ─────────────────────────────────────────────────────────────────────────
-- V6 : Order module tables
--      orders, order_items, order_status_history
--
-- Rules:
--   • DECIMAL(12,2) for all monetary columns — never FLOAT/DOUBLE
--   • address_snapshot stored as JSON (point-in-time snapshot of delivery address)
--   • idempotency_key prevents duplicate checkout submissions
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE orders (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,
    order_number        VARCHAR(30)     NOT NULL,           -- human-readable, e.g. ORD-20261130-00001
    user_id             BIGINT          NOT NULL,
    store_id            BIGINT          NOT NULL,
    status              VARCHAR(30)     NOT NULL DEFAULT 'PENDING_PAYMENT',
    subtotal            DECIMAL(12,2)   NOT NULL,
    delivery_fee        DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    discount_amount     DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    total_amount        DECIMAL(12,2)   NOT NULL,
    address_snapshot    JSON            NOT NULL,           -- snapshot at time of order
    idempotency_key     VARCHAR(100)    NOT NULL,
    created_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_order_number      (order_number),
    UNIQUE KEY uq_order_idempotency (idempotency_key),
    CONSTRAINT fk_ord_user  FOREIGN KEY (user_id)  REFERENCES users (id),
    CONSTRAINT fk_ord_store FOREIGN KEY (store_id) REFERENCES stores (id),
    CONSTRAINT chk_ord_status CHECK (status IN (
        'PENDING_PAYMENT','CONFIRMED','PREPARING','OUT_FOR_DELIVERY',
        'DELIVERED','CANCELLED','PAYMENT_FAILED','REFUNDED'
    )),
    INDEX idx_ord_user   (user_id),
    INDEX idx_ord_store  (store_id),
    INDEX idx_ord_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE order_items (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    order_id        BIGINT          NOT NULL,
    sku_id          BIGINT          NOT NULL,
    -- Snapshots so order history is never affected by catalogue changes
    product_name    VARCHAR(255)    NOT NULL,
    sku_code        VARCHAR(100)    NOT NULL,
    unit_price      DECIMAL(12,2)   NOT NULL,
    quantity        INT             NOT NULL,
    total_price     DECIMAL(12,2)   NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
    INDEX idx_oi_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE order_status_history (
    id          BIGINT          NOT NULL AUTO_INCREMENT,
    order_id    BIGINT          NOT NULL,
    from_status VARCHAR(30),
    to_status   VARCHAR(30)     NOT NULL,
    note        VARCHAR(500),
    created_at  DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_osh_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
    INDEX idx_osh_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
