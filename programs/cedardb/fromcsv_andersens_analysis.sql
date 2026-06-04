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


\copy addressOf FROM 'AddressOf.csv' WITH (FORMAT CSV, HEADER TRUE);
\copy assign FROM 'Assign.csv' WITH (FORMAT CSV, HEADER TRUE);
\copy load FROM 'Load.csv' WITH (FORMAT CSV, HEADER TRUE);
\copy store FROM 'Store.csv' WITH (FORMAT CSV, HEADER TRUE);


