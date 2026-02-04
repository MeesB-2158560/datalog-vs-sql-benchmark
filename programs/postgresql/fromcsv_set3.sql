DROP TABLE IF EXISTS arc;
DROP TABLE IF EXISTS nullEdge;

CREATE TABLE arc (
    x BIGINT,
    y BIGINT
);
CREATE TABLE nullEdge (
    x BIGINT,
    y BIGINT
);

\copy arc(x, y) FROM 'Arc.csv' DELIMITER ',' CSV HEADER;
\copy nullEdge(x, y) FROM 'NullEdge.csv' DELIMITER ',' CSV HEADER;

