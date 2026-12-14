USE DEPI_Final_Project;

SELECT
    CASE
        WHEN is_repeat_customer = 1
            THEN 'Repeat Customers'
        ELSE 'One-Time Customers'
    END AS CustomerType,

    COUNT(*) AS TotalCustomers,

    CAST(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS CustomerPercentage,

    CAST(
        SUM(total_spent) AS DECIMAL(18,2)
    ) AS TotalSpending,

    CAST(
        AVG(total_spent) AS DECIMAL(18,2)
    ) AS AverageSpending,

    CAST(
        AVG(CAST(n_orders AS FLOAT)) AS DECIMAL(10,2)
    ) AS AverageOrders

FROM Customers_RFM
GROUP BY is_repeat_customer
ORDER BY is_repeat_customer;