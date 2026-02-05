DROP TABLE IF EXISTS arc;
CREATE TABLE arc (
    x BIGINT,
    y BIGINT
);

\copy arc(x, y) FROM 'Arc.csv' DELIMITER ',' CSV HEADER;
