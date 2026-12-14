USE OnlineShoppersIntention;
GO

-- 1. Comparsion between the fact table and clean table
SELECT COUNT(*) AS CleanRows FROM dbo.CleanShopper;
SELECT COUNT(*) AS FactRows  FROM dbo.FACT_ONLINE_SHOPPER;

-- 2. (Purchases, Sessions, ConversionRate)
SELECT
    SUM(CASE WHEN Revenue = 1 THEN 1 ELSE 0 END) AS Purchases,
    COUNT(*) AS Sessions,
    CAST(SUM(CASE WHEN Revenue = 1 THEN 1 ELSE 0 END) AS DECIMAL(10,4)) / NULLIF(COUNT(*),0) AS ConversionRate
FROM dbo.FACT_ONLINE_SHOPPER;

-- 3.  (Orphan Keys) - It should return 0
SELECT TOP 20 f.Fact_ID
FROM dbo.FACT_ONLINE_SHOPPER f
LEFT JOIN dbo.Dim_VISITOR v       ON v.visitor_id = f.visitor_id
LEFT JOIN dbo.Dim_DEVICE d        ON d.device_id = f.device_id
LEFT JOIN dbo.Dim_GEOGRAPHY g     ON g.geography_id = f.geography_id
LEFT JOIN dbo.Dim_TRAFFIC t       ON t.traffic_id = f.traffic_id
LEFT JOIN dbo.Dim_VISIT_CONTEXT x ON x.context_id = f.context_id
WHERE v.visitor_id IS NULL OR d.device_id IS NULL OR g.geography_id IS NULL
   OR t.traffic_id IS NULL OR x.context_id IS NULL;
GO