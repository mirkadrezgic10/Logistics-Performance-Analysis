-- ===============================================
-- 1. CUSTOMER REVENUE AND PARETO ANALYSIS
-- ===============================================
WITH CustomerRevenue AS ( 
    SELECT 
        c.customerid, 
        c.customername, 
        SUM(s.shippingrevenuersd) AS TotalRevenue 
    FROM customers c 
    JOIN shipments s 
        ON c.customerid = s.customerid 
    GROUP BY 
        c.customerid, 
        c.customername 
), 

CustomerPareto AS ( 
    SELECT 
        customerid, 
        customername, 
        TotalRevenue, 
        SUM(TotalRevenue) OVER () AS AllRevenue, 
        SUM(TotalRevenue) OVER ( 
            ORDER BY TotalRevenue DESC, customerid 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW 
        ) AS CumulativeRevenue, 
        RANK() OVER ( 
            ORDER BY TotalRevenue DESC 
        ) AS RevenueRank 
    FROM CustomerRevenue 
) 

SELECT 
    customerid, 
    customername, 
    TotalRevenue, 
    RevenueRank, 
    ROUND( 
        TotalRevenue * 100.0 / NULLIF(AllRevenue, 0), 
        2 
    ) AS RevenueShare, 
    CumulativeRevenue, 
    ROUND( 
        CumulativeRevenue * 100.0 / NULLIF(AllRevenue, 0), 
        2 
    ) AS CumulativeRevenueShare 
 FROM CustomerPareto 
ORDER BY TotalRevenue DESC, customerid;

-- =====================================================
-- 2. MONTHLY REVENUE AND PROFITABILITY ANALYSIS
-- =====================================================

WITH MonthlyData AS ( 
    SELECT 
        DATE_TRUNC('month', orderdate) AS OrderMonth, 
        COUNT(shipmentid) AS TotalShipments, 
        SUM(shippingrevenuersd) AS TotalRevenue, 
        SUM(transportcostrsd) AS TotalCost, 
        SUM(shippingrevenuersd - transportcostrsd) AS TotalProfit 
    FROM shipments 
    GROUP BY DATE_TRUNC('month', orderdate) 
), 

MonthlyAnalysis AS ( 
    SELECT 
        OrderMonth, 
        TotalShipments, 
        TotalRevenue, 
        TotalCost, 
        TotalProfit, 
        ROUND( 
            TotalProfit * 100.0 / NULLIF(TotalRevenue, 0), 
            2 
        ) AS ProfitMargin, 
        LAG(TotalRevenue) OVER ( 
            ORDER BY OrderMonth 
        ) AS PreviousMonthRevenue 
    FROM MonthlyData 
) 

SELECT 
    OrderMonth, 
    TotalShipments, 
    TotalRevenue, 
    TotalCost, 
    TotalProfit, 
    ProfitMargin, 
    PreviousMonthRevenue, 
    TotalRevenue - PreviousMonthRevenue AS MoMRevenueChange,
    ROUND(
          (TotalRevenue - PreviousMonthRevenue) * 100.0
           / NULLIF(PreviousMonthRevenue, 0),
           2
    ) AS RevenueGrowthPercentage 
FROM MonthlyAnalysis 
ORDER BY OrderMonth;

-- =====================================================
-- 3. CUSTOMER REVENUE RANKING
-- =====================================================

WITH CustomerRevenue AS (
    SELECT
        c.customerid,
        c.customername,
        COUNT(s.shipmentid) AS TotalShipments,
        SUM(s.shippingrevenuersd) AS TotalRevenue
    FROM customers c
    JOIN shipments s
        ON c.customerid = s.customerid
    GROUP BY
        c.customerid,
        c.customername
),

CustomerRanking AS (
    SELECT
        customerid,
        customername,
        TotalShipments,
        TotalRevenue,
        RANK() OVER (
            ORDER BY TotalRevenue DESC
        ) AS RevenueRank,
        SUM(TotalRevenue) OVER () AS AllCustomersRevenue
    FROM CustomerRevenue
)

SELECT
    customerid,
    customername,
    TotalShipments,
    TotalRevenue,
    RevenueRank,
    ROUND(
        TotalRevenue * 100.0 / NULLIF(AllCustomersRevenue, 0),
        2
    ) AS RevenueShare

FROM CustomerRanking
ORDER BY RevenueRank;
-- =====================================================
-- 4. REVENUE AND PROFITABILITY BY CUSTOMER SEGMENT
-- =====================================================

SELECT
    c.customertype,
    c.industry,
    COUNT(DISTINCT c.customerid) AS TotalCustomers,
    COUNT(s.shipmentid) AS TotalShipments,
    SUM(s.shippingrevenuersd) AS TotalRevenue,
    SUM(
        s.shippingrevenuersd - s.transportcostrsd
    ) AS TotalProfit,
    ROUND(
        SUM(s.shippingrevenuersd - s.transportcostrsd)
        * 100.0 /
        NULLIF(SUM(s.shippingrevenuersd), 0),
        2
    ) AS ProfitMargin
FROM customers c
JOIN shipments s
    ON c.customerid = s.customerid
GROUP BY
    c.customertype,
    c.industry
ORDER BY TotalProfit DESC;
