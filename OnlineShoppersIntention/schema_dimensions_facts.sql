USE OnlineShoppersIntention;
GO

/* 1.(Dimensions) */
CREATE TABLE dbo.Dim_VISITOR (
    visitor_id INT IDENTITY(1,1) PRIMARY KEY,
    visitor_type VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.Dim_DEVICE (
    device_id INT IDENTITY(1,1) PRIMARY KEY,
    operating_systems INT NOT NULL,
    browser INT NOT NULL
);

CREATE TABLE dbo.Dim_GEOGRAPHY (
    geography_id INT IDENTITY(1,1) PRIMARY KEY,
    region INT NOT NULL
);

CREATE TABLE dbo.Dim_TRAFFIC (
    traffic_id INT IDENTITY(1,1) PRIMARY KEY,
    traffic_type INT NOT NULL
);

CREATE TABLE dbo.Dim_VISIT_CONTEXT (
    context_id INT IDENTITY(1,1) PRIMARY KEY,
    [month] VARCHAR(20) NOT NULL,
    weekend TINYINT NOT NULL,
    special_day DECIMAL(5,2) NOT NULL
);

/* 2.(Fact Table) */
CREATE TABLE dbo.FACT_ONLINE_SHOPPER (
    Fact_ID BIGINT IDENTITY(1,1) PRIMARY KEY,

    -- Administrative Measures
    Administrative INT,
    Administrative_Duration DECIMAL(18,4),

    -- Informational Measures
    Informational INT,
    Informational_Duration DECIMAL(18,4),

    -- Product Related Measures
    ProductRelated INT,
    ProductRelated_Duration DECIMAL(18,4),

    -- Rate & Value Measures + Target
    BounceRates DECIMAL(18,6),
    ExitRates DECIMAL(18,6),
    PageValues DECIMAL(18,4),
    Revenue BIT,

    -- Foreign Keys
    visitor_id INT NOT NULL,
    device_id INT NOT NULL,
    geography_id INT NOT NULL,
    traffic_id INT NOT NULL,
    context_id INT NOT NULL,

    FOREIGN KEY (visitor_id)   REFERENCES dbo.Dim_VISITOR(visitor_id),
    FOREIGN KEY (device_id)    REFERENCES dbo.Dim_DEVICE(device_id),
    FOREIGN KEY (geography_id) REFERENCES dbo.Dim_GEOGRAPHY(geography_id),
    FOREIGN KEY (traffic_id)   REFERENCES dbo.Dim_TRAFFIC(traffic_id),
    FOREIGN KEY (context_id)   REFERENCES dbo.Dim_VISIT_CONTEXT(context_id)
);
GO

/* 3. CleanShopper */
INSERT INTO dbo.Dim_VISITOR (visitor_type)
SELECT DISTINCT LTRIM(RTRIM(VisitorType))
FROM dbo.CleanShopper
WHERE VisitorType IS NOT NULL AND LTRIM(RTRIM(VisitorType)) <> '';

INSERT INTO dbo.Dim_DEVICE (operating_systems, browser)
SELECT DISTINCT
    TRY_CONVERT(INT, OperatingSystems),
    TRY_CONVERT(INT, Browser)
FROM dbo.CleanShopper
WHERE TRY_CONVERT(INT, OperatingSystems) IS NOT NULL
  AND TRY_CONVERT(INT, Browser) IS NOT NULL;

INSERT INTO dbo.Dim_GEOGRAPHY (region)
SELECT DISTINCT TRY_CONVERT(INT, Region)
FROM dbo.CleanShopper
WHERE TRY_CONVERT(INT, Region) IS NOT NULL;

INSERT INTO dbo.Dim_TRAFFIC (traffic_type)
SELECT DISTINCT TRY_CONVERT(INT, TrafficType)
FROM dbo.CleanShopper
WHERE TRY_CONVERT(INT, TrafficType) IS NOT NULL;

INSERT INTO dbo.Dim_VISIT_CONTEXT ([month], weekend, special_day)
SELECT DISTINCT
    UPPER(LTRIM(RTRIM([Month]))),
    CASE
        WHEN LOWER(LTRIM(RTRIM(Weekend))) IN ('true', '1') THEN 1
        ELSE 0
    END,
    COALESCE(TRY_CONVERT(DECIMAL(5,2), SpecialDay), 0.00)
FROM dbo.CleanShopper
WHERE [Month] IS NOT NULL AND LTRIM(RTRIM([Month])) <> '';
GO