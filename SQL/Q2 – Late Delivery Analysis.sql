USE DEPI_Final_Project;

SELECT
    COUNT(*) AS TotalOrders,

    SUM(CASE
        WHEN is_late_delivery = 1 THEN 1
        ELSE 0
    END) AS LateOrders,

    SUM(CASE
        WHEN is_late_delivery = 0 THEN 1
        ELSE 0
    END) AS OnTimeOrders,

    CAST(
        100.0 * SUM(CASE
            WHEN is_late_delivery = 1 THEN 1
            ELSE 0
        END) / COUNT(*) AS DECIMAL(10,2)
    ) AS LateDeliveryPercentage,

    CAST(
        AVG(CASE
            WHEN is_late_delivery = 1 THEN delay_days
        END) AS DECIMAL(10,2)
    ) AS AverageDelayDays

FROM Orders_ML;