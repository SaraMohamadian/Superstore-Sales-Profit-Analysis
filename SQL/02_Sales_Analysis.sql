-- =============================================
-- 02. SALES ANALYSIS
-- =============================================

use SuperStoreDB;
GO

-- 1. Monthly Sales and Profit Analysis

SELECT
	YEAR([Order Date]) AS SalesYear,
	MONTH([Order Date]) AS SalesMonth,
	COUNT(DISTINCT [Order ID]) AS TotalOrders,

	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
		AS decimal(12,2)
	) AS ProfitMargin

FROM dbo.Orders_Clean

GROUP BY 
	YEAR([Order Date]),
	MONTH([Order Date])

ORDER BY 
	SalesYear,
	SalesMonth;

-- 2. Year-over-Year Sales and Profit Growth Analysis

;WITH YearlySales AS
(
	SELECT
		YEAR([Order Date]) AS SalesYear,
		COUNT(distinct [Order ID]) AS TotalOrders,
		SUM(Sales) AS TotalSales,
		SUM(Profit) AS TotalProfit,
		CAST(
			100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
			AS DECIMAL(10,2)
		) AS ProfitMargin

	FROM dbo.Orders_Clean
	GROUP BY YEAR([Order Date])
),

YearlyComparison AS(
	SELECT 
		SalesYear,
        TotalOrders,
        TotalSales,
        TotalProfit,
        ProfitMargin, 
		LAG(TotalSales) OVER (ORDER BY SalesYear) AS PreviousYearSales,
		LAG(TotalProfit) OVER (ORDER BY SalesYear) AS PreviousYearProfit

	FROM YearlySales
)

SELECT 
	SalesYear,
	TotalOrders,
	TotalSales,
	TotalProfit,
	ProfitMargin,

	CAST(
		100.0 * (TotalSales - PreviousYearSales)
		/ nullif (PreviousYearSales, 0) 
		AS decimal(10, 2)
	) AS SalesGrowthPercent,

	CAST(
		100.0 * (TotalProfit - PreviousYearProfit)
		/ nullif (PreviousYearProfit, 0)
		AS decimal(10,2)
	) AS ProfitGrowthPercent

FROM YearlyComparison
ORDER BY SalesYear;

-- 3. Overall Sales and Profitability by Category (2011-2014)

SELECT
    Category,
    COUNT(*) AS TotalOrderLines,
    COUNT(DISTINCT [Order ID]) AS TotalOrders,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,

    CAST(
        100.0 * SUM(Profit) /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM dbo.Orders_Clean

GROUP BY Category

ORDER BY
    TotalSales DESC,
    TotalProfit DESC;


-- 4. Annual Sales Contribution by Category

SELECT
	YEAR([Order Date]) AS SalesYear,
	Category,

	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF( SUM(Sales), 0)
		AS DECIMAL(10,2)
	) AS ProfitMargin,

	CAST(
		100.0 * SUM(Sales) /
		SUM( SUM(Sales)) OVER (PARTITION BY YEAR([Order Date]))
		AS DECIMAL(10,2)
	) AS SalesShare

FROM dbo.Orders_Clean

GROUP BY
	YEAR([Order Date]),
	Category
ORDER BY
	SalesYear,
	Category;

-- 5. Sub-Category Sales Contribution Analysis (2013-2014)

SELECT 
	YEAR([Order Date]) AS SalesYear,
	Category,
	[Sub-Category],

	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF( SUM(Sales), 0)
		AS DECIMAL(10, 2)
	) AS ProfitMargin,

	CAST(
		100.0 * SUM(Sales) /
		SUM(SUM(Sales)) OVER 
		(PARTITION BY YEAR([Order Date]), Category)
		AS DECIMAL (10, 2)
	) AS SubCategorySalesShare

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) IN (2013, 2014)

GROUP BY 
	YEAR([Order Date]),
	Category, 
	[Sub-Category]

ORDER BY 
	Category,
	[Sub-Category],
	SalesYear;


