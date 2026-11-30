# Flipkart Retail Product Analysis – SQL

## Project Overview
This project focuses on analyzing a synthetic Flipkart product dataset using PostgreSQL. It explores product ratings, customer reviews, stock availability, pricing, and sales performance through practical SQL business questions.

## Dataset Information
- **Source:** Kaggle
- **Dataset Type:** Synthetic
- **Records:** 80,000
- **Columns:** 20
- **Database:** PostgreSQL

## Business Questions

**Q1. Identifying Products in Highly Rated Categories**
- Identify categories containing at least one product with a rating of 4.5 or above and at least 1,000 reviews.
- Retrieve all products belonging to those categories.

**Q2. Analyzing Product Availability Across Business Regions**
- Identify products currently available in stock.
- Map seller cities to their respective business regions using a supplementary table.

**Q3. Ranking Products Within Each Category**
- Rank products by final price within each category.
- Retrieve the top three price ranks, including tied products.

**Q4. Comparing High-Demand and Highly Rated Products**
- Compare products with at least 1,000 units sold against highly rated products with substantial reviews.
- Analyze category-level product counts, sales volume, average ratings, and returnability.

## SQL Concepts Covered
- Common Table Expressions (CTEs)
- Multi-row Subqueries
- IN Operator
- INNER JOIN
- Window Functions
- DENSE_RANK()
- PARTITION BY
- UNION ALL
- Conditional Aggregation
- CASE WHEN
- Aggregate Functions
- String Functions
- GROUP BY and Filtering

## Project Files
- `project_9_flipkart_retail_product_analysis.sql` – SQL queries for all four business questions.
- `Project_9_Flipkart_SQL_Documentation.txt` – Project documentation, dataset details, business requirements, and expected outputs.

## Tools Used
- PostgreSQL
- pgAdmin 4
- Git and GitHub

## Project Status
Completed – All four SQL queries have been implemented and reviewed against their respective business requirements.
