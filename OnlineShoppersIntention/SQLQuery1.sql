create database OnlineShoppersIntention
go

use OnlineShoppersIntention 

CREATE TABLE dbo.Raw_OnlineShoppers
(
    Administrative NVARCHAR(50),
    Administrative_Duration VARCHAR(50),
    Informational VARCHAR(50),
    Informational_Duration VARCHAR(50),
    ProductRelated VARCHAR(50),
    ProductRelated_Duration VARCHAR(50),
    BounceRates VARCHAR(50),
    ExitRates VARCHAR(50),
    PageValues VARCHAR(50),
    SpecialDay VARCHAR(50),
    Month VARCHAR(50),
    OperatingSystems VARCHAR(50),
    Browser VARCHAR(50),
    Region VARCHAR(50),
    TrafficType VARCHAR(50),
    VisitorType VARCHAR(100),
    Weekend VARCHAR(50),
    Revenue VARCHAR(50)
);



-- Showing the Number of the rows
SELECT 
    (SELECT COUNT(*) FROM dbo.CleanShopper) AS Clean_Rows,
    (SELECT COUNT(*) FROM dbo.RejectedShopper) AS Rejected_Rows;

-- Detecting NUll values
SELECT 
    SUM(CASE WHEN Administrative_Duration IS NULL THEN 1 ELSE 0 END) AS Null_AdminDur,
    SUM(CASE WHEN Informational_Duration IS NULL THEN 1 ELSE 0 END) AS Null_InfoDur,
    SUM(CASE WHEN ProductRelated_Duration IS NULL THEN 1 ELSE 0 END) AS Null_ProdDur,
    SUM(CASE WHEN BounceRates IS NULL THEN 1 ELSE 0 END) AS Null_Bounce,
    SUM(CASE WHEN ExitRates IS NULL THEN 1 ELSE 0 END) AS Null_Exit,
    SUM(CASE WHEN PageValues IS NULL THEN 1 ELSE 0 END) AS Null_PageVal,
    SUM(CASE WHEN Month IS NULL OR VisitorType IS NULL THEN 1 ELSE 0 END) AS Null_Categories
FROM CleanShopper;

-- Detecting the rejected values in the cleaned table
SELECT 
    SUM(CASE WHEN TRY_CAST(ProductRelated_Duration AS DECIMAL(18,4)) < 0 
             OR TRY_CAST(Administrative_Duration AS DECIMAL(18,4)) < 0 
             OR TRY_CAST(Informational_Duration AS DECIMAL(18,4)) < 0 THEN 1 ELSE 0 END) AS Negative_Durations,
    SUM(CASE WHEN TRY_CAST(BounceRates AS DECIMAL(18,4)) < 0 
             OR TRY_CAST(BounceRates AS DECIMAL(18,4)) > 1 THEN 1 ELSE 0 END) AS Invalid_Bounce,
    SUM(CASE WHEN TRY_CAST(ExitRates AS DECIMAL(18,4)) < 0 
             OR TRY_CAST(ExitRates AS DECIMAL(18,4)) > 1 THEN 1 ELSE 0 END) AS Invalid_Exit
FROM CleanShopper;

-- Detecting for the letters shape and null values
SELECT DISTINCT Month FROM CleanShopper;
SELECT DISTINCT VisitorType FROM CleanShopper;
SELECT DISTINCT Weekend, Revenue FROM CleanShopper;

-- Detect for the Redunded Values
SELECT Administrative, Administrative_Duration, Informational, Informational_Duration, 
       ProductRelated, ProductRelated_Duration, BounceRates, ExitRates, PageValues, 
       SpecialDay, Month, OperatingSystems, Browser, Region, TrafficType, VisitorType, Weekend, Revenue,
       COUNT(*) AS DupCount
FROM CleanShopper
GROUP BY Administrative, Administrative_Duration, Informational, Informational_Duration, 
         ProductRelated, ProductRelated_Duration, BounceRates, ExitRates, PageValues, 
         SpecialDay, Month, OperatingSystems, Browser, Region, TrafficType, VisitorType, Weekend, Revenue
HAVING COUNT(*) > 1;


-- Demnostration for the Rows
SELECT COUNT(*) AS Clean_Count FROM CleanShopper;

SELECT COUNT(*) AS Rejected_Count FROM RejectedShopper;

SELECT 
    COALESCE(Reject_Reason, 'Unspecified') AS Reject_Reason,
    COUNT(*) AS Rows_Count
FROM RejectedShopper
GROUP BY COALESCE(Reject_Reason, 'Unspecified')
ORDER BY Rows_Count DESC;


-- Another sql statement to show the number of the rows
SELECT 
    (SELECT COUNT(*) FROM CleanShopper) AS Clean_Rows,
    (SELECT COUNT(*) FROM RejectedShopper) AS Rejected_Rows,
    (SELECT COUNT(*) FROM CleanShopper) + (SELECT COUNT(*) FROM RejectedShopper) AS Total_Loaded_Rows;