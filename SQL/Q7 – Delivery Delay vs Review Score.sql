USE DEPI_Final_Project;

SELECT
    CASE
        WHEN is_late_delivery = 1 THEN 'Late Delivery'
        ELSE 'On-Time Delivery'
    END AS DeliveryStatus,

    COUNT(*) AS TotalOrders,

    COUNT(CASE
        WHEN has_review = 1 THEN 1
    END) AS ReviewedOrders,

    CAST(
        AVG(CASE
            WHEN has_review = 1 THEN review_score
        END) AS DECIMAL(10,2)
    ) AS AverageReviewScore,

    CAST(
        100.0 * SUM(CASE
            WHEN has_review = 1 AND review_score <= 2 THEN 1
            ELSE 0
        END)
        / NULLIF(SUM(CASE
            WHEN has_review = 1 THEN 1
            ELSE 0
        END), 0)
        AS DECIMAL(10,2)
    ) AS LowReviewPercentage

FROM Orders_ML
GROUP BY is_late_delivery;