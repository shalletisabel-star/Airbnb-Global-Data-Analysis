USE airbnb_gobal;
-- =========================================
-- AIRBNB GLOBAL DATA ANALYSIS PROJECT
-- Database: airbnb_gobal
-- Main table: listings_full
-- Total listings: 279,712
-- Tools: MySQL, Excel, Power BI, Tableau
-- =========================================

-- =========================================
-- 1. DATA QUALITY CHECK: DUPLICATE LISTINGS
-- =========================================

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT listing_id) AS unique_listings,
    COUNT(*) - COUNT(DISTINCT listing_id) AS duplicate_listings
FROM listings_full;

-- =========================================
-- 2. DATA QUALITY CHECK: MISSING VALUES
-- =========================================

SELECT
    SUM(city IS NULL OR TRIM(city) = '') AS missing_city,
    SUM(price IS NULL OR TRIM(price) = '') AS missing_price,
    SUM(room_type IS NULL OR TRIM(room_type) = '') AS missing_room_type,
    SUM(accommodates IS NULL OR TRIM(accommodates) = '') AS missing_accommodates,
    SUM(bedrooms IS NULL OR TRIM(bedrooms) = '') AS missing_bedrooms
FROM listings_full;

-- =========================================
-- 3. INSTANT BOOKING ANALYSIS
-- =========================================

SELECT
    instant_bookable,
    COUNT(*) AS total_listings
FROM listings_full
GROUP BY instant_bookable;


-- =========================================
-- 4. TOP 10 PROPERTY TYPES
-- =========================================

SELECT
    property_type,
    COUNT(*) AS total_listings
FROM listings_full
GROUP BY property_type
ORDER BY total_listings DESC
LIMIT 10;

-- =========================================
-- 5. TOP 10 CITIES BY LISTINGS
-- =========================================

SELECT
    city,
    COUNT(*) AS total_listings
FROM listings_full
GROUP BY city
ORDER BY total_listings DESC
LIMIT 10;


-- =========================================
-- 6. AVERAGE PRICE BY CITY
-- =========================================

SELECT
    city,
    COUNT(*) AS total_listings,
    ROUND(AVG(price), 2) AS average_price
FROM listings_full
GROUP BY city
ORDER BY average_price DESC;


-- =========================================
-- 7. PRICE RANGE ANALYSIS
-- =========================================

SELECT
    CASE
        WHEN CAST(price AS DECIMAL(10,2)) = 0 THEN 'Zero'
        WHEN CAST(price AS DECIMAL(10,2)) <= 100 THEN '1-100'
        WHEN CAST(price AS DECIMAL(10,2)) <= 500 THEN '101-500'
        WHEN CAST(price AS DECIMAL(10,2)) <= 1000 THEN '501-1000'
        WHEN CAST(price AS DECIMAL(10,2)) <= 5000 THEN '1001-5000'
        ELSE 'Above 5000'
    END AS price_range,
    COUNT(*) AS total_listings
FROM listings_full
GROUP BY price_range
ORDER BY MIN(CAST(price AS DECIMAL(10,2)));


-- =========================================
-- 8. MINIMUM NIGHTS ANALYSIS
-- =========================================

SELECT
    minimum_nights,
    COUNT(*) AS total_listings
FROM listings_full
GROUP BY minimum_nights
ORDER BY total_listings DESC
LIMIT 10;



-- =========================================
-- 9. SUPERHOST ANALYSIS
-- =========================================

SELECT
    host_is_superhost,
    COUNT(*) AS total_listings
FROM listings_full
GROUP BY host_is_superhost
ORDER BY total_listings DESC;

-- =========================================
-- 10. SUPERHOST VS AVERAGE RATING
-- =========================================

SELECT
    host_is_superhost,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(AVG(CAST(review_scores_rating AS DECIMAL(10,2))), 2) AS average_rating
FROM listings_full
WHERE host_is_superhost IN ('t', 'f')
  AND review_scores_rating IS NOT NULL
  AND TRIM(review_scores_rating) <> ''
GROUP BY host_is_superhost;


-- =========================================
-- 11. AVERAGE RATING BY CITY
-- =========================================

SELECT
    city,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(AVG(CAST(review_scores_rating AS DECIMAL(10,2))), 2) AS average_rating
FROM listings_full
WHERE review_scores_rating IS NOT NULL
  AND TRIM(review_scores_rating) <> ''
GROUP BY city
HAVING COUNT(review_scores_rating) >= 100
ORDER BY average_rating DESC;


-- =========================================
-- 12. INSTANT BOOKING VS AVERAGE RATING
-- =========================================

SELECT
    instant_bookable,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(AVG(CAST(review_scores_rating AS DECIMAL(10,2))), 2) AS average_rating
FROM listings_full
WHERE instant_bookable IN ('t', 'f')
  AND review_scores_rating IS NOT NULL
  AND TRIM(review_scores_rating) <> ''
GROUP BY instant_bookable;


-- =========================================
-- 13. AVERAGE RATING BY PRICE RANGE
-- =========================================

SELECT
    CASE
        WHEN CAST(price AS DECIMAL(10,2)) <= 100 THEN '1-100'
        WHEN CAST(price AS DECIMAL(10,2)) <= 500 THEN '101-500'
        WHEN CAST(price AS DECIMAL(10,2)) <= 1000 THEN '501-1000'
        WHEN CAST(price AS DECIMAL(10,2)) <= 5000 THEN '1001-5000'
        ELSE 'Above 5000'
    END AS price_range,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(AVG(CAST(review_scores_rating AS DECIMAL(10,2))), 2) AS average_rating
FROM listings_full
WHERE CAST(price AS DECIMAL(10,2)) > 0
  AND review_scores_rating IS NOT NULL
  AND TRIM(review_scores_rating) <> ''
GROUP BY price_range
ORDER BY MIN(CAST(price AS DECIMAL(10,2)));



-- =========================================
-- 14. HOST RESPONSE TIME VS AVERAGE RATING
-- =========================================

SELECT
    host_response_time,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(review_scores_rating AS DECIMAL(10,2))), 2) AS average_rating
FROM listings_full
WHERE host_response_time IS NOT NULL
  AND TRIM(host_response_time) <> ''
  AND review_scores_rating IS NOT NULL
  AND TRIM(review_scores_rating) <> ''
GROUP BY host_response_time
ORDER BY average_rating DESC;


-- =========================================
-- 15. HOST ACCEPTANCE RATE BY CITY
-- =========================================

SELECT
    city,
    COUNT(host_acceptance_rate) AS total_listings,
    ROUND(
        AVG(CAST(REPLACE(host_acceptance_rate, '%', '') AS DECIMAL(10,2))),
        2
    ) AS average_acceptance_rate
FROM listings_full
WHERE host_acceptance_rate IS NOT NULL
  AND TRIM(host_acceptance_rate) <> ''
GROUP BY city
ORDER BY average_acceptance_rate DESC;


-- =========================================
-- 16. SUPERHOST PERCENTAGE BY CITY
-- =========================================

SELECT
    city,
    COUNT(*) AS total_listings,
    SUM(host_is_superhost = 't') AS superhost_listings,
    ROUND(
        SUM(host_is_superhost = 't') * 100.0 / COUNT(*),
        2
    ) AS superhost_percentage
FROM listings_full
WHERE host_is_superhost IN ('t', 'f')
GROUP BY city
ORDER BY superhost_percentage DESC;


-- =========================================
-- 17. AVERAGE RATING BY PROPERTY TYPE
-- =========================================

SELECT
    property_type,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(
        AVG(CAST(review_scores_rating AS DECIMAL(10,2))),
        2
    ) AS average_rating
FROM listings_full
WHERE review_scores_rating IS NOT NULL
  AND TRIM(review_scores_rating) <> ''
GROUP BY property_type
HAVING COUNT(review_scores_rating) >= 100
ORDER BY average_rating DESC
LIMIT 10;


-- =========================================
-- 18. SUPERHOST VS INSTANT BOOKING
-- =========================================

SELECT
    host_is_superhost,
    instant_bookable,
    COUNT(*) AS total_listings
FROM listings_full
WHERE host_is_superhost IN ('t', 'f')
  AND instant_bookable IN ('t', 'f')
GROUP BY host_is_superhost, instant_bookable
ORDER BY host_is_superhost, instant_bookable;


-- =========================================
-- 19. AVERAGE PRICE PER GUEST BY CITY
-- =========================================

SELECT
    city,
    COUNT(*) AS total_listings,
    ROUND(
        AVG(
            CAST(price AS DECIMAL(10,2)) /
            NULLIF(CAST(accommodates AS DECIMAL(10,2)), 0)
        ),
        2
    ) AS average_price_per_guest
FROM listings_full
WHERE CAST(price AS DECIMAL(10,2)) > 0
  AND CAST(accommodates AS DECIMAL(10,2)) > 0
GROUP BY city
ORDER BY average_price_per_guest DESC;


-- =========================================
-- 20. MINIMUM NIGHTS BY CITY
-- =========================================

SELECT
    city,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(minimum_nights AS DECIMAL(10,2))), 2)
        AS average_minimum_nights,
    SUM(CAST(minimum_nights AS UNSIGNED) = 1)
        AS one_night_listings,
    SUM(CAST(minimum_nights AS UNSIGNED) >= 30)
        AS long_stay_listings
FROM listings_full
GROUP BY city
ORDER BY average_minimum_nights DESC;


-- =========================================
-- 21. AVERAGE GUEST CAPACITY BY CITY
-- =========================================

SELECT
    city,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(accommodates AS DECIMAL(10,2))), 2)
        AS average_guest_capacity,
    SUM(CAST(accommodates AS UNSIGNED) >= 6)
        AS listings_for_6_or_more_guests
FROM listings_full
GROUP BY city
ORDER BY average_guest_capacity DESC;


-- =========================================
-- 22. AVERAGE PRICE BY GUEST CAPACITY
-- =========================================

SELECT
    accommodates,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(price AS DECIMAL(10,2))), 2)
        AS average_price
FROM listings_full
WHERE CAST(price AS DECIMAL(10,2)) > 0
GROUP BY accommodates
ORDER BY CAST(accommodates AS UNSIGNED);


-- =========================================
-- 23. GUEST CAPACITY BY NUMBER OF BEDROOMS
-- =========================================

SELECT
    bedrooms,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(accommodates AS DECIMAL(10,2))), 2)
        AS average_guest_capacity
FROM listings_full
WHERE bedrooms IS NOT NULL
  AND TRIM(bedrooms) <> ''
GROUP BY bedrooms
ORDER BY CAST(bedrooms AS UNSIGNED);


-- =========================================
-- 24. UNUSUAL BEDROOM LISTINGS
-- =========================================

SELECT
    listing_id,
    city,
    property_type,
    bedrooms,
    accommodates
FROM listings_full
WHERE CAST(bedrooms AS DECIMAL(10,2)) >= 20
ORDER BY CAST(bedrooms AS DECIMAL(10,2)) DESC;


-- =========================================
-- 25. REVIEW CATEGORY RATINGS
-- =========================================

SELECT
    ROUND(AVG(NULLIF(review_scores_accuracy, '')), 2) AS accuracy,
    ROUND(AVG(NULLIF(review_scores_cleanliness, '')), 2) AS cleanliness,
    ROUND(AVG(NULLIF(review_scores_checkin, '')), 2) AS checkin,
    ROUND(AVG(NULLIF(review_scores_communication, '')), 2) AS communication,
    ROUND(AVG(NULLIF(review_scores_location, '')), 2) AS location,
    ROUND(AVG(NULLIF(review_scores_value, '')), 2) AS value
FROM listings_full;


-- =========================================
-- 26. PRICE DATA QUALITY CHECK
-- =========================================

SELECT
    COUNT(*) AS total_listings,
    SUM(CAST(price AS DECIMAL(10,2)) = 0) AS zero_price_listings,
    SUM(CAST(price AS DECIMAL(10,2)) = 9999) AS maximum_price_listings
FROM listings_full;

USE your_database;

SELECT city,
       COUNT(*) AS all_listings,
       COUNT(review_scores_rating) AS rated_listings
FROM listings
GROUP BY city;

SELECT table_name, table_rows
FROM information_schema.tables
WHERE table_schema = 'Airbnb_gobal';

SELECT city,
       COUNT(*) AS all_listings,
       COUNT(review_scores_rating) AS rated_listings
FROM listings_full
GROUP BY city
ORDER BY all_listings DESC;

SELECT city,
       COUNT(*) AS total_listings,
       ROUND(AVG(review_scores_rating), 2) AS average_rating,
       ROUND(AVG(accommodates), 2) AS average_guest_capacity
FROM listings_full
GROUP BY city
ORDER BY total_listings DESC;

SELECT city,
       COUNT(*) AS total_listings,
       ROUND(AVG(NULLIF(review_scores_rating, 0)), 2) AS average_rating,
       ROUND(AVG(accommodates), 2) AS average_guest_capacity
FROM listings_full
GROUP BY city
ORDER BY total_listings DESC;

