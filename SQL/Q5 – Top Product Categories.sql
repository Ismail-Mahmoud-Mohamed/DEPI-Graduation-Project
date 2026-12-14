USE DEPI_Final_Project;

SELECT TOP 10
    category AS ProductCategory,
    COUNT(*) AS TotalOrders,
    SUM(n_items) AS TotalItemsSold,
    SUM(items_value) AS TotalRevenue,
    AVG(items_value) AS AverageRevenuePerOrder
FROM Orders_ML
GROUP BY category
ORDER BY TotalRevenue DESC;