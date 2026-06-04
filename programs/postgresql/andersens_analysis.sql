WITH RECURSIVE pointsTo(x, y) AS (
    -- 1. Base rule (non-recursive)
    SELECT y, x FROM addressOf

    UNION

    -- 2. Recursive rules, grouped and wrapped in the parser hack
    (
        WITH p AS (TABLE pointsTo)
        
        -- Assign rule
        SELECT a.x, p.y
        FROM assign a
        JOIN p ON a.y = p.x
        
        UNION
        
        -- Load rule (Double join on p)
        SELECT l.x, p2.y
        FROM load l
        JOIN p p1 ON l.y = p1.x
        JOIN p p2 ON p1.y = p2.x
        
        UNION
        
        -- Store rule (Double join on p)
        SELECT p1.y, p2.y
        FROM store s
        JOIN p p1 ON s.x = p1.x
        JOIN p p2 ON s.y = p2.x
    )
)
SELECT COUNT(*) FROM pointsTo;
