-- Query the hello-world service from SQL through the adbc_scanner extension.
--
--   export GRAINLIFT_DRIVER=/absolute/path/to/libadbc_driver_grainlift.dylib   # .so on Linux
--   uvx haybarn-cli==2.0.0rc11 < examples/query.sql
-- For DuckDB 2.0, enable allow_extension_repositories and install/load from
-- query_farm instead of community.
--
-- The service must be running (grainlift-hello-world). It accepts anonymous
-- clients; for a token-protected service add 'grainlift.auth.bearer_token'.

INSTALL adbc_scanner FROM community;
LOAD adbc_scanner;

-- Haybarn 2.0: functions take an attachment alias instead of a BIGINT handle.
CREATE SECRET hello_client (
    TYPE adbc,
    DRIVER (getenv('GRAINLIFT_DRIVER')),
    URI 'grainlift+http://127.0.0.1:8080',
    EXTRA_OPTIONS MAP {'grainlift.target': 'hello'}
);
ATTACH '' AS hello (TYPE adbc, SECRET 'hello_client');

-- adbc_scan sends the quoted SQL to the service and returns Arrow batches to DuckDB.
SELECT * FROM adbc_scan('hello', 'SELECT ''Hello, world!'' AS message');

-- The results are ordinary DuckDB relations: aggregate, join or export them locally.
SELECT count(*) AS numbers, sum(number) AS total
FROM adbc_scan('hello', 'SELECT * FROM numbers(100000)');

SELECT *
FROM adbc_scan('hello', 'SELECT * FROM running_total(2500)')
ORDER BY number DESC
LIMIT 3;

DETACH hello;
