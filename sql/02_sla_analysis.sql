-- =====================================================
-- 1. SLA COMPARISON BY SHIPMENT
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
ORDER BY DaysOverSLA DESC;

-- =====================================================
-- 2. SLA COMPLIANCE BY SERVICE
-- =====================================================

WITH ShipmentSLA AS (
    SELECT
        s.shipmentid,
        ser.servicename,
        CASE
            WHEN s.deliverydate - s.pickupdate <= ser.sla_days
            THEN 1
            ELSE 0
        END AS IsOnTime
    FROM shipments s
    JOIN services ser
        ON s.serviceid = ser.serviceid
    WHERE s.deliverystatus = 'Delivered'
      AND s.deliverydate IS NOT NULL
),

ServiceCompliance AS (
    SELECT
        servicename,
        COUNT(shipmentid) AS DeliveredShipments,
        SUM(IsOnTime) AS OnTimeShipments
    FROM ShipmentSLA
    GROUP BY servicename
)

SELECT
    servicename,
    DeliveredShipments,
    OnTimeShipments,
    DeliveredShipments - OnTimeShipments AS LateShipments,
    ROUND(
        OnTimeShipments * 100.0 /
        NULLIF(DeliveredShipments, 0),
        2
    ) AS SLAComplianceRate
FROM ServiceCompliance
ORDER BY SLAComplianceRate DESC;

-- =====================================================
-- 3. OVERAL SLA COMPLIANCE
-- =====================================================

WITH ShipmentSLA AS (
    SELECT
        s.shipmentid,
        CASE
            WHEN s.deliverydate - s.pickupdate <= ser.sla_days
            THEN 1
            ELSE 0
        END AS IsOnTime
    FROM shipments s
    JOIN services ser
        ON s.serviceid = ser.serviceid
    WHERE s.deliverystatus = 'Delivered'
      AND s.deliverydate IS NOT NULL
)

SELECT
    COUNT(shipmentid) AS TotalDeliveredShipments,
    SUM(IsOnTime) AS OnTimeShipments,
    COUNT(shipmentid) - SUM(IsOnTime) AS LateShipments,
    ROUND(
        SUM(IsOnTime) * 100.0 /
        NULLIF(COUNT(shipmentid), 0),
        2
    ) AS SLAComplianceRate,

    ROUND(
        (COUNT(shipmentid) - SUM(IsOnTime)) * 100.0 /
        NULLIF(COUNT(shipmentid), 0),
        2
    ) AS SLAFailureRate
FROM ShipmentSLA;