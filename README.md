# Superstore Sales & Profit Analysis

## Project Overview

This project analyzes the Superstore dataset to evaluate sales performance, profitability, product performance, and the impact of discounts.

The analysis was conducted using **SQL Server** for data exploration and analysis, and **Power BI** for interactive dashboard development.

The main goal is to identify business trends, understand profitability challenges, and provide data-driven insights.

## Tools & Technologies

- **SQL Server:** Data quality assessment, data analysis, aggregations, CTEs, window functions, and profitability analysis.
- **Power BI:** Data visualization, interactive dashboards, and business performance monitoring.
- **DAX:** Calculated measures and KPI development.
- **Microsoft Excel:** Source dataset.

## Power BI Dashboard Preview

### 1. Sales & Profit Overview
![Sales & Profit Overview](Screenshots/Sales%20%26%20Profit%20Overview.png)

### 2. Discount & Profitability Analysis
![Discount & Profitability Analysis](Screenshots/Discount%20%26%20Profitability%20Analysis.png)

### 3. Product & Sub-Category Analysis
![Product & Sub-Category Analysis](Screenshots/Product%20%26%20Sub-Category%20Analysis.png)
## Repository Structure

```text
Superstore-Sales-Profit-Analysis/
│
├── Dataset/
│   └── Superstore.xls
│
├── SQL/
│   ├── 00_Create_Orders_Table.sql
│   ├── 01_Data_Quality.sql
│   ├── 02_Sales_Analysis.sql
│   ├── 03_Profit_Analysis.sql
│   └── 04_Discount_Analysis.sql
│
├── PowerBI/
│   └── Superstore_Sales_Profit_Analysis.pbix
│
├── Screenshots/
│   ├── Sales & Profit Overview.png
│   ├── Discount & Profitability Analysis.png
│   └── Product & Sub-Category Analysis.png
│
└── README.md
```
## Setup & Data Import

### 1. Create the Database

Create a SQL Server database named `SuperStoreDB`.

### 2. Create the Table

Open and execute the following SQL script in SQL Server Management Studio (SSMS):

`SQL/00_Create_Orders_Table.sql`

This script creates the `dbo.Orders_Clean` table with the required columns and data types.

### 3. Import the Dataset

Import the Excel source file:

`Dataset/Superstore.xls`

into the SQL Server table `dbo.Orders_Clean`.

During the import process, ensure that the source columns are mapped correctly to the destination table and that the data types are compatible with the table schema.

### 4. Verify the Data

After importing the dataset, verify the row count:

```sql
SELECT COUNT(*) AS TotalRows
FROM dbo.Orders_Clean;
```

The expected row count is **9,994**.

### 5. Run the Analysis

Execute the SQL scripts in the following order:

1. `01_Data_Quality.sql`
2. `02_Sales_Analysis.sql`
3. `03_Profit_Analysis.sql`
4. `04_Discount_Analysis.sql`

### 6. Open the Power BI Report

Open the Power BI report:

`PowerBI/Superstore_Sales_Profit_Analysis.pbix`

If necessary, update the data source connection to your local SQL Server instance and refresh the report.

## Project Workflow

1. **Data Preparation:** Preparing the source dataset and creating the SQL Server table.
2. **Data Quality Assessment:** Checking missing values, duplicate records, invalid numeric values, date consistency, and geographic data quality.
3. **Sales Analysis:** Analyzing monthly and yearly sales trends, year-over-year growth, and category contributions.
4. **Profit Analysis:** Investigating profitable and loss-making products, product profitability, and loss distribution.
5. **Discount Analysis:** Evaluating the relationship between discount levels and profitability across categories and sub-categories.
6. **Dashboard Development:** Building interactive Power BI dashboards to communicate the findings.

## Key Findings

- **Total Sales:** 2,297,200.78
- **Total Profit:** 286,395.91
- **Total Orders:** 5,009
- **Total Products:** 1,862
- **Overall Profit Margin:** 12.47%

### Category Performance

- Technology achieved the highest total profit.
- Office Supplies also demonstrated a strong profit margin.
- Furniture generated substantial sales but had a considerably lower profit margin.

### Discount & Profitability

- Transactions without discounts showed a higher overall profit margin.
- Higher discount levels were generally associated with lower profitability.
- Some product categories and sub-categories experienced losses at higher discount levels.

### Product Performance

- Several products generated negative overall profit despite having both profitable and loss-making transactions.
- The analysis also examined how losses were distributed across products using Pareto analysis.

## Power BI Dashboard

The Power BI report contains three interactive pages:

1. **Sales & Profit Overview:** Overall business performance, sales trends, and category-level profitability.
2. **Discount Analysis:** Discount ranges, profitability, and discount performance across products and categories.
3. **Product Analysis:** Product-level sales, profit, and performance comparisons.

## Notes

This project is a portfolio project developed for practical learning and demonstrating SQL and Power BI skills.

The findings describe patterns and associations in the dataset and do not necessarily establish causal relationships.
