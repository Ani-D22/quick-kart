-- ─────────────────────────────────────────────────────────────────────────
-- V7 : Payment module tables
--      payments, payment_transactions, refunds
--
-- Rules:
--   • A payment is a separate entity from an order.
--   • An order can have multiple payment attempts (first may fail).
--   • Never call the payment gateway while holding an open DB transaction.
--   • Use provider-side idempotency keys; treat webhook as authoritative.
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE payments (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,
    order_id            BIGINT          NOT NULL,
    provider            VARCHAR(50)     NOT NULL DEFAULT 'SIMULATED',  -- SIMULATED | RAZORPAY | STRIPE …
    provider_payment_id VARCHAR(255),                                  -- gateway's payment ID
    amount              DECIMAL(12,2)   NOT NULL,
    currency            VARCHAR(5)      NOT NULL DEFAULT 'INR',
    status              VARCHAR(20)     NOT NULL DEFAULT 'INITIATED',  -- INITIATED|PENDING|SUCCESS|FAILED
    payment_method      VARCHAR(50),                                   -- UPI | CARD | COD …
    idempotency_key     VARCHAR(100)    NOT NULL,
    created_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_payment_idempotency (idempotency_key),
    CONSTRAINT fk_pay_order FOREIGN KEY (order_id) REFERENCES orders (id),
    CONSTRAINT chk_pay_status CHECK (status IN ('INITIATED','PENDING','SUCCESS','FAILED')),
    INDEX idx_pay_order  (order_id),
    INDEX idx_pay_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Individual gateway interactions (initiation, verification, retries)
CREATE TABLE payment_transactions (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    payment_id      BIGINT          NOT NULL,
    type            VARCHAR(30)     NOT NULL,    -- INITIATION | VERIFICATION | WEBHOOK | REFUND
    gateway_ref     VARCHAR(255),
    request_body    JSON,
    response_body   JSON,
    status          VARCHAR(20)     NOT NULL,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_pt_payment FOREIGN KEY (payment_id) REFERENCES payments (id),
    INDEX idx_pt_payment (payment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE refunds (
    id                  BIGINT          NOT NULL AUTO_INCREMENT,
    payment_id          BIGINT          NOT NULL,
    order_id            BIGINT          NOT NULL,
    amount              DECIMAL(12,2)   NOT NULL,
    reason              VARCHAR(500),
    provider_refund_id  VARCHAR(255),
    status              VARCHAR(20)     NOT NULL DEFAULT 'PENDING',  -- PENDING|SUCCESS|FAILED
    created_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_ref_payment FOREIGN KEY (payment_id) REFERENCES payments (id),
    CONSTRAINT fk_ref_order   FOREIGN KEY (order_id)   REFERENCES orders (id),
    CONSTRAINT chk_ref_status CHECK (status IN ('PENDING','SUCCESS','FAILED')),
    INDEX idx_ref_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
