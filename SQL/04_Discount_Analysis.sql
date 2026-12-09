-- =============================================
-- 04. DISCOUNT ANALYSIS
-- =============================================

use SuperStoreDB;
GO

-- 1. Discount & Profitability Overview

SELECT
	Discount,
	COUNT(*) AS TotalRows,
	COUNT(distinct [Order ID]) AS TotalOrders,
	
	SUM(sales) AS TotalSales,
	SUM(profit) AS TotalProfit,

	CAST(
		100.0 * SUM(profit) / NULLIF(SUM(sales), 0)
		AS decimal(10, 2)
	) AS ProfitMargin,

	CAST(
		AVG(Profit)
		AS decimal(10,2)
	) AS AvgProfitPerRow

FROM dbo.Orders_Clean

GROUP BY Discount
ORDER BY Discount;

-- 2. Discount Analysis by Category

SELECT
    Category,
    Discount,
    COUNT(*) AS TotalRows,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,

    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM dbo.Orders_Clean

GROUP BY Category, Discount
ORDER BY Category, Discount;

-- 3. Discount Analysis by Sub-Category

SELECT
    Category,
    [Sub-Category],
    Discount,
    COUNT(*) AS TotalRows,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,

    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM dbo.Orders_Clean

GROUP BY Category, [Sub-Category], Discount
ORDER BY Category, [Sub-Category], Discount;

-- 4. Profit and Loss Breakdown by Discount

SELECT
	Category,
	[Sub-Category],
	Discount,

	COUNT(*) AS TotalRows,

	SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END) AS LossRows,

	CAST(
		100.0 * SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END)
		/ NULLIF(COUNT(*), 0)
		AS DECIMAL(10, 2)
	) AS LossRowPercentage,

	CAST(
		AVG(CASE WHEN Profit < 0 THEN Profit END)
		AS DECIMAL(10, 2)
	) AS AvgLossPerRow,
	
	CAST(
		AVG(CASE WHEN Profit > 0 THEN Profit END) 
		AS DECIMAL(10, 2)
	)AS AvgProfitPerRow,

	SUM(CASE WHEN Profit < 0 THEN Profit ELSE 0 END) AS TotalLoss,
	SUM(CASE WHEN Profit > 0 THEN Profit ELSE 0 END) AS TotalPositiveProfit,

	SUM(Profit) AS NetProfit

FROM dbo.Orders_Clean

GROUP BY 
	Category,
    [Sub-Category],
    Discount

ORDER BY TotalLoss ASC;

-- 5. Annual Discount Overview

SELECT
	YEAR([Order Date]) AS SalesYear,
	count(*) AS TotalRows,

	CAST(AVG(Discount) AS DECIMAL(10,4)) AS AvgDiscountPerRow,

	SUM(CASE WHEN Discount >= 0.3 THEN 1 ELSE 0 END) AS HighDiscountRows,

	CAST(
		100.0 * SUM(CASE WHEN Discount >= 0.3 THEN 1 ELSE 0 END)
		/ COUNT(*) AS DECIMAL(10, 2)
	) AS HighDiscountPercentage,

	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
		AS DECIMAL(10, 2)
	) AS ProfitMargin

FROM dbo.Orders_Clean

GROUP BY YEAR([Order Date])
ORDER BY SalesYear;

-- 6. Discount and Profitability by Sub-Category (2014)

SELECT
	Category,
	[Sub-Category],
	Discount,
	
	COUNT(*) AS TotalRows,

	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF( SUM(Sales) , 0)
		AS DECIMAL(10,2)
	) AS ProfitMargin,

	SUM(
		CASE WHEN Profit < 0 THEN 1 ELSE 0 END
	) AS LossRows

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) = 2014
	  AND
	  [Sub-Category] IN (
		'Tables',
		'Binders',
		'Machines',
		'Bookcases',
		'Supplies'
	  )

GROUP BY
	Category,
	[Sub-Category],
	Discount

ORDER BY
	[Sub-Category],
	Discount;

-- 7. Tables Discount Impact Analysis (2011-2014)

;with TableDiscountAnalysis AS
(
	SELECT 
	Category,
	[Sub-Category],

	YEAR([Order Date]) AS SalesYear,
	
	Quantity,
	Sales,
	Profit,

	CASE
		WHEN Discount = 0	  THEN 'No Discount'
		WHEN Discount <= 0.10 THEN '0-10%'
		WHEN Discount <= 0.20 THEN '10-20%'
		WHEN Discount <= 0.30 THEN '20-30%'
		WHEN Discount <= 0.50 THEN '30-50%'
		ELSE 'Above 50%'
	END AS DiscountRange,

	Discount

	FROM dbo.Orders_Clean
	WHERE [Sub-Category] = 'Tables'
)

SELECT 
	Category,
	[Sub-Category],
	DiscountRange,
	SalesYear,	

	SUM(Quantity) AS TotalQuantity,
	SUM(Sales) AS TotalSales,
	
	ROUND(
		1.0 * SUM(Sales) / NULLIF ( SUM(Quantity) , 0 )
		, 2
	) AS AverageSellingPrice,

	ROUND(
		1.0 * SUM(Profit) / NULLIF ( SUM(Quantity) , 0 )
		, 2
	) AS ProfitPerUnit

FROM TableDiscountAnalysis

GROUP BY
	Category,
	[Sub-Category],
	DiscountRange,
	SalesYear

ORDER BY
	SalesYear,
	MIN(Discount);

-- 8. Profitability by Discount Range (2014)

SELECT

	CASE
		WHEN Discount = 0 THEN 'No Discount'
		WHEN Discount <= 0.10 THEN '0-10%'
		WHEN Discount <= 0.20 THEN '10-20%'
		WHEN Discount <= 0.30 THEN '20-30%'
		WHEN Discount <= 0.50 THEN '30-50%'
		ELSE 'Above 50%'
	END AS DiscountRange,

	COUNT(*) AS TotalRows,
	
	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,
	
	CAST(
		AVG(Profit)
		AS DECIMAL(10, 2)
	)AS AvgProfitPerRow,
	
	CAST(
		100.0 * SUM(Profit) / NULLIF (SUM(Sales), 0)
		AS DECIMAL(10, 2)
	)AS ProfitMargin

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) = 2014

GROUP BY
	CASE
		WHEN Discount = 0 THEN 'No Discount'
		WHEN Discount <= 0.10 THEN '0-10%'
		WHEN Discount <= 0.20 THEN '10-20%'
		WHEN Discount <= 0.30 THEN '20-30%'
		WHEN Discount <= 0.50 THEN '30-50%'
		ELSE 'Above 50%'
	END

ORDER BY
	MIN(Discount);

-- 9. Category Profitability by Discount Range (2014)

SELECT	
	Category,

	CASE
		WHEN Discount = 0 THEN 'No Discount'
		WHEN Discount <= 0.10 THEN '0-10%'
		WHEN Discount <= 0.20 THEN '10-20%'
		WHEN Discount <= 0.30 THEN '20-30%'
		WHEN Discount <= 0.50 THEN '30-50%'
		ELSE 'Above 50%'
	END AS DiscountRange,

	COUNT(*) AS TotalRows,

	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF (SUM(Sales), 0)
		AS DECIMAL(10, 2)
	)AS ProfitMargin

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) = 2014

GROUP BY
	Category,
	CASE
		WHEN Discount = 0 THEN 'No Discount'
		WHEN Discount <= 0.10 THEN '0-10%'
		WHEN Discount <= 0.20 THEN '10-20%'
		WHEN Discount <= 0.30 THEN '20-30%'
		WHEN Discount <= 0.50 THEN '30-50%'
		ELSE 'Above 50%'
	END

ORDER BY
	Category,
	MIN(Discount);
