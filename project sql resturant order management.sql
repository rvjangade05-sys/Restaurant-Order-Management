create database Restaurant_Order_Management;
use  Restaurant_Order_Management;

Create table Tables (
table_id int primary key,
table_number int not null,
capacity int );

insert into Tables values(101, 1, 4), (102, 2, 8), (103, 3, 6), (104, 5, 10), (106, 12, 12);
select *from Tables;

create table customers (
customer_id int primary key,
name varchar(50),
phone varchar(100) );

insert into customers values (101, 'Ram', 9699663110), (102, 'Harsh', 9096205224), (103, 'Niraj', 9595699865), (104, 'Soham', 9696205224), (105, 'Kartik', 7517941104), (106, 'Dipanshu', 7797871111), (107,'Roshan', 7517941043);
select *from customers;


create table Menu_items (
item_id int primary key,
item_name varchar (50),
category varchar(100),
price varchar(100) );

insert into Menu_items values (1, 'Tomato Soup', 'Appetizer', 120.00),
(2, 'Caesar Salad', 'Appetizer', 150.00),
(3, 'Paneer Butter Masala', 'Main Course', 250.00),
(4, 'Chicken Biryani', 'Main Course', 300.00),
(5, 'Veg Fried Rice', 'Main Course', 220.00),
(6, 'Chocolate Lava Cake', 'Dessert', 180.00);
select *from Menu_items;


create table Chefs (
Chefs_id int primary key,
name varchar(100),
specialty varchar(150));

 insert into Chefs values (1, 'Gordon Ramsay', 'Italian & French Cuisine'),
(2, 'Jamie Oliver', 'Healthy & British Cuisine'),
(3, 'Sanjeev Kapoor', 'Indian Cuisine'),
(4, 'Alice Waters', 'Farm-to-Table & Organic'),
(5, 'Wolfgang Puck', 'Fusion Cuisine'),
(6, 'Thomas Keller', 'French & Contemporary Cuisine');
select *from Chefs;



CREATE TABLE Orders_Items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    item_id INT,
    quantity INT,
    special_instructions VARCHAR(150)
);

INSERT INTO Orders_Items VALUES
(1, 1, 1, 2, 'Extra crispy'),
(2, 1, 3, 1, 'No spice'),
(3, 2, 2, 1, ''),
(4, 2, 4, 2, 'Less butter'),
(5, 3, 3, 1, ''),
(6, 3, 5, 1, ''),
(7, 4, 4, 3, ''),
(8, 4, 6, 2, ''),
(9, 5, 1, 1, ''),
(10, 5, 5, 2, '');

select*from orders_items;


create TABLE Orders (
    order_id INT PRIMARY KEY,
    table_id INT,
    customer_id INT,
    server_id INT,
    chef_id INT,
    order_date DATE,
    status VARCHAR(50)
    );

INSERT INTO Orders VALUES
(1, 1, 1, 101, 1, '2025-10-01', 'Completed'),
(2, 2, 2, 102, 2, '2025-10-02', 'Completed'),
(3, 3, 3, 101, 1, '2025-10-03', 'Active'),
(4, 4, 4, 103, 3, '2025-10-04', 'Completed'),
(5, 5, 5, 104, 2, '2025-10-05', 'Completed');

select*from orders;

## 1. Calculate the total sales revenue per menu category (Appetizer, Main Course, etc.).
SELECT m.category, 
       SUM(m.price * oi.quantity) AS total_revenue
FROM Orders_Items oi
JOIN Menu_Items m ON oi.item_id = m.item_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY m.category;

## 2.	Find the top 5 most ordered menu items.

SELECT mi.item_name,
    SUM(oi.quantity) AS total_quantity_ordered
FROM orders_items oi
JOIN menu_items mi ON oi.item_id = mi.item_id
GROUP BY mi.item_name
ORDER BY total_quantity_ordered DESC
LIMIT 5;

##3. List all active orders for a specific table.

SELECT 
    o.order_id,
    o.order_date,
    o.status
FROM orders o
WHERE o.table_id = table_id
AND o.status = 'Active';

## 4.	Calculate the average order value per table.    

SELECT 
    table_id,
    AVG(order_total) AS avg_order_value
FROM (
    SELECT 
        o.order_id,
        table_id,
        SUM(oi.quantity * mi.price) AS order_total
    FROM 
        Orders o
    JOIN 
        orders_items oi ON o.order_id = oi.order_id
    JOIN 
        menu_items mi ON oi.item_id = mi.item_id
    GROUP BY 
        o.order_id, o.table_id
) AS subquery
GROUP BY 
    table_id;

##5. Identify menu items that have never been ordered

SELECT 
    mi.item_id,
    mi.item_name
FROM 
    menu_items mi
LEFT JOIN 
    orders_items oi ON mi.item_id = oi.item_id
WHERE 
    oi.item_id IS NULL;

## 6. Find the table with the highest total revenue

SELECT 
    o.table_id,
    SUM(oi.quantity * mi.price) AS total_revenue
FROM 
    orders o
JOIN 
    orders_items oi ON o.order_id = oi.order_id
JOIN 
    menu_items mi ON oi.item_id = mi.item_id
GROUP BY 
    o.table_id
ORDER BY 
    total_revenue DESC
LIMIT 1;

## 7. Count the number of orders handled by each server

SELECT 
    server_id,
    COUNT(order_id) AS total_orders_handled
FROM 
    orders
GROUP BY 
    server_id;

##8. Find orders that include more than 4 different menu items

SELECT 
    order_id,
    COUNT(DISTINCT item_id) AS item_count
FROM 
    orders_items
GROUP BY 
    order_id
HAVING 
    COUNT(DISTINCT item_id) > 4;
    
    ##9. Calculate the daily revenue trend for the last 30 days
    
    SELECT 
    o.order_date,
    SUM(oi.quantity * mi.price) AS daily_revenue
FROM 
    orders o
JOIN 
    orders_items oi ON o.order_id = oi.order_id
JOIN 
    menu_items mi ON oi.item_id = mi.item_id
WHERE 
    o.order_date >= CURDATE() - INTERVAL 30 DAY
GROUP BY 
    o.order_date
ORDER BY 
    o.order_date;


## 10. Identify the most profitable menu item (highest total revenue)

SELECT 
    mi.item_name,
    SUM(oi.quantity * mi.price) AS total_revenue
FROM 
    orders_items oi
JOIN 
    menu_items mi ON oi.item_id = mi.item_id
GROUP BY 
    mi.item_name
ORDER BY 
    total_revenue DESC
LIMIT 1;


