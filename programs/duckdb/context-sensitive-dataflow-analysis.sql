WITH RECURSIVE null_path(x, y) AS (
    SELECT x, y
    FROM nullEdge
    UNION 

    SELECT np.x, a.y
    FROM null_path np
    JOIN arc a ON np.y = a.x 
)
SELECT COUNT(*) FROM null_path;

