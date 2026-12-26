
CREATE DATABASE IF NOT EXISTS santa_db;
USE santa_db;

DROP TABLE IF EXISTS wish_lists;
DROP TABLE IF EXISTS behavior_log;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS my_2027_goals;

CREATE TABLE wish_lists (
    request_id INT PRIMARY KEY,
    child_id INT NOT NULL,
    gift_name VARCHAR(100) NOT NULL
);

CREATE TABLE behavior_log (
    child_id INT PRIMARY KEY,
    child_name VARCHAR(100) NOT NULL,
    nice_score INT NOT NULL
);

CREATE TABLE addresses (
    child_id INT PRIMARY KEY,
    street VARCHAR(150) NOT NULL,
    city VARCHAR(100) NOT NULL
);

CREATE TABLE inventory (
    gift_name VARCHAR(100) PRIMARY KEY,
    stock_qty INT NOT NULL
);

CREATE TABLE my_2027_goals (
    id INT PRIMARY KEY,
    skill VARCHAR(100) NOT NULL,
    status VARCHAR(30) NOT NULL,
    times_postponed INT DEFAULT 0
);


INSERT INTO wish_lists (request_id, child_id, gift_name) VALUES
    (1, 101, 'Bicycle'),
    (2, 101, 'Bicycle'),      -- duplicate
    (3, 102, 'LEGO Set'),
    (4, 103, 'Bicycle'),
    (5, 104, 'Board Game'),
    (6, 104, 'Board Game'),   -- duplicate
    (7, 105, 'Skateboard'),
    (8, 106, 'LEGO Set'),
    (9, 107, 'Bicycle');

INSERT INTO behavior_log (child_id, child_name, nice_score) VALUES
    (101, 'Maya', 92),
    (102, 'Liam', 85),
    (103, 'Noah', 40),        -- naughty
    (104, 'Zoe', 78),
    (105, 'Arjun', 95),
    (106, 'Emma', 55),        -- naughty
    (107, 'Lucas', 88);

INSERT INTO addresses (child_id, street, city) VALUES
    (101, '12 Maple St', 'London'),
    (102, '45 Oak Ave', 'London'),
    (103, '78 Pine Rd', 'Tokyo'),
    (104, '9 River Ln', 'New York'),
    (105, '21 Lake Dr', 'Tokyo'),
    (106, '64 Hill St', 'New York');


INSERT INTO inventory (gift_name, stock_qty) VALUES
    ('Bicycle', 1),           -- shortage!
    ('LEGO Set', 5),
    ('Board Game', 1),        -- zero buffer
    ('Skateboard', 3);

INSERT INTO my_2027_goals (id, skill, status, times_postponed) VALUES
    (1, 'SQL', 'postponed', 4),
    (2, 'Python', 'in_progress', 1),
    (3, 'Public Speaking', 'postponed', 6),
    (4, 'Data Visualization', 'completed', 0),
    (5, 'Cloud Basics', 'postponed', 2);
    
SELECT DISTINCT child_id, gift_name
FROM wish_lists
ORDER BY child_id;

-- =========================================================
-- STEP 2: CASE WHEN (Separate Naughty and Nice lists)
-- =========================================================
SELECT
    child_id,
    child_name,
    nice_score,
    CASE
        WHEN nice_score >= 70 THEN 'Nice'
        ELSE 'Naughty'
    END AS list_status
FROM behavior_log
ORDER BY list_status DESC, nice_score DESC;

-- =========================================================
-- STEP 3: JOIN (Match Nice children to gift & address)
-- =========================================================
WITH clean_wishes AS (
    SELECT DISTINCT child_id, gift_name
    FROM wish_lists
),
classified_children AS (
    SELECT
        child_id,
        child_name,
        CASE
            WHEN nice_score >= 70 THEN 'Nice'
            ELSE 'Naughty'
        END AS list_status
    FROM behavior_log
)
SELECT
    c.child_id,
    c.child_name,
    w.gift_name,
    COALESCE(a.street, 'MISSING ADDRESS') AS street,
    COALESCE(a.city, 'UNKNOWN') AS city
FROM classified_children AS c
JOIN clean_wishes AS w
    ON c.child_id = w.child_id
LEFT JOIN addresses AS a
    ON c.child_id = a.child_id
WHERE c.list_status = 'Nice'
ORDER BY city, c.child_name;

WITH clean_wishes AS (
    SELECT DISTINCT child_id, gift_name
    FROM wish_lists
)
SELECT
    COALESCE(a.city, 'UNKNOWN') AS city,
    COUNT(*) AS total_gifts
FROM clean_wishes AS w
JOIN behavior_log AS b
    ON w.child_id = b.child_id
LEFT JOIN addresses AS a
    ON w.child_id = a.child_id
WHERE b.nice_score >= 70
GROUP BY COALESCE(a.city, 'UNKNOWN')
ORDER BY total_gifts DESC;

WITH clean_wishes AS (
    SELECT DISTINCT child_id, gift_name
    FROM wish_lists
),
demand AS (
    SELECT
        w.gift_name,
        COUNT(*) AS gifts_needed
    FROM clean_wishes AS w
    JOIN behavior_log AS b
        ON w.child_id = b.child_id
    WHERE b.nice_score >= 70
    GROUP BY w.gift_name
)
SELECT
    i.gift_name,
    COALESCE(d.gifts_needed, 0) AS gifts_needed,
    i.stock_qty,
    i.stock_qty - COALESCE(d.gifts_needed, 0) AS stock_balance,
    CASE
        WHEN i.stock_qty < COALESCE(d.gifts_needed, 0) THEN 'CRITICAL: Shortage'
        WHEN i.stock_qty = COALESCE(d.gifts_needed, 0) THEN 'WARNING: Zero buffer'
        ELSE 'OK'
    END AS status_alert
FROM inventory AS i
LEFT JOIN demand AS d
    ON i.gift_name = d.gift_name
ORDER BY stock_balance ASC;


SELECT skill, times_postponed
FROM my_2027_goals
WHERE status = 'postponed'
ORDER BY times_postponed DESC
LIMIT 1;