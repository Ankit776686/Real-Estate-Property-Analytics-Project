---Step 1: Create Database---

CREATE DATABASE real_estate_db;

USE real_estate_db;

---Step 2: Create Agents Table---

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100),
    city VARCHAR(50),
    experience_years INT
);

---Step 3: Create Customers Table---

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    customer_type VARCHAR(20)
);


---Step 4: Create Properties Table---

CREATE TABLE properties (
    property_id INT PRIMARY KEY,
    property_type VARCHAR(50),
    city VARCHAR(50),
    bedrooms INT,
    listing_price DECIMAL(12,2),
    listing_date DATE,
    agent_id INT,
    FOREIGN KEY (agent_id)
        REFERENCES agents(agent_id)
);

---Step 5: Create Transactions Table---

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    property_id INT,
    customer_id INT,
    transaction_type VARCHAR(20),
    transaction_date DATE,
    sale_price DECIMAL(12,2),
    FOREIGN KEY (property_id)
        REFERENCES properties(property_id),
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

---Step 6: Insert Sample Agents---

INSERT INTO agents VALUES
(101,'Amit Sharma','Mumbai',8),
(102,'Priya Singh','Delhi',6),
(103,'Rahul Mehta','Pune',10),
(104,'Sneha Patel','Bangalore',5);

---Step 7: Insert Sample Customers---

INSERT INTO customers VALUES
(1,'Rahul Verma','Mumbai','Buyer'),
(2,'Anjali Gupta','Delhi','Tenant'),
(3,'Rohan Patel','Pune','Buyer'),
(4,'Neha Sharma','Bangalore','Tenant'),
(5,'Aakash Shah','Hyderabad','Buyer');

---Step 8: Insert Sample Properties---

INSERT INTO properties VALUES
(1001,'Apartment','Mumbai',2,8500000,'2025-01-05',101),
(1002,'Villa','Delhi',4,22000000,'2025-01-08',102),
(1003,'Apartment','Pune',3,9500000,'2025-01-12',103),
(1004,'Studio','Bangalore',1,4200000,'2025-01-15',104),
(1005,'Villa','Hyderabad',5,28000000,'2025-01-18',103);

---Step 9: Insert Sample Transactions---

INSERT INTO transactions VALUES
(5001,1001,1,'Sale','2025-02-01',8300000),
(5002,1002,2,'Rent','2025-02-03',45000),
(5003,1003,3,'Sale','2025-02-05',9200000),
(5004,1004,4,'Rent','2025-02-08',28000),
(5005,1005,5,'Sale','2025-02-12',27500000);


---Step 10: Display All Agents---

SELECT *
FROM agents;


---Business KPIs You Can Build---

---1. Total Properties Listed---

SELECT COUNT(*) AS Total_Properties_Listed
FROM properties;

---2. Total Properties Sold---

SELECT COUNT(*) AS Total_Properties_Sold
FROM transactions
WHERE transaction_type = 'Sale';

---3. Total Rental Properties---

SELECT COUNT(*) AS Total_Rental_Properties
FROM transactions
WHERE transaction_type = 'Rent';

---4. Total Sales Revenue---

SELECT SUM(sale_price) AS Total_Sales_Revenue
FROM transactions
WHERE transaction_type = 'Sale';

---5. Average Property Price---

SELECT AVG(listing_price) AS Average_Property_Price
FROM properties;

---6. Average Rent---

SELECT AVG(sale_price) AS Average_Rent
FROM transactions
WHERE transaction_type = 'Rent';

---7. Revenue by City---

SELECT 
    p.city,
    SUM(t.sale_price) AS Total_Revenue
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale'
GROUP BY p.city
ORDER BY Total_Revenue DESC;


---8. Revenue by Property Type---

SELECT 
    p.property_type,
    SUM(t.sale_price) AS Total_Revenue
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale'
GROUP BY p.property_type
ORDER BY Total_Revenue DESC;

---9. Top Performing Agents---

SELECT 
    a.agent_id,
    a.agent_name,
    COUNT(t.transaction_id) AS Properties_Sold,
    SUM(t.sale_price) AS Total_Sales
FROM agents a
JOIN properties p
    ON a.agent_id = p.agent_id
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale'
GROUP BY a.agent_id, a.agent_name
ORDER BY Total_Sales DESC;

---10. Agent-wise Sales---

SELECT 
    a.agent_name,
    COUNT(t.transaction_id) AS Total_Sales,
    SUM(t.sale_price) AS Sales_Revenue
FROM agents a
JOIN properties p
    ON a.agent_id = p.agent_id
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale'
GROUP BY a.agent_name
ORDER BY Sales_Revenue DESC;

---11. Average Selling Time---

SELECT 
    AVG(DATEDIFF(DAY, p.listing_date, t.transaction_date)) 
        AS Average_Selling_Days
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale';


----12. Property Listing Trend----

SELECT 
    listing_date,
    COUNT(*) AS Properties_Listed
FROM properties
GROUP BY listing_date
ORDER BY listing_date;


---For a monthly dashboard:---


SELECT 
    FORMAT(listing_date, 'yyyy-MM') AS Listing_Month,
    COUNT(*) AS Properties_Listed
FROM properties
GROUP BY FORMAT(listing_date, 'yyyy-MM')
ORDER BY Listing_Month;

---13. Monthly Sales Trend---

SELECT 
    FORMAT(transaction_date, 'yyyy-MM') AS Sales_Month,
    COUNT(*) AS Total_Sales,
    SUM(sale_price) AS Sales_Revenue
FROM transactions
WHERE transaction_type = 'Sale'
GROUP BY FORMAT(transaction_date, 'yyyy-MM')
ORDER BY Sales_Month;

----14. Most Expensive Property Sold----

SELECT TOP 1
    p.property_id,
    p.property_type,
    p.city,
    t.sale_price
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale'
ORDER BY t.sale_price DESC;

---15. Cheapest Property Sold---

SELECT TOP 1
    p.property_id,
    p.property_type,
    p.city,
    t.sale_price
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale'
ORDER BY t.sale_price ASC;

---16. Property Demand by City---

SELECT 
    p.city,
    COUNT(t.transaction_id) AS Total_Demand
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
GROUP BY p.city
ORDER BY Total_Demand DESC;


---17. Buyer vs Tenant Ratio---

SELECT 
    c.customer_type,
    COUNT(*) AS Total_Customers,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(5,2)
    ) AS Percentage
FROM customers c
JOIN transactions t
    ON c.customer_id = t.customer_id
GROUP BY c.customer_type;

---18. Average Bedrooms Sold---

SELECT 
    AVG(CAST(p.bedrooms AS DECIMAL(10,2))) AS Average_Bedrooms_Sold
FROM properties p
JOIN transactions t
    ON p.property_id = t.property_id
WHERE t.transaction_type = 'Sale';

---19. Conversion Rate — Listed to Sold---

SELECT 
    COUNT(DISTINCT CASE 
        WHEN t.transaction_type = 'Sale' 
        THEN t.property_id 
    END) * 100.0 / COUNT(DISTINCT p.property_id) 
        AS Conversion_Rate
FROM properties p
LEFT JOIN transactions t
    ON p.property_id = t.property_id;

----------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------
---Step : Find Properties Above ₹1 Crore---

SELECT *
FROM properties
WHERE listing_price > 10000000;

---Step : Find Properties with More Than 3 Bedrooms---

SELECT *
FROM properties
WHERE bedrooms > 3;


-------------📊 Business KPIs You Can Build-----------------
-------------📈 Total Properties Listed---------------------
-------------📈 Total Properties Sold
-------------📈 Total Rental Properties
-------------📈 Total Sales Revenue
-------------📈 Average Property Price
-------------📈 Average Rent
-------------📈 Revenue by City
-------------📈 Revenue by Property Type
-------------📈 Top Performing Agents
-------------📈 Agent-wise Sales
-------------📈 Average Selling Time
-------------📈 Property Listing Trend
-------------📈 Monthly Sales Trend
-------------📈 Most Expensive Property Sold
-------------📈 Cheapest Property Sold
-------------📈 Property Demand by City
-------------📈 Buyer vs Tenant Ratio
-------------📈 Average Bedrooms Sold
-------------📈 Conversion Rate (Listed to Sold)
-------------📈 Executive Real Estate Dashboard


-----------------COMPLETE PROJECT-----------