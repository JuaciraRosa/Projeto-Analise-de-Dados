-- Projeto de Análise de Dados - UC10811
-- Fase 1: Conceção do modelo de dados
-- SGBD: SQLite


PRAGMA foreign_keys = ON;

-- =========================
-- 1. MODELO OPERACIONAL
-- =========================

CREATE TABLE IF NOT EXISTS customers (
    customer_id TEXT PRIMARY KEY,
    customer_unique_id TEXT NOT NULL,
    customer_zip_code_prefix INTEGER,
    customer_city TEXT,
    customer_state TEXT
);

CREATE TABLE IF NOT EXISTS sellers (
    seller_id TEXT PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city TEXT,
    seller_state TEXT
);

CREATE TABLE IF NOT EXISTS products (
    product_id TEXT PRIMARY KEY,
    product_category_name TEXT,
    product_weight_g REAL
);

CREATE TABLE IF NOT EXISTS category_translation (
    product_category_name TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

CREATE TABLE IF NOT EXISTS orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id TEXT NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id TEXT NOT NULL,
    seller_id TEXT NOT NULL,
    shipping_limit_date TEXT,
    price REAL NOT NULL,
    freight_value REAL,
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);

CREATE TABLE IF NOT EXISTS order_payments (
    order_id TEXT NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value REAL NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE IF NOT EXISTS order_reviews (
    review_id TEXT PRIMARY KEY,
    order_id TEXT NOT NULL,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_items_product ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_items_seller ON order_items(seller_id);
CREATE INDEX IF NOT EXISTS idx_payments_order ON order_payments(order_id);
CREATE INDEX IF NOT EXISTS idx_reviews_order ON order_reviews(order_id);

-- =========================
-- 2. DIMENSÕES DO MODELO ESTRELA
-- =========================

CREATE TABLE IF NOT EXISTS DimCliente (
    cliente_key INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id TEXT UNIQUE,
    customer_unique_id TEXT,
    codigo_postal INTEGER,
    cidade TEXT,
    regiao TEXT
);

CREATE TABLE IF NOT EXISTS DimProduto (
    produto_key INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id TEXT UNIQUE,
    categoria_original TEXT,
    categoria_ingles TEXT,
    peso_g REAL
);

CREATE TABLE IF NOT EXISTS DimVendedor (
    vendedor_key INTEGER PRIMARY KEY AUTOINCREMENT,
    seller_id TEXT UNIQUE,
    codigo_postal INTEGER,
    cidade TEXT,
    regiao TEXT
);

CREATE TABLE IF NOT EXISTS DimTempo (
    tempo_key INTEGER PRIMARY KEY,
    data_completa TEXT NOT NULL,
    ano INTEGER,
    trimestre INTEGER,
    mes INTEGER,
    dia INTEGER,
    dia_semana INTEGER
);

CREATE TABLE IF NOT EXISTS DimPagamento (
    pagamento_key INTEGER PRIMARY KEY AUTOINCREMENT,
    tipo_pagamento TEXT UNIQUE
);

-- FactEncomendas: uma linha por artigo (order item) de cada encomenda.
CREATE TABLE IF NOT EXISTS FactEncomendas (
    encomenda_item_key INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id TEXT NOT NULL,
    order_item_id INTEGER NOT NULL,
    cliente_key INTEGER,
    produto_key INTEGER,
    vendedor_key INTEGER,
    tempo_key INTEGER,
    preco REAL NOT NULL,
    portes REAL,
    quantidade INTEGER NOT NULL DEFAULT 1,
    FOREIGN KEY (cliente_key) REFERENCES DimCliente(cliente_key),
    FOREIGN KEY (produto_key) REFERENCES DimProduto(produto_key),
    FOREIGN KEY (vendedor_key) REFERENCES DimVendedor(vendedor_key),
    FOREIGN KEY (tempo_key) REFERENCES DimTempo(tempo_key),
    UNIQUE(order_id, order_item_id)
);

-- FactPagamentos: uma linha por registo/sequência de pagamento.
CREATE TABLE IF NOT EXISTS FactPagamentos (
    pagamento_fact_key INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id TEXT NOT NULL,
    pagamento_sequencial INTEGER NOT NULL,
    cliente_key INTEGER,
    tempo_key INTEGER,
    pagamento_key INTEGER,
    prestacoes INTEGER,
    valor_pagamento REAL NOT NULL,
    FOREIGN KEY (cliente_key) REFERENCES DimCliente(cliente_key),
    FOREIGN KEY (tempo_key) REFERENCES DimTempo(tempo_key),
    FOREIGN KEY (pagamento_key) REFERENCES DimPagamento(pagamento_key),
    UNIQUE(order_id, pagamento_sequencial)
);

-- FactAvaliacoes: uma linha por avaliação recebida.
CREATE TABLE IF NOT EXISTS FactAvaliacoes (
    avaliacao_key INTEGER PRIMARY KEY AUTOINCREMENT,
    review_id TEXT UNIQUE,
    order_id TEXT NOT NULL,
    cliente_key INTEGER,
    tempo_key INTEGER,
    pontuacao INTEGER,
    FOREIGN KEY (cliente_key) REFERENCES DimCliente(cliente_key),
    FOREIGN KEY (tempo_key) REFERENCES DimTempo(tempo_key)
);
