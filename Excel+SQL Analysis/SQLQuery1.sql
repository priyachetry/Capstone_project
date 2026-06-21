create database capstoneproject

--10 essential sql queries


--1. Select with WHERE and ORDER BY
--Question 1) Retrieve transactions where amount > 500 sorted by descending
select *
from transactions
where total_amount > 500
order by total_amount desc;


--2. COUNT by category
--Question 2) count number of orders in each category
select p.category,count(*) as total_orders
from order_items oi
join products p on oi.product_id = p.product_id
group by p.category;


--3. SUM (Total revenue)
--Question 3) Calculate total revenue
select sum(total_amount) as total_revenue
from transactions;


--4. AVG (Average order value)
--Question 4) Find average transaction amount
select avg(total_amount) as avg_order_value
from transactions;


--5. GROUP BY (Monthly Revenue) 
--Question 5) Calculate monthly revenue
select
     month(order_date) as month,
     sum(total_amount) as monthly_revenue
from transactions
group by month(order_date)
order by month;


--6. INNER JOIN (Order with Products)
--Question 6) Show product name,quantity,and price
select
    p.product_name,
    oi.quantity,
    oi.unit_price
from order_items oi
inner join products p
on oi.product_id = p.product_id;


--7. Subquery (Top Customers)
--Question 7)Find top 5 customers by spending 
select *
from customers
where customer_id in (
    select top 5 customer_id
    from transactions
    group by customer_id
    order by sum(total_amount) desc
);


--8. CASE Statement (Customer Segmentation)
--Question 8)Segment customer based on spending 
select
    customer_id,
    sum(total_amount) as total_spent,
    case
       when sum(total_amount) > 1000 then 'high value'
       when sum(total_amount) between 500 and 1000 then 'medium value'
       else 'low value'
    end as customer_segment
from transactions
group by customer_id;


--9. Window Function (ROW_NUMBER Ranking)
--Question 9) Rank customers based on spending
select
    customer_id,
    sum(total_amount) as total_spent,
    row_number() over (order by sum(total_amount) desc) as rang_no
from transactions
group by customer_id;


--10. Top Selling Products
--Question 10) Find top-selling product
select
    p.product_name,
    sum(cast(oi.quantity as int)) as total_sold
from order_items oi
join products p
on oi.product_id = p.product_id
group by p.product_name
order by total_sold desc;


--11. Top Cities
--Question 11) Top cities by revenue
select c.region,
sum(cast(t.total_amount as decimal(10,2))) as revenue
from customers c
join transactions t on c.customer_id = t.customer_id
group by c.region
order by revenue desc;


--12. Repeated Customers
--Question 12) Repeat customer
select customer_id,count(*) as total_orders
from transactions
group by customer_id
having count(*) > 1;

