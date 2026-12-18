-- ─────────────────────────────────────────────────────────────────────────
-- V3 : Catalogue module tables
--      categories, brands, products, product_variants,
--      product_images, product_store_listings
-- ─────────────────────────────────────────────────────────────────────────

CREATE TABLE categories (
    id          BIGINT          NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100)    NOT NULL,
    slug        VARCHAR(120)    NOT NULL,
    parent_id   BIGINT,                     -- self-referencing for sub-categories
    is_active   BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at  DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_category_slug (slug),
    CONSTRAINT fk_cat_parent FOREIGN KEY (parent_id) REFERENCES categories (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE brands (
    id          BIGINT          NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100)    NOT NULL,
    slug        VARCHAR(120)    NOT NULL,
    is_active   BOOLEAN         NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_brand_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE products (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    name            VARCHAR(255)    NOT NULL,
    slug            VARCHAR(300)    NOT NULL,
    description     TEXT,
    category_id     BIGINT          NOT NULL,
    brand_id        BIGINT,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_product_slug (slug),
    CONSTRAINT fk_prod_category FOREIGN KEY (category_id) REFERENCES categories (id),
    CONSTRAINT fk_prod_brand FOREIGN KEY (brand_id) REFERENCES brands (id),
    INDEX idx_prod_category (category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- A product_variant is the purchasable SKU (e.g. "500g", "1L")
CREATE TABLE product_variants (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    product_id      BIGINT          NOT NULL,
    sku_code        VARCHAR(100)    NOT NULL,
    name            VARCHAR(255)    NOT NULL,   -- e.g. "Amul Butter 500g"
    weight_grams    INT,
    unit_label      VARCHAR(50),                -- e.g. "500g", "1 litre"
    mrp             DECIMAL(12,2)   NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_sku_code (sku_code),
    CONSTRAINT fk_pv_product FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE,
    INDEX idx_pv_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE product_images (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    product_id      BIGINT          NOT NULL,
    image_url       VARCHAR(1000)   NOT NULL,
    display_order   INT             NOT NULL DEFAULT 0,
    is_primary      BOOLEAN         NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id),
    CONSTRAINT fk_pi_product FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE,
    INDEX idx_pi_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Links a SKU to a specific store with its selling price
CREATE TABLE product_store_listings (
    id              BIGINT          NOT NULL AUTO_INCREMENT,
    store_id        BIGINT          NOT NULL,
    variant_id      BIGINT          NOT NULL,   -- references product_variants
    selling_price   DECIMAL(12,2)   NOT NULL,
    is_available    BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)     NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_store_variant (store_id, variant_id),
    CONSTRAINT fk_psl_store   FOREIGN KEY (store_id)   REFERENCES stores (id),
    CONSTRAINT fk_psl_variant FOREIGN KEY (variant_id) REFERENCES product_variants (id),
    INDEX idx_psl_store (store_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
