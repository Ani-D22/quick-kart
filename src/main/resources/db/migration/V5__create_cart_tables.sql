-- ─────────────────────────────────────────────────────────────────────────
-- V5 : Cart module tables
--      carts, cart_items
--
-- One active cart per user (enforced by unique index on user_id + status).
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE carts (
    id          BIGINT          NOT NULL AUTO_INCREMENT,
    user_id     BIGINT          NOT NULL,
    store_id    BIGINT          NOT NULL,
    status      VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',   -- ACTIVE | CHECKED_OUT | ABANDONED
    created_at  DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at  DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_cart_user  FOREIGN KEY (user_id)  REFERENCES users (id),
    CONSTRAINT fk_cart_store FOREIGN KEY (store_id) REFERENCES stores (id),
    CONSTRAINT chk_cart_status CHECK (status IN ('ACTIVE','CHECKED_OUT','ABANDONED')),
    -- Only one ACTIVE cart per user
    INDEX idx_cart_user_status (user_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE cart_items (
    id          BIGINT          NOT NULL AUTO_INCREMENT,
    cart_id     BIGINT          NOT NULL,
    sku_id      BIGINT          NOT NULL,
    quantity    INT             NOT NULL DEFAULT 1,
    unit_price  DECIMAL(12,2)   NOT NULL,   -- price at the time of add
    created_at  DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at  DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_cart_sku (cart_id, sku_id),
    CONSTRAINT fk_ci_cart FOREIGN KEY (cart_id) REFERENCES carts (id) ON DELETE CASCADE,
    CONSTRAINT fk_ci_sku  FOREIGN KEY (sku_id)  REFERENCES product_variants (id),
    CONSTRAINT chk_ci_qty CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
