-- ─────────────────────────────────────────────────────────────────────────
-- V9 : Infrastructure / Messaging tables
--      outbox_events, processed_events, idempotency_records, notifications
--
-- Transactional Outbox pattern:
--   • outbox_events is written in the SAME transaction as the business operation.
--   • A background publisher polls PENDING events and publishes to RabbitMQ.
--   • processed_events prevents duplicate processing by consumers.
--   • idempotency_records enforces once-only execution at the API level.
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE outbox_events (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    aggregate_type  VARCHAR(100)    NOT NULL,   -- e.g. 'Order', 'Payment'
    aggregate_id    BIGINT          NOT NULL,
    event_type      VARCHAR(100)    NOT NULL,   -- e.g. 'order.created', 'payment.success'
    payload         JSON            NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'PENDING',  -- PENDING|PUBLISHED|FAILED
    retry_count     INT             NOT NULL DEFAULT 0,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    published_at    DATETIME(6),
    PRIMARY KEY (id),
    CONSTRAINT chk_oe_status CHECK (status IN ('PENDING','PUBLISHED','FAILED')),
    INDEX idx_oe_status_created (status, created_at)   -- for publisher polling
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- One row per (consumer_group, event_id) — prevents duplicate message processing
CREATE TABLE processed_events (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    event_id        VARCHAR(255)    NOT NULL,   -- RabbitMQ message ID or outbox event ID
    consumer_group  VARCHAR(100)    NOT NULL,   -- e.g. 'notification-consumer'
    processed_at    DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_pe_event_consumer (event_id, consumer_group)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- API-level idempotency (checkout, payment initiation)
CREATE TABLE idempotency_records (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    idempotency_key VARCHAR(100)    NOT NULL,
    request_hash    VARCHAR(64),                -- SHA-256 of request body for validation
    response_body   JSON,
    status_code     INT,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    expires_at      DATETIME(6)     NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_idem_key (idempotency_key),
    INDEX idx_idem_expires (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Notification module table
CREATE TABLE notifications (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    user_id         BIGINT          NOT NULL,
    type            VARCHAR(30)     NOT NULL,   -- EMAIL | SMS | PUSH
    channel         VARCHAR(50),                -- provider used
    subject         VARCHAR(255),
    body            TEXT,
    status          VARCHAR(20)     NOT NULL DEFAULT 'PENDING',  -- PENDING|SENT|FAILED
    reference_id    BIGINT,                     -- order_id or delivery_id
    reference_type  VARCHAR(50),
    sent_at         DATETIME(6),
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users (id),
    CONSTRAINT chk_notif_status CHECK (status IN ('PENDING','SENT','FAILED')),
    INDEX idx_notif_user   (user_id),
    INDEX idx_notif_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
