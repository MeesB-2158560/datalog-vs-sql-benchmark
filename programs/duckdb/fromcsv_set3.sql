CREATE OR REPLACE TABLE arc AS
SELECT *
FROM read_csv('Arc.csv',
    delim = ',',
    header = true,
    columns = {
        'x': 'BIGINT',
        'y': 'BIGINT',
    });

CREATE OR REPLACE TABLE nullEdge AS
SELECT *
FROM read_csv('NullEdge.csv',
    delim = ',',
    header = true,
    columns = {
        'x': 'BIGINT',
        'y': 'BIGINT',
    });


