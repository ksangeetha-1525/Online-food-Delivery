-CREATE ONLINE_FOOD_DEL DATABSE

CREATE DATABASE ONLINE_FOOD_DEL;
USE ONLINE_FOOD_DEL;

--CREATE TABLES (cuatomer--restrurant--menu--order---order_del)

create table customers
(customer_id int primary key,
customer_name varchar(60),
email varchar(60),
city varchar(60),
signup_date date
);

--create resturant table

create table restaurant
(restaurant_id int primary key,
rest_name varchar(60),
city varchar(60),
reg_date date);

--create menu_item table

create table menu_item
(item_id int primary key,
restaurant_id int,
item_name varchar(60),
price decimal(10,2),
constraint fk_menu_rest
foreign key(restaurant_id)
references restaurant(restaurant_id)
);
show tables;
--create order table

CREATE TABLE `order` (
  order_id INT PRIMARY KEY,
  customer_id INT,
  restaurant_id INT,
  order_date DATE,
  order_status VARCHAR(30),
  total_amount DECIMAL(10,2),
  CONSTRAINT fk_order_customer
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_order_restaurant
    FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id)
);
 --create order_details table
 
 CREATE TABLE order_details (
  order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
  order_id INT,
  item_id INT,
  quantity INT,
  item_price DECIMAL(10,2),
  CONSTRAINT fk_orderdetails_order
    FOREIGN KEY (order_id) REFERENCES `order`(order_id),
  CONSTRAINT fk_orderdetails_item
    FOREIGN KEY (item_id) REFERENCES menu_item(item_id)
);


--underdtand our food ordering system -queries

use online_food_del;

--1 Find name & price of all items costing more than 300/-

select item_name , price
from menu_item
where price>300;

--2 List top 5 cheapest food items

select item_name , price
from menu_item
order by price asc
limit 5;

--3 List all restaurants located in Delhi

SELECT *
FROM restaurant
WHERE city = 'Delhi';

-- 4 Show top 3 most expensive menu items

SELECT *
FROM menu_item
ORDER BY price DESC
LIMIT 3;

-- 5 List order IDs where quantity > 2

SELECT order_id
FROM order_details
WHERE quantity > 2;


use online_food_del;

alter table orders_details
rename to order_details;

--1 shows all orders along with resturant name from which they are placed

SELECT o.order_id, r.rest_name
FROM `order` o
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
LIMIT 0, 1000;

--2 list all customer names and order dates for orders placed in jan 2023

SELECT c.customer_name, o.order_date, o.order_id
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
WHERE o.order_date BETWEEN '2023-01-01' AND '2023-01-31'
LIMIT 0, 1000;

--3 List all customers along with their city who placed an order on or after
 '2023-01-01'
 
SELECT DISTINCT c.customer_name, c.city
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2023-01-01';

 --4 .Show restaurant names and order IDs for orders placed from restaurants
 in Mumbai

SELECT r.rest_name, o.order_id
FROM restaurant r
JOIN `order` o ON r.restaurant_id = o.restaurant_id
WHERE r.city = 'Mumbai';

 --5 .Customers who have ordered from a specific restaurant - (any name of
 your choice)
 
 SELECT DISTINCT c.customer_name
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
WHERE r.rest_name = 'Spice Garden';

 use online_food_del;
 
 --1 count how many orders each customer has placed

SELECT c.customer_name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.customer_name;

--2 show total revenue earned from each city

SELECT SUM(m.price * od.quantity) AS total_revenue, r.city
FROM restaurant r
JOIN menu_item m ON r.restaurant_id = m.restaurant_id
JOIN order_details od ON od.item_id = m.item_id
JOIN `order` o ON o.order_id = od.order_id
GROUP BY r.city
LIMIT 0, 1000;

--3 Find the total number of times each food item was ordered

SELECT m.item_name, SUM(od.quantity) AS total_ordered
FROM menu_item m
JOIN order_details od ON m.item_id = od.item_id
GROUP BY m.item_name;

  --4 Calculate the average order value for each customer city

SELECT c.city, AVG(o.total_amount) AS avg_order_value
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.city;

--5 Find how many different food items were ordered per
 restaurant
 
 SELECT r.rest_name, COUNT(DISTINCT od.item_id) AS unique_items_ordered
FROM restaurant r
JOIN menu_item m ON r.restaurant_id = m.restaurant_id
JOIN order_details od ON m.item_id = od.item_id
GROUP BY r.rest_name;

use online_food_del;
--1 find clients with more than 5 total orders.
city.total order-count()

SELECT r.city, COUNT(o.order_id) AS total_orders
FROM `order` o
JOIN restaurant r ON o.restaurant_id = r.restaurant_id
GROUP BY r.city
LIMIT 0, 1000;

--2 show food items that earned more than 1000/- in total revenue
item_name (revenue = price*quantity)

SELECT m.item_name, SUM(m.price * od.quantity) AS revenue
FROM menu_item m
JOIN order_details od ON m.item_id = od.item_id
GROUP BY m.item_name
HAVING SUM(m.price * od.quantity) > 1000;

--3 ist customers who placed more than 3 orders

SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3
LIMIT 0, 1000;

--4. Display menu items that were ordered more than 2 times

SELECT m.item_id, m.item_name, COUNT(od.order_id) AS times_ordered
FROM menu_item m
JOIN order_details od ON m.item_id = od.item_id
GROUP BY m.item_id, m.item_name
HAVING COUNT(od.order_id) > 2;

 --5. Find categories where the average item price is greater than ₹300

SELECT item_id, item_name, price
FROM menu_item
WHERE price > 300;

use online_food_del;

--1. show menu item,price along with the average price of all items

select item_name,price,(select avg(price) from menu_item) as avg_price
from menu_item;

--2 show customers who placed at least one order

select customer_name, customer_id
from customers
where customer_id in (select customer_id from order_details)
limit 0, 1000;

--3   Show each food item and how much more it costs than the average

SELECT item_name,price,
    ROUND(price - (SELECT AVG(price) FROM menu_item), 2) AS price_difference_from_avg
FROM 
    menu_item;

--4 . List food items that cost more than the average pric

SELECT item_name,price
FROM menu_item
WHERE price > (SELECT AVG(price) FROM menu_item);

--5  Show customers who haven’t placed any orders (HINT: USE “not in” )

SELECT customer_id, customer_name
FROM customers
WHERE customer_id NOT IN (
        SELECT customer_id FROM `order`
    );
    
    use online_food_del;
    
    --summary query
    
    --1.total orders per city 
  
SELECT
    r.city,
    COUNT(o.order_id) AS total_orders
FROM order_details AS o
JOIN menu_item AS m
    ON o.item_id = m.item_id
JOIN restaurant AS r
    ON m.restaurant_id = r.restaurant_id
GROUP BY r.city
ORDER BY total_orders desc;

--jaipur, Hydrabad, Delhi have the heighest number of food orders compared to other cities
--active markets
--focus-marketing efforts,special offers
--expanshion starategies
--improve operations in other cities

--2  revenue generated by each food item

SELECT
    m.item_name,
    SUM(m.price * o.quantity) AS total_revenue
FROM order_details AS o
JOIN menu_item AS m
    ON o.item_id = m.item_id
GROUP BY m.item_name
ORDER BY total_revenue DESC;

--insights -best performing food items
--aloo paratha,fish curry,and hakka noodles the top 3 food item  generating higher revenue
--promote it more prominetity on app
--ensure consiste availability and faster delivery

--3 Top 5 Spending Customers
SELECT 
    c.customer_id, 
    c.customer_name, 
    SUM(m.price * od.quantity) AS total_spent
FROM customers AS c
JOIN `order` AS o
    ON c.customer_id = o.customer_id
JOIN order_details AS od
    ON o.order_id = od.order_id
JOIN menu_item AS m
    ON od.item_id = m.item_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC
LIMIT 5;

--4.Restaurant-wise Order Count
SELECT 
    r.restaurant_id,
    r.rest_name AS restaurant_name,
    COUNT(o.order_id) AS total_orders
FROM restaurant AS r
JOIN `order` AS o
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.rest_name
ORDER BY total_orders DESC
LIMIT 0, 1000;

--5  Average Order Value by City

SELECT 
    r.city,
    ROUND(AVG(order_totals.total_amount), 2) AS avg_order_value
FROM (
    SELECT 
        o.order_id,
        r.city,
        SUM(mi.price * od.quantity) AS total_amount
    FROM `order` o
    JOIN restaurant r 
        ON o.restaurant_id = r.restaurant_id
    JOIN order_details od 
        ON o.order_id = od.order_id
    JOIN menu_item mi 
        ON od.item_id = mi.item_id
    GROUP BY o.order_id, r.city
) AS order_totals
GROUP BY r.city
ORDER BY avg_order_value DESC
LIMIT 0, 1000;

DESCRIBE restaurant;




SELECT 
    r.city, 
    AVG(o.total_amount) AS avg_order_value
FROM 
    restaurant AS r
JOIN 
    `order` AS o
    ON r.restaurant_id = o.restaurant_id
GROUP BY 
    r.city
ORDER BY 
    avg_order_value DESC
LIMIT 0, 1000;

-- 1.Monthly Order Trends
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(order_id) AS total_orders
FROM `order`
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

--2 .Top 3 Cities by Revenue

SELECT 
    r.city,
    SUM(o.total_amount) AS total_revenue
FROM restaurant AS r
JOIN `order` AS o 
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.city
ORDER BY total_revenue
LIMIT 3;

--3 . Number of Unique Customers per City 
SELECT 
    r.city,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM restaurant AS r
JOIN `order` AS o
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.city
ORDER BY unique_customers DESC;

--4 Most Frequently Ordered Items

SELECT 
    m.item_name,
    COUNT(od.item_id) AS order_count
FROM order_details AS od
JOIN menu_item AS m
    ON od.item_id = m.item_id
GROUP BY m.item_name
ORDER BY order_count DESC;

--5 Restaurants with Low Order Counts (< 30)
SELECT 
    r.restaurant_id,
    r.rest_name,
    COUNT(o.order_id) AS total_orders
FROM restaurant AS r
JOIN `order` AS o
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.rest_name
HAVING total_orders < 30
ORDER BY total_orders ASC;


---14 days pro level

Day 1

use online_food_del;

--1. get the top 5 customers based on total orders placed

SELECT c.customer_name, c.customer_id, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.customer_name, c.customer_id
ORDER BY total_orders DESC
LIMIT 5;

--2 show total amount spent by each customer

SELECT c.customer_name,c.customer_id,SUM(m.price * od.quantity) AS total_spent
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item m ON od.item_id = m.item_id
GROUP BY c.customer_name, c.customer_id
ORDER BY total_spent DESC;

--3  which restaturant has served the highest number of unique customers

SELECT r.rest_name, COUNT(DISTINCT o.customer_id) AS unique_customers
FROM restaurant r
JOIN `order` o ON r.restaurant_id = o.restaurant_id
GROUP BY r.rest_name
ORDER BY unique_customers DESC
LIMIT 1;

--4 Find top 3 most frequently ordered items.

SELECT m.item_name,SUM(od.quantity) AS total_ordered
FROM order_details od
JOIN menu_item m ON od.item_id = m.item_id
GROUP BY m.item_name
ORDER BY total_ordered DESC
LIMIT 3;

 --5. Get list of customers who have placed more than 3 orders.
SELECT c.customer_id,c.customer_name,COUNT(o.order_id) AS total_orders
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3
ORDER BY total_orders DESC;

--6 Find average quantity per order per restaurant.
SELECT 
    r.rest_name,
    AVG(order_qty.total_quantity) AS avg_quantity_per_order
FROM restaurant r
JOIN `order` o 
    ON r.restaurant_id = o.restaurant_id
JOIN (
    SELECT 
        od.order_id, 
        SUM(od.quantity) AS total_quantity
    FROM order_details od
    GROUP BY od.order_id
) AS order_qty
    ON o.order_id = order_qty.order_id
GROUP BY r.rest_name
ORDER BY avg_quantity_per_order DESC;

 --7 List customers and the restaurants they’ve ordered from more than once.

SELECT 
    c.customer_name,
    r.rest_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN `order` o 
    ON c.customer_id = o.customer_id
JOIN restaurant r 
    ON o.restaurant_id = r.restaurant_id
GROUP BY c.customer_name, r.rest_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;

 --8 Identify the top 3 revenue-generating restaurant
SELECT 
    r.rest_name,
    SUM(m.price * od.quantity) AS total_revenue
FROM restaurant r
JOIN `order` o 
    ON r.restaurant_id = o.restaurant_id
JOIN order_details od 
    ON o.order_id = od.order_id
JOIN menu_item m 
    ON od.item_id = m.item_id
GROUP BY r.rest_name
ORDER BY total_revenue DESC
LIMIT 3;


use online_food_del;

--1 tag customers based on city (mum-metro_cust, delhi-metro_cust, rest non-metro_cuat)

SELECT customer_name,customer_id,city,
    CASE
        WHEN city = 'Mumbai' THEN 'Metro Customer'
        WHEN city = 'Delhi' THEN 'Metro Customer'
        ELSE 'Non-Metro Customer'
    END AS city_type
FROM customers;

--2 count orders placed by metro vs non metro customers

SELECT 
    CASE
        WHEN c.city IN ('Delhi', 'Mumbai') THEN 'Metro'
        ELSE 'Non_Metro'
    END AS customer_type, 
    COUNT(*) AS total_orders
FROM `order` o
JOIN customers c 
    ON o.customer_id = c.customer_id
GROUP BY customer_type;

--3 high vs low value orders (based on total price)
SELECT 
    o.order_id, 
    SUM(m.price * od.quantity) AS total_value,
    CASE
        WHEN SUM(m.price * od.quantity) > 1000 THEN 'High Value'
        ELSE 'Low Value'
    END AS order_category
FROM `order` o
JOIN order_details od 
    ON o.order_id = od.order_id
JOIN menu_item m 
    ON od.item_id = m.item_id
GROUP BY o.order_id;

--4 : Conditional Count – How Many High Value Orders (ABOVE ₹500) & low value orders (BELOW ₹500)
SELECT 
    SUM(CASE WHEN total_value > 500 THEN 1 ELSE 0 END) AS high_value_orders,
    SUM(CASE WHEN total_value <= 500 THEN 1 ELSE 0 END) AS low_value_orders
FROM (
    SELECT 
        o.order_id,
        SUM(m.price * od.quantity) AS total_value
    FROM `order` o
    JOIN order_details od 
        ON o.order_id = od.order_id
    JOIN menu_item m 
        ON od.item_id = m.item_id
    GROUP BY o.order_id
) AS order_totals;

--5 :Categorize Restaurants Based on Year of Registration as an old or new partner (BEFORE 2025 AS OLD PARTNER) 
SELECT 
    restaurant_id,
    rest_name,
    city,
    reg_date,
    CASE
        WHEN YEAR(reg_date) < 2025 THEN 'Old Partner'
        ELSE 'New Partner'
    END AS partner_category
FROM restaurant;

--6  Tag Each Item as "Premium", "Standard", or "Economy" Based on Price ( Price > ₹500 'Premium' , ₹201 to ₹500 →'Standard' , ≤ ₹200 →'Economy' )

SELECT 
    item_id,
    item_name,
    price,
    CASE
        WHEN price > 500 THEN 'Premium'
        WHEN price BETWEEN 201 AND 500 THEN 'Standard'
        ELSE 'Economy'
    END AS price_category
FROM menu_item;

--7  Reward Tier to customers Based on Number of Orders Placed (( >= 10 ) Gold, (BETWEEN 5 AND 9 ) Silver, (<9) Bronze) 
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    CASE
        WHEN COUNT(o.order_id) >= 10 THEN 'Gold'
        WHEN COUNT(o.order_id) BETWEEN 5 AND 9 THEN 'Silver'
        ELSE 'Bronze'
    END AS reward_tier
FROM customers c
LEFT JOIN `order` o 
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

--8  Classify Customers as "Active", "Moderate", or "Inactive" Based on Signup Year (If signed up in 2025 →'Active' ,   in 2024 →'Moderate' ,  Else →'Inactive')

SELECT 
customer_id,
    customer_name,
    signup_date,
    CASE
        WHEN YEAR(signup_date) = 2025 THEN 'Active'
        WHEN YEAR(signup_date) = 2024 THEN 'Moderate'
        ELSE 'Inactive'
    END AS activity_status
FROM customers;


use online_food_del;
 --1:  Find customers who placed more orders than the average number of orders per customer.

SELECT customer_id, COUNT(order_id) AS total_orders
FROM `order`
GROUP BY customer_id
HAVING COUNT(order_id) > (
    SELECT AVG(order_count)
    FROM (
        SELECT COUNT(order_id) AS order_count
        FROM `order`
        GROUP BY customer_id
    ) AS customer_order_counts
);

--2 Show me the customers who never ordered from a restaurant located in their own city.

SELECT c.customer_id, c.customer_name, c.city
FROM customers c
WHERE c.customer_id NOT IN (
    SELECT o.customer_id
    FROM `order` o
    JOIN restaurant r ON o.restaurant_id = r.restaurant_id
    JOIN customers c2 ON o.customer_id = c2.customer_id
    WHERE c2.city = r.city
);

--3 For each city, list the restaurant with the highest total revenue.
DESC restaurant;
DESC order_details;

WITH revenue_per_restaurant AS (
    SELECT r.city,
           r.restaurant_id,
           r.rest_name AS restaurant_name,
           SUM(od.quantity * od.item_price) AS total_revenue,
           ROW_NUMBER() OVER (
               PARTITION BY r.city
               ORDER BY SUM(od.quantity * od.item_price) DESC
           ) AS rn
    FROM restaurant r
    JOIN `order` o ON r.restaurant_id = o.restaurant_id
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY r.city, r.restaurant_id, r.rest_name
)
SELECT city, restaurant_id, restaurant_name, total_revenue
FROM revenue_per_restaurant
WHERE rn = 1;

--4 Top 5 Most Expensive Menu Items
DESC menu_item;

SELECT item_id, item_name, price
FROM menu_item
ORDER BY price DESC
LIMIT 5;

--5 Find the restaurant with the highest average item price

SELECT r.restaurant_id,
       r.rest_name,
       r.city,
       AVG(m.price) AS avg_item_price
FROM restaurant r
JOIN menu_item m ON r.restaurant_id = m.restaurant_id
GROUP BY r.restaurant_id, r.rest_name, r.city
ORDER BY avg_item_price DESC
LIMIT 1;

--6 Find all restaurants that have received more orders than the average number of orders per restaurant.
SELECT r.restaurant_id,
       r.rest_name,
       r.city,
       COUNT(o.order_id) AS total_orders
FROM restaurant r
JOIN `order` o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.rest_name, r.city
HAVING COUNT(o.order_id) > (
    SELECT AVG(order_count)
    FROM (
        SELECT COUNT(o2.order_id) AS order_count
        FROM `order` o2
        GROUP BY o2.restaurant_id
    ) AS subquery
);

--7 List the most frequently ordered menu item (overall), and how many times it was ordered.

SELECT m.item_id,
       m.item_name,
       SUM(od.quantity) AS total_ordered
FROM order_details od
JOIN menu_item m ON od.item_id = m.item_id
GROUP BY m.item_id, m.item_name
ORDER BY total_ordered DESC
LIMIT 1;

--8 Customers with more than 2 total orders

SELECT c.customer_id,
       c.customer_name,
       COUNT(o.order_id) AS total_orders
FROM customers c
JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 2;

 --1.First Order of Each Customer 
 
 use online_food_del;
SELECT o.*
FROM `order` o
JOIN (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM `order`
    GROUP BY customer_id
) f 
ON o.customer_id = f.customer_id
AND o.order_date = f.first_order_date;

--2  Top 2 Most Expensive Items in Each Restaurant
SELECT *
FROM (
    SELECT 
        m.item_id,
        m.restaurant_id,
        m.item_name,
        m.price,
        ROW_NUMBER() OVER (PARTITION BY m.restaurant_id ORDER BY m.price DESC) AS rn
    FROM menu_item m
) ranked
WHERE rn <= 2;

--3 : Find Frequent Diners using NTILE

SELECT customer_id, total_orders,
       NTILE(4) OVER (ORDER BY total_orders DESC) AS diner_category
FROM (
    SELECT customer_id, COUNT(*) AS total_orders
    FROM `order`
    GROUP BY customer_id
) t;

--4 Assign a Serial Number to All Orders  (Gives a unique number to every order in order of date.) 

SELECT 
    ROW_NUMBER() OVER (ORDER BY order_date ASC) AS serial_no,
    o.*
FROM `order` o;


--5 Get First Item in the Menu per restaurant  (Find the alphabetically first item per restaurant.) 

SELECT restaurant_id, MIN(item_name) AS first_item
FROM menu_item
GROUP BY restaurant_id;

--6  Total Number of Orders Each Customer Placed ( Show total orders per customer without collapsing rows.) 

SELECT 
    o.order_id,
    o.customer_id,
    o.order_date,
    COUNT(*) OVER (PARTITION BY o.customer_id) AS total_orders_per_customer
FROM `order` o;

--7 Restaurant with Highest Price Menu Item ,1 per restaurant ---(Find the most expensive item in each restaurant.) 

DESCRIBE restaurant;
SELECT r.restaurant_id, r.rest_name, 
       MAX(m.price) AS highest_price
FROM menu_item m
JOIN restaurant r ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.rest_name;

--8 Average Price of Items for Each Restaurant (Compare item price to restaurants average price.

SELECT 
    r.restaurant_id,
    r.rest_name,
    m.item_id,
    m.item_name,
    m.price,
    AVG(m.price) OVER (PARTITION BY m.restaurant_id) AS avg_price_per_restaurant
FROM menu_item m
JOIN restaurant r ON m.restaurant_id = r.restaurant_id;

--1  Customer’s Last Order Date

SELECT customer_id, MAX(order_date) AS last_order_date
FROM `order`
GROUP BY customer_id;

--2  Identify Repeat Customers (Customers who have more than 1 order.

SELECT customer_id, COUNT(*) AS total_orders
FROM `order`
GROUP BY customer_id
HAVING COUNT(*) > 1;

--3  Get Previous and Next Item Ordered by Each Customer
SELECT 
    o.customer_id,
    o.order_id,
    o.order_date,
    m.item_name,
    LAG(m.item_name) OVER (PARTITION BY o.customer_id ORDER BY o.order_date)  AS prev_item,
    LEAD(m.item_name) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS next_item
FROM `order` o
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item m ON od.item_id = m.item_id;

--4 :Previous Order Date for Each Customer ( Compare each order’s date to the previous one for that customer.)

SELECT 
    o.customer_id,
    o.order_id,
    o.order_date,
    LAG(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS prev_order_date
FROM `order` o
ORDER BY o.customer_id, o.order_date;

--5 Next Order Date for Each Customer (Look ahead to see when the customer placed their next order.)

SELECT 
    o.customer_id,
    o.order_id,
    o.order_date,
    LEAD(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS next_order_date
FROM `order` o
ORDER BY o.customer_id, o.order_date;

--6  Find the Cheapest Item per Restaurant

SELECT r.restaurant_id, r.rest_name, 
       MIN(m.price) AS cheapest_price
FROM menu_item m
JOIN restaurant r ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.rest_name;

--7 :Percentile Bucket for Customers (Top/Bottom Tiers) -   (Divide customers into 5 groups (like top 20%, bottom 20%, etc.).)
SELECT 
    c.customer_id,
    c.customer_name,
    t.total_orders,
    NTILE(5) OVER (ORDER BY t.total_orders DESC) AS percentile_bucket
FROM (
    SELECT customer_id, COUNT(*) AS total_orders
    FROM `order`
    GROUP BY customer_id
) t
JOIN customers c ON c.customer_id = t.customer_id
ORDER BY percentile_bucket, total_orders DESC;

--8  Rank Restaurants by Total Revenue  Without Gaps (restaurants with the same revenue should have the same rank, without skipping numbers.)
SELECT 
    r.restaurant_id,
    r.rest_name,
    SUM(od.quantity * m.price) AS total_revenue,
    DENSE_RANK() OVER (ORDER BY SUM(od.quantity * m.price) DESC) AS revenue_rank
FROM `order` o
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item m ON od.item_id = m.item_id
JOIN restaurant r ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.rest_name
ORDER BY total_revenue DESC;

use online_food_del;
--1  customer_total_spend
SELECT 
    c.customer_id,
    c.customer_name,
    SUM(od.quantity * m.price) AS customer_total_spend
FROM customers c
JOIN `order` o       ON c.customer_id = o.customer_id
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item m      ON od.item_id = m.item_id
GROUP BY c.customer_id, c.customer_name
ORDER BY customer_total_spend DESC;

--2  customer_order_count

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS customer_order_count
FROM customers c
LEFT JOIN `order` o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY customer_order_count DESC;

--3  most_ordered_items

SELECT 
    m.item_id,
    m.item_name,
    SUM(od.quantity) AS total_ordered
FROM order_details od
JOIN menu_item m ON od.item_id = m.item_id
GROUP BY m.item_id, m.item_name
ORDER BY total_ordered DESC;

--4 Create a SQL view named avg_spend_per_order that displays each order’s ID, the customer ID, and the total spend for that order.
SELECT * FROM avg_spend_per_order;

SELECT *
FROM avg_spend_per_order
ORDER BY total_spend DESC
LIMIT 5;

-- 5  Create a SQL view named restaurant_performance that displays each restaurant’s ID, name, total number of orders, and total
 revenue. 
 SELECT * FROM restaurant_performance;
SELECT 
    rp.restaurant_id,
    r.rest_name AS restaurant_name,
    rp.total_orders,
    rp.total_revenue,
    rp.total_revenue / rp.total_orders AS avg_revenue_per_order,
    RANK() OVER (ORDER BY rp.total_revenue DESC) AS revenue_rank
FROM 
    restaurant_performance rp
JOIN 
    restaurant r ON rp.restaurant_id = r.restaurant_id;

--6  Create a SQL view named city_customer_spending that displays each city and the total amount spent by customers from that city. 

SELECT * FROM city_customer_spending;
CREATE OR REPLACE VIEW city_customer_spending AS
SELECT 
    city, 
    total_spent,
    RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM city_customer_spending;

--7 :Create a SQL view named top_high_value_orders that displays the top 5 highest-value orders. The view should include the order ID,
 customer name, order date, and the total order value.
 
SELECT * FROM top_high_value_orders;
CREATE OR REPLACE VIEW bottom_low_value_orders AS
SELECT 
    o.order_id,
    c.customer_name AS customer_name,
    o.order_date,
    SUM(od.quantity * m.price) AS total_order_value
FROM 
    `order` o
JOIN 
    customers c ON o.customer_id = c.customer_id
JOIN 
    order_details od ON o.order_id = od.order_id
JOIN 
    menu_item m ON od.item_id = m.item_id
GROUP BY 
    o.order_id, c.customer_name, o.order_date
ORDER BY 
    total_order_value ASC
LIMIT 5;

SELECT * FROM bottom_low_value_orders;

--8 Create a SQL view named customers_without_orders that lists all customers who have never placed an order. The view should include the
 customer ID, name, email, city, and signup date.
 
 CREATE OR REPLACE VIEW customers_without_orders AS
SELECT 
    c.customer_id,
    c.customer_name,
    c.email,
    c.city,
    c.signup_date
FROM 
    customers c
LEFT JOIN 
    `order` o ON c.customer_id = o.customer_id
WHERE 
    o.order_id IS NULL;


--1 Find top 3 customers (based on total spending) using a temporary table

-- Step 1: Create a temporary table with total spending per customer
CREATE TEMPORARY TABLE temp_customer_spending AS
SELECT 
    c.customer_id,
    c.customer_name,
    SUM(od.quantity * m.price) AS total_spent
FROM 
    customers c
JOIN 
    `order` o ON c.customer_id = o.customer_id
JOIN 
    order_details od ON o.order_id = od.order_id
JOIN 
    menu_item m ON od.item_id = m.item_id
GROUP BY 
    c.customer_id, c.customer_name;

-- Step 2: Select top 3 customers by spending
SELECT 
    customer_id,
    customer_name,
    total_spent
FROM 
    temp_customer_spending
ORDER BY 
    total_spent DESC
LIMIT 3;

--2 Top 3 restaurants by revenue
DESCRIBE restaurant;

SELECT  
    r.restaurant_id,  
    r.rest_name AS restaurant_name,  
    SUM(od.quantity * m.price) AS total_revenue  
FROM  
    restaurant r  
JOIN  
    menu_item m ON r.restaurant_id = m.restaurant_id  
JOIN  
    order_details od ON m.item_id = od.item_id  
JOIN  
    `order` o ON od.order_id = o.order_id  
GROUP BY  
    r.restaurant_id, r.rest_name  
ORDER BY  
    total_revenue DESC  
LIMIT 3;

--3 Explorers: customers who ordered from 5+ different restaurants

SELECT  
    o.customer_id,  
    c.customer_name,   -- adjust column name if needed  
    COUNT(DISTINCT r.restaurant_id) AS distinct_restaurants  
FROM  
    `order` o  
JOIN order_details od  
    ON o.order_id = od.order_id  
JOIN menu_item m  
    ON od.item_id = m.item_id  
JOIN restaurant r  
    ON m.restaurant_id = r.restaurant_id  
JOIN customers c  
    ON o.customer_id = c.customer_id  
GROUP BY  
    o.customer_id, c.customer_name  
HAVING  
    COUNT(DISTINCT r.restaurant_id) >= 5;


 --Task 1 — Customer Order Count
 --Goal:
 --Make a temporary table with each customer’s total number of orders.
 --Then, show customers who have more than 2 orders.

-- Step 1: Create a temporary table with each customer's order count
CREATE TEMPORARY TABLE temp_customer_order_count AS
SELECT 
    o.customer_id,
    COUNT(o.order_id) AS total_orders
FROM 
    `order` o
GROUP BY 
    o.customer_id;

-- Step 2: Query customers with more than 2 orders
SELECT 
    c.customer_id,
    c.customer_name,   -- adjust if column name is different
    t.total_orders
FROM 
    temp_customer_order_count t
JOIN 
    customers c ON t.customer_id = c.customer_id
WHERE 
    t.total_orders > 2;

-- Task 2 — Restaurant Revenue
 --Goal:
 --Create a temporary table with total revenue per restaurant.
 --Then, display restaurants where revenue is above ₹20,000.

-- Step 1: Create a temporary table with total revenue per restaurant
CREATE TEMPORARY TABLE temp_restaurant_revenue AS
SELECT 
    r.restaurant_id,
    r.rest_name,
    SUM(od.quantity * m.price) AS total_revenue
FROM 
    restaurant r
JOIN 
    menu_item m ON r.restaurant_id = m.restaurant_id
JOIN 
    order_details od ON m.item_id = od.item_id
JOIN 
    `order` o ON od.order_id = o.order_id
GROUP BY 
    r.restaurant_id, r.rest_name;

-- Step 2: Display restaurants with revenue above 20,000
SELECT 
    restaurant_id,
    rest_name,
    total_revenue
FROM 
    temp_restaurant_revenue
WHERE 
    total_revenue > 20000;


-- Task 3 — High Value Orders
 --Goal:
 --Make a temporary table with each order’s total value.
 --Then, show only orders above ₹1,000

-- Step 1: Create a temporary table with each order's total value
CREATE TEMPORARY TABLE temp_order_value AS
SELECT 
    o.order_id,
    o.customer_id,
    o.order_date,
    SUM(od.quantity * m.price) AS total_value
FROM 
    `order` o
JOIN 
    order_details od ON o.order_id = od.order_id
JOIN 
    menu_item m ON od.item_id = m.item_id
GROUP BY 
    o.order_id, o.customer_id, o.order_date;

-- Step 2: Show only orders above ₹1,000
SELECT 
    order_id,
    customer_id,
    order_date,
    total_value
FROM 
    temp_order_value
WHERE 
    total_value > 1000
ORDER BY 
    total_value DESC
    
    --Task 4 — Popular Items
 --Goal:
 --Create a temporary table with total quantity sold per menu item.
 --Then, show the top 5 items by quantity.
 
 DROP TEMPORARY TABLE IF EXISTS temp_popular_items;

CREATE TEMPORARY TABLE temp_popular_items AS
SELECT 
    m.item_id,
    m.item_name,
    SUM(od.quantity) AS total_quantity_sold
FROM 
    menu_item m
JOIN 
    order_details od ON m.item_id = od.item_id
GROUP BY 
    m.item_id, m.item_name;

    SELECT 
    item_id,
    item_name,
    total_quantity_sold
FROM 
    temp_popular_items
ORDER BY 
    total_quantity_sold DESC
LIMIT 5;

	--Task 5 — “Big cart” orders: orders with 5+ items (quantity-wise)
 --Goal:
 --Goal: Find orders with 5+ items using a temp table of order item counts
   DROP TEMPORARY TABLE IF EXISTS temp_order_item_counts;

CREATE TEMPORARY TABLE temp_order_item_counts AS
SELECT 
    o.order_id,
    SUM(od.quantity) AS total_items
FROM 
    `order` o
JOIN 
    order_details od ON o.order_id = od.order_id
GROUP BY 
    o.order_id;
    
    SELECT 
    order_id,
    total_items
FROM 
    temp_order_item_counts
WHERE 
    total_items >= 5;

 --1 Total orders per customer
    use online_food_del;
    SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM 
    customers c
LEFT JOIN 
    `order` o ON c.customer_id = o.customer_id
GROUP BY 
    c.customer_id, c.customer_name
ORDER BY 
    total_orders DESC;

    --2 First order date per customer
    
    SELECT 
    c.customer_id,
    c.customer_name,
    MIN(o.order_date) AS first_order_date
FROM 
    customers c
JOIN 
    `order` o ON c.customer_id = o.customer_id
GROUP BY 
    c.customer_id, c.customer_name
ORDER BY 
    first_order_date;

    --3  Number of menu items per restaurant
    
    SELECT 
    r.restaurant_id,
    r.rest_name,
    COUNT(m.item_id) AS total_menu_items
FROM 
    restaurant r
LEFT JOIN 
    menu_item m ON r.restaurant_id = m.restaurant_id
GROUP BY 
    r.restaurant_id, r.rest_name
ORDER BY 
    total_menu_items DESC;

-- Task 1 .Top 5 most‑sold items (by quantity)    [ CTE Name: item_qty 🔹
 Columns in CTE: item_id, item_name, total_qty.....🔹
 What it contains:
 Each menu item’s total quantity sold across all orders..]
    
    WITH item_qty AS (
    SELECT 
        m.item_id,
        m.item_name,
        SUM(od.quantity) AS total_qty
    FROM 
        menu_item m
    JOIN 
        order_details od ON m.item_id = od.item_id
    GROUP BY 
        m.item_id, m.item_name
)
SELECT 
    item_id,
    item_name,
    total_qty
FROM 
    item_qty
ORDER BY 
    total_qty DESC
LIMIT 5;

--Task 2. Customers who never ordered       
[ CTE Name: active_customers  🔹
 Columns in CTE: customer_id... 🔹
 What it contains: IDs of
 customers who have placed orders — later used with LEFT JOIN to find those who haven’t
 
 WITH active_customers AS (
    SELECT DISTINCT 
        o.customer_id
    FROM 
        `order` o
)
SELECT 
    c.customer_id,
    c.customer_name,
    c.email,
    c.city,
    c.signup_date
FROM 
    customers c
LEFT JOIN 
    active_customers ac 
    ON c.customer_id = ac.customer_id
WHERE 
    ac.customer_id IS NULL;

    --Task 3  Active customer list (placed at least one order) CTE Name: active_customers 🔹
 Columns in CTE: customer_id 🔹
 What it contains: IDs of
 customers who have placed at least one order.
 
 WITH active_customers AS (
    SELECT DISTINCT 
        o.customer_id
    FROM 
        `order` o
)
SELECT 
    customer_id
FROM 
    active_customers;

    -- Task 4  Items sold per day (quantity)  CTE Name: day_items 🔹
 Columns in CTE: d (date), items_sold 🔹
 What it contains: Total number of items
 sold on each date
 
 WITH day_items AS (
    SELECT 
        o.order_date AS d,
        SUM(od.quantity) AS items_sold
    FROM 
        `order` o
    JOIN 
        order_details od ON o.order_id = od.order_id
    GROUP BY 
        o.order_date
)
SELECT 
    d, 
    items_sold
FROM 
    day_items
ORDER BY 
    d;

-- Task 5 Average item price per restaurant  CTE Name: avg_price🔹
 Columns in CTE: restaurant_id, avg_item_price  🔹
 What it contains: Average
 price of menu items in each restaurant.

WITH avg_price AS (
    SELECT 
        m.restaurant_id,
        AVG(m.price) AS avg_item_price
    FROM 
        menu_item m
    GROUP BY 
        m.restaurant_id
)
SELECT 
    restaurant_id,
    avg_item_price
FROM 
    avg_price
ORDER BY 
    avg_item_price DESC;

-- 1. Cheapest Item in Each Restaurant

WITH cheapest_items AS (
    SELECT 
        m.restaurant_id,
        m.item_id,
        m.item_name,
        m.price,
        ROW_NUMBER() OVER (PARTITION BY m.restaurant_id ORDER BY m.price ASC) AS rn
    FROM 
        menu_item m
)
SELECT 
    restaurant_id,
    item_id,
    item_name,
    price AS cheapest_price
FROM 
    cheapest_items
WHERE 
    rn = 1;

--2 Customers Who Ordered From More Than 2 Restaurants

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT r.restaurant_id) AS restaurant_count
FROM 
    customers c
JOIN 
    `order` o ON c.customer_id = o.customer_id
JOIN 
    order_details od ON o.order_id = od.order_id
JOIN 
    menu_item m ON od.item_id = m.item_id
JOIN 
    restaurant r ON m.restaurant_id = r.restaurant_id
GROUP BY 
    c.customer_id, c.customer_name
HAVING 
    COUNT(DISTINCT r.restaurant_id) > 2
ORDER BY 
    restaurant_count DESC;

--3  Orders Placed on Weekend

SELECT 
    o.order_id,
    c.customer_name,
    o.order_date
FROM 
    `order` o
JOIN 
    customers c ON o.customer_id = c.customer_id
WHERE 
    DAYOFWEEK(o.order_date) IN (1, 7)   -- 1=Sunday, 7=Saturday in MySQL
ORDER BY 
    o.order_date;

-- Task 1 Menu Items That Were Never Ordered  -   There may be menu items listed but never sold.   Your task: Find all items from menu_item that
 do not appear in order_details. (Hint use -Left Join)
 
 SELECT 
    m.item_id,
    m.item_name,
    m.restaurant_id,
    m.price
FROM 
    menu_item m
LEFT JOIN 
    order_details od 
    ON m.item_id = od.item_id
WHERE 
    od.item_id IS NULL;


-- Task 2 Orders With More Than 3 Items -  Identify big orders by quantity. Your task: List order IDs where the total quantity of items ordered was
 more than 3.     (Hint: Use SUM(quantity) grouped by order_id.)
 
 SELECT 
    od.order_id,
    SUM(od.quantity) AS total_items
FROM 
    order_details od
GROUP BY 
    od.order_id
HAVING 
    SUM(od.quantity) > 3;

-- Task 3 One-Time Customers - Some customers placed only one order ever.  Your task: List all such customers along with their total number of
 orders (which should be 1)
 
 SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM 
    customers c
JOIN 
    `order` o ON c.customer_id = o.customer_id
GROUP BY 
    c.customer_id, c.customer_name
HAVING 
    COUNT(o.order_id) = 1;

-- Task 4  Restaurant Revenue Leaderboard - We want to rank restaurants based on how much money they made.  Your task: Calculate total revenue
 for each restaurant and assign a rank (1 = highest revenue).  Show: restaurant_name, revenue, revenue_rank.  [Hint: use rank() 

SELECT 
    r.rest_name AS restaurant_name,
    SUM(od.quantity * m.price) AS revenue,
    RANK() OVER (ORDER BY SUM(od.quantity * m.price) DESC) AS revenue_rank
FROM 
    restaurant r
JOIN 
    menu_item m ON r.restaurant_id = m.restaurant_id
JOIN 
    order_details od ON m.item_id = od.item_id
JOIN 
    `order` o ON od.order_id = o.order_id
GROUP BY 
    r.restaurant_id, r.rest_name
ORDER BY 
    revenue_rank;

-- Task 5 Customers Who Ordered From More Than 3  Restaurants  [Hint: as we did in demo query

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT o.restaurant_id) AS restaurants_ordered
FROM 
    customers c
JOIN 
    `order` o ON c.customer_id = o.customer_id
GROUP BY 
    c.customer_id, c.customer_name
HAVING 
    COUNT(DISTINCT o.restaurant_id) > 3
ORDER BY 
    restaurants_ordered DESC;

use online_food_del;

--1 Orders for a Specific Customer
SHOW TABLES;
DESCRIBE `order`;
SELECT 
    o.order_id,
    o.customer_id,
    o.order_date,
    SUM(od.quantity * mi.price) AS order_value
FROM `order` o
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item mi ON od.item_id = mi.item_id
WHERE o.customer_id = 5
GROUP BY o.order_id, o.customer_id, o.order_date
ORDER BY o.order_date;


-- 2 – Customers in a Specific City

SELECT 
    customer_id,
    customer_name,
    city
FROM customers
WHERE city = 'Chennai';

-- 3 – Best-Selling Menu Items
SELECT 
    mi.item_id,
    mi.item_name,
    SUM(od.quantity) AS total_sold
FROM order_details od
JOIN menu_item mi ON od.item_id = mi.item_id
GROUP BY mi.item_id, mi.item_name
ORDER BY total_sold DESC
LIMIT 5;

--  task 1  Restaurants in a Specific City - Task: Make a stored procedure that shows all restaurants from a city you pass as input.
 -- Input parameter: city_name.
 -- Output: restaurant_id, rest_name, city

DELIMITER $$

CREATE PROCEDURE GetRestaurantsByCity(IN city_name VARCHAR(100))
BEGIN
    SELECT 
        restaurant_id,
        rest_name,
        city
    FROM restaurant
    WHERE city = city_name;
END $$

DELIMITER ;
-- to call delimiter
CALL GetRestaurantsByCity('Chennai');



--  task 2 Revenue Between Two Dates  -Task: Create a stored procedure to calculate the total revenue from all orders between two dates you provide.
 -- Inputs: start_date, end_date.
 -- Output: One row with total_revenue.
 -- Join the tables orders, order_details, and menu_item to calculate revenue = price × quantity.
 -- use : WHERE o.order_date BETWEEN .................  &............

 -- formula - revenue = SUM(quantity × price)
DROP PROCEDURE IF EXISTS GetRevenueBetweenDates;

DELIMITER $$

CREATE PROCEDURE GetRevenueBetweenDates(
    IN start_date DATE,
    IN end_date DATE
)
BEGIN
    SELECT 
        SUM(od.quantity * mi.price) AS total_revenue
    FROM `order` o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN menu_item mi ON od.item_id = mi.item_id
    WHERE o.order_date BETWEEN start_date AND end_date;
END $$

DELIMITER ;

-- If you just want to use the existing one:
SHOW CREATE PROCEDURE GetRevenueBetweenDates;

--  Task 3 Top N Customers by Orders - Task:  Make a stored procedure that shows the top N customers based on how many orders they have placed.
 -- Input: limit_num (the number of customers to return).
 -- Output: customer_name, total_orders.
 -- Sort from highest to lowest orders.

 DELIMITER $$

CREATE PROCEDURE GetTopNCustomers(IN limit_num INT)
BEGIN
    SELECT 
        c.customer_name,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN `order` o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
    ORDER BY total_orders DESC
    LIMIT limit_num;
END $$

DELIMITER ;


CALL GetTopNCustomers(5);

 -- task 4 Orders for a Specific Restaurant - Task: Create a stored procedure to display all orders placed with a specific restaurant.
 -- Input: rest_id.
 -- Output: order_id, customer_id, restaurant_id, order_date
DELIMITER $$

CREATE PROCEDURE GetOrdersByRestaurant(IN rest_id INT)
BEGIN
    SELECT 
        order_id,
        customer_id,
        restaurant_id,
        order_date
    FROM `order`
    WHERE restaurant_id = rest_id;
END $$

DELIMITER ;

CALL GetOrdersByRestaurant(2);

-- task 5 First Order Date for Each Customer - Task: Make a stored procedure that shows when each customer placed their very first order.
 -- No input needed.
 -- Output: customer_id, first_order (earliest order_date).

DELIMITER $$

CREATE PROCEDURE GetFirstOrderDate()
BEGIN
    SELECT 
        customer_id,
        MIN(order_date) AS first_order
    FROM `order`
    GROUP BY customer_id;
END $$

DELIMITER ;

CALL GetFirstOrderDate();

--1. Customer Signups Category - Task: Classify customers as “Early Bird” (signup before 2024), “Regular” (2024), or “New” (2025).
use online_food_del;

SELECT 
    customer_id,
    customer_name,
    signup_date,
    CASE
        WHEN YEAR(signup_date) < 2024 THEN 'Early Bird'
        WHEN YEAR(signup_date) = 2024 THEN 'Regular'
        WHEN YEAR(signup_date) = 2025 THEN 'New'
        ELSE 'Unknown'
    END AS signup_category
FROM 
    customers
ORDER BY 
    signup_date;

--2  Customers with Max Orders-  Task: Find customers who placed the maximum number of orders.
WITH customer_orders AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN `order` o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT 
    customer_id,
    customer_name,
    total_orders
FROM customer_orders
WHERE total_orders = (SELECT MAX(total_orders) FROM customer_orders);

--3  Menu Items Priced Above Global Average-  Task: Show items that are priced higher than the average price of all menu items.

SELECT 
    item_id,
    item_name,
    price
FROM 
    menu_item
WHERE 
    price > (SELECT AVG(price) FROM menu_item);

--4  Restaurants With More Items Than Avg - Task: Show restaurants that offer more menu items than the overall average.

SELECT r.restaurant_id,r.rest_name,COUNT(m.item_id) AS item_count
FROM restaurant r
JOIN menu_item m ON r.restaurant_id = m.restaurant_id
GROUP BY 
    r.restaurant_id, r.rest_name
HAVING 
    COUNT(m.item_id) > (
        SELECT AVG(item_cnt)
        FROM (
            SELECT COUNT(item_id) AS item_cnt
            FROM menu_item
            GROUP BY restaurant_id
        ) t
    );

 --5 Monthly Order Summary - Task: Build a CTE for monthly orders and then filter only months with >50 orders

WITH monthly_orders AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,   -- Year-Month format
        COUNT(o.order_id) AS total_orders
    FROM `order` o
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT month,
    total_orders
FROM 
    monthly_orders
WHERE 
    total_orders > 50
ORDER BY 
    month;

--1 ..Restaurant Size Category -- Task: Based on menu items, mark restaurants as Small (<5 items), Medium (5–10), or Large (>10).

SELECT 
    r.restaurant_id,
    r.rest_name,
    COUNT(m.item_id) AS total_items,
    CASE 
        WHEN COUNT(m.item_id) < 5 THEN 'Small'
        WHEN COUNT(m.item_id) BETWEEN 5 AND 10 THEN 'Medium'
        ELSE 'Large'
    END AS size_category
FROM restaurant r
LEFT JOIN 
    menu_item m ON r.restaurant_id = m.restaurant_id
GROUP BY 
    r.restaurant_id, r.rest_name
ORDER BY total_items DESC;

--2 Orders per Customer with Rank --  Task: Use a CTE to calculate orders per customer and rank them.

WITH customer_orders AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    LEFT JOIN `order` o ON c.customer_id = o.customer_id
    GROUP BY 
        c.customer_id, c.customer_name
)
SELECT customer_id,customer_name,total_orders,
    RANK() OVER (ORDER BY total_orders DESC) AS order_rank
FROM customer_orders
ORDER BY order_rank;

--3 Store Top 3 Restaurants --  Task: Create a temporary table of top 3 restaurants by revenue.

CREATE TEMPORARY TABLE top3_restaurants AS
SELECT 
    r.restaurant_id,
    r.rest_name,
    SUM(od.quantity * m.price) AS total_revenue
FROM 
    restaurant r
JOIN 
    menu_item m ON r.restaurant_id = m.restaurant_id
JOIN 
    order_details od ON m.item_id = od.item_id
JOIN 
    `order` o ON od.order_id = o.order_id
GROUP BY 
    r.restaurant_id, r.rest_name
ORDER BY 
    total_revenue DESC
LIMIT 3;

SELECT * FROM top3_restaurants;

--4 Store Orders Last 7 Days -- Task: Create a temp table of orders from the last 7 days.

DROP TEMPORARY TABLE IF EXISTS recent_orders;

CREATE TEMPORARY TABLE recent_orders AS
SELECT 
    o.order_id,
    o.customer_id,
    o.restaurant_id,
    o.order_date
FROM 
    `order` o
WHERE 
    o.order_date >= CURDATE() - INTERVAL 7 DAY;

SELECT * FROM recent_orders;

--5 Create View for Customer Spend -- Task: Create a view showing total spend per customer






