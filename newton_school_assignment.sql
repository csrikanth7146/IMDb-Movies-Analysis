alter table tablename
rename movies;
drop table movies;
select count(*) as genre_count from genre;
select count(*) as ratings_count from ratings;
select count(*) as movies_count from movies;
select count(*) as director_mapping_count from director_mapping;
select count(*) as role_mapping_count from role_mapping;
select count(*) as names_count from names;

desc movies;

select * from movies
where id is null
or title is null
or year is null
or date_published is null
or duration is null
or country is null
or worldwide_gross_income is null
or languages is null
or production_company is null;

select year, month(date_published)as month_name, count(*) as number_of_movies
from movies
where month(date_published) is not null
group by year, month_name
order by year, month_name;	

select * from movies;

desc movies;

alter table movies
modify date_published date;

select country, title, year
from movies
where (country="usa"and year=2019)or (country="india" and year=2019)
order by country;

select genre
from genre
group by genre;

desc genre;

select * from genre;

select genre, count(genre) as movies_produced
from genre
group by genre
order by movies_produced desc;

select genre, count(genre) as movies_produced
from genre
where genre="drama"
group by genre
order by movies_produced desc;

select genre, avg(duration)
from movies m
join genre g
on m.id=g.movie_id
group by genre;

with actual as(select genre, count(genre) as movies_produced, rank()over(order by count(*) desc) as rank_overall
from genre
group by genre)
select *
from actual
where genre="thriller";

select * from ratings;
select distinct * from movies
where title="runam";

select max(avg_rating), min(avg_rating),max(total_votes), min(total_votes),max(median_rating), min(median_rating)
from ratings;

select distinct title, avg_rating
from movies m
join ratings r
on m.id=r.movie_id
order by avg_rating desc
limit 10;

select median_rating, count(movie_id)
from ratings
group by median_rating
order by median_rating desc;

select m.production_company, count(movie_id) as deci
from movies m
join ratings r
on m.id=r.movie_id
where avg_rating>8 and production_company IS NOT NULL AND production_company <> ''
group by m.production_company
order by deci desc
limit 1;

select * from genre;
select * from movies;
select * from ratings;

select g.genre, count(distinct m.id)as movie_count
from genre g
join movies m on g.movie_id=m.id
join ratings r on r.movie_id=m.id
where r.total_votes>1000
and(m.country='USA')
and str_to_date(m.date_published,'%y-%m-%d')>='2017-03-01'
and STR_TO_DATE(m.date_published, '%Y-%m-%d')<'2017-04-01'
group by g.genre
order by movie_count desc;

select g.genre, m.title, r.avg_rating
from genre g
join movies m on g.movie_id=m.id
join ratings r on r.movie_id=m.id
where avg_rating>8 and title like 'the%'
ORDER BY g.genre, r.avg_rating DESC, m.title;

select * from names;

select
case when count(*)>count(id) then 'id has nulls' end as id_nulls,
case when count(*)>count(name) then 'name has nulls' end as name_nulls,
case when count(*)>count(height) then 'height has nulls' end as height_nulls,
case when count(*)>count(date_of_birth) then 'date_of_birth has nulls' end as date_of_birth_nulls,
case when count(*)>count(known_for_movies) then 'known_for_movies has nulls' end as known_for_movies_nulls
from names;

select * from ratings;
select * from genre;
select * from movies;
select * from director_mapping;
select * from names;


select g.genre, count(*) as number_1
from genre g
join ratings r on g.movie_id=r.movie_id
join director_mapping d_m on g.movie_id=d_m.movie_id
join names n on n.id=d_m.movie_id
where r.avg_rating>8
group by g.genre
order by number_1 desc;

WITH high_rated AS (
  SELECT r.movie_id
  FROM ratings r
  WHERE r.avg_rating > 8
),
top_genres AS (
  SELECT g.genre, COUNT(*) AS cnt
  FROM genre g
  JOIN high_rated h ON h.movie_id = g.movie_id
  GROUP BY g.genre
  ORDER BY cnt DESC
  LIMIT 3
),
director_counts AS (
  SELECT 
      g.genre,
      dm.director_id,
      n.name AS director_name,
      COUNT(DISTINCT m.id) AS film_count
  FROM top_genres tg
  JOIN genre g            ON g.genre = tg.genre
  JOIN movies m           ON m.id = g.movie_id
  JOIN ratings r          ON r.movie_id = m.id AND r.avg_rating > 8
  JOIN director_mapping dm ON dm.movie_id = m.id
  JOIN names n            ON n.id = dm.director_id
  GROUP BY g.genre, dm.director_id, n.name
),
ranked AS (
  SELECT 
      genre,
      director_id,
      director_name,
      film_count,
      ROW_NUMBER() OVER (PARTITION BY genre ORDER BY film_count DESC) AS rn
  FROM director_counts
)
SELECT genre, director_name, film_count
FROM ranked
WHERE rn <= 3
ORDER BY genre, film_count DESC;










WITH high_rated AS (
  SELECT r.movie_id
  FROM ratings r
  WHERE r.avg_rating > 8
),
top_genres AS (
  SELECT g.genre, COUNT(*) AS cnt
  FROM genre g
  JOIN high_rated h ON h.movie_id = g.movie_id
  GROUP BY g.genre
  ORDER BY cnt DESC
  LIMIT 3
),
director_counts AS (
  SELECT 
      g.genre,
      dm.name_id,
      n.name AS director_name,
      COUNT(DISTINCT m.id) AS film_count
  FROM top_genres tg
  JOIN genre g            ON g.genre = tg.genre
  JOIN movies m           ON m.id = g.movie_id
  JOIN ratings r          ON r.movie_id = m.id AND r.avg_rating > 8
  JOIN director_mapping dm ON dm.movie_id = m.id
  JOIN names n            ON n.id = dm.name_id
  GROUP BY g.genre, dm.name_id, n.name
),
ranked AS (
  SELECT 
      genre,
      id,
      name,
      film_count,
      ROW_NUMBER() OVER (PARTITION BY genre ORDER BY film_count DESC) AS rn
  FROM director_counts
)
SELECT genre, director_name, film_count
FROM ranked
WHERE rn <= 3
ORDER BY genre, film_count DESC;

























WITH top_genres AS (
    SELECT g.genre, COUNT(*) AS movie_count
    FROM genre g
    JOIN ratings r ON g.movie_id = r.movie_id
    WHERE r.avg_rating > 8
    GROUP BY g.genre
    ORDER BY movie_count DESC
    LIMIT 3
),
director_counts AS (
    SELECT 
        g.genre,
        dm.name_id, 
        n.name,
        COUNT(DISTINCT g.movie_id) AS movie_count
    FROM genre g
    JOIN ratings r ON g.movie_id = r.movie_id
    JOIN director_mapping dm ON g.movie_id = dm.movie_id
    JOIN names n ON dm.name_id = n.id
    WHERE r.avg_rating > 8
    AND g.genre IN (SELECT genre FROM top_genres)
    GROUP BY g.genre, dm.name_id, n.name
),
ranked AS (
    SELECT genre, name, movie_count,
           ROW_NUMBER() OVER (PARTITION BY genre ORDER BY movie_count DESC) AS rn
    FROM director_counts
)
SELECT genre, name AS director, movie_count
FROM ranked
WHERE rn <= 3
ORDER BY genre, movie_count DESC;




select * from role_mapping;
select * from ratings;
select * from names;

select n.name,r_m.category, count(*)
from ratings r
join role_mapping r_m
on r.movie_id=r_m.movie_id
join names n
on r.movie_id=n.known_for_movies
where r.median_rating>=8 and category='actor'
group by n.name, r_m.category
order by count(*) desc
limit 2;

SELECT n.name AS actor_name,
       COUNT(*) AS movies_median_ge_8,
       ROUND(AVG(r.avg_rating), 2) AS avg_rating,
       SUM(r.total_votes) AS total_votes
FROM role_mapping rm
JOIN names n ON n.id = rm.name_id
JOIN ratings r ON r.movie_id = rm.movie_id
WHERE rm.category IN ('actor','actress')
  AND r.median_rating >= 8
GROUP BY actor_name
ORDER BY movies_median_ge_8 DESC, avg_rating DESC, total_votes DESC
LIMIT 2;

select * from role_mapping;
select * from ratings;
select * from names;



select n.name as name_1, count(*) as movies_mr_g_8, round(avg(avg_rating),2) as average_rating, sum(r.total_votes) as total_votes
FROM role_mapping r_m
JOIN names n ON n.id = r_m.name_id
JOIN ratings r ON r.movie_id = r_m.movie_id
where r_m.category in ('actor','actress') and r.median_rating>=8
group by n.name
order by movies_mr_g_8 desc, average_rating desc, total_votes desc
limit 2;



select * from director_mapping;
select * from genre;
select * from movies;
select * from ratings;

select m.production_company, count(title), sum(total_votes) as total_votes
from movies m
join ratings r on m.id=r.movie_id
group by production_company
order by total_votes desc
limit 3;

select * from role_mapping;
select * from names;
select * from ratings;

select n.name, 
round(avg(r.avg_rating),2) as avg_rating,
row_number()over(order by avg(r.avg_rating) desc) as rank_position
from role_mapping r_m
join names n on r_m.name_id=n.id
join ratings r on r_m.movie_id=r.movie_id
where r_m.category in ('actor','actress')
group by n.name;



select * from ratings;
select * from role_mapping;


select n.name, round(avg(r.avg_rating),2) as average_rating
from names n
join role_mapping r_m on r_m.name_id=n.id
join ratings r on r.movie_id=r_m.movie_id
where r_m.category like 'actress'
group by n.name
order by average_rating desc
limit 5;

select * from genre;
select * from ratings;
select * from movies;

select genre, avg_rating, title
from genre g
join ratings r on g.movie_id=r.movie_id
join movies m on m.id=g.movie_id
where genre='thriller'
group by avg_rating, genre, title
order by avg_rating desc;


select * from movies;
select * from genre;

select genre, avg(duration) as average_duration, sum(avg(duration))over(order by genre)as running_total, 
avg(avg(duration)) over (order by genre rows between 2 preceding and current row) as moving_average
from genre g
join movies m on m.id=g.movie_id
group by genre;


SELECT 
    g.genre,
    m.year,
    AVG(m.duration) AS avg_duration,
    AVG(AVG(m.duration)) OVER (
        PARTITION BY g.genre 
        ORDER BY m.year
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3
FROM movies m
JOIN genre g ON m.id = g.movie_id
GROUP BY g.genre, m.year
ORDER BY g.genre, m.year;

















with ranking_1 as (SELECT g.genre, 
AVG(m.duration) AS average_duration, 
SUM(AVG(m.duration)) OVER (ORDER BY g.genre) AS running_total, 
case when count(*) over(order by g.genre rows between 2 preceding and current row)=3 then avg(avg(duration))over(order by g.genre rows between 2 preceding and current row)else null end as 3_moving_average,
row_number()over(order by g.genre) as ranking
FROM genre g 
JOIN movies m ON m.id = g.movie_id 
GROUP BY g.genre 
ORDER BY g.genre)
select *
from ranking_1
where ranking=2;

select * from movies;


select * from
(select title, year, worlwide_gross_income, row_number()over(partition by year order by worlwide_gross_income desc)as ranking
from movies)as sub_1
where ranking<=5
order by year, ranking;



SELECT *
FROM (
    SELECT 
        distinct title,
        year,
        worlwide_gross_income,
        ROW_NUMBER() OVER (
            PARTITION BY year
            ORDER BY worlwide_gross_income DESC
        ) AS ranking
    FROM movies
) ranked
WHERE ranking <= 5
ORDER BY year, ranking;


select * from movies;
select * from genre;

select g.genre, sum(m.worlwide_gross_income)
from genre g
join movies m on m.id=g.movie_id
group by g.genre
limit 3;

SELECT 
    g.genre,
    m.worlwide_gross_income AS total_gross
  FROM movies m
  JOIN genre g ON m.id = g.movie_id

  LIMIT 3;
  
  
  
select * from movies;
select * from ratings;
select * from genre;
select * from names;



select distinct production_company, length(languages)-length(replace(languages,',',''))+1 as lang_count, worlwide_gross_income
from movies m
join ratings r on m.id=r.movie_id
where worlwide_gross_income>'$'
group by m.production_company, lang_count, worlwide_gross_income
having lang_count>1
order by lang_count desc
limit 2;


select * from role_mapping;
select * from names;
select * from ratings;
select * from genre;


select name, avg_rating
from role_mapping r_m
join names n on r_m.name_id=n.id
join ratings r on r_m.movie_id=r.movie_id
join genre g on r_m.movie_id=g.movie_id
where avg_rating>8 and category='actress' and genre='drama'
group by name, avg_rating
order by avg_rating
limit 3;

select * from director_mapping;
select * from names;
select * from movies;
select * from ratings;

select n.name, avg(m.duration) as a_i_m_d, avg_rating, count(*) as number_of_movies, title
from director_mapping d_m
join names n on d_m.name_id=n.id
join movies m on d_m.movie_id=m.id
join ratings r on d_m.movie_id=r.movie_id
group by n.name, avg_rating, title
order by a_i_m_d desc
limit 9;

-- Top 9 directors by number of movies + avg duration, avg rating, avg inter-movie gap
WITH movie_ratings AS (
  -- per-movie average rating (handles multiple rating rows per movie)
  SELECT movie_id, AVG(avg_rating) AS avg_rating
  FROM ratings
  GROUP BY movie_id
),
director_movies AS (
  -- join director -> name -> movie, attach per-movie avg rating
  SELECT
    dm.name_id        AS director_id,
    n.name            AS director_name,
    m.id              AS movie_id,
    -- try to get numeric duration (assumes duration is stored as numeric or numeric string)
    NULLIF(CAST(m.duration AS UNSIGNED), 0) AS duration_minutes,
    -- cast release_date to DATE; if stored as string 'YYYY-MM-DD' this will work
    CAST(m.release_date AS DATE) AS release_date,
    mr.avg_rating
  FROM director_mapping dm
  JOIN names n        ON dm.name_id = n.id
  JOIN movies m       ON dm.movie_id = m.id
  LEFT JOIN movie_ratings mr ON m.id = mr.movie_id
  -- optionally filter out movies lacking release_date if you want consistent gap calculations:
  -- WHERE m.release_date IS NOT NULL
),
director_with_gaps AS (
  -- compute the previous release for each director and the days-difference between consecutive releases
  SELECT
    dm.*,
    LAG(release_date) OVER (PARTITION BY director_id ORDER BY release_date) AS prev_release,
    DATEDIFF(release_date, LAG(release_date) OVER (PARTITION BY director_id ORDER BY release_date)) AS inter_days
  FROM director_movies dm
)
SELECT
  director_id,
  director_name,
  COUNT(DISTINCT movie_id)                       AS movie_count,
  ROUND(AVG(duration_minutes), 2)                AS avg_duration_minutes,
  ROUND(AVG(avg_rating), 3)                      AS avg_movie_rating,
  ROUND(AVG(inter_days), 1)                      AS avg_inter_release_days,
  MIN(release_date)                              AS first_release_date,
  MAX(release_date)                              AS last_release_date
FROM director_with_gaps
GROUP BY director_id, director_name
ORDER BY movie_count DESC, avg_movie_rating DESC
LIMIT 9;

-- Top 9 directors by number of movies (using your exact table/column names)
WITH movie_info AS (
  SELECT
    dm.name_id                                AS director_id,
    n.name                                    AS director_name,
    m.id                                      AS movie_id,
    CAST(m.duration AS UNSIGNED)              AS duration_minutes,
    -- try common date formats; NULL if none match
    COALESCE(
      STR_TO_DATE(m.date_published, '%m/%d/%Y'),
      STR_TO_DATE(m.date_published, '%m/%d/%y'),
      STR_TO_DATE(m.date_published, '%Y-%m-%d'),
      STR_TO_DATE(m.date_published, '%Y')     -- may produce partial date; often yields NULL
    )                                          AS release_date,
    r.avg_rating
  FROM director_mapping dm
  JOIN names n    ON dm.name_id = n.id
  JOIN `Movies` m ON dm.movie_id = m.id
  LEFT JOIN ratings r ON m.id = r.movie_id
),
with_gaps AS (
  SELECT
    mi.*,
    LAG(release_date) OVER (PARTITION BY director_id ORDER BY release_date) AS prev_release,
    DATEDIFF(release_date, LAG(release_date) OVER (PARTITION BY director_id ORDER BY release_date)) AS inter_days
  FROM movie_info mi
)
SELECT
  director_id,
  director_name,
  COUNT(DISTINCT movie_id)                       AS movie_count,
  ROUND(AVG(duration_minutes), 2)                AS avg_duration_minutes,
  ROUND(AVG(avg_rating), 3)                      AS avg_movie_rating,
  ROUND(AVG(inter_days), 1)                      AS avg_inter_release_days,
  MIN(release_date)                              AS first_release_date,
  MAX(release_date)                              AS last_release_date
FROM with_gaps
GROUP BY director_id, director_name
ORDER BY movie_count DESC, avg_movie_rating DESC
LIMIT 9;

/* They should produce good content movies*/





































