# make the cafe_pos database if it isn't there yet
CREATE DATABASE IF NOT EXISTS cafe_pos;
# switch into cafe_pos so everything runs here
USE cafe_pos;

# drop old order_summary table if we're starting fresh
DROP TABLE IF EXISTS order_summary;
# drop old order_items table if it's still around
DROP TABLE IF EXISTS order_items;
# drop old orders table if it's still around
DROP TABLE IF EXISTS orders;
# drop old menu_items table if it's still around
DROP TABLE IF EXISTS menu_items;
# drop old customers table if it's still around
DROP TABLE IF EXISTS customers;
# drop old admins table if it's still around
DROP TABLE IF EXISTS admins;

# table for admin logins
CREATE TABLE admins
(
# auto id for admins
admin_id INT PRIMARY KEY AUTO_INCREMENT,
# admin login name
username VARCHAR(50),
# admin password
password VARCHAR(100)
);

# add main admin account
INSERT
INTO admins
(
username,password
)
# admin login details
VALUES
(
'saim','saim123'
);

# table to keep track of customers
CREATE TABLE customers
(
# auto id for each customer
customer_id INT PRIMARY KEY AUTO_INCREMENT,
# customer name
name VARCHAR(100),
# customer phone number
phone VARCHAR(20)
);

# table for cafe drinks, pastries, and cakes
CREATE TABLE menu_items
(
# auto id for each menu item
item_id INT PRIMARY KEY AUTO_INCREMENT,
# item name
name VARCHAR(100),
# category like Coffee, Croissant, or Cheesecake
category VARCHAR(30),
# price for one item
price DECIMAL(10,2),
# stock quantity left for this item
stock_quantity INT
);

# one main table with order, customer, item, price, and total together
CREATE TABLE order_summary
(
# order id
order_id INT PRIMARY KEY AUTO_INCREMENT,
# who placed the order
customer_name VARCHAR(100),
# their phone number
phone_number VARCHAR(20),
# what item they ordered
item_ordered VARCHAR(100),
# price of that single item
item_price DECIMAL(10,2),
# how many they took
quantity INT,
# cash or card
payment_method VARCHAR(20),
# total bill for the order
total_amount DECIMAL(10,2),
# exact time the order happened
order_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

# add initial cafe menu items and stock quantity
INSERT
INTO menu_items
(
name,category,price,stock_quantity
)
VALUES
# spanish latte
('Spanish Latte','Coffee',650.00,30),
# iced americano
('Iced Americano','Coffee',500.00,25),
# flat white
('Flat White','Coffee',580.00,20),
# classic butter croissant
('Classic Butter Croissant','Croissant',450.00,12),
# almond croissant
('Almond Croissant','Croissant',550.00,8),
# chocolate croissant
('Chocolate Croissant','Croissant',520.00,4),
# san sebastian cheesecake
('San Sebastian Cheesecake','Cheesecake',850.00,10),
# lotus biscoff cheesecake
('Lotus Biscoff Cheesecake','Cheesecake',900.00,3);