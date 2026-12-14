USE DEPI_Final_Project;

SELECT
    YEAR(order_purchase_timestamp) AS SalesYear,
    MONTH(order_purchase_timestamp) AS SalesMonth,
    COUNT(*) AS TotalOrders,
    SUM(items_value) AS TotalRevenue,
    AVG(items_value) AS AverageOrderValue
FROM Orders_ML
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp)
ORDER BY
    SalesYear,
    SalesMonth;