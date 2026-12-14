-- =====================================================
-- 1. DELAYED SHIPMENTS STATISTICS
-- =====================================================

SELECT
    s.shipmentid,
    ser.servicename,
    s.pickupdate,
    s.deliverydate,
    s.deliverydate - s.pickupdate AS DeliveryDays,
    ser.sla_days AS SLADays,
    (s.deliverydate - s.pickupdate) - ser.sla_days AS DaysOverSLA
FROM shipments s
JOIN services ser
    ON s.serviceid = ser.serviceid
WHERE s.deliverydate IS NOT NULL
  AND s.deliverydate - s.pickupdate > ser.sla_days
ORDER BY DaysOverSLA DESC;

-- =====================================================
-- 2. DELAYED SHIPMENTS STATISTICS
-- =====================================================

WITH DelayedShipmentInfo AS (
    SELECT
        s.shipmentid,
        s.pickupdate,
        s.deliverydate,
        s.deliverydate - s.pickupdate AS delivery_days,
        ser.sla_days,
        (s.deliverydate - s.pickupdate) - ser.sla_days AS days_over_sla
    FROM shipments s
    JOIN services ser
        ON s.serviceid = ser.serviceid
    WHERE s.deliverydate - s.pickupdate > ser.sla_days
)

SELECT
    COUNT(shipmentid) AS CountShipments,
    ROUND(AVG(days_over_sla), 2) AS AvgDelayedDays,
    MAX(days_over_sla) AS MaxDelayedDays,
    MIN(days_over_sla) AS MinDelayedDays
FROM DelayedShipmentInfo;

-- =====================================================
-- 3. DELAYED SHIPMENTS BY SERVICE
-- =====================================================

WITH ShipmentData AS ( 

    SELECT 
        s.shipmentid, 
        ser.servicename, 
        s.deliverydate - s.pickupdate AS delivery_days, 
        ser.sla_days, 
        (s.deliverydate - s.pickupdate) - ser.sla_days AS days_over_sla, 
        CASE 
            WHEN (s.deliverydate - s.pickupdate) > ser.sla_days 
            THEN 1 
            ELSE 0 
        END AS is_delayed 
    FROM shipments s 
    JOIN services ser 
        ON s.serviceid = ser.serviceid 
) 

SELECT 
    servicename, 
    COUNT(shipmentid) AS total_shipments, 
    SUM(is_delayed) AS delayed_shipments, 
    ROUND( 
        SUM(is_delayed) * 100.0 / COUNT(shipmentid), 
        2 
    ) AS delayed_percentage, 
    ROUND( 
        AVG( 
            CASE WHEN is_delayed = 1 THEN days_over_sla END 
        ),2 
    ) AS avg_delay_days 
FROM ShipmentData 
GROUP BY servicename 
ORDER BY delayed_percentage DESC; 
