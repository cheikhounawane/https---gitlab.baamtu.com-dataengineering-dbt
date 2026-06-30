-- ============================================================
-- INIT DATABASE — Schémas et tables sources (raw_data)
-- Simule les données brutes chargées par un outil EL (Fivetran)
-- ============================================================

-- Schémas
CREATE SCHEMA IF NOT EXISTS raw_data;
CREATE SCHEMA IF NOT EXISTS dbt_staging;
CREATE SCHEMA IF NOT EXISTS dbt_intermediate;
CREATE SCHEMA IF NOT EXISTS dbt_marts;
CREATE SCHEMA IF NOT EXISTS dbt_snapshots;
CREATE SCHEMA IF NOT EXISTS dbt_seeds;
CREATE SCHEMA IF NOT EXISTS dbt_test_failures;

-- Permissions
GRANT ALL PRIVILEGES ON DATABASE ecommerce TO dbt_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA raw_data TO dbt_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA raw_data TO dbt_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA raw_data GRANT ALL ON TABLES TO dbt_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA raw_data GRANT ALL ON SEQUENCES TO dbt_user;

-- ============================================================
-- TABLE : customers
-- ============================================================
CREATE TABLE IF NOT EXISTS raw_data.customers (
    id              SERIAL PRIMARY KEY,
    email           VARCHAR(255) NOT NULL,
    first_name      VARCHAR(100),
    last_name       VARCHAR(100),
    phone           VARCHAR(50),
    city            VARCHAR(100),
    country_code    CHAR(2),
    segment         VARCHAR(50),      -- 'B2C', 'B2B', 'VIP'
    registered_at   TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT NOW(),
    deleted_at      TIMESTAMP,
    _loaded_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- TABLE : products
-- ============================================================
CREATE TABLE IF NOT EXISTS raw_data.products (
    id              SERIAL PRIMARY KEY,
    sku             VARCHAR(100) UNIQUE NOT NULL,
    name            VARCHAR(255),
    category        VARCHAR(100),
    subcategory     VARCHAR(100),
    brand           VARCHAR(100),
    unit_cost       NUMERIC(10,2),
    unit_price      NUMERIC(10,2),
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT NOW(),
    updated_at      TIMESTAMP DEFAULT NOW(),
    _loaded_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- TABLE : orders
-- ============================================================
CREATE TABLE IF NOT EXISTS raw_data.orders (
    id              SERIAL PRIMARY KEY,
    customer_id     INTEGER REFERENCES raw_data.customers(id),
    status          VARCHAR(50),      -- 'pending','processing','completed','cancelled','refunded'
    channel         VARCHAR(50),      -- 'web','mobile','retail','marketplace','partner'
    coupon_code     VARCHAR(100),
    discount_amount NUMERIC(10,2) DEFAULT 0,
    shipping_cost   NUMERIC(10,2) DEFAULT 0,
    subtotal        NUMERIC(10,2),
    total_amount    NUMERIC(10,2),
    currency        CHAR(3) DEFAULT 'EUR',
    created_at      TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT NOW(),
    shipped_at      TIMESTAMP,
    delivered_at    TIMESTAMP,
    _loaded_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- TABLE : order_items
-- ============================================================
CREATE TABLE IF NOT EXISTS raw_data.order_items (
    id              SERIAL PRIMARY KEY,
    order_id        INTEGER REFERENCES raw_data.orders(id),
    product_id      INTEGER REFERENCES raw_data.products(id),
    quantity        INTEGER,
    unit_price      NUMERIC(10,2),
    total_price     NUMERIC(10,2),
    discount        NUMERIC(10,2) DEFAULT 0,
    created_at      TIMESTAMP DEFAULT NOW(),
    _loaded_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- TABLE : payments
-- ============================================================
CREATE TABLE IF NOT EXISTS raw_data.payments (
    id              SERIAL PRIMARY KEY,
    order_id        INTEGER REFERENCES raw_data.orders(id),
    method          VARCHAR(50),      -- 'card','paypal','bank_transfer','crypto'
    provider        VARCHAR(50),      -- 'stripe','paypal','lydia'
    status          VARCHAR(50),      -- 'pending','succeeded','failed','refunded'
    amount          NUMERIC(10,2),
    currency        CHAR(3) DEFAULT 'EUR',
    transaction_ref VARCHAR(255),
    paid_at         TIMESTAMP,
    created_at      TIMESTAMP DEFAULT NOW(),
    _loaded_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- TABLE : sessions (comportement web)
-- ============================================================
CREATE TABLE IF NOT EXISTS raw_data.sessions (
    id              SERIAL PRIMARY KEY,
    session_id      VARCHAR(255) UNIQUE,
    customer_id     INTEGER REFERENCES raw_data.customers(id),
    source          VARCHAR(100),     -- 'google_organic','google_cpc','facebook','direct'
    medium          VARCHAR(100),
    campaign        VARCHAR(255),
    device_type     VARCHAR(50),      -- 'desktop','mobile','tablet'
    country_code    CHAR(2),
    pages_viewed    INTEGER DEFAULT 1,
    duration_seconds INTEGER,
    converted       BOOLEAN DEFAULT FALSE,
    started_at      TIMESTAMP,
    ended_at        TIMESTAMP,
    _loaded_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- INDEX pour les performances
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON raw_data.orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON raw_data.orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_status ON raw_data.orders(status);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON raw_data.order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON raw_data.order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_payments_order_id ON raw_data.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_sessions_customer_id ON raw_data.sessions(customer_id);
CREATE INDEX IF NOT EXISTS idx_sessions_started_at ON raw_data.sessions(started_at);

-- ============================================================
-- Vue utilitaire pour Superset (lecture directe des marts)
-- ============================================================
GRANT USAGE ON SCHEMA dbt_marts TO dbt_user;
GRANT USAGE ON SCHEMA dbt_staging TO dbt_user;
GRANT SELECT ON ALL TABLES IN SCHEMA dbt_marts TO dbt_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA dbt_marts GRANT SELECT ON TABLES TO dbt_user;
