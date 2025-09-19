/*-----------------------------------------------------------------------------
                  Project: Monday Coffee – MIS Expansion Report
                  Objective: 
                    Analyze sales data to identify top 3 cities 
                    for opening new coffee shops in India.  

                  Focus Areas:
                    - Sales & Revenue by City
                    - Customer Base & Growth Trend
                    - Profitability Insights  

-------------------------------------------------------------------------------*/

select * from city
select * from customers
select * from products
select * from sales

-- Reports and Analysis


-- Q1. Coffee Consumers Count
-- How many people in each city are estimated to consume coffee, given that 25% of the population does?

SELECT  
    city_name,  
    CAST(ROUND((population * 0.25) / 1000000.0, 2) AS DECIMAL(10,2)) AS coffee_consumers_inmillion,  
    city_rank  
FROM city
ORDER BY population DESC;

-- Q2. Total Revenue from Coffee Sales
-- What is the total revenue generated from coffee sales across all cities in the last quarter of 2023?

select  ct.city_name,
        sum(s.total) as Total_revenue
from sales s 
     join customers c
     on s.customer_id = c.customer_id
     join city ct
     on c.city_id = ct.city_id
where year(s.sale_date) = 2023
      and
      DATEPART(QUARTER, s.sale_date) = 4
group by ct.city_name
order by Total_revenue desc


-- Q3. Sales Count for Each Product
-- How many units of each coffee product have been sold?
SELECT p.product_name , count(s.product_id) as total_units_sold
from products p join sales s
on p.product_id = s.product_id
group by p.product_name
order by total_units_sold desc


-- Q4. Average Sales Amount per City
-- What is the average sales amount per customer in each city?

select ct.city_name , count(distinct s.customer_id) as total_custs,
        sum(s.total)  as total_revenue_from_city,
        cast(cast(sum(s.total) as decimal (10,2))/
        cast(count(distinct s.customer_id) as decimal (10,2))as decimal (10,2)) as avg_revenue_per_customer
from sales s
join customers c
on s.customer_id = c.customer_id
join city ct
on ct.city_id = c.city_id
group by ct.city_name 
order by total_revenue_from_city desc,
            avg_revenue_per_customer desc


-- Q5. City Population and Coffee Consumers
-- Provide a list of cities along with their populations and estimated coffee consumers.

with city_table as
(select city_name,
CONCAT( cast(round(population* 0.25 / 1000000 , 2) as decimal(10,2)), ' M') as coffee_consumers_inmillions
from city),

cust_table as
(select ct.city_name, count(distinct c.customer_id) as customer_count
from city ct join customers c
on ct.city_id = c.city_id
group by ct.city_name)

select city_table.city_name,
       city_table.coffee_consumers_inmillions,
       cust_table.customer_count
from city_table join cust_table
ON city_table.city_name = cust_table.city_name
order by city_table.coffee_consumers_inmillions desc,
       cust_table.customer_count desc

-- Q6. Top Selling Products by City
-- What are the top 3 selling products in each city based on sales volume?

select * from 
(select ct.city_name , p.product_name, count(s.product_id) as total_order,
       DENSE_RANK() over(partition by ct.city_name order by count(s.product_id) desc) as ranks
from products p join sales s
on p.product_id = s.product_id
join customers c
on c.customer_id = s.customer_id
join city ct
on ct.city_id = c.city_id
group by ct.city_name , p.product_name) as Table_
where ranks <= 3


-- Q7. Customer Segmentation by City
-- How many unique customers are there in each city who have purchased coffee products?
select * from products

SELECT ct.city_name, count(distinct c.customer_id) as cx_count
from customers c join city ct
on ct.city_id = c.city_id
group by ct.city_name

------OR-------

SELECT 
	ci.city_name,
	COUNT(DISTINCT c.customer_id) as unique_cx
FROM city as ci
LEFT JOIN
customers as c
ON c.city_id = ci.city_id
JOIN sales as s
ON s.customer_id = c.customer_id
WHERE 
	s.product_id IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14)
GROUP BY ci.city_name

-- Q8. Average Sale vs Rent
-- Find each city and their average sale per customer and avg rent per customer
with avg_tab as
(
select ct.city_name, sum(s.total) as total_revenue,
         count(distinct s.customer_id) as total_cx,
        cast(cast(sum(s.total)as decimal (10,2))/cast(count(distinct s.customer_id)as decimal (10,2)) as decimal (10,2)) as avg_sales_per_customer
        from sales s join customers c
        on s.customer_id = c.customer_id
        join city ct
        on ct.city_id = c.city_id
        group by ct.city_name
),
city_tab as
(
select city_name, estimated_rent
from city
)
select atb.city_name,
        ctb.estimated_rent,
       cast(cast(ctb.estimated_rent as decimal (10,2))/cast(atb.total_cx as decimal (10,2)) as decimal (10,2))as avg_rent_per_cutomer,
       avg_sales_per_customer
from avg_tab as atb join city_tab ctb
on atb.city_name = ctb.city_name
order by   avg_sales_per_customer  desc,
            avg_rent_per_cutomer desc

-- Q9. Monthly Sales Growth
-- Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly).
-- by each city
with monthly_sales as
(select ct.city_name,
       month(s.sale_date) month_num, 
       year(s.sale_date) as year_num,
       sum(s.total) as total_sales
from sales s join customers c
on s.customer_id = c.customer_id
join city ct
on ct.city_id = c.city_id
group by ct.city_name,month(sale_date), year(sale_date) 

), 
growth_table as
(
select city_name,
        month_num,
        year_num,
        total_sales,
        lag(total_sales, 1) over(partition by city_name order by year_num,month_num ) as last_month_sale
        from monthly_sales)
select city_name,
       month_num,
       year_num,
       last_month_sale,
       total_sales,
      cast(cast(total_sales-last_month_sale as decimal(10,2))/ last_month_sale *100 as decimal(10,2)) as growth_ratio
       from growth_table
where last_month_sale is not null

-- Q10. Market Potential Analysis
-- Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer

with sale_table as
(select ct.city_name, sum(s.total) as total_sale,
         count(distinct s.customer_id) as total_customer
        from sales s join customers c
        on s.customer_id = c.customer_id
        join city ct
        on ct.city_id = c.city_id
        group by ct.city_name
        ),
city_table as
(
select city_name, estimated_rent as total_rent,
            CAST(ROUND((population * 0.25) / 1000000.0, 2) AS DECIMAL(10,2)) AS estimated_coffee_consumers_inmillion
        from city
)
select   st.city_name,
              st.total_sale,
              st.total_customer,
              ct.total_rent,
              ct.estimated_coffee_consumers_inmillion,
              cast(cast(st.total_sale as decimal (10,2))/cast(st.total_customer  as decimal (10,2)) as decimal (10,2)) as avg_sale_per_cust,
              cast(cast(ct.total_rent as decimal (10,2))/cast(st.total_customer  as decimal (10,2)) as decimal (10,2)) as avg_rent_per_cust

    from sale_table st join city_table ct
on st.city_name = ct.city_name
order by  st.total_sale desc


/* -- Key Findings & Insights
City 1: Pune
	1.Average rent per customer is very low.
	2.Highest total revenue.
	3.Average sales per customer is also high.

City 2: Delhi
	1.Highest estimated coffee consumers at 7.7 million.
	2.Highest total number of customers, which is 68.
	3.Average rent per customer is 330 (still under 500).

City 3: Jaipur
	1.Highest number of customers, which is 69.
	2.Average rent per customer is very low at 156.
	3.Average sales per customer is better at 11.6k. ------*/