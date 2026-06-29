# Retail Store Sales Analysis SQL Power-BI

## Overview 
The retail business had sales data spread across three relational tables but no unified view of which customers drove the most value, which products were declining, and how revenue trended over time. Leadership needed actionable KPIs to guide inventory, marketing, and retention decisions.

## Tools & Technologies 
1.	SQL (MS SQL Server) - 
  •	Window Functions (SUM OVER, LAG)	
  •	CTEs
  •	Running totals
  •	YoY product comparison
  •	Customer segmentation (RFM-style)	
  •	SQL Views
  •	CASE expressions	
  •	DATEDIFF for tenure calculation
2.	Power BI
  •	DAX
  •	Drill through

## Business Questions Answered 
•	How has revenue trended year-over-year and month-over-month?
•	Which products are above or below their historical average sales?
•	Which category drives the most revenue and what is its % share?
•	How can we segment customers into actionable tiers (VIP, Regular, New)? 
  
## Key Queries Performed
•	Year-over-year sales and order volume trend
•	Running monthly revenue total per year
•	Product performance vs average (above/below avg + YoY change)
•	Category revenue share (% of total)
•	Product cost range distribution
•	Customer segmentation: VIP / Regular / New
•	Customer Report View (demographics + behaviour + spending)
•	Product Report View (category, lifespan, orders)

## Key Findings
•	Total revenue: $29.4M across 60,398 transactions 
•	18,484 customers across 5 countries — US largest (7,482 customers)
•	Identified top revenue-generating years and months for seasonal planning
•	295 products with clear above/below average segmentation by year
•	Segmented customers into VIP (long tenure + high spend), Regular, and New for targeted CRM campaigns 
•	VIP customers (12+ month tenure + >$5K spend) are a small but high-value segment
•	Flagged products with declining YoY sales for markdown or discontinuation review
•	Category revenue share analysis reveals top categories driving 80% of sales

## Recommendations
•	Focus retention spend on VIP customers (high spend + 12+ month tenure)
•	Run promotions on below-average products before end of year
•	Expand inventory in highest-revenue categories identified in cost-range analysis
