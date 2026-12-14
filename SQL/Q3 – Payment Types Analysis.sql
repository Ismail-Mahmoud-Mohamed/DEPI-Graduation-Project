USE DEPI_Final_Project;

SELECT
    main_payment_type AS PaymentType,
    COUNT(*) AS TotalOrders,
    SUM(payment_total) AS TotalPaymentValue,
    AVG(payment_total) AS AveragePaymentValue,
    CAST(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS OrderPercentage
FROM Orders_ML
GROUP BY main_payment_type
ORDER BY TotalOrders DESC;