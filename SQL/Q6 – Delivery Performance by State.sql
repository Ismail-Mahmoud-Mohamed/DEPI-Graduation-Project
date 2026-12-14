USE DEPI_Final_Project;

SELECT
    customer_state AS CustomerState,
    COUNT(*) AS TotalOrders,

    SUM(CASE
        WHEN is_late_delivery = 1 THEN 1
        ELSE 0
    END) AS LateOrders,

    CAST(
        100.0 * SUM(CASE
            WHEN is_late_delivery = 1 THEN 1
            ELSE 0
        END) / COUNT(*) AS DECIMAL(10,2)
    ) AS LateDeliveryPercentage,

    CAST(
        AVG(delivery_days) AS DECIMAL(10,2)
    ) AS AverageDeliveryDays

FROM Orders_ML
GROUP BY customer_state
HAVING COUNT(*) >= 100
ORDER BY LateDeliveryPercentage DESC;