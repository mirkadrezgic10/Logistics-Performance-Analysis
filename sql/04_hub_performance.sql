-- =====================================================
-- 1. SHIPMENT DELAY PERFORMANCE ACROSS ORIGIN HUBS
-- =====================================================

WITH HubData AS (
    SELECT
        s.shipmentid,
        h.hubid,
        h.hubname,
        s.deliverydate - s.pickupdate AS delivery_days,
        ser.sla_days,
        (s.deliverydate - s.pickupdate) - ser.sla_days AS days_over_sla,
        CASE
            WHEN s.deliverydate - s.pickupdate > ser.sla_days
            THEN 1
            ELSE 0
        END AS is_delayed
    FROM shipments s
    JOIN hubs h
        ON s.originhubid = h.hubid
    JOIN services ser
        ON s.serviceid = ser.serviceid
)

SELECT
    hubid,
    hubname,
    COUNT(shipmentid) AS TotalShipment,
    SUM(is_delayed) AS DelayedShipment,
    ROUND(
        SUM(is_delayed) * 100.0 / COUNT(shipmentid),
        2
    ) AS DelayedPercentage,

    ROUND(
        AVG(CASE
            WHEN is_delayed = 1 THEN days_over_sla
        END),
        2
    ) AS AvgDelayedDays

FROM HubData
GROUP BY hubid, hubname
ORDER BY DelayedPercentage DESC;

-- ====================================================================
-- 2. HUB-TO-HUB ROUTE ANALYSIS - ORIGIN AND DESTINATION HUBS
-- ====================================================================

SELECT
    h1.hubname AS OriginHub,
    h2.hubname AS DestinationHub,
    COUNT(s.shipmentid) AS TotalShipments,
    SUM(s.shippingrevenuersd) AS TotalRevenue,
    SUM(
        s.shippingrevenuersd - s.transportcostrsd
    ) AS TotalProfit,
    ROUND(AVG(s.distancekm), 2) AS AvgDistanceKm,
    ROUND(AVG(s.transportcostrsd), 2) AS AvgTransportCost
FROM shipments s
JOIN hubs h1
    ON s.originhubid = h1.hubid
JOIN hubs h2
    ON s.destinationhubid = h2.hubid
GROUP BY
    h1.hubname,
    h2.hubname
ORDER BY TotalShipments DESC;
