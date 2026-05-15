SET memory_limit='100GB';
WITH RECURSIVE pointsTo(x, y) AS (
    SELECT y, x FROM addressOf
    UNION

    SELECT a.x, p.y
    FROM assign a
    JOIN pointsTo p ON a.y = p.x
    UNION

    SELECT l.x, p2.y
    FROM load l
    JOIN pointsTo p1 ON l.y = p1.x
    JOIN pointsTo p2 ON p1.y = p2.x
    UNION

    SELECT p1.y, p2.y
    FROM store s
    JOIN pointsTo p1 ON s.x = p1.x
    JOIN pointsTo p2 ON s.y = p2.x
)
SELECT COUNT(*) FROM pointsTo;

