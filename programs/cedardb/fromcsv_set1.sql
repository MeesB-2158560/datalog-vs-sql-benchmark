DROP TABLE IF EXISTS arc;

CREATE TABLE arc (
    x INT,
    y INT
);

\copy arc FROM 'Arc.csv' WITH (FORMAT CSV, HEADER TRUE);



