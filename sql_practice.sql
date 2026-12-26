USE santa_db;

-- 1. WHERE: Find only the "Nice" kids (score 70 or higher)
SELECT child_name, nice_score
FROM behavior_log
WHERE nice_score >= 70;

-- 2. ORDER BY: Rank all kids from highest nice_score to lowest
SELECT child_name, nice_score
FROM behavior_log
ORDER BY nice_score DESC;

-- 3. COUNT: How many children are in the database?
SELECT COUNT(*) AS total_children
FROM behavior_log;

-- 4. SUM: How many total gifts does Santa have in stock?
SELECT SUM(stock_qty) AS total_stock
FROM inventory;

-- 5. AVG: What is the average nice score?
SELECT AVG(nice_score) AS average_score
FROM behavior_log;