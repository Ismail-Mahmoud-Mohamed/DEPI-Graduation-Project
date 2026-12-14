USE DEPI_Final_Project;

SELECT
    primary_seller_state AS SellerState,
    COUNT(*) AS TotalOrders,
    SUM(items_value) AS TotalRevenue,
    AVG(items_value) AS AverageOrderValue,
    COUNT(DISTINCT customer_unique_id) AS UniqueCustomers
FROM Orders_ML
GROUP BY primary_seller_state
ORDER BY TotalRevenue DESC;