SET memory_limit='100GB';
WITH RECURSIVE sg(a, b) AS (
    SELECT x, x FROM edges
    UNION
    SELECT y, y FROM edges
    UNION
    
    SELECT e1.y, e2.y
    FROM edges e1
    JOIN sg ON e1.x = sg.a
    JOIN edges e2 ON sg.b = e2.x
)
SELECT COUNT(*) FROM sg;

