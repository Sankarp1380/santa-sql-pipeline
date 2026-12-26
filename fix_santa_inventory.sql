USE santa_db;

-- 1. Add Lucas's missing address (child_id 107)
INSERT IGNORE INTO addresses (child_id, street, city)
VALUES (107, '33 Snow Rd', 'London');

-- 2. Restock Bicycles from 1 to 3 so there is no shortage
UPDATE inventory
SET stock_qty = 3
WHERE gift_name = 'Bicycle';

-- 3. Check the updated inventory dashboard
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