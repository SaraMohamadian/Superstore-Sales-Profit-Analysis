-- =============================================
-- Project: Superstore Sales & Profit Analysis
-- 00: Create Orders Table
-- =============================================

USE SuperStoreDB;
GO

IF OBJECT_ID('dbo.Orders_Clean', 'U') IS NULL
BEGIN

    CREATE TABLE dbo.Orders_Clean
    (
        [Row ID]        INT             NOT NULL PRIMARY KEY,
        [Order ID]      NVARCHAR(50)    NOT NULL,
        [Order Date]    DATE            NOT NULL,
        [Ship Date]     DATE            NOT NULL,
        [Ship Mode]     NVARCHAR(50)    NOT NULL,

        [Customer ID]   NVARCHAR(50)    NOT NULL,
        [Customer Name] NVARCHAR(100)   NOT NULL,
        [Segment]       NVARCHAR(50)    NOT NULL,

        [Country]       NVARCHAR(100)   NOT NULL,
        [City]          NVARCHAR(100)   NOT NULL,
        [State]         NVARCHAR(100)   NOT NULL,
        [Postal Code]   NVARCHAR(20)    NULL,
        [Region]        NVARCHAR(50)    NOT NULL,

        [Product ID]    NVARCHAR(50)    NOT NULL,
        [Category]      NVARCHAR(50)    NOT NULL,
        [Sub-Category]  NVARCHAR(50)    NOT NULL,
        [Product Name]  NVARCHAR(255)   NOT NULL,

        [Sales]         DECIMAL(18,4)   NOT NULL,
        [Quantity]      INT             NOT NULL,
        [Discount]      DECIMAL(5,4)    NOT NULL,
        [Profit]        DECIMAL(18,4)   NOT NULL
    );

END;
GO

-- Verify Table Structure and Row Count

SELECT
    COUNT(*) AS TotalRows
FROM dbo.Orders_Clean;
GO