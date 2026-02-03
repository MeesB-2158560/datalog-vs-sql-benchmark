DROP TABLE IF EXISTS Arc;

CREATE TABLE Arc (
    x INT,
    y INT
);

\copy Arc FROM 'Arc.csv' WITH (FORMAT CSV, HEADER TRUE);



