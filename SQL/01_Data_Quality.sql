-- =============================================
-- Project: Superstore Sales & Profit Analysis
-- 01: Data Quality
-- =============================================

USE SuperStoreDB;
GO

-- 1. Dataset Overview

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT [Order ID]) AS TotalOrders,
    COUNT(DISTINCT [Product ID]) AS TotalProducts,
    MIN([Order Date]) AS FirstOrderDate,
    MAX([Order Date]) AS LastOrderDate
FROM dbo.Orders_Clean;

-- 2. Null Value Analysis

SELECT

	COUNT (*) AS TotalRows ,

	COUNT ( CASE WHEN [Row ID]        IS NULL  THEN 1 END ) AS NULL_RowID,
	COUNT ( CASE WHEN [Order ID]      IS NULL  THEN 1 END ) AS NULL_OrderID,
	COUNT ( CASE WHEN [Order Date]    IS NULL  THEN 1 END ) AS NULL_OrderDate,
	COUNT ( CASE WHEN [Ship Date]     IS NULL  THEN 1 END ) AS NULL_ShipDate,
	COUNT ( CASE WHEN [Ship Mode]     IS NULL  THEN 1 END ) AS NULL_ShipMode,
	COUNT ( CASE WHEN [Customer ID]   IS NULL  THEN 1 END ) AS NULL_CustomerID,
	COUNT ( CASE WHEN [Customer Name] IS NULL  THEN 1 END ) AS NULL_CustomerName,
	COUNT ( CASE WHEN [Segment]       IS NULL  THEN 1 END ) AS NULL_Segment,
	COUNT ( CASE WHEN [Country]       IS NULL  THEN 1 END ) AS NULL_Country,
	COUNT ( CASE WHEN [City]          IS NULL  THEN 1 END ) AS NULL_City,
	COUNT ( CASE WHEN [State]         IS NULL  THEN 1 END ) AS NULL_State,
	COUNT ( CASE WHEN [Postal Code]   IS NULL  THEN 1 END ) AS NULL_PostalCode,
	COUNT ( CASE WHEN [Region]        IS NULL  THEN 1 END ) AS NULL_Region,
	COUNT ( CASE WHEN [Product ID]    IS NULL  THEN 1 END ) AS NULL_ProductID,
	COUNT ( CASE WHEN [Category]      IS NULL  THEN 1 END ) AS NULL_Category,
	COUNT ( CASE WHEN [Sub-Category]  IS NULL  THEN 1 END ) AS NULL_SubCategory,
	COUNT ( CASE WHEN [Product Name]  IS NULL  THEN 1 END ) AS NULL_ProductName,
	COUNT ( CASE WHEN [Sales]         IS NULL  THEN 1 END ) AS NULL_Sales,
	COUNT ( CASE WHEN [Quantity]      IS NULL  THEN 1 END ) AS NULL_Quantity,
	COUNT ( CASE WHEN [Discount]      IS NULL  THEN 1 END ) AS NULL_Discount,
	COUNT ( CASE WHEN [Profit]        IS NULL  THEN 1 END ) AS NULL_Profit

FROM dbo.Orders_Clean;

-- 3. Duplicate Records Check

SELECT
	[Row ID],
	COUNT(*) AS DuplicateCount
FROM dbo.Orders_Clean
GROUP BY [Row ID]
HAVING COUNT(*) > 1;

-- 4. Numeric Data Validation

SELECT
	
	COUNT( CASE WHEN Sales < 0 THEN 1 END ) AS NegativeSales,
	COUNT( CASE WHEN Sales = 0 THEN 1 END ) AS ZeroSales,
	COUNT( CASE WHEN Profit IS NULL THEN 1 END ) AS NullProfit,
	COUNT( CASE WHEN Quantity <= 0 THEN 1 END ) AS InvalidQuantity,
	COUNT( CASE WHEN Discount < 0 OR Discount > 1 THEN 1 END ) AS InvalidDiscount

FROM dbo.Orders_Clean;

-- 5. Geographic Data Quality
-- 5.1 Identify Locations with Missing Postal Codes

;WITH Geography AS
(
SELECT

	Country,
	City,
	[State],
	Region,
	COUNT(*) AS NullPostalCodeRows

FROM dbo.Orders_Clean
WHERE [Postal Code] IS NULL
GROUP BY Country, City, [State], Region
)

SELECT  
	Country,
	City,
	[State],
	Region,
	NullPostalCodeRows
FROM Geography;

-- 5.2 Detailed Records with Missing Postal Codes

SELECT
	[Customer ID],
	[Customer Name],
	Country,
	City,
	[State],
	[Postal Code],
	Region
FROM dbo.Orders_Clean
WHERE [Postal Code] IS NULL;

-- 5.3 Postal Code Completeness Analysis in Vermont

SELECT 
	
	City,
	[State],
	
	COUNT(*) AS TotalRows,
	COUNT([Postal Code]) AS NonNullPostalCodes,

	COUNT(*) - COUNT([Postal Code]) AS NullPostalCodes


FROM dbo.Orders_Clean
WHERE [State] = 'Vermont'
GROUP BY City, [State];

-- 6. Date Validation

SELECT

	MIN([Order Date]) AS FirstOrderDate,
	MAX([Order Date]) AS LastOrderDate,

	MIN([Ship Date]) AS FirstShipDate,
	MAX([Ship Date]) AS LastShipDate,

	COUNT
	(
		CASE
			WHEN [Ship Date] < [Order Date]
			THen 1
		END
	) AS InvalidDateSequence

FROM dbo.Orders_Clean;

-- 7. Order_Level Validation

SELECT
	SUM(OrderLineCount) AS TotalOrderLines,
	COUNT(*) AS TotalOrders,
	
	CAST
	(
		AVG(1.0 * OrderLineCount)
		AS DECIMAL (10 , 2)
	) AS AvgLinesPerOrder,

	MAX(OrderLineCount) AS MaxOrderLines

FROM
(
	SELECT
		[Order ID],
		COUNT(*) AS OrderLineCount

	FROM dbo.Orders_Clean
	GROUP BY [Order ID]

) AS OrderSummary;

-- 8. Additional Investigation: Orders Associated with Multiple Customers

SELECT
	[Order ID],
	COUNT( DISTINCT [Customer ID] ) AS CustomerCount
FROM dbo.Orders_Clean
GROUP BY [Order ID]
HAVING COUNT( DISTINCT [Customer ID] ) > 1;
