USE DEPI_Final_Project;

WITH MonthlyRevenue AS (
    SELECT
        DATEFROMPARTS(
            YEAR(order_purchase_timestamp),
            MONTH(order_purchase_timestamp),
            1
        ) AS SalesMonth,

        SUM(items_value) AS TotalRevenue

    FROM Orders_ML
    GROUP BY
        YEAR(order_purchase_timestamp),
        MONTH(order_purchase_timestamp)
),
RevenueGrowth AS (
    SELECT
        SalesMonth,
        TotalRevenue,

        LAG(TotalRevenue) OVER (
            ORDER BY SalesMonth
        ) AS PreviousMonthRevenue

    FROM MonthlyRevenue
)
SELECT
    SalesMonth,
    CAST(TotalRevenue AS DECIMAL(18,2)) AS TotalRevenue,

    CAST(PreviousMonthRevenue AS DECIMAL(18,2))
        AS PreviousMonthRevenue,

    CAST(
        100.0 * (TotalRevenue - PreviousMonthRevenue)
        / NULLIF(PreviousMonthRevenue, 0)
        AS DECIMAL(10,2)
    ) AS MoMGrowthPercentage

FROM RevenueGrowth
ORDER BY SalesMonth;