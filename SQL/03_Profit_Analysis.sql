-- =============================================
-- 03. PROFIT ANALYSIS
-- =============================================

use SuperStoreDB;
GO

-- 1. Mixed-Profit Products: Transaction Status Analysis (2014)

;WITH ProductPerformance AS
(
	SELECT
		[Product ID],
		[Product Name],
		[Sub-Category],
		SUM(Profit) AS TotalProfit,
		SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END) AS LossRows,
		SUM(CASE WHEN Profit > 0 THEN 1 ELSE 0 END) AS ProfitRows
	FROM dbo.orders_clean

	WHERE YEAR([Order Date]) = 2014

	GROUP BY 
		[Product ID],
		[Product Name],
		[Sub-Category]
),
MixedProducts AS
(
	SELECT
		[Product ID],
		[Product Name],
		[Sub-Category]

	FROM ProductPerformance

	WHERE TotalProfit < 0
		AND LossRows > 0
		AND ProfitRows > 0
)

SELECT 
	CASE
		WHEN o.Profit < 0 THEN 'Loss'
		WHEN o.Profit > 0 THEN 'Profit'
		ELSE 'Zero'
	END AS TransactionStatus,
	COUNT(*) AS OrderLines,
	AVG(o.Discount) AS AvgDiscount,
	SUM(o.Sales) AS TotalSales,
	SUM(o.Profit) AS TotalProfit,
	AVG(o.Profit) AS AvgProfitPerOrderLine
	

FROM  dbo.Orders_Clean o
INNER JOIN MixedProducts m
	  ON   o.[Product ID] = m.[Product ID]
      AND  o.[Product Name] = m.[Product Name]
	  AND  o.[Sub-Category] = m.[Sub-Category]

WHERE YEAR(o.[Order Date]) = 2014

GROUP BY
	CASE
		WHEN o.Profit < 0 THEN 'Loss'
		WHEN o.Profit > 0 THEN 'Profit'
		ELSE 'Zero'
	END;

-- 2. Mixed-Profit Products: Profit and Loss by Sub-Category (2014)

;WITH ProductPerformance AS
(
	SELECT
		[Product ID],
		[Product Name],
		[Sub-Category],

		SUM(Profit) AS TotalProfit,
		SUM(CASE WHEN Profit < 0 THEN 1 ELSE 0 END) AS LossRows,
		SUM(CASE WHEN Profit > 0 THEN 1 ELSE 0 END) AS ProfitRows

	FROM dbo.Orders_Clean

	WHERE YEAR([Order Date]) = 2014

	GROUP BY
		[Product ID],
		[Product Name],
		[Sub-Category]
),
MixedProducts AS
(
	SELECT 
		[Product ID],
		[Product Name],
		[Sub-Category],
		TotalProfit,
		LossRows,
		ProfitRows

	FROM ProductPerformance
	WHERE TotalProfit < 0
	  AND LossRows > 0
	  AND ProfitRows > 0
)

SELECT
	o.[Sub-Category],

	CASE
		WHEN o.Profit < 0 THEN 'Loss'
		WHEN o.Profit > 0 THEN 'Profit'
	END AS TransactionStatus,

	COUNT (*) AS OrderLines,
	AVG(o.Discount) AS AvgDiscount,
	SUM(o.Profit) AS TotalProfit
	
FROM  dbo.Orders_Clean o
INNER JOIN MixedProducts m
	  ON   o.[Product ID] = m.[Product ID]
	  AND  o.[Product Name] = m.[Product Name]
	  AND  o.[Sub-Category] = m.[Sub-Category]

WHERE YEAR([Order Date]) = 2014
  AND o.Profit <> 0

GROUP BY
	o.[Sub-Category],
	CASE
		WHEN o.Profit < 0 THEN 'Loss'
		WHEN o.Profit > 0 Then 'Profit'
	END

ORDER BY
	o.[Sub-Category],
	TransactionStatus;

-- 3. Loss-Making Products: Transaction-Level Profit Breakdown (2014)

;WITH LossMakingProduct AS
(
SELECT 
	[Product ID],
	[Product Name],
	[Sub-Category]

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) = 2014
GROUP BY 
	[Product ID],
	[Product Name],
	[Sub-Category]

HAVING SUM(Profit) < 0 
)

SELECT
	o.[Product ID],
	o.[Product Name],
	o.[Sub-Category],

	COUNT(*) AS TotalOrderLines,

	SUM(CASE WHEN o.Profit < 0 THEN 1 ELSE 0 END)
	AS LossRows,

	SUM(CASE WHEN o.Profit > 0 THEN 1 ELSE 0 END)
	AS ProfitRows,

	SUM(CASE WHEN o.Profit = 0 THEN 1 ELSE 0 END)
	AS ZeroProfitRows,

	SUM(o.Profit) AS TotalProfit

FROM dbo.Orders_Clean o

INNER JOIN LossMakingProduct p
	ON o.[Product ID] = p.[Product ID]
	AND o.[Product Name] = p.[Product Name]
	AND o.[Sub-Category] = p.[Sub-Category]

WHERE YEAR(o.[Order Date]) = 2014

GROUP BY 
	o.[Product ID], 
	o.[Product Name],
	o.[Sub-Category]

ORDER BY TotalProfit ASC;

-- 4. Loss-Making Products: Performance Classification (2014)

;WITH LossMakingProducts AS
(
    SELECT
        [Product ID],
        [Product Name],
        [Sub-Category]
    FROM dbo.Orders_Clean
    WHERE YEAR([Order Date]) = 2014
    GROUP BY
        [Product ID],
        [Product Name],
        [Sub-Category]
    HAVING SUM(Profit) < 0
),
ProductPerformance AS
(
    SELECT
        o.[Product ID],
        o.[Product Name],
        o.[Sub-Category],
        COUNT(*) AS TotalRows,
        SUM(CASE WHEN o.Profit < 0 THEN 1 ELSE 0 END) AS LossRows,
        SUM(CASE WHEN o.Profit > 0 THEN 1 ELSE 0 END) AS ProfitRows,
        SUM(CASE WHEN o.Profit = 0 THEN 1 ELSE 0 END) AS ZeroProfitRows,
        SUM(o.Profit) AS TotalProfit
    FROM dbo.Orders_Clean o
    INNER JOIN LossMakingProducts p
        ON o.[Product ID] = p.[Product ID]
        AND o.[Product Name] = p.[Product Name]
        AND o.[Sub-Category] = p.[Sub-Category]
    WHERE YEAR(o.[Order Date]) = 2014
    GROUP BY
        o.[Product ID],
        o.[Product Name],
        o.[Sub-Category]
)
SELECT
    CASE
        WHEN LossRows = TotalRows THEN 'Only Loss'
        WHEN ProfitRows > 0 THEN 'Mixed'
        ELSE 'Loss + Zero'
    END AS ProductStatus,
    COUNT(*) AS ProductCounts,
    SUM(TotalProfit) AS TotalNetProfit
FROM ProductPerformance
GROUP BY
    CASE
        WHEN LossRows = TotalRows THEN 'Only Loss'
        WHEN ProfitRows > 0 THEN 'Mixed'
        ELSE 'Loss + Zero'
    END
ORDER BY ProductCounts DESC;

-- 5. Loss-Making Product Analysis (2014)

SELECT
	[Product ID],
	[Product Name],
	[Sub-Category],

	COUNT(*) AS TotalOrderLines,
	SUM(Quantity) AS TotalQuantity,
	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF( SUM(Sales), 0) 
		AS DECIMAL(10, 2)
	) AS ProfitMargin,

	CAST( AVG(Discount) AS DECIMAL(10, 4) ) AS AvgDiscount

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) = 2014

GROUP BY
	[Product ID],
	[Product Name],
	[Sub-Category]

HAVING SUM(Profit) < 0

ORDER BY TotalProfit ASC;

-- 6. Summary of Loss-Making Products (2014)

;WITH LossMakingProductSummary AS (
SELECT
	[Product ID],
	[Product Name],
	[Sub-Category],

	COUNT(*) AS TotalRows,
	SUM(Quantity) AS TotalQuantity,
	SUM(Sales) AS TotalSales,
	SUM(Profit) AS TotalProfit,

	CAST(
		100.0 * SUM(Profit) / NULLIF( SUM(Sales), 0) 
		AS DECIMAL(10, 2)
	) AS ProfitMargin,

	CAST( AVG(Discount) AS DECIMAL(10, 4) ) AS AvgDiscount

FROM dbo.Orders_Clean

WHERE YEAR([Order Date]) = 2014

GROUP BY
	[Product ID],
	[Product Name],
	[Sub-Category]

HAVING SUM(Profit) < 0

)

SELECT 
	COUNT(*) AS LossMakingProductCount,
	SUM(TotalSales) AS TotalSalesOfLossMakingProducts,
	SUM(TotalProfit) AS TotalNetLoss
FROM LossMakingProductSummary;

-- 7. Pareto Analysis of Product Losses (2014)

;WITH ProductLosses AS
(
    SELECT
        [Product ID],
        [Product Name],
        [Sub-Category],
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit

    FROM dbo.Orders_Clean

    WHERE YEAR([Order Date]) = 2014

    GROUP BY
        [Product ID],
        [Product Name],
        [Sub-Category]

    HAVING SUM(Profit) < 0
),

ParetoAnalysis AS
(
    SELECT
        [Product ID],
        [Product Name],
        [Sub-Category],
		TotalSales,
		TotalProfit,

        ABS(TotalProfit) AS LossAmount,

        SUM(ABS(TotalProfit)) OVER()
            AS TotalLossAmount,

        SUM(ABS(TotalProfit)) OVER
        (
            ORDER BY TotalProfit ASC, [Product ID] ASC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeLoss

    FROM ProductLosses
)

SELECT
    [Product ID],
    [Product Name],
    [Sub-Category],
    TotalSales,
    TotalProfit,
    LossAmount,
    CumulativeLoss,

    CAST(
        100.0 * CumulativeLoss /
        NULLIF(TotalLossAmount, 0)
        AS DECIMAL(10,2)
    ) AS CumulativeLossPercentage

FROM ParetoAnalysis

ORDER BY TotalProfit ASC, [Product ID] ASC;
