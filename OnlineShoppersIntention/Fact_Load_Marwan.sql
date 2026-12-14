USE OnlineShoppersIntention;
GO

INSERT INTO dbo.FACT_ONLINE_SHOPPER (
    Administrative, Administrative_Duration,
    Informational, Informational_Duration,
    ProductRelated, ProductRelated_Duration,
    BounceRates, ExitRates, PageValues, Revenue,
    visitor_id, device_id, geography_id, traffic_id, context_id
)
SELECT
    COALESCE(TRY_CONVERT(INT, c.Administrative), 0),
    COALESCE(TRY_CONVERT(DECIMAL(18,4), c.Administrative_Duration), 0.0000),
    COALESCE(TRY_CONVERT(INT, c.Informational), 0),
    COALESCE(TRY_CONVERT(DECIMAL(18,4), c.Informational_Duration), 0.0000),
    COALESCE(TRY_CONVERT(INT, c.ProductRelated), 0),
    COALESCE(TRY_CONVERT(DECIMAL(18,4), c.ProductRelated_Duration), 0.0000),
    COALESCE(TRY_CONVERT(DECIMAL(18,6), c.BounceRates), 0.000000),
    COALESCE(TRY_CONVERT(DECIMAL(18,6), c.ExitRates), 0.000000),
    COALESCE(TRY_CONVERT(DECIMAL(18,4), c.PageValues), 0.0000),
    CASE WHEN LOWER(LTRIM(RTRIM(c.Revenue))) IN ('true','1') THEN 1 ELSE 0 END,

    v.visitor_id,
    d.device_id,
    g.geography_id,
    t.traffic_id,
    ctx.context_id
FROM dbo.CleanShopper c
JOIN dbo.Dim_VISITOR v
    ON v.visitor_type = LTRIM(RTRIM(c.VisitorType))
JOIN dbo.Dim_DEVICE d
    ON d.operating_systems = TRY_CONVERT(INT, c.OperatingSystems)
   AND d.browser          = TRY_CONVERT(INT, c.Browser)
JOIN dbo.Dim_GEOGRAPHY g
    ON g.region = TRY_CONVERT(INT, c.Region)
JOIN dbo.Dim_TRAFFIC t
    ON t.traffic_type = TRY_CONVERT(INT, c.TrafficType)
JOIN dbo.Dim_VISIT_CONTEXT ctx
    ON ctx.[month] = UPPER(LTRIM(RTRIM(c.[Month])))
   AND ctx.weekend = CASE WHEN LOWER(LTRIM(RTRIM(c.Weekend))) IN ('true','1') THEN 1 ELSE 0 END
   AND ctx.special_day = COALESCE(TRY_CONVERT(DECIMAL(5,2), c.SpecialDay), 0.00);
GO