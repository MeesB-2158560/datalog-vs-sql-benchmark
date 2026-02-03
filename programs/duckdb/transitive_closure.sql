SET memory_limit='100GB';
WITH RECURSIVE reachable(x, y) AS (
    SELECT x, y FROM arc
  UNION
    SELECT r.x, a.y
    FROM reachable r
    JOIN arc a ON r.y = a.x
)
SELECT COUNT(*) FROM reachable;
