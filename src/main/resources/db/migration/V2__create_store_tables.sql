-- ─────────────────────────────────────────────────────────────────────────
-- V2 : Store module tables
--      stores, store_serviceable_pincodes, store_operating_hours
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE stores (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    name            VARCHAR(150)    NOT NULL,
    owner_user_id   BIGINT          NOT NULL,
    address_line1   VARCHAR(255)    NOT NULL,
    address_line2   VARCHAR(255),
    city            VARCHAR(100)    NOT NULL,
    state           VARCHAR(100)    NOT NULL,
    pincode         VARCHAR(10)     NOT NULL,
    latitude        DECIMAL(9,6),
    longitude       DECIMAL(9,6),
    phone           VARCHAR(20),
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_store_owner FOREIGN KEY (owner_user_id) REFERENCES users (id),
    INDEX idx_store_pincode (pincode),
    INDEX idx_store_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE store_serviceable_pincodes (
    id          BIGINT      NOT NULL AUTO_INCREMENT,
    store_id    BIGINT      NOT NULL,
    pincode     VARCHAR(10) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_store_pincode (store_id, pincode),
    CONSTRAINT fk_ssp_store FOREIGN KEY (store_id) REFERENCES stores (id) ON DELETE CASCADE,
    INDEX idx_ssp_pincode (pincode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE store_operating_hours (
    id          BIGINT          NOT NULL AUTO_INCREMENT,
    store_id    BIGINT          NOT NULL,
    day_of_week TINYINT         NOT NULL,  -- 1=Monday … 7=Sunday
    open_time   TIME            NOT NULL,
    close_time  TIME            NOT NULL,
    is_closed   BOOLEAN         NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_store_day (store_id, day_of_week),
    CONSTRAINT fk_soh_store FOREIGN KEY (store_id) REFERENCES stores (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
