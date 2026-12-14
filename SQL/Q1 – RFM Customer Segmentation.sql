USE DEPI_Final_Project;

SELECT
    COUNT(*) AS TotalCustomers,
    SUM(total_spent) AS TotalRevenue,
    AVG(total_spent) AS AvgCustomerSpending,
    AVG(recency_days) AS AvgRecencyDays,
    AVG(n_orders) AS AvgOrdersPerCustomer,
    AVG(avg_review_score) AS AvgReviewScore
FROM Customers_RFM;



USE DEPI_Final_Project;

SELECT
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Customers_RFM'
  AND (
      COLUMN_NAME LIKE '%segment%'
      OR COLUMN_NAME LIKE '%score%'
      OR COLUMN_NAME LIKE '%cluster%'
  );


  USE DEPI_Final_Project;

SELECT TOP 10
    customer_unique_id,
    n_orders,
    recency_days,
    total_spent,
    avg_order_value
FROM Customers_RFM
ORDER BY total_spent DESC;


USE DEPI_Final_Project;

WITH RFM_Scores AS (
    SELECT
        customer_unique_id,
        n_orders,
        recency_days,
        total_spent,

        NTILE(5) OVER (
            ORDER BY recency_days DESC
        ) AS R_Score,

        NTILE(5) OVER (
            ORDER BY n_orders ASC
        ) AS F_Score,

        NTILE(5) OVER (
            ORDER BY total_spent ASC
        ) AS M_Score

    FROM Customers_RFM
),
CustomerSegments AS (
    SELECT *,
        CASE
            WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4
                THEN 'Champions'

            WHEN F_Score >= 4 AND M_Score >= 3
                THEN 'Loyal Customers'

            WHEN R_Score >= 4 AND F_Score <= 2
                THEN 'Recent Customers'

            WHEN R_Score <= 2 AND F_Score >= 3
                THEN 'At Risk'

            WHEN R_Score <= 2 AND F_Score <= 2
                THEN 'Hibernating'

            ELSE 'Potential Customers'
        END AS CustomerSegment
    FROM RFM_Scores
)
SELECT
    CustomerSegment,
    COUNT(*) AS TotalCustomers,
    SUM(total_spent) AS TotalSpending,
    AVG(total_spent) AS AverageSpending,
    AVG(n_orders) AS AverageOrders
FROM CustomerSegments
GROUP BY CustomerSegment
ORDER BY TotalSpending DESC;


USE DEPI_Final_Project;

SELECT
    n_orders AS NumberOfOrders,
    COUNT(*) AS TotalCustomers,
    CAST(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS CustomerPercentage
FROM Customers_RFM
GROUP BY n_orders
ORDER BY n_orders;