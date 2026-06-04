-- Clean up existing tables
DROP TABLE IF EXISTS addressOf;
DROP TABLE IF EXISTS assign;
DROP TABLE IF EXISTS load;
DROP TABLE IF EXISTS store;
DROP TABLE IF EXISTS pointsTo;

-- Load addressOf from CSV
CREATE TABLE addressOf AS 
SELECT * FROM read_csv('AddressOf.csv', 
    header = true, 
    columns = {'x': 'BIGINT', 'y': 'BIGINT'});

-- Load assign from CSV
CREATE TABLE assign AS 
SELECT * FROM read_csv('Assign.csv', 
    header = true, 
    columns = {'x': 'BIGINT', 'y': 'BIGINT'});

-- Load load from CSV
CREATE TABLE load AS 
SELECT * FROM read_csv('Load.csv', 
    header = true, 
    columns = {'x': 'BIGINT', 'y': 'BIGINT'});

-- Load store from CSV
CREATE TABLE store AS 
SELECT * FROM read_csv('Store.csv', 
    header = true, 
    columns = {'x': 'BIGINT', 'y': 'BIGINT'});

-- Initialize empty pointsTo table for results
CREATE TABLE pointsTo (
    x BIGINT,
    y BIGINT
);
