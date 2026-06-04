SET memory_limit='100GB';
WITH RECURSIVE sg(a, b) AS (
    SELECT x, x FROM arc
    UNION
    SELECT y, y FROM arc
    UNION
    
    SELECT e1.y, e2.y
    FROM arc e1
    JOIN sg ON e1.x = sg.a
    JOIN arc e2 ON sg.b = e2.x
)
SELECT COUNT(*) FROM sg;

