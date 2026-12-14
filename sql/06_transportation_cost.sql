-- =============================================================
-- 1. TRANSPORTATION COST BY DISTANCE AND WEIGHT CATEGORY
-- =============================================================

WITH ShipmentCategories AS (
    SELECT
        shipmentid,
        shippingrevenuersd,
        transportcostrsd,
        CASE
            WHEN distancekm <= 100 THEN 'Short Distance'
            WHEN distancekm <= 300 THEN 'Medium Distance'
            ELSE 'Long Distance'
        END AS DistanceCategory,
        CASE
            WHEN weightkg <= 5 THEN 'Light'
            WHEN weightkg <= 20 THEN 'Medium'
            ELSE 'Heavy'
        END AS WeightCategory
    FROM shipments
)

SELECT
    DistanceCategory,
    WeightCategory,
    COUNT(shipmentid) AS TotalShipments,
    SUM(shippingrevenuersd) AS TotalRevenue,
    SUM(transportcostrsd) AS TotalCost,
    SUM(shippingrevenuersd - transportcostrsd) AS TotalProfit,
    ROUND(
        AVG(transportcostrsd),
        2
    ) AS AvgTransportCost,
    ROUND(
        SUM(shippingrevenuersd - transportcostrsd) * 100.0
        / NULLIF(SUM(shippingrevenuersd), 0),
        2
    ) AS ProfitMargin
FROM ShipmentCategories
GROUP BY
    DistanceCategory,
    WeightCategory
ORDER BY DistanceCategory, WeightCategory;
