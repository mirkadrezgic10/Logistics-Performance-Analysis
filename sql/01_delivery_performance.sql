-- =========================================
-- 1. DELIVERY PERFORMANCE BY SERVICE 
-- =========================================

WITH ShipmentData AS (
    SELECT
        s.shipmentid,
        ser.servicename,
        ser.sla_days,
        s.deliverydate - s.pickupdate AS DeliveryDays,

        CASE
            WHEN s.deliverystatus = 'Delivered' THEN 1
            ELSE 0
        END AS IsDelivered,

        CASE
            WHEN s.deliverystatus = 'Delivered'
             AND s.deliverydate - s.pickupdate <= ser.sla_days
            THEN 1
            ELSE 0
        END AS IsOnTime

    FROM shipments s
    JOIN services ser
        ON s.serviceid = ser.serviceid
),

ServicePerformance AS (
    SELECT
        servicename,
        sla_days,
        COUNT(shipmentid) AS TotalShipments,
        SUM(IsDelivered) AS DeliveredShipments,
        SUM(IsOnTime) AS OnTimeShipments,

        AVG(
            CASE
                WHEN IsDelivered = 1 THEN DeliveryDays
            END
        ) AS AvgDeliveryDays

    FROM ShipmentData
    GROUP BY servicename, sla_days
)

SELECT
    servicename,
    TotalShipments,
    DeliveredShipments,

    ROUND(
        DeliveredShipments * 100.0 / TotalShipments,
        2
    ) AS DeliveryRate,

    ROUND(AvgDeliveryDays, 2) AS AvgDeliveryDays,
    sla_days AS SLADays,
    OnTimeShipments,

    ROUND(
        OnTimeShipments * 100.0 /
        NULLIF(DeliveredShipments, 0),
        2
    ) AS OnTimeRate

FROM ServicePerformance
ORDER BY OnTimeRate DESC;

-- =========================================
-- 1. DELIVERY ATTEMPTS ANALYSIS
-- =========================================

SELECT
    s.deliveryattempts,
    COUNT(s.shipmentid) AS TotalShipments,
    SUM(s.shippingrevenuersd) AS TotalRevenue,
    SUM(s.transportcostrsd) AS TotalCost,
    ROUND(
        AVG(s.deliverydate - s.pickupdate),
        2
    ) AS AvgDeliveryDays,

    ROUND(
        AVG(
            CASE
                WHEN s.deliverydate - s.pickupdate > ser.sla_days
                THEN (s.deliverydate - s.pickupdate) - ser.sla_days
            END
        ),
        2
    ) AS AvgDelayDays

FROM shipments s
JOIN services ser
    ON s.serviceid = ser.serviceid

GROUP BY s.deliveryattempts
ORDER BY s.deliveryattempts;

-- ==============================================
-- 2. SHIPMENT STATUS AND PERFORMANCE ANALYSIS
-- ==============================================

SELECT
    deliverystatus,
    COUNT(shipmentid) AS TotalShipments,
    ROUND(
        COUNT(shipmentid) * 100.0 /
        SUM(COUNT(shipmentid)) OVER (),
        2
    ) AS ShipmentPercentage,
    SUM(shippingrevenuersd) AS TotalRevenue,
    SUM(transportcostrsd) AS TotalCost,
    SUM(
        shippingrevenuersd - transportcostrsd
    ) AS TotalProfit,
    ROUND(
        AVG(deliveryattempts),
        2
    ) AS AvgDeliveryAttempts
FROM shipments
GROUP BY deliverystatus
ORDER BY TotalShipments DESC;