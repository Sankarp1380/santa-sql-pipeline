USE santa_db;

-- Clear the sample goals
TRUNCATE TABLE my_2027_goals;

-- Add YOUR real 2027 goals (edit the names, status, and numbers!)
INSERT INTO my_2027_goals (id, skill, status, times_postponed) VALUES
    (1, 'SQL', 'in_progress', 1),
    (2, 'Python', 'postponed', 3),
    (3, 'Communication', 'postponed', 5),
    (4, 'Excel', 'completed', 0);

-- Find the #1 skill you postpone the most
SELECT skill, times_postponed
FROM my_2027_goals
WHERE status = 'postponed'
ORDER BY times_postponed DESC
LIMIT 1;