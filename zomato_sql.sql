
-- DATABASE SETUP & DATA INGESTION
-- ============================================================================

-- Create dedicated project database
CREATE DATABASE zomato_db
    WITH ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    TEMPLATE = template0;

-- Reconnect to zomato_db before running the statements below.

-- Create the raw table schema
CREATE TABLE raw_zomato (
    restaurant_id         BIGINT,
    restaurant_name       TEXT,
    country_code          INTEGER,
    city                  TEXT,
    address               TEXT,
    locality              TEXT,
    locality_verbose      TEXT,
    longitude             DOUBLE PRECISION,
    latitude              DOUBLE PRECISION,
    cuisines              TEXT,
    avg_cost_for_two      INTEGER,
    currency              TEXT,
    has_table_booking     VARCHAR(3),
    has_online_delivery   VARCHAR(3),
    is_delivering_now     VARCHAR(3),
    switch_to_order_menu  VARCHAR(3),
    price_range           SMALLINT,
    aggregate_rating      NUMERIC(3,1),
    rating_color          TEXT,
    rating_text           TEXT,
    votes                 INTEGER
);

-- Load CSV data
-- Update the file path to match your local environment before running.
COPY raw_zomato FROM 'C:/Users/zomato_data/zomato.csv' 
    DELIMITER ',' CSV HEADER ENCODING 'UTF8';

-- Verify ingestion — expected result: 9551
SELECT COUNT(*) FROM raw_zomato;


-- ============================================================================
-- DATA CLEANING
-- ============================================================================

-- Create a clean working table
CREATE TABLE zomato_clean AS SELECT * FROM raw_zomato;
ALTER TABLE zomato_clean ADD PRIMARY KEY (restaurant_id);

-- Fix NULL cuisines
UPDATE zomato_clean
SET cuisines = 'Unknown'
WHERE cuisines IS NULL OR TRIM(cuisines) = '';

-- Normalize Yes/No columns
UPDATE zomato_clean
SET has_table_booking   = UPPER(TRIM(has_table_booking)),
    has_online_delivery = UPPER(TRIM(has_online_delivery)),
    is_delivering_now   = UPPER(TRIM(is_delivering_now));

-- Flag/classify ratings
ALTER TABLE zomato_clean ADD COLUMN rating_status VARCHAR(20);

UPDATE zomato_clean
SET rating_status = CASE
    WHEN aggregate_rating = 0    THEN 'Not Rated'
    WHEN aggregate_rating < 2.5  THEN 'Poor'
    WHEN aggregate_rating < 3.5  THEN 'Average'
    WHEN aggregate_rating < 4.0  THEN 'Good'
    WHEN aggregate_rating < 4.5  THEN 'Very Good'
    ELSE 'Excellent'
END;

-- Create country name lookup and join
CREATE TABLE country_map (
    country_code  INTEGER PRIMARY KEY,
    country_name  TEXT
);

INSERT INTO country_map VALUES
    (1,'India'),(14,'Australia'),(30,'Brazil'),(37,'Canada'),
    (94,'Indonesia'),(148,'New Zealand'),(162,'Philippines'),
    (166,'Qatar'),(184,'Singapore'),(189,'South Africa'),
    (191,'Sri Lanka'),(208,'Turkey'),(214,'UAE'),(215,'UK'),(216,'USA');

ALTER TABLE zomato_clean ADD COLUMN country_name TEXT;

UPDATE zomato_clean z
SET country_name = c.country_name
FROM country_map c
WHERE z.country_code = c.country_code;

-- Remove exact duplicates
DELETE FROM zomato_clean
WHERE ctid NOT IN (
    SELECT MIN(ctid) FROM zomato_clean
    GROUP BY restaurant_id
);


-- ============================================================================
-- EXPLORATORY DATA ANALYSIS (SQL)
-- ============================================================================

-- Summary statistics
SELECT
    COUNT(*)                                                    AS total_restaurants,
    COUNT(DISTINCT city)                                        AS unique_cities,
    COUNT(DISTINCT country_name)                                AS unique_countries,
    ROUND(AVG(aggregate_rating), 2)                             AS avg_rating,
    MAX(aggregate_rating)                                       AS max_rating,
    ROUND(AVG(votes), 0)                                        AS avg_votes,
    MAX(votes)                                                  AS max_votes,
    COUNT(*) FILTER (WHERE has_online_delivery = 'YES')         AS online_delivery_count,
    COUNT(*) FILTER (WHERE has_table_booking = 'YES')           AS table_booking_count
FROM zomato_clean;

-- Top 10 cities by restaurant count
SELECT
    city, country_name,
    COUNT(*)                          AS restaurant_count,
    ROUND(AVG(aggregate_rating), 2)   AS avg_rating
FROM zomato_clean
WHERE aggregate_rating > 0
GROUP BY city, country_name
ORDER BY restaurant_count DESC
LIMIT 10;

-- Rating distribution by price range
SELECT
    price_range,
    COUNT(*)                          AS count,
    ROUND(AVG(aggregate_rating), 2)   AS avg_rating,
    ROUND(AVG(votes), 0)              AS avg_votes
FROM zomato_clean
WHERE aggregate_rating > 0
GROUP BY price_range
ORDER BY price_range;

-- Online delivery adoption by country
SELECT
    country_name,
    COUNT(*) AS total,
    SUM(CASE WHEN has_online_delivery = 'YES' THEN 1 ELSE 0 END) AS with_delivery,
    ROUND(100.0 * SUM(CASE WHEN has_online_delivery = 'YES' THEN 1 ELSE 0 END)
        / COUNT(*), 1) AS delivery_pct
FROM zomato_clean
GROUP BY country_name
ORDER BY delivery_pct DESC;


-- ============================================================================
-- ADVANCED SQL ANALYTICS
-- ============================================================================

-- Window function — Rank restaurants within each city by rating + votes
SELECT
    restaurant_name, city, country_name,
    aggregate_rating, votes,
    RANK() OVER (PARTITION BY city ORDER BY aggregate_rating DESC, votes DESC) AS city_rank
FROM zomato_clean
WHERE aggregate_rating > 0
ORDER BY city, city_rank;

-- Top cuisine per country
WITH cuisine_counts AS (
    SELECT
        country_name, cuisines,
        COUNT(*) AS cnt,
        ROW_NUMBER() OVER (PARTITION BY country_name ORDER BY COUNT(*) DESC) AS rn
    FROM zomato_clean
    GROUP BY country_name, cuisines
)
SELECT country_name, cuisines AS top_cuisine, cnt
FROM cuisine_counts
WHERE rn = 1
ORDER BY cnt DESC;

-- Price-to-rating value index
SELECT
    restaurant_name, city, country_name,
    price_range, aggregate_rating, votes,
    ROUND(aggregate_rating / NULLIF(price_range, 0), 2) AS value_score
FROM zomato_clean
WHERE aggregate_rating > 3
ORDER BY value_score DESC
LIMIT 20;

-- Delivery & booking summary view
CREATE VIEW vw_service_summary AS
SELECT
    country_name,
    COUNT(*)                            AS total_restaurants,
    ROUND(AVG(aggregate_rating), 2)     AS avg_rating,
    ROUND(AVG(avg_cost_for_two), 0)     AS avg_cost,
    SUM(CASE WHEN has_online_delivery = 'YES' THEN 1 ELSE 0 END) AS delivery_enabled,
    SUM(CASE WHEN has_table_booking = 'YES' THEN 1 ELSE 0 END)   AS booking_enabled,
    ROUND(100.0 * SUM(CASE WHEN has_online_delivery = 'YES' THEN 1 ELSE 0 END)
        / COUNT(*), 1) AS delivery_pct
FROM zomato_clean
GROUP BY country_name;

-- Export final views for Power BI
-- Update output paths to match your local environment before running.
COPY (SELECT * FROM zomato_clean)
    TO '/your/output/path/zomato_clean.csv'
    DELIMITER ',' CSV HEADER;

COPY (SELECT * FROM vw_service_summary)
    TO '/your/output/path/service_summary.csv'
    DELIMITER ',' CSV HEADER;
