WITH CustomerInfo AS (
    SELECT
        customerID,
        MAX(OrderDate) AS LastShipment,
        CURRENT_DATE - MAX(OrderDate) AS Recency,
        COUNT(shipmentID) AS Frequency,
        SUM(shippingrevenuersd) AS Monetary
    FROM shipments
    GROUP BY customerID
),

RFMScore AS (
    SELECT
        customerID,
        LastShipment,
        Recency,
        Frequency,
        Monetary,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM CustomerInfo
)

SELECT
    customerID,
    LastShipment,
    Recency,
    Frequency,
    Monetary,
    CONCAT(R_Score, F_Score, M_Score) AS RFM_Code,
	CASE
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4
            THEN 'Champions'
        WHEN F_Score >= 4 AND M_Score >= 3
            THEN 'Loyal Customers'
        WHEN R_Score >= 4 AND F_Score BETWEEN 2 AND 3 AND M_Score >= 2
            THEN 'Potential Loyalists'
        WHEN R_Score >= 4 AND F_Score = 1
            THEN 'Recent Customers'
        WHEN R_Score <= 2 AND F_Score >= 4 AND M_Score >= 4
            THEN 'Cant Lose Them'
        WHEN R_Score <= 2 AND (F_Score >= 3 OR M_Score >= 3)
            THEN 'At Risk'
        WHEN R_Score = 1 AND F_Score = 1 AND M_Score = 1
            THEN 'Lost'
        WHEN R_Score <= 2 AND F_Score <= 2 AND M_Score <= 2
            THEN 'Hibernating'
        ELSE 'Need Attention'
    END AS CustomerSegment
FROM RFMScore
ORDER BY rfm_code;
