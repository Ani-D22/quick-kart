-- ─────────────────────────────────────────────────────────────────────────
-- V8 : Delivery module tables
--      delivery_partners, deliveries, delivery_tracking
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE delivery_partners (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    user_id         BIGINT          NOT NULL,   -- references users (has ROLE_DELIVERY_PARTNER)
    name            VARCHAR(100)    NOT NULL,
    phone           VARCHAR(20)     NOT NULL,
    vehicle_type    VARCHAR(50),                -- BIKE | SCOOTER | CYCLE …
    is_available    BOOLEAN         NOT NULL DEFAULT FALSE,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_dp_user (user_id),
    CONSTRAINT fk_dp_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE deliveries (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,
    order_id            BIGINT          NOT NULL,
    partner_id          BIGINT,
    status              VARCHAR(30)     NOT NULL DEFAULT 'PENDING',
    -- PENDING | ASSIGNED | PICKED_UP | OUT_FOR_DELIVERY | DELIVERED | FAILED
    pickup_address      JSON            NOT NULL,   -- store address snapshot
    delivery_address    JSON            NOT NULL,   -- customer address snapshot
    assigned_at         DATETIME(6),
    picked_up_at        DATETIME(6),
    delivered_at        DATETIME(6),
    created_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_del_order (order_id),
    CONSTRAINT fk_del_order   FOREIGN KEY (order_id)   REFERENCES orders (id),
    CONSTRAINT fk_del_partner FOREIGN KEY (partner_id) REFERENCES delivery_partners (id),
    CONSTRAINT chk_del_status CHECK (status IN (
        'PENDING','ASSIGNED','PICKED_UP','OUT_FOR_DELIVERY','DELIVERED','FAILED'
    )),
    INDEX idx_del_partner (partner_id),
    INDEX idx_del_status  (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE delivery_tracking (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    delivery_id     BIGINT          NOT NULL,
    latitude        DECIMAL(9,6),
    longitude       DECIMAL(9,6),
    status_note     VARCHAR(255),
    recorded_at     DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_dt_delivery FOREIGN KEY (delivery_id) REFERENCES deliveries (id) ON DELETE CASCADE,
    INDEX idx_dt_delivery (delivery_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
