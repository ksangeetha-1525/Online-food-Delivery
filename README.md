# Online-food-Delivery
An Online Food Delivery Database System in MySQL Workbench models workflows connecting customers, restaurants, and drivers. Using EER diagrams and forward engineering, it builds normalized tables for Users, Restaurants, Menus, Orders, Deliveries, and Payments, ensuring data integrity via foreign keys and enabling fast SQL order tracking.
# 🍔 Online Food Delivery Database System (`ONLINE_FOOD_DEL`)

An enterprise-grade relational database design and analytical modeling project for an **Online Food Delivery Platform**, designed and implemented using **MySQL Workbench**.

This system models the transactional and relational data workflows that connect **Customers**, **Restaurants**, **Menu Items**, **Orders**, and **Order Line-Item Details**, tracking multi-city food delivery operations, menu catalogs, customer purchasing patterns, and financial performance.

---

## 📸 System Visualization & Architecture

### 1. Enhanced Entity-Relationship (EER) Diagram

Designed in MySQL Workbench, mapping explicit foreign keys, primary keys, indexing, and cardinalities:
*(See Figure 1: Schema Diagram)*


### 2. Analytical Dashboard & Query Execution

Running advanced multi-table joins, subqueries, and window functions within MySQL Workbench:
*(See Figure 2: Query Workspace)*


---

## 🏛️ Database Schema Architecture (3NF)

The database adheres strictly to **Third Normal Form (3NF)** to eliminate redundancy, avoid update anomalies, and maintain referential integrity.

### 1. Entity Dictionary & Tables

#### `customers`

Stores customer profile information and geographical segmentation.

* `customer_id` (`INT`, Primary Key): Unique identifier for each customer.
* `customer_name` (`VARCHAR(60)`): Full name.
* `email` (`VARCHAR(60)`): Contact email address.
* `city` (`VARCHAR(60)`): Delivery city location (used for regional grouping).
* `signup_date` (`DATE`): Date the customer registered.

#### `restaurant`

Stores registered restaurant partner profiles and operational cities.

* `restaurant_id` (`INT`, Primary Key): Unique restaurant ID.
* `rest_name` (`VARCHAR(60)`): Restaurant name.
* `city` (`VARCHAR(60)`): City of operation.
* `reg_date` (`DATE`): Onboarding partnership date.

#### `menu_item`

Catalog of food items offered by restaurants with real-time pricing.

* `item_id` (`INT`, Primary Key): Unique dish identifier.
* `restaurant_id` (`INT`, Foreign Key → `restaurant`): Owning restaurant.
* `item_name` (`VARCHAR(60)`): Name of dish/beverage.
* `price` (`DECIMAL(10,2)`): Item unit cost.

#### `order`

Header table recording order transactions, dates, status, and total order amounts.

* `order_id` (`INT`, Primary Key): Unique order number.
* `customer_id` (`INT`, Foreign Key → `customers`): Placing customer.
* `restaurant_id` (`INT`, Foreign Key → `restaurant`): Target restaurant.
* `order_date` (`DATE`): Order timestamp/date.
* `order_status` (`VARCHAR(30)`): Lifecycle status (`Pending`, `Preparing`, `Out for Delivery`, `Delivered`, `Cancelled`).
* `total_amount` (`DECIMAL(10,2)`): Aggregated order value.

#### `order_details`

Junction line-item table handling many-to-many relationships between orders and menu items.

* `order_detail_id` (`INT`, Primary Key, Auto-Increment): Unique line-item ID.
* `order_id` (`INT`, Foreign Key → `order`): Associated order.
* `item_id` (`INT`, Foreign Key → `menu_item`): Ordered dish.
* `quantity` (`INT`): Number of units ordered.
* `item_price` (`DECIMAL(10,2)`): Historical price at time of order.

---

## 💻 Full SQL Script (`01_schema.sql`)

```sql
-- ==========================================================
-- ONLINE FOOD DELIVERY DATABASE SYSTEM
-- ==========================================================

CREATE DATABASE IF NOT EXISTS ONLINE_FOOD_DEL;
USE ONLINE_FOOD_DEL;

-- 1. Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    email VARCHAR(60) UNIQUE NOT NULL,
    city VARCHAR(60) NOT NULL,
    signup_date DATE NOT NULL,
    INDEX idx_customer_city (city)
);

-- 2. Restaurant Table
CREATE TABLE restaurant (
    restaurant_id INT PRIMARY KEY,
    rest_name VARCHAR(60) NOT NULL,
    city VARCHAR(60) NOT NULL,
    reg_date DATE NOT NULL,
    INDEX idx_restaurant_city (city)
);

-- 3. Menu Item Table
CREATE TABLE menu_item (
    item_id INT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(60) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_menu_rest 
        FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 4. Orders Table
CREATE TABLE `order` (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) DEFAULT 'Pending',
    total_amount DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_restaurant 
        FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_order_date (order_date)
);

-- 5. Order Details Table (Junction Table)
CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    item_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_orderdetails_order 
        FOREIGN KEY (order_id) REFERENCES `order`(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_orderdetails_item 
        FOREIGN KEY (item_id) REFERENCES menu_item(item_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

```

---

## 📊 Analytical Insights & Query Framework

This repository includes progressive queries divided into operational tiers:

### 1. Basic & Conditional Queries

* **Cost Filtering:** Dishes costing $> ₹300$ or finding the cheapest items.
* **Geographical Filtering:** Restaurants in specified metropolitan hubs (e.g., Delhi, Mumbai, Hyderabad).
* **Multi-Item Carts:** Orders containing quantities $> 2$ units.

### 2. Multi-Table Aggregation & Joins

* **Order History:** Linking customers, restaurants, order dates, and cities.
* **Revenue by City:**
```sql
SELECT r.city, SUM(m.price * od.quantity) AS total_revenue
FROM restaurant r
JOIN menu_item m ON r.restaurant_id = m.restaurant_id
JOIN order_details od ON od.item_id = m.item_id
JOIN `order` o ON o.order_id = od.order_id
GROUP BY r.city
ORDER BY total_revenue DESC;

```



### 3. Customer Segmentation (CASE WHEN)

Categorizes users and orders into actionable operational buckets:

* **Market Type:** Metro (`Delhi`, `Mumbai`) vs. Non-Metro customers.
* **Value Tiers:** High-Value ($> ₹1,000$) vs. Low-Value orders.
* **Loyalty Tiers:** Gold ($\ge 10$ orders), Silver ($5\text{--}9$ orders), Bronze ($< 5$ orders).
* **Price Segments:** Economy ($\le ₹200$), Standard ($₹201\text{--}₹500$), Premium ($> ₹500$).

### 4. Advanced Window Functions & CTEs

* **Ranking Restaurants by Revenue (Dense Rank):**
```sql
SELECT r.rest_name, SUM(od.quantity * m.price) AS revenue,
       DENSE_RANK() OVER (ORDER BY SUM(od.quantity * m.price) DESC) AS revenue_rank
FROM `order` o
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item m ON od.item_id = m.item_id
JOIN restaurant r ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.rest_name;

```


* **Order Sequencing (LAG & LEAD):** Tracking customer behavior between subsequent orders.

### 5. Production Views & Stored Procedures

* `avg_spend_per_order`: View calculating total bill values per transaction.
* `restaurant_performance`: View summarizing order velocity and revenue.
* `GetRevenueBetweenDates(start, end)`: Stored procedure calculating revenue intervals.
* `GetRestaurantsByCity(city_name)`: Procedural lookups for regional partners.

---

## 🚀 Getting Started

1. **Clone the Repo:**
```bash
git clone https://github.com/yourusername/online-food-delivery-db.git
cd online-food-delivery-db

```


2. **Setup DB:** Open **MySQL Workbench**, run `01_schema.sql`, populate with your dataset, and run `02_analytics_queries.sql`.
3. **Open EER Model:** Import `online_food_del.mwb` directly in Workbench to view and modify relationships.

---

## 📄 License

Licensed under the [MIT License](https://www.google.com/search?q=LICENSE). Feel free to fork and build upon this database design!
An enterprise-grade **Online Food Delivery Database System (`ONLINE_FOOD_DEL`)** designed, modeled, and analyzed in **MySQL Workbench** has been prepared for your GitHub repository.

---

### 📂 Repository Documentation Structure

The project files, database architecture, visual models, and analytical queries are structured below:

* **EER Diagram:** [View Schema Diagram (`6c8abc2b0da9.jpg`)](https://www.google.com/search?q=%231-enhanced-entity-relationship-eer-diagram)
* **Workbench Interface:** [View Execution Workspace (`archive_dfedc5_0.jpg`)](https://www.google.com/search?q=%232-analytical-dashboard--query-execution)

---

### 📋 Recommended GitHub Repository About & Description

* **Repository Title:** `online-food-delivery-db-mysql`
* **About / Description (350 Chars):**

> Enterprise-grade Online Food Delivery database system modeled in MySQL Workbench. Supports 3NF normalized tables for Customers, Restaurants, Menus, Orders, and Order Details with robust foreign key constraints, analytical queries, window functions, and views.

* **GitHub Topics / Tags:** `mysql`, `mysql-workbench`, `database-design`, `sql-queries`, `eer-diagram`, `food-delivery`, `relational-database`, `3nf-normalization`, `stored-procedures`, `data-analytics`

---

### 🍔 Full `README.md` for GitHub

```markdown
# 🍔 Online Food Delivery Database Management System (MySQL Workbench)

![MySQL](https://img.shields.io/badge/MySQL-8.0+-005C84?style=for-the-badge&logo=mysql&logoColor=white)
![MySQL Workbench](https://img.shields.io/badge/MySQL_Workbench-EER_Modeling-orange?style=for-the-badge)
![Database Normalization](https://img.shields.io/badge/Normalization-3NF_Compliance-success?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)

An enterprise-grade relational database design and analytical modeling project for an **Online Food Delivery Platform**, built using **MySQL Workbench**. 

This system models the transactional and relational data workflows connecting **Customers**, **Restaurants**, **Menu Items**, **Orders**, and **Order Line-Item Details**, tracking multi-city food delivery operations, menu catalogs, customer purchasing patterns, and financial performance.

---

## 📸 System Visualizations

### 1. Enhanced Entity-Relationship (EER) Diagram
Designed visually in MySQL Workbench with explicit primary/foreign keys, indexing, and cardinalities:
![EER Diagram](6c8abc2b0da9.jpg)

### 2. Analytical Dashboard & Query Execution
Running multi-table joins, subqueries, and window functions within the MySQL Workbench environment:
![Query Execution](archive_dfedc5_0.jpg)

---

## 🏛️ Database Schema Architecture (3NF)

The database adheres strictly to **Third Normal Form (3NF)** to eliminate redundancy, avoid update anomalies, and maintain referential integrity.

### 1. Entity Dictionary & Tables

#### `customers`
Stores customer profile information and geographical segmentation.
* `customer_id` (`INT`, Primary Key): Unique identifier for each customer.
* `customer_name` (`VARCHAR(60)`): Full name.
* `email` (`VARCHAR(60)`): Contact email address.
* `city` (`VARCHAR(60)`): Delivery city location (used for regional grouping).
* `signup_date` (`DATE`): Date the customer registered.

#### `restaurant`
Stores registered restaurant partner profiles and operational cities.
* `restaurant_id` (`INT`, Primary Key): Unique restaurant ID.
* `rest_name` (`VARCHAR(60)`): Restaurant name.
* `city` (`VARCHAR(60)`): City of operation.
* `reg_date` (`DATE`): Onboarding partnership date.

#### `menu_item`
Catalog of food items offered by restaurants with real-time pricing.
* `item_id` (`INT`, Primary Key): Unique dish identifier.
* `restaurant_id` (`INT`, Foreign Key → `restaurant`): Owning restaurant.
* `item_name` (`VARCHAR(60)`): Name of dish/beverage.
* `price` (`DECIMAL(10,2)`): Item unit cost.

#### `order`
Header table recording order transactions, dates, status, and total order amounts.
* `order_id` (`INT`, Primary Key): Unique order number.
* `customer_id` (`INT`, Foreign Key → `customers`): Placing customer.
* `restaurant_id` (`INT`, Foreign Key → `restaurant`): Target restaurant.
* `order_date` (`DATE`): Order date.
* `order_status` (`VARCHAR(30)`): Lifecycle status (`Pending`, `Preparing`, `Out for Delivery`, `Delivered`, `Cancelled`).
* `total_amount` (`DECIMAL(10,2)`): Aggregated order value.

#### `order_details`
Junction line-item table handling many-to-many relationships between orders and menu items.
* `order_detail_id` (`INT`, Primary Key, Auto-Increment): Unique line-item ID.
* `order_id` (`INT`, Foreign Key → `order`): Associated order.
* `item_id` (`INT`, Foreign Key → `menu_item`): Ordered dish.
* `quantity` (`INT`): Number of units ordered.
* `item_price` (`DECIMAL(10,2)`): Historical price at time of order.

---

## 💻 Full SQL Script (`01_schema.sql`)

```sql
-- ==========================================================
-- ONLINE FOOD DELIVERY DATABASE SYSTEM
-- ==========================================================

CREATE DATABASE IF NOT EXISTS ONLINE_FOOD_DEL;
USE ONLINE_FOOD_DEL;

-- 1. Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    email VARCHAR(60) UNIQUE NOT NULL,
    city VARCHAR(60) NOT NULL,
    signup_date DATE NOT NULL,
    INDEX idx_customer_city (city)
);

-- 2. Restaurant Table
CREATE TABLE restaurant (
    restaurant_id INT PRIMARY KEY,
    rest_name VARCHAR(60) NOT NULL,
    city VARCHAR(60) NOT NULL,
    reg_date DATE NOT NULL,
    INDEX idx_restaurant_city (city)
);

-- 3. Menu Item Table
CREATE TABLE menu_item (
    item_id INT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(60) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_menu_rest 
        FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 4. Orders Table
CREATE TABLE `order` (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) DEFAULT 'Pending',
    total_amount DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_customer 
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_order_restaurant 
        FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_order_date (order_date)
);

-- 5. Order Details Table (Junction Table)
CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    item_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_orderdetails_order 
        FOREIGN KEY (order_id) REFERENCES `order`(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_orderdetails_item 
        FOREIGN KEY (item_id) REFERENCES menu_item(item_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

```

---

## 📊 Progressive Query Framework

The project includes an organized query workspace mapping out analytical business questions:

### Tier 1: Core Operations & Filtering

* **Pricing Audits:** Cost filtering ($> ₹300$) and budget food items (Top 5 cheapest).
* **Regional Logistics:** Restaurant distribution across metropolitan cities like Delhi, Mumbai, and Jaipur.
* **Line-Item Checks:** Identifying orders containing quantity bulk items ($> 2$).

### Tier 2: Relational Joins & Aggregations

* **Order Mapping:** Associating customers, order dates, and restaurant details.
* **City Revenue Contribution:**
```sql
SELECT r.city, SUM(m.price * od.quantity) AS total_revenue
FROM restaurant r
JOIN menu_item m ON r.restaurant_id = m.restaurant_id
JOIN order_details od ON od.item_id = m.item_id
JOIN `order` o ON o.order_id = od.order_id
GROUP BY r.city
ORDER BY total_revenue DESC;

```



### Tier 3: Business Logic & Customer Segmentation (CASE WHEN)

* **Market Demographics:** Segmenting Metro (`Delhi`, `Mumbai`) vs. Non-Metro customers.
* **Order Value Tiers:** High-Value ($> ₹1,000$) vs. Low-Value order tagging.
* **Reward Loyalty Tiers:** Gold ($\ge 10$ orders), Silver ($5\text{--}9$ orders), Bronze ($< 5$ orders).
* **Menu Price Classification:** Economy ($\le ₹200$), Standard ($₹201\text{--}₹500$), Premium ($> ₹500$).

### Tier 4: Advanced Subqueries, CTEs & Window Functions

* **Revenue Leaderboard (DENSE_RANK):**
```sql
SELECT r.rest_name, SUM(od.quantity * m.price) AS revenue,
       DENSE_RANK() OVER (ORDER BY SUM(od.quantity * m.price) DESC) AS revenue_rank
FROM `order` o
JOIN order_details od ON o.order_id = od.order_id
JOIN menu_item m ON od.item_id = m.item_id
JOIN restaurant r ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.rest_name;

```


* **Order Sequencing:** Tracking previous and next items ordered using `LAG` and `LEAD`.
* **Common Table Expressions (CTEs):** Segmenting monthly order velocities, highest-spending customers, and inactive accounts.

### Tier 5: Views & Stored Procedures

* `avg_spend_per_order`: View calculating total bill values per transaction.
* `restaurant_performance`: View summarizing order velocity and revenue.
* `GetRevenueBetweenDates(start, end)`: Stored procedure calculating revenue intervals.
* `GetRestaurantsByCity(city_name)`: Procedural lookups for regional partners.

---

## 🚀 How to Run the Project

1. **Clone the Repository:**
```bash
git clone [https://github.com/your-username/online-food-delivery-db.git](https://github.com/your-username/online-food-delivery-db.git)
cd online-food-delivery-db

```


2. **Open MySQL Workbench:** Connect to your MySQL server.
3. **Execute DDL Script:** Open `sql/01_schema.sql` and run it to create the schema and tables.
4. **Seed Sample Data:** Execute `sql/02_seed_data.sql` to populate sample values.
5. **Run Analytical Queries:** Execute `sql/03_analytics.sql` to see insights, views, and stored procedures in action.

---

## 📄 License

This project is open-source and available under the [MIT License](https://www.google.com/search?q=LICENSE).

```

```
