USE netflix_db;

-- 1. Content Portfolio Split (Movies vs TV Shows)
SELECT 
    type,
    COUNT(*) AS total_titles,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage_share
FROM netflix_titles
GROUP BY type;

-- 2. Year-over-Year (YoY) Content Growth using CTE & LAG() Window Function
WITH yearly_additions AS (
    SELECT 
        year_added,
        COUNT(*) AS titles_added
    FROM netflix_titles
    WHERE year_added >= 2012
    GROUP BY year_added
)
SELECT 
    year_added,
    titles_added,
    LAG(titles_added) OVER (ORDER BY year_added) AS prev_year_titles,
    ROUND((titles_added - LAG(titles_added) OVER (ORDER BY year_added)) * 100.0 / 
          LAG(titles_added) OVER (ORDER BY year_added), 2) AS yoy_growth_pct
FROM yearly_additions
ORDER BY year_added;

-- 3. Top 10 Content Producing Countries (Excluding Unknown)
SELECT 
    country,
    COUNT(DISTINCT show_id) AS total_titles,
    SUM(CASE WHEN type = 'Movie' THEN 1 ELSE 0 END) AS movies,
    SUM(CASE WHEN type = 'TV Show' THEN 1 ELSE 0 END) AS tv_shows
FROM netflix_countries
WHERE country != 'Unknown'
GROUP BY country
ORDER BY total_titles DESC
LIMIT 10;

-- 4. Top 3 Genres per Content Type using DENSE_RANK()
WITH genre_counts AS (
    SELECT 
        type,
        genre,
        COUNT(*) AS total_titles,
        DENSE_RANK() OVER (PARTITION BY type ORDER BY COUNT(*) DESC) AS rnk
    FROM netflix_genres
    GROUP BY type, genre
)
SELECT type, genre, total_titles, rnk
FROM genre_counts
WHERE rnk <= 3;

-- 5. Average Content Lag (Release Year to Netflix Addition) by Content Type
SELECT 
    type,
    ROUND(AVG(content_lag), 2) AS avg_lag_years,
    MIN(content_lag) AS min_lag,
    MAX(content_lag) AS max_lag
FROM netflix_titles
GROUP BY type;

-- 6. India Content Strategy Breakdown (Ratings & Content Type)
SELECT 
    t.type,
    t.rating,
    COUNT(*) AS india_titles
FROM netflix_titles t
JOIN netflix_countries c ON t.show_id = c.show_id
WHERE c.country = 'India'
GROUP BY t.type, t.rating
ORDER BY india_titles DESC
LIMIT 10;

-- 7. Top 10 Most Prolific Directors on Netflix
SELECT 
    director,
    COUNT(*) AS total_titles,
    SUM(CASE WHEN type = 'Movie' THEN 1 ELSE 0 END) AS movies,
    SUM(CASE WHEN type = 'TV Show' THEN 1 ELSE 0 END) AS tv_shows
FROM netflix_titles
WHERE director != 'Unknown'
GROUP BY director
ORDER BY total_titles DESC
LIMIT 10;

-- 8. Seasonality Analysis: Best Months for Content Releases
SELECT 
    month_num,
    month_added,
    COUNT(*) AS total_releases,
    SUM(CASE WHEN type = 'Movie' THEN 1 ELSE 0 END) AS movies,
    SUM(CASE WHEN type = 'TV Show' THEN 1 ELSE 0 END) AS tv_shows
FROM netflix_titles
GROUP BY month_num, month_added
ORDER BY month_num;