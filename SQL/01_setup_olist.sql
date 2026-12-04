
IF DB_ID('OlistDB') IS NULL CREATE DATABASE OlistDB;
GO
USE OlistDB;
GO

/* -------------------------------------------------------- */
DROP TABLE IF EXISTS dbo.order_reviews, dbo.order_payments, dbo.order_items,
                     dbo.orders, dbo.products, dbo.sellers, dbo.customers;
GO

/* -------------------------------------------------------- */
CREATE TABLE dbo.customers (
    customer_id         CHAR(32)     NOT NULL PRIMARY KEY,
    customer_unique_id  CHAR(32)     NOT NULL,
    customer_city       NVARCHAR(100) NULL,
    customer_state      CHAR(2)      NULL
);

CREATE TABLE dbo.sellers (
    seller_id     CHAR(32)      NOT NULL PRIMARY KEY,
    seller_city   NVARCHAR(100) NULL,
    seller_state  CHAR(2)       NULL
);

CREATE TABLE dbo.products (
    product_id        CHAR(32)     NOT NULL PRIMARY KEY,
    product_weight_g  INT          NULL,
    Volume_cm3        INT          NULL,
    Category          VARCHAR(100) NULL
);

CREATE TABLE dbo.orders (
    order_id                       CHAR(32)    NOT NULL PRIMARY KEY,
    customer_id                    CHAR(32)    NOT NULL,
    order_status                   VARCHAR(20) NOT NULL,
    order_purchase_timestamp       DATE        NULL,
    order_approved_at              DATE        NULL,
    order_delivered_carrier_date   DATE        NULL,
    order_delivered_customer_date  DATE        NULL,
    order_estimated_delivery_date  DATE        NULL,
    Actual_Delivery_Days           INT         NULL,
    Delivery_Status                VARCHAR(20) NULL
);

CREATE TABLE dbo.order_items (
    order_id          CHAR(32)      NOT NULL,
    order_item_id     INT           NOT NULL,
    product_id        CHAR(32)      NOT NULL,
    seller_id         CHAR(32)      NOT NULL,
    price             DECIMAL(10,2) NOT NULL,
    freight_value     DECIMAL(10,2) NOT NULL,
    Total_Item_Value  DECIMAL(12,2) NULL,
    Freight_Ratio     FLOAT         NULL,
    CONSTRAINT PK_order_items PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE dbo.order_payments (
    order_id              CHAR(32)      NOT NULL,
    payment_sequential    INT           NOT NULL,
    payment_type          VARCHAR(20)   NULL,
    payment_installments  INT           NULL,
    payment_value         DECIMAL(12,2) NULL,
    CONSTRAINT PK_order_payments PRIMARY KEY (order_id, payment_sequential)
);


CREATE TABLE dbo.order_reviews (
    review_id     CHAR(32) NOT NULL,
    order_id      CHAR(32) NOT NULL,
    review_score  TINYINT  NULL
);
GO

/* ----------------------------------------------- */
DECLARE @path NVARCHAR(260) = N'C:\olist_clean\olist_clean\'; 
DECLARE @sql  NVARCHAR(MAX);

DECLARE @tables TABLE (tbl SYSNAME, ord INT);
INSERT @tables VALUES ('customers',1),('sellers',2),('products',3),('orders',4),
                      ('order_items',5),('order_payments',6),('order_reviews',7);

DECLARE @t SYSNAME;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT tbl FROM @tables ORDER BY ord;
OPEN c; FETCH NEXT FROM c INTO @t;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'BULK INSERT dbo.' + QUOTENAME(@t) + N'
        FROM ''' + @path + N'olist_' + @t + N'_dataset.csv''
        WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'',
              CODEPAGE = ''65001'', KEEPNULLS, TABLOCK);';
    PRINT 'Loading ' + @t + ' ...';
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM c INTO @t;
END
CLOSE c; DEALLOCATE c;
GO

/* ---------------------------------------------------------- */
ALTER TABLE dbo.orders         ADD CONSTRAINT FK_orders_customers  FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id);
ALTER TABLE dbo.order_items    ADD CONSTRAINT FK_items_orders      FOREIGN KEY (order_id)    REFERENCES dbo.orders(order_id);
ALTER TABLE dbo.order_items    ADD CONSTRAINT FK_items_products    FOREIGN KEY (product_id)  REFERENCES dbo.products(product_id);
ALTER TABLE dbo.order_items    ADD CONSTRAINT FK_items_sellers     FOREIGN KEY (seller_id)   REFERENCES dbo.sellers(seller_id);
ALTER TABLE dbo.order_payments ADD CONSTRAINT FK_pay_orders        FOREIGN KEY (order_id)    REFERENCES dbo.orders(order_id);
ALTER TABLE dbo.order_reviews  ADD CONSTRAINT FK_reviews_orders    FOREIGN KEY (order_id)    REFERENCES dbo.orders(order_id);

CREATE CLUSTERED INDEX IX_reviews_order ON dbo.order_reviews(order_id);
CREATE INDEX IX_orders_customer   ON dbo.orders(customer_id);
CREATE INDEX IX_orders_purchase   ON dbo.orders(order_purchase_timestamp);
CREATE INDEX IX_items_product     ON dbo.order_items(product_id);
CREATE INDEX IX_items_seller      ON dbo.order_items(seller_id);
CREATE INDEX IX_customers_unique  ON dbo.customers(customer_unique_id);
GO

/* -------------------------------------------------------- */
SELECT 'customers' AS tbl, COUNT(*) AS rows_loaded, 99441  AS expected FROM dbo.customers      UNION ALL
SELECT 'sellers',          COUNT(*), 3095   FROM dbo.sellers        UNION ALL
SELECT 'products',         COUNT(*), 32951  FROM dbo.products       UNION ALL
SELECT 'orders',           COUNT(*), 99441  FROM dbo.orders         UNION ALL
SELECT 'order_items',      COUNT(*), 112650 FROM dbo.order_items    UNION ALL
SELECT 'order_payments',   COUNT(*), 103886 FROM dbo.order_payments UNION ALL
SELECT 'order_reviews',    COUNT(*), 99224  FROM dbo.order_reviews;
GO
