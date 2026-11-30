/*
Q1. Identifying Products in Highly Rated Categories

Business scenario:
The e-commerce team wants to identify all products belonging to categories that have at least one highly rated product with substantial customer reviews.

Business requirements:
Identify products belonging to categories where at least one product satisfies both conditions:
- Rating is 4.5 or above.
- Review count is 1,000 or above.

Expected output columns:
1. Product ID
2. Product Name
3. Category
4. Brand
5. Rating
6. Review Count
7. Final Price
SQL concepts:
- Multi-row subquery
- IN operator
- Filtering
- CTE
*/

WITH filtering_rows AS (
    SELECT
        product_id,
        product_name,
        category,
        brand,
        rating,
        review_count,
        final_price
    FROM project_9_flipkart_product_data_analysis
    WHERE category IN (
        SELECT 
            DISTINCT category
        FROM project_9_flipkart_product_data_analysis
        WHERE rating >= 4.5 AND review_count >= 1000
    )
)

SELECT
    product_id,
    product_name,
    category,
    brand,
    rating,
    review_count,
    final_price  
FROM filtering_rows

/*
Q2. Analyzing Product Availability Across Business Regions

Business scenario:
The e-commerce team wants to understand the availability of products across different business regions. The dataset contains the seller's city, but the team maintains a separate reference table that maps each city to its business region.
city, but the team maintains a separate reference table that maps each city to its business region.

Business requirements:
1. Retrieve products that are currently available in stock (stock_available > 0).
2. Match each product's seller_city with the supplementary city-region mapping table.
3. Display the products along with their corresponding business region.
4. Include the product's price and available stock quantity.

Supplementary table
Table name: city_region_mapping
Column	Data type	Description
seller_city	VARCHAR	Seller's city

business_region	VARCHAR	Business region associated with the city

Sample records:
seller_city	business_region
Chennai	South
Bengaluru	South
Hyderabad	South
Mumbai	West
Pune	West
Delhi	North
Kolkata	East
Ahmedabad	West

These are illustrative records. Ensure the city names match the actual distinct values in your dataset.
Expected output columns
1. Product ID
2. Product Name
3. Category
4. Seller
5. Seller City
6. Business Region
7. Final Price
8. Stock Available

SQL concepts
- JOIN operations
- INNER JOIN
- Filtering
- CTE
*/


CREATE TABLE city_region_mapping (
    "seller_city" VARCHAR(50) NOT NULL, 
    "business_region" VARCHAR(50) NOT NULL)

SELECT * FROM city_region_mapping

INSERT INTO city_region_mapping ("seller_city" , "business_region")
VALUES
    ('Chennai', 'South'),
    ('Bengaluru', 'South'),
    ('Hyderabad', 'South'),
    ('Mumbai','West'),
    ('Pune', 'West'),
    ('Delhi', 'North'),
    ('Kolkata', 'East'),
    ('Ahmedabad', 'West')

SELECT * FROM city_region_mapping

WITH joining_table AS (
    SELECT
        main_tab.product_id,
        main_tab.product_name,
        main_tab.category,
        main_tab.seller,
        main_tab.seller_city,
        supp_tab.business_region,
        main_tab.final_price,
        main_tab.stock_available
    FROM project_9_flipkart_product_data_analysis AS main_tab
    INNER JOIN city_region_mapping AS supp_tab
        ON main_tab.seller_city = supp_tab.seller_city
    WHERE main_tab.stock_available > 0
)

SELECT
    cte_1.product_id,
    cte_1.product_name,
    cte_1.category,
    cte_1.seller,
    cte_1.seller_city,
    cte_1.business_region,
    cte_1.final_price,
    cte_1.stock_available
FROM joining_table AS cte_1

/*
Project 9 – Q3: Ranking Products Within Each Category

Business scenario:
The e-commerce team wants to identify the highest-priced products within each product category to understand how product prices are distributed across categories.

Business requirements:
1. Consider all products, regardless of stock availability.
2. Rank products within each category based on final_price, from highest to lowest.
3. Assign a ranking separately within each category.
4. Return the top 3 ranked products from every category.
5. If multiple products have the same price, assign them the same rank.

Expected output columns
1. Product ID
2. Product Name
3. Category
4. Brand
5. Final Price
6. Price Rank

SQL concepts
- Window Functions
- DENSE_RANK()
- PARTITION BY
- ORDER BY
- Filtering
- CTE
Your task: Write the SQL query to meet these requirements. Incorporate the CTE independently.
*/

WITH price_rank_calculation AS (
    SELECT
        product_id,
        product_name,
        category,
        brand,
        final_price,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY final_price DESC
        ) AS price_rank
    FROM project_9_flipkart_product_data_analysis
),

filtering_rank AS (
    SELECT
        product_id,
        product_name,
        category,
        brand,
        final_price,
        price_rank
    FROM price_rank_calculation
    WHERE price_rank <= 3
)

SELECT
    product_id,
    product_name,
    category,
    brand,
    final_price,
    price_rank
FROM filtering_rank

/*
Project 9 – Q4: Comparing High-Demand and Highly Rated Products
Business scenario:

The e-commerce team wants to compare two groups of products: products with high sales volume and products with strong customer ratings. They want a category-level summary to understand how these groups perform.
Business requirements
Create two separate category-level analyses:

Group 1 – High-demand products
- Consider products with units_sold >= 1000.
- Calculate the number of qualifying products.
- Calculate their total units sold and average rating.

Group 2 – Highly rated products
- Consider products with rating >= 4.5 AND review_count >= 1000.
- Calculate the number of qualifying products.
- Calculate their total units sold and average rating.

For both groups:
1. Group the results by category.
2. Use conditional aggregation to calculate the number of returnable and non-returnable products.
3. Combine both result sets using UNION ALL.
4. Standardize category names in the output using a string function.

Expected output columns
1. Analysis Group (High Demand / Highly Rated)
2. Category
3. Product Count
4. Total Units Sold
5. Average Rating
6. Returnable Product Count
7. Non-Returnable Product Count

SQL concepts
- Set Operations (UNION ALL)
- Conditional Aggregation (CASE WHEN with aggregate functions)
- String Functions (UPPER, TRIM)
- GROUP BY
- Filtering
- CTE
One dataset limitation: Your dataset does not contain a date column, so date/time functions are not applicable to this question. We won't force them into the query.

Your task: Write the SQL query covering both groups and combine their results using UNION ALL. Incorporate the CTE independently, as per our SOP.
*/

WITH high_demand_product AS (
    SELECT
        'High Demand' AS "Analysis Group",
        UPPER(TRIM(category)) AS category_name,
        COUNT(*) AS qualifying_products,
        SUM(units_sold) AS total_units,
        AVG(rating) AS average_rating,
        COUNT(
            CASE 
                WHEN is_returnable = 'TRUE' THEN 1
            END
        ) AS returnable_products,
        COUNT(
            CASE
                WHEN is_returnable = 'FALSE' THEN 1
            END
        ) AS non_returnable_products
    FROM project_9_flipkart_product_data_analysis
    WHERE units_sold >= 1000
    GROUP BY UPPER(TRIM(category))
),

high_rated_product AS (
    SELECT
        'Highly Rated' AS "Analysis Group",
        UPPER(TRIM(category)) AS category_name,
        COUNT(*) AS qualifying_products,
        SUM(units_sold) AS total_units,
        AVG(rating) AS average_rating,
        COUNT(
            CASE 
                WHEN is_returnable = TRUE THEN 1
            END
        ) AS returnable_products,
        COUNT(
            CASE
                WHEN is_returnable = FALSE THEN 1
            END
        ) AS non_returnable_products
    FROM project_9_flipkart_product_data_analysis
    WHERE rating >= 4.5 AND review_count >= 1000
    GROUP BY UPPER(TRIM(category))
),

applying_union_all AS (
    SELECT 
        "Analysis Group",
        category_name,
        qualifying_products,
        total_units,
        average_rating,
        returnable_products,
        non_returnable_products
    FROM high_demand_product

    UNION ALL 

    SELECT
        "Analysis Group",
        category_name,
        qualifying_products,
        total_units,
        average_rating,
        returnable_products,
        non_returnable_products
    FROM high_rated_product
)

SELECT
    "Analysis Group",
    category_name,
    qualifying_products,
    total_units,
    average_rating,
    returnable_products,
    non_returnable_products
FROM applying_union_all






