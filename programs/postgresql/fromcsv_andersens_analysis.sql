DROP TABLE IF EXISTS arc;

CREATE TABLE addressOf (
    x INT,
    y INT
);
CREATE TABLE assign (
    x INT,
    y INT
);
CREATE TABLE load (
    x INT,
    y INT
);
CREATE TABLE store (
    x INT,
    y INT
);
CREATE TABLE pointsTo (
    x INT,
    y INT
);


\copy addressOf FROM 'AddressOf.csv' DELIMITER ',' CSV HEADER;
\copy assign FROM 'Assign.csv' DELIMITER ',' CSV HEADER;
\copy load FROM 'Load.csv' DELIMITER ',' CSV HEADER;
\copy store FROM 'Store.csv' DELIMITER ',' CSV HEADER;


