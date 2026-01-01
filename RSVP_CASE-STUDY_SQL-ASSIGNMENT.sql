USE imdb ;

-- Q1. Find the total number of rows in each table of the schema?
-- Type your code below:

SELECT * FROM
( SELECT "director_mapping" AS Table_name , count(*) AS  rowcount FROM DIRECTOR_MAPPING
 UNION
 SELECT 'role_mapping' AS Table_name , count(*)  AS rowcount FROM ROLE_MAPPING
 UNION
 select 'ratings' AS Table_name , count(*) AS rowcount FROM  RATINGS
 union 
 SELECT 'genre' AS Table_name , count(*) AS rowcount FROM GENRE
 UNION
 SELECT 'names' AS Table_name , count(*) AS rowcount FROM NAMES
 UNION
 SELECT 'movie' AS Table_name , count(*) AS rowcount FROM MOVIE
 ) AS consolidated
 ORDER BY rowcount DESC;


-- Q2. Which columns in the movie table have null values?
-- Type your code below:

SELECT * FROM MOVIE ORDER BY 'worlwide_gross_income' ;

SELECT * 
FROM 
	(
    SELECT "Country", COUNT(*) AS null_values_count FROM MOVIE WHERE country IS NULL 
	UNION
	SELECT "Worlwidegrossincome" , COUNT(*) AS null_values_count FROM movie WHERE worlwide_gross_income IS NULL
	UNION 
	SELECT "languages" , COUNT(*) AS null_values_count FROM movie WHERE languages IS NULL
	UNION 
	SELECT "production_company" , COUNT(*) AS null_values_count FROM movie WHERE production_company IS NULL
	UNION
	SELECT "year" , COUNT(*) AS null_values_count FROM movie WHERE year IS NULL
	UNION
	SELECT "date_published" , COUNT(*) AS null_values_count FROM movie WHERE date_published IS NULL
	UNION 
	SELECT "duration" , COUNT(*) AS null_values_count FROM movie WHERE duration IS NULL 
    ) AS null_values_table
ORDER BY null_values_count DESC;

/* The  below four columns contains the null values in the table named "Movie" :

1.Worlwidegrossincome
	2.production_company
	3.languages
	4.Country
*/



-- Q3. Find the total number of movies released each year? How does the trend look month wise? (Output expected)

/* Output format for the first part:

+---------------+-------------------+
| Year			|	number_of_movies|
+-------------------+----------------
|	2017		|	2134			|
|	2018		|		.			|
|	2019		|		.			|
+---------------+-------------------+


Output format for the second part of the question:
+---------------+-------------------+
|	month_num	|	number_of_movies|
+---------------+----------------
|	1			|	 134			|
|	2			|	 231			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

-- 1st part solution

select  year , 
        count(title) as number_of_movies 
from movie 
group by year ;

-- 2nd part solution

select  month(date_published) as month_num , 
        count(title) as number_of_movies 
from movie 
group by month_num
order by month_num;

-- March month has released  most number of movies with 824 movie in it. And the trend od movie publishing is following the sine function.

/*The highest number of movies is produced in the month of March.
So, now that you have understood the month-wise trend of movies, let’s take a look at the other details in the movies table. 
We know USA and India produces huge number of movies each year. Lets find the number of movies produced by USA or India for the last year.*/
  
-- Q4. How many movies were produced in the USA or India in the year 2019??
-- Type your code below:
SELECT country,
	   COUNT(title) AS number_of_movies
FROM movie 
WHERE country IN ('India','USA') AND Year = 2019
GROUP BY COUNTRY;


/* USA and India produced more than a thousand movies(you know the exact number!) in the year 2019.
Exploring table Genre would be fun!! 
Let’s find out the different genres in the dataset.*/

-- Q5. Find the unique list of the genres present in the data set?
-- Type your code below:

SELECT genre
FROM GENRE
GROUP BY genre;


/* So, RSVP Movies plans to make a movie of one of these genres.
Now, wouldn’t you want to know which genre had the highest number of movies produced in the last year?
Combining both the movie and genres table can give more interesting insights. */

-- Q6.Which genre had the highest number of movies produced overall?
-- Type your code below:

SELECT genre,
       count(title) as number_of_movies
FROM GENRE g 
     LEFT JOIN
     MOVIE m 
     on g.movie_id = m.id
GROUP BY genre
ORDER BY number_of_movies DESC;

-- "Drama" movies was most released in the past 3 years.

/* So, based on the insight that you just drew, RSVP Movies should focus on the ‘Drama’ genre. 
But wait, it is too early to decide. A movie can belong to two or more genres. 
So, let’s find out the count of movies that belong to only one genre.*/

-- Q7. How many movies belong to only one genre?
-- Type your code below:

select genre , count(distinct title) as uniquecount
FROM GENRE g 
     LEFT JOIN
     MOVIE m 
     on g.movie_id = m.id
where genre in ("Drama","Comedy","Thriller","Action","Horror","Romance","Crime","Adventure","Mystery","Sci-Fi","Fantasy","Family","Others")
GROUP BY genre
order by uniquecount desc;



/* There are more than three thousand movies which has only one genre associated with them.
So, this figure appears significant. 
Now, let's find out the possible duration of RSVP Movies’ next project.*/

-- Q8.What is the average duration of movies in each genre? 
-- (Note: The same movie can belong to multiple genres.)


/* Output format:

+---------------+-------------------+
| genre			|	avg_duration	|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

select genre,
		round(avg(duration),2) as avg_duration
from genre g
     left join
     movie m 
     on g.movie_id = m.id
group by genre
order by round(avg(duration),2) desc;

-- 'Action' movies has the lomgest playback duration.


/* Now you know, movies of genre 'Drama' (produced highest in number in 2019) has the average duration of 106.77 mins.
Lets find where the movies of genre 'thriller' on the basis of number of movies.*/

-- Q9.What is the rank of the ‘thriller’ genre of movies among all the genres in terms of number of movies produced? 
-- (Hint: Use the Rank function)


/* Output format:
+---------------+-------------------+---------------------+
| genre			|		movie_count	|		genre_rank    |	
+---------------+-------------------+---------------------+
|drama			|	2312			|			2		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:

select genre , count(distinct title) as movie_count,
       rank() over ( order by count(distinct title) desc) as "Rank"
FROM GENRE g 
     LEFT JOIN
     MOVIE m 
     on g.movie_id = m.id
GROUP BY genre;

-- "Thriller" movie is in top 3 ranking. 


/*Thriller movies is in top 3 among all genres in terms of number of movies
 In the previous segment, you analysed the movies and genres tables. 
 In this segment, you will analyse the ratings table as well.
To start with lets get the min and max values of different columns in the table*/

-- Segment 2:


-- Q10.  Find the minimum and maximum values in  each column of the ratings table except the movie_id column?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
| min_avg_rating|	max_avg_rating	|	min_total_votes   |	max_total_votes 	 |min_median_rating|min_median_rating|
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
|		0		|			5		|	       177		  |	   2000	    		 |		0	       |	8			 |
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+*/
-- Type your code below:

SELECT MIN(avg_rating) AS min_avg_rating ,
	   MAX(avg_rating) AS max_avg_rating ,
       MIN(total_votes) AS min_total_votes,
       MAX(total_votes) AS max_total_votes ,
       MIN(median_rating) AS min_median_rating ,
       MAX(median_rating) AS max_median_rating 
FROM RATINGS;

/* avg_rating ranges from 1 to 10
   total_votes ranges from 100 to 725138
   median_rating ranges from 1 to 10.
*/

 
-- Q11. Which are the top 10 movies based on average rating?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		movie_rank    |
+---------------+-------------------+---------------------+
| Fan			|		9.6			|			5	  	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
-- Keep in mind that multiple movies can be at the same rank. You only have to find out the top 10 movies (if there are more than one movies at the 10th place, consider them all.)
WITH RankedMovies AS (
    SELECT
        m.title,
        r.avg_rating,
        RANK() OVER (ORDER BY r.avg_rating DESC) AS movie_rank
    FROM
        movie m
    JOIN
        ratings r ON m.id = r.movie_id
)
SELECT
    title,
    avg_rating,
    movie_rank
FROM
    RankedMovies
WHERE
    movie_rank <= 10
ORDER BY
    movie_rank, title;

/* Do you find you favourite movie FAN in the top 10 movies with an average rating of 9.6? If not, please check your code again!!
So, now that you know the top 10 movies, do you think character actors and filler actors can be from these movies?
Summarising the ratings table based on the movie counts by median rating can give an excellent insight.*/

-- Q12. Summarise the ratings table based on the movie counts by median ratings.
/* Output format:

+---------------+-------------------+
| median_rating	|	movie_count		|
+-------------------+----------------
|	1			|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
-- Order by is good to have
SELECT
    median_rating,
    COUNT(*) AS movie_count
FROM
    ratings
GROUP BY
    median_rating
ORDER BY
    median_rating;


/* Movies with a median rating of 7 is highest in number. 
Now, let's find out the production house with which RSVP Movies can partner for its next project.*/

-- Q13. Which production house has produced the most number of hit movies (average rating > 8)??
/* Output format:
+------------------+-------------------+---------------------+
|production_company|movie_count	       |	prod_company_rank|
+------------------+-------------------+---------------------+
| The Archers	   |		1		   |			1	  	 |
+------------------+-------------------+---------------------+*/
-- Type your code below:

WITH HitMovies AS (
    SELECT
        m.production_company,
        COUNT(*) AS movie_count
    FROM
        movie m
    JOIN
        ratings r ON m.id = r.movie_id
    WHERE
        r.avg_rating > 8
    GROUP BY
        m.production_company
)
SELECT
    production_company,
    movie_count,
    RANK() OVER (ORDER BY movie_count DESC) AS prod_company_rank
FROM
    HitMovies
ORDER BY
    prod_company_rank, production_company;

-- It's ok if RANK() or DENSE_RANK() is used too
-- Answer can be Dream Warrior Pictures or National Theatre Live or both

-- Q14. How many movies released in each genre during March 2017 in the USA had more than 1,000 votes?
/* Output format:

+---------------+-------------------+
| genre			|	movie_count		|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

SELECT
    g.genre,
    COUNT(*) AS movie_count
FROM
    movie m
JOIN
    genre g ON m.id = g.movie_id
JOIN
    ratings r ON m.id = r.movie_id
WHERE
    m.country = 'USA'
    AND m.date_published BETWEEN '2017-03-01' AND '2017-03-31'
    AND r.total_votes > 1000
GROUP BY
    g.genre
ORDER BY
    genre;

-- Lets try to analyse with a unique problem statement.
-- Q15. Find movies of each genre that start with the word ‘The’ and which have an average rating > 8?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		genre	      |
+---------------+-------------------+---------------------+
| Theeran		|		8.3			|		Thriller	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
SELECT
    m.title,
    r.avg_rating,
    g.genre
FROM
    movie m
JOIN
    genre g ON m.id = g.movie_id
JOIN
    ratings r ON m.id = r.movie_id
WHERE
    m.title LIKE 'The %'
    AND r.avg_rating > 8
ORDER BY
    g.genre, m.title;

-- You should also try your hand at median rating and check whether the ‘median rating’ column gives any significant insights.
-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?
-- Type your code below:

SELECT
    COUNT(*) AS movie_count
FROM
    movie m
JOIN
    ratings r ON m.id = r.movie_id
WHERE
    m.date_published BETWEEN '2018-04-01' AND '2019-04-01'
    AND r.median_rating = 8;

-- Once again, try to solve the problem given below.
-- Q17. Do German movies get more votes than Italian movies? 
-- Hint: Here you have to find the total number of votes for both German and Italian movies.
-- Type your code below:

SELECT
    m.country,
    SUM(r.total_votes) AS total_votes
FROM
    movie m
JOIN
    ratings r ON m.id = r.movie_id
WHERE
    m.country IN ('Germany', 'Italy')
GROUP BY
    m.country
ORDER BY
    total_votes DESC;

-- Answer is Yes

/* Now that you have analysed the movies, genres and ratings tables, let us now analyse another table, the names table. 
Let’s begin by searching for null values in the tables.*/




-- Segment 3:



-- Q18. Which columns in the names table have null values??
/*Hint: You can find null values for individual columns or follow below output format
+---------------+-------------------+---------------------+----------------------+
| name_nulls	|	height_nulls	|date_of_birth_nulls  |known_for_movies_nulls|
+---------------+-------------------+---------------------+----------------------+
|		0		|			123		|	       1234		  |	   12345	    	 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:

SELECT
    COUNT(CASE WHEN name IS NULL THEN 1 END) AS name_nulls,
    COUNT(CASE WHEN height IS NULL THEN 1 END) AS height_nulls,
    COUNT(CASE WHEN date_of_birth IS NULL THEN 1 END) AS date_of_birth_nulls,
    COUNT(CASE WHEN known_for_movies IS NULL THEN 1 END) AS known_for_movies_nulls
FROM
    names;


/* There are no Null value in the column 'name'.
The director is the most important person in a movie crew. 
Let’s find out the top three directors in the top three genres who can be hired by RSVP Movies.*/

-- Q19. Who are the top three directors in the top three genres whose movies have an average rating > 8?
-- (Hint: The top three genres would have the most number of movies with an average rating > 8.)
/* Output format:

+---------------+-------------------+
| director_name	|	movie_count		|
+---------------+-------------------|
|James Mangold	|		4			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

WITH TopGenres AS (
    SELECT
        g.genre,
        COUNT(*) AS movie_count
    FROM
        genre g
    JOIN
        ratings r ON g.movie_id = r.movie_id
    WHERE
        r.avg_rating > 8
    GROUP BY
        g.genre
    ORDER BY
        movie_count DESC
    LIMIT 3
),
TopDirectors AS (
    SELECT
        d.name_id,
        g.genre,
        COUNT(*) AS movie_count
    FROM
        director_mapping d
    JOIN
        genre g ON d.movie_id = g.movie_id
    JOIN
        ratings r ON d.movie_id = r.movie_id
    JOIN
        names n ON d.name_id = n.id
    WHERE
        r.avg_rating > 8
        AND g.genre IN (SELECT genre FROM TopGenres)
    GROUP BY
        d.name_id, g.genre
    ORDER BY
        movie_count DESC
)
SELECT
    n.name AS director_name,
    SUM(td.movie_count) AS movie_count
FROM
    TopDirectors td
JOIN
    names n ON td.name_id = n.id
GROUP BY
    n.name
ORDER BY
    movie_count DESC
LIMIT 3;


/* James Mangold can be hired as the director for RSVP's next project. Do you remeber his movies, 'Logan' and 'The Wolverine'. 
Now, let’s find out the top two actors.*/

-- Q20. Who are the top two actors whose movies have a median rating >= 8?
/* Output format:

+---------------+-------------------+
| actor_name	|	movie_count		|
+-------------------+----------------
|Christain Bale	|		10			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:

SELECT
    n.name AS actor_name,
    COUNT(*) AS movie_count
FROM
    role_mapping rm
JOIN
    ratings r ON rm.movie_id = r.movie_id
JOIN
    names n ON rm.name_id = n.id
WHERE
    r.median_rating >= 8
    AND rm.category = 'actor'
GROUP BY
    n.name
ORDER BY
    movie_count DESC
LIMIT 2;



-- Q21. Which are the top three production houses based on the number of votes received by their movies?
/* Output format:
+------------------+--------------------+---------------------+
|production_company|vote_count			|		prod_comp_rank|
+------------------+--------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:
SELECT     production_company,
           SUM(TOTAL_VOTES)                                  AS vote_count,
           DENSE_RANK() OVER(ORDER BY SUM(TOTAL_VOTES) DESC) AS prod_comp_rank
FROM       MOVIE M
INNER JOIN RATINGS RA
ON         M.ID=RA.MOVIE_ID
GROUP BY   PRODUCTION_COMPANY
LIMIT      3;

/*Yes Marvel Studios rules the movie world.
So, these are the top three production houses based on the number of votes received by the movies they have produced.

Since RSVP Movies is based out of Mumbai, India also wants to woo its local audience. 
RSVP Movies also wants to hire a few Indian actors for its upcoming project to give a regional feel. 
Let’s find who these actors could be.*/

-- Q22. Rank actors with movies released in India based on their average ratings. Which actor is at the top of the list?
-- Note: The actor should have acted in at least five Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actor_name	|	total_votes		|	movie_count		  |	actor_avg_rating 	 |actor_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Yogi Babu	|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

WITH ACTORS
AS
  (
             SELECT     NAME                                                       AS actor_name ,
                        SUM(TOTAL_VOTES)                                           AS total_votes,
                        COUNT(NAME)                                                AS movie_count,
                        ROUND(SUM(AVG_RATING * TOTAL_VOTES) / SUM(TOTAL_VOTES), 2) AS actor_avg_rating
             FROM       NAMES N
             INNER JOIN ROLE_MAPPING RO
             ON         N.ID = RO.NAME_ID
             INNER JOIN MOVIE M
             ON         RO.MOVIE_ID = M.ID
             INNER JOIN RATINGS RA
             ON         M.ID = RA.MOVIE_ID
             WHERE      COUNTRY REGEXP 'india'
              AND        CATEGORY = 'actor'
             GROUP BY   NAME
             HAVING     MOVIE_COUNT >= 5)
  SELECT   *,
           DENSE_RANK() OVER ( ORDER BY ACTOR_AVG_RATING DESC, TOTAL_VOTES DESC) AS actor_rank
  FROM     ACTORS;
  
-- Top actor is Vijay Sethupathi

-- Q23.Find out the top five actresses in Hindi movies released in India based on their average ratings? 
-- Note: The actresses should have acted in at least three Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	actress_avg_rating 	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Tabu		|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
WITH actress_summary AS (
    SELECT     n.NAME AS actress_name,
               SUM(r.total_votes) AS total_votes,
               COUNT(r.movie_id) AS movie_count,
               ROUND(SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes), 2) AS actress_avg_rating
    FROM       movie AS m
    INNER JOIN ratings AS r
        ON m.id = r.movie_id
    INNER JOIN role_mapping AS rm
        ON m.id = rm.movie_id
    INNER JOIN names AS n
        ON rm.name_id = n.id
    WHERE      rm.category = 'ACTRESS'
    AND        m.country = 'INDIA'
    AND        m.languages LIKE '%HINDI%'
    GROUP BY   n.NAME
    HAVING     movie_count >= 3
)
SELECT   *,
         RANK() OVER(ORDER BY actress_avg_rating DESC) AS actress_rank
FROM     actress_summary
LIMIT 5;

/* Taapsee Pannu tops with average rating 7.74. 
Now let us divide all the thriller movies in the following categories and find out their numbers.*/

/* Q24. Consider thriller movies having at least 25,000 votes. Classify them according to their average ratings in
   the following categories:  

			Rating > 8: Superhit
			Rating between 7 and 8: Hit
			Rating between 5 and 7: One-time-watch
			Rating < 5: Flop
	
    Note: Sort the output by average ratings (desc).
--------------------------------------------------------------------------------------------*/
/* Output format:
+---------------+-------------------+
| movie_name	|	movie_category	|
+---------------+-------------------+
|	Get Out		|			Hit		|
|		.		|			.		|
|		.		|			.		|
+---------------+-------------------+*/

-- Type your code below:

WITH thriller_movies
     AS (SELECT DISTINCT title,
                         avg_rating
         FROM   movie AS M
                INNER JOIN ratings AS R
                        ON R.movie_id = M.id
                INNER JOIN genre AS G using(movie_id)
         WHERE  genre LIKE 'THRILLER')
SELECT *,
       CASE
         WHEN avg_rating > 8 THEN 'Superhit movies'
         WHEN avg_rating BETWEEN 7 AND 8 THEN 'Hit movies'
         WHEN avg_rating BETWEEN 5 AND 7 THEN 'One-time-watch movies'
         ELSE 'Flop movies'
       END AS avg_rating_category
FROM   thriller_movies; 



/* Until now, you have analysed various tables of the data set. 
Now, you will perform some tasks that will give you a broader understanding of the data in this segment.*/

-- Segment 4:

-- Q25. What is the genre-wise running total and moving average of the average movie duration? 
-- (Note: You need to show the output table in the question.) 
/* Output format:
+---------------+-------------------+---------------------+----------------------+
| genre			|	avg_duration	|running_total_duration|moving_avg_duration  |
+---------------+-------------------+---------------------+----------------------+
|	comdy		|			145		|	       106.2	  |	   128.42	    	 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:

WITH GENRE
     AS (SELECT GENRE,
                ROUND(AVG(DURATION), 2)                      AS avg_duration,
                SUM(AVG(DURATION))
                  OVER (
                    ORDER BY GENRE ROWS UNBOUNDED PRECEDING) AS
                running_total_duration,
                AVG(AVG(DURATION))
                  OVER (
                    ORDER BY GENRE ROWS UNBOUNDED PRECEDING) AS
                moving_avg_duration
         FROM   MOVIE m
                INNER JOIN GENRE g
						ON m.ID = g.MOVIE_ID
         GROUP  BY GENRE)
SELECT genre,
       avg_duration,
       ROUND(RUNNING_TOTAL_DURATION, 2) AS running_total_duration,
       ROUND(MOVING_AVG_DURATION, 2)    AS moving_avg_duration
FROM   GENRE;
                
-- Round is good to have and not a must have; Same thing applies to sorting


-- Let us find top 5 movies of each year with top 3 genres.

-- Q26. Which are the five highest-grossing movies of each year that belong to the top three genres? 
-- (Note: The top 3 genres would have the most number of movies.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| genre			|	year			|	movie_name		  |worldwide_gross_income|movie_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	comedy		|			2017	|	       indian	  |	   $103244842	     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

-- Top 3 Genres based on most number of movies

WITH TOP_3_GENRE
AS
  (
           SELECT   GENRE
           FROM     GENRE
           GROUP BY GENRE
           ORDER BY COUNT(GENRE) DESC
           LIMIT    3 ),
  TOP_MOVIES
AS
  (
  
			SELECT     genre,
                        year,
                        TITLE                                                                                                                     AS movie_name,
                        CAST(REPLACE(IFNULL(WORLWIDE_GROSS_INCOME,0),'$ ','') AS DECIMAL(10))                                                     AS worldwide_gross_income_$,
                        ROW_NUMBER() OVER (PARTITION BY YEAR ORDER BY CAST(REPLACE(IFNULL(WORLWIDE_GROSS_INCOME,0),'$ ','') AS DECIMAL(10)) DESC) AS movie_rank
             FROM       MOVIE M
             INNER JOIN GENRE G
             ON         M.ID = G.MOVIE_ID
             WHERE      GENRE IN
                        (
                               SELECT *
                               FROM   TOP_3_GENRE) )
  SELECT *
  FROM   TOP_MOVIES
  WHERE  MOVIE_RANK<=5;

-- Finally, let’s find out the names of the top two production houses that have produced the highest number of hits among multilingual movies.
-- Q27.  Which are the top two production houses that have produced the highest number of hits (median rating >= 8) among multilingual movies?
/* Output format:
+-------------------+-------------------+---------------------+
|production_company |movie_count		|		prod_comp_rank|
+-------------------+-------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:

SELECT     production_company,
           COUNT(PRODUCTION_COMPANY)                                  AS movie_count ,
           DENSE_RANK() OVER(ORDER BY COUNT(PRODUCTION_COMPANY) DESC) AS prod_comp_rank
FROM       MOVIE M
INNER JOIN RATINGS RA
ON         M.ID=RA.MOVIE_ID
WHERE      MEDIAN_RATING>=8
AND        LANGUAGES REGEXP ','
GROUP BY   PRODUCTION_COMPANY
LIMIT      2;

-- Multilingual is the important piece in the above question. It was created using POSITION(',' IN languages)>0 logic
-- If there is a comma, that means the movie is of more than one language


-- Q28. Who are the top 3 actresses based on the number of Super Hit movies (Superhit movie: average rating of movie > 8) in 'drama' genre?

-- Note: Consider only superhit movies to calculate the actress average ratings.
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes
-- should act as the tie breaker. If number of votes are same, sort alphabetically by actress name.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	  actress_avg_rating |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Laura Dern	|			1016	|	       1		  |	   9.6000		     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/

-- Type your code below:
SELECT     NAME                                                  AS actress_name,
           SUM(TOTAL_VOTES)                                      AS total_votes,
           COUNT(NAME)                                           AS movie_count,
           ROUND(SUM(AVG_RATING*TOTAL_VOTES)/SUM(TOTAL_VOTES),2) AS actress_avg_rating,
           ROW_NUMBER() OVER (ORDER BY COUNT(NAME) DESC)         AS actress_rank
FROM       GENRE G
INNER JOIN MOVIE M
ON         G.MOVIE_ID=M.ID
INNER JOIN RATINGS RA
USING     (MOVIE_ID)
INNER JOIN ROLE_MAPPING RO
USING      (MOVIE_ID)
INNER JOIN NAMES N
ON         RO.NAME_ID=N.ID
WHERE      AVG_RATING >8
AND        GENRE = 'drama'
AND        CATEGORY = 'actress'
GROUP BY   NAME
LIMIT      3;








/* Q29. Get the following details for top 9 directors (based on number of movies)
Director id
Name
Number of movies
Average inter movie duration in days
Average movie ratings
Total votes
Min rating
Max rating
total movie durations

Format:
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
| director_id	|	director_name	|	number_of_movies  |	avg_inter_movie_days |	avg_rating	| total_votes  | min_rating	| max_rating | total_duration |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
|nm1777967		|	A.L. Vijay		|			5		  |	       177			 |	   5.65	    |	1754	   |	3.7		|	6.9		 |		613		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+

--------------------------------------------------------------------------------------------*/
-- Type you code below:

WITH production_company_summary
     AS (SELECT production_company,
                Count(*) AS movie_count
         FROM   movie AS m
                inner join ratings AS r
                        ON r.movie_id = m.id
         WHERE  median_rating >= 8
                AND production_company IS NOT NULL
                AND Position(',' IN languages) > 0
         GROUP  BY production_company
         ORDER  BY movie_count DESC)
SELECT *,
       Rank()
         over(
           ORDER BY movie_count DESC) AS prod_comp_rank
FROM   production_company_summary
LIMIT 2; 








