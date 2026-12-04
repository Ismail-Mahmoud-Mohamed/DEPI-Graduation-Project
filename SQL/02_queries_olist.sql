
USE OlistDB;
GO

/* -------------------------------------------------------------------------------------- */

-- 1) توزيع الأوردرات حسب الحالة
SELECT order_status, COUNT(*) AS orders,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct
FROM dbo.orders
GROUP BY order_status
ORDER BY orders DESC;

-- 2) نسبة الشحنات المتأخرة (للأوردرات اللي اتسلمت بس)
SELECT Delivery_Status, COUNT(*) AS orders,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct
FROM dbo.orders
WHERE order_status = 'delivered'
GROUP BY Delivery_Status;

-- 3) توزيع طرق الدفع وإجمالي القيمة
SELECT payment_type, COUNT(DISTINCT order_id) AS orders,
       SUM(payment_value) AS total_value,
       AVG(payment_installments * 1.0) AS avg_installments
FROM dbo.order_payments
GROUP BY payment_type
ORDER BY total_value DESC;

/* -------------------------------------------------------------------------------- */

-- 4) الإيراد الشهري وعدد الأوردرات (مع متوسط قيمة الأوردر)
SELECT YEAR(o.order_purchase_timestamp)  AS yr,
       MONTH(o.order_purchase_timestamp) AS mth,
       COUNT(DISTINCT o.order_id)        AS orders,
       SUM(i.price)                      AS revenue,
       SUM(i.price) / COUNT(DISTINCT o.order_id) AS avg_order_value
FROM dbo.orders o
JOIN dbo.order_items i ON i.order_id = o.order_id
WHERE o.order_status <> 'canceled'
GROUP BY YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp)
ORDER BY yr, mth;

-- 5) أعلى 10 كاتيجوري في الإيراد
SELECT TOP 10 p.Category,
       COUNT(*)      AS items_sold,
       SUM(i.price)  AS revenue,
       AVG(i.price)  AS avg_price
FROM dbo.order_items i
JOIN dbo.products p ON p.product_id = i.product_id
GROUP BY p.Category
ORDER BY revenue DESC;

-- 6) أكتر الولايات طلبا + متوسط وقت التوصيل ونسبة التأخير
SELECT c.customer_state,
       COUNT(*)                                   AS orders,
       AVG(o.Actual_Delivery_Days * 1.0)          AS avg_delivery_days,
       CAST(100.0 * SUM(CASE WHEN o.Delivery_Status = 'Late' THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,2))           AS late_pct
FROM dbo.orders o
JOIN dbo.customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY orders DESC;

-- 7) هل التأخير بيأثر على تقييم العميل؟
SELECT o.Delivery_Status,
       COUNT(*)                          AS reviews,
       AVG(r.review_score * 1.0)         AS avg_score
FROM dbo.orders o
JOIN dbo.order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY o.Delivery_Status;

/* ----------------------------------------------------------------------------------------- */

-- 8) أفضل 3 بايعين في كل ولاية حسب الإيراد
WITH seller_rev AS (
    SELECT s.seller_state, s.seller_id, SUM(i.price) AS revenue
    FROM dbo.order_items i
    JOIN dbo.sellers s ON s.seller_id = i.seller_id
    GROUP BY s.seller_state, s.seller_id
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY seller_state ORDER BY revenue DESC) AS rnk
    FROM seller_rev
)
SELECT seller_state, seller_id, revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY seller_state, rnk;

-- 9) نمو الإيراد شهر بشهر (MoM %) + إجمالي تراكمي
WITH monthly AS (
    SELECT DATEFROMPARTS(YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp), 1) AS month_start,
           SUM(i.price) AS revenue
    FROM dbo.orders o
    JOIN dbo.order_items i ON i.order_id = o.order_id
    WHERE o.order_status <> 'canceled'
    GROUP BY DATEFROMPARTS(YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp), 1)
)
SELECT month_start, revenue,
       LAG(revenue) OVER (ORDER BY month_start) AS prev_month,
       CAST(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month_start))
            / NULLIF(LAG(revenue) OVER (ORDER BY month_start), 0) AS DECIMAL(18,2)) AS mom_growth_pct,
       SUM(revenue) OVER (ORDER BY month_start ROWS UNBOUNDED PRECEDING) AS running_total
FROM monthly
ORDER BY month_start;

-- 10) العملاء المتكررين: customer_unique_id هو العميل الحقيقي (customer_id بيتغير مع كل أوردر)
WITH per_customer AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
    FROM dbo.customers c
    JOIN dbo.orders o ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
)
SELECT CASE WHEN orders = 1 THEN '1 order'
            WHEN orders = 2 THEN '2 orders'
            ELSE '3+ orders' END AS segment,
       COUNT(*) AS customers,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct
FROM per_customer
GROUP BY CASE WHEN orders = 1 THEN '1 order'
              WHEN orders = 2 THEN '2 orders'
              ELSE '3+ orders' END;

-- 11) تصنيف الكاتيجوري حسب الإيراد التراكمي (تحليل Pareto 80/20)
WITH cat AS (
    SELECT p.Category, SUM(i.price) AS revenue
    FROM dbo.order_items i
    JOIN dbo.products p ON p.product_id = i.product_id
    GROUP BY p.Category
)
SELECT Category, revenue,
       CAST(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC ROWS UNBOUNDED PRECEDING)
            / SUM(revenue) OVER () AS DECIMAL(5,2)) AS cumulative_pct
FROM cat
ORDER BY revenue DESC;

-- 12) نسبة الشحن من سعر المنتج حسب الكاتيجوري (مين غالي في الشحن؟)
SELECT TOP 10 p.Category,
       AVG(i.Freight_Ratio)                          AS avg_freight_ratio,
       AVG(i.freight_value)                          AS avg_freight,
       AVG(p.product_weight_g * 1.0)                 AS avg_weight_g
FROM dbo.order_items i
JOIN dbo.products p ON p.product_id = i.product_id
GROUP BY p.Category
HAVING COUNT(*) >= 100
ORDER BY avg_freight_ratio DESC;
