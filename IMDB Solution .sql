USE imdb;

/* Now that you have imported the data sets, let’s explore some of the tables. 
 To begin with, it is beneficial to know the shape of the tables and whether any column has null values.
 Further in this segment, you will take a look at 'movies' and 'genre' tables.*/



-- Segment 1:




-- Q1. Find the total number of rows in each table of the schema?
-- Type your code below:


-- show tables;

SELECT 'movie'  AS Table_Name, Count(*) AS No_of_Rows FROM movie
UNION
SELECT 'genre'  AS Table_Name, Count(*) AS No_of_Rows FROM genre
UNION
SELECT 'director_mapping' AS Table_Name, Count(*) AS No_of_Rows FROM director_mapping
UNION
SELECT 'role_mapping' AS Table_Name, Count(*) AS No_of_Rows FROM role_mapping
UNION
SELECT 'names'  AS Table_Name, Count(*) AS No_of_Rows FROM names
UNION
SELECT 'ratings' AS Table_Name, Count(*)  AS No_of_Rows FROM ratings; 

-- RESULT
-- Total rows in movie table: 7997
-- Total rows in genre table: 14662
-- Total rows in director_mapping table : 3867
-- Total rows in role_mapping table: 15615
-- Total rows in names table: 25735
-- Total rows in ratings table: 7997

-- Q2. Which columns in the movie table have null values?
-- Type your code below:

SELECT 
	SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END ) AS id_null_count,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END ) AS title_null_count,
    SUM(CASE WHEN year IS NULL THEN 1 ELSE 0 END ) AS year_null_count,
    SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END ) AS date_published_null_count,
    SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END ) AS duration_null_count,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END ) AS country_null_count,
    SUM(CASE WHEN worlwide_gross_income IS NULL THEN 1 ELSE 0 END ) AS worlwide_gross_income_null_count,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END ) AS languages_null_count,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END ) AS production_company_null_count
FROM movie;

-- Columns 'country','worlwide_gross_income','languages','production_company' have null values.

-- Now as you can see four columns of the movie table has null values. Let's look at the at the movies released each year. 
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


-- Year wise number of movies released

SELECT 
    Year, COUNT(id) AS number_of_movies
FROM
    movie
GROUP BY YEAR;

-- month wise movie releases across years
SELECT 
    MONTH(date_published) AS month_num,
    COUNT(id) AS number_of_movies
FROM
    movie
GROUP BY month_num
ORDER BY month_num;

-- Highest number of movies released in the year 2017 (3052 movies)
-- Highest number of movies were released in the month of March (824 movies)

/*The highest number of movies is produced in the month of March.
So, now that you have understood the month-wise trend of movies, let’s take a look at the other details in the movies table. 
We know USA and India produces huge number of movies each year. Lets find the number of movies produced by USA or India for the last year.*/
  
-- Q4. How many movies were produced in the USA or India in the year 2019??
-- Type your code below:

SELECT 
    COUNT(id) AS No_of_Movies_Produced
FROM
    movie
WHERE
		year = '2019'
        AND (country LIKE '%India%'
        OR country LIKE '%USA%');
        
-- 1059 movies were produced in the USA or India in the year 2019

/* USA and India produced more than a thousand movies(you know the exact number!) in the year 2019.
Exploring table Genre would be fun!! 
Let’s find out the different genres in the dataset.*/

-- Q5. Find the unique list of the genres present in the data set?
-- Type your code below:

SELECT DISTINCT genre AS GENRE_CATEGORY 
FROM genre;

-- Movies belong to 13 genres in the datasets - Drame, Fantasy, Triller, Comedy, Horror, Family, Romance, Adventure,Action, Sci-Fi, Crime, Mystery, Others.

/* So, RSVP Movies plans to make a movie of one of these genres.
Now, wouldn’t you want to know which genre had the highest number of movies produced in the last year?
Combining both the movie and genres table can give more interesting insights. */

-- Q6.Which genre had the highest number of movies produced overall?
-- Type your code below:

SELECT g.Genre , count(m.id) AS No_of_Movies
FROM movie m
INNER JOIN genre g
ON m.id = g.movie_id
GROUP BY g.Genre
ORDER BY No_of_Movies DESC
LIMIT 1 ;

-- 4285 movies listed under Drama genre and are the highest among all genres.

/* So, based on the insight that you just drew, RSVP Movies should focus on the ‘Drama’ genre. 
But wait, it is too early to decide. A movie can belong to two or more genres. 
So, let’s find out the count of movies that belong to only one genre.*/

-- Q7. How many movies belong to only one genre?
-- Type your code below:

SELECT Count(movie_id) AS Movies_with_One_Genre
FROM   genre
WHERE  movie_id IN (SELECT movie_id
                    FROM   genre
                    GROUP  BY movie_id
                    HAVING Count(genre) = 1);

-- 3289 movies have only one genre associated with them.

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

SELECT 
    genre, ROUND(AVG(duration),2) AS avg_duration
FROM
    movie m
        INNER JOIN
    genre g ON m.id = g.movie_id
GROUP BY genre
ORDER BY avg_duration desc;

-- Action genre has the highest duration of 112.88 seconds followed by romance(109.53), crime(107.05) and Drama (106.77) genres.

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

WITH genre_ranks AS (

SELECT 
	genre,
	count(movie_id) as movie_count,
    RANK() OVER (ORDER BY count(movie_id) DESC) AS genre_rank
FROM genre
GROUP BY genre)
SELECT * FROM genre_ranks WHERE genre = 'Thriller';

-- Thriller movies have rank 3 with 1484 movies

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

SELECT 
    MIN(avg_rating) AS min_avg_rating,
    MAX(avg_rating) AS max_avg_rating,
    MIN(total_votes) AS min_total_votes,
    MAX(total_votes) AS max_total_votes,
    MIN(median_rating) AS min_median_rating,
    MAX(median_rating) AS max_median_rating
FROM
    ratings;    
     

/* So, the minimum and maximum values in each column of the ratings table are in the expected range. 
This implies there are no outliers in the table. 
Now, let’s find out the top 10 movies based on average rating.*/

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
-- It's ok if RANK() or DENSE_RANK() is used too

WITH MOVIE_RANK as
(
SELECT
	title, avg_rating,
    DENSE_RANK() over(ORDER BY avg_rating DESC) AS movie_rank
FROM
	movie m
		INNER JOIN
    ratings r
		ON m.id=r.movie_id
)
SELECT * FROM MOVIE_RANK
WHERE movie_rank <=10;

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
    median_rating, COUNT(movie_id) AS movie_count
FROM
    ratings
GROUP BY median_rating
ORDER BY movie_count DESC;

-- There are 2257 movies with median rating 7.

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

WITH ProdCompanyRank as (
SELECT production_company,
		COUNT(movie_id) as movie_count,
        RANK() over(ORDER BY COUNT(movie_id) DESC) as prod_company_rank
FROM movie m
	 INNER JOIN
     ratings r
ON m.id=r.movie_id
WHERE avg_rating >8 AND
	  production_company IS NOT NULL
GROUP BY production_company
)
select * 
FROM ProdCompanyRank
WHERE prod_company_rank =1;

-- Dream Warrior Pictures and National Theatre Live production houses have produced the most number of hit movies (average rating > 8)
-- They have rank as 1 and movie count as 3 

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
    g.genre, COUNT(m.id) AS movie_count
FROM
    genre g
        INNER JOIN
    movie m ON g.movie_id = m.id
        INNER JOIN
    ratings r ON r.movie_id = m.id
WHERE
    MONTH(m.date_published) = 3
        AND m.year = 2017
        AND m.country LIKE '%USA%'
        AND r.total_votes > 1000
GROUP BY g.genre
ORDER BY movie_count DESC;

-- 24 Drama movies were released in March 2017 in the USA and had more than 1,000 votes
-- Top 3 genres are drama, comedy and action during March 2017 in the USA and had more than 1,000 votes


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
    title,
    MAX(avg_rating) AS avg_rating,
    GROUP_CONCAT(genre
        SEPARATOR ', ') AS genre
FROM
    movie m
        INNER JOIN
    genre g ON m.id = g.movie_id
        INNER JOIN
    ratings r ON r.movie_id = m.id
WHERE
    title LIKE 'The%' AND avg_rating > 8
GROUP BY title
ORDER BY avg_rating DESC;

-- There are 8 movies which begin with "The" in their title.
-- Out of the list The Brighton Miracle has highest average rating of 9.5 and it's from Drama
-- Majority of the movies in the list belong to Drama genre.

-- You should also try your hand at median rating and check whether the ‘median rating’ column gives any significant insights.


-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?
-- Type your code below:


SELECT 
    median_rating, COUNT(id) AS movie_count
FROM
    movie m
        INNER JOIN
    ratings r ON m.id = r.movie_id
WHERE
    date_published BETWEEN '2018-04-01' AND '2019-04-01'
        AND median_rating = 8
GROUP BY median_rating;

-- 361 movies have released between 1 April 2018 and 1 April 2019 which has a median rating of 8

-- Once again, try to solve the problem given below.
-- Q17. Do German movies get more votes than Italian movies? 
-- Hint: Here you have to find the total number of votes for both German and Italian movies.
-- Type your code below:

WITH german_votes_summary AS (
    SELECT 'Languages' AS Votes_Count_Based_On, SUM(total_votes) AS German_votes
    FROM movie m
    INNER JOIN ratings r ON m.id = r.movie_id
    WHERE languages LIKE '%German%'
),
italian_votes_summary AS (
    SELECT 'Languages' AS Votes_Count_Based_On, SUM(total_votes) AS Italian_votes
    FROM movie m
    INNER JOIN ratings r ON m.id = r.movie_id
    WHERE languages LIKE '%Italian%'
)
SELECT 
    *,
    CASE
        WHEN German_votes > Italian_votes THEN 'Yes'
        ELSE 'No'
    END AS 'German movies get more votes than Italian movies?'
FROM
    german_votes_summary
        INNER JOIN
    italian_votes_summary USING (Votes_Count_Based_On); 

-- German movies received more votes than Italian movies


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
		SUM(CASE WHEN 'name' IS NULL THEN 1 ELSE 0 END) AS name_nulls, 
		SUM(CASE WHEN height IS NULL THEN 1 ELSE 0 END) AS height_nulls,
		SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS date_of_birth_nulls,
		SUM(CASE WHEN known_for_movies IS NULL THEN 1 ELSE 0 END) AS known_for_movies_nulls
		
FROM names;

-- 'name' column has no NULL value
-- Height(17335), date_of_birth(13431), known_for_movies(15226) columns contain NULLS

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


WITH top_3_genres as (
SELECT 
    g.genre
FROM
    genre g
        INNER JOIN
    ratings r ON g.movie_id = r.movie_id
WHERE
    avg_rating > 8
GROUP BY g.genre
ORDER BY COUNT(g.movie_id) DESC
LIMIT 3
)
SELECT 
    n.name AS director_name, COUNT(m.id) AS movie_count
FROM
    movie m
        INNER JOIN
    director_mapping dm ON m.id = dm.movie_id
        INNER JOIN
    names n ON dm.name_id = n.id
        INNER JOIN
    ratings r ON m.id = r.movie_id
        INNER JOIN
    genre g ON m.id = g.movie_id
        INNER JOIN
    top_3_genres t3 ON g.genre = t3.genre
WHERE
    r.avg_rating > 8
GROUP BY n.name
ORDER BY COUNT(m.id) DESC
LIMIT 3;

-- James Mangold , Anthony Russo and Joe Russo are top three directors in the top three genres whose movies have an average rating > 8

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
    n.name AS actor_name, COUNT(m.id) AS movie_count
FROM
    movie m
        INNER JOIN
    role_mapping rm ON m.id = rm.movie_id
        INNER JOIN
    names n ON rm.name_id = n.id
        INNER JOIN
    ratings r ON r.movie_id = m.id
WHERE
    r.median_rating >= 8
        AND rm.category = 'actor'
GROUP BY n.name
ORDER BY COUNT(m.id) DESC
LIMIT 2;

-- Top 2 actors are Mammootty and Mohanlal with movie counts 8 and 5 respectively.

/* Have you find your favourite actor 'Mohanlal' in the list. If no, please check your code again. 
RSVP Movies plans to partner with other global production houses. 
Let’s find out the top three production houses in the world.*/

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

WITH RankingBasedOnVote AS(
SELECT production_company,
		SUM(total_votes) AS vote_count,
        RANK() OVER(ORDER BY SUM(total_votes) DESC) AS prod_comp_rank
FROM movie m
	INNER JOIN ratings r
on m.id=r.movie_id
GROUP BY production_company
)
SELECT 
    *
FROM
    RankingBasedOnVote
WHERE
    prod_comp_rank < 4;

-- Top three production houses based on the number of votes received by their movies are Marvel Studios, Twentieth Century Fox and Warner Bros.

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
WITH top_actor AS (
SELECT 
    n.name AS actor_name,
    SUM(total_votes) AS total_votes,
    COUNT(DISTINCT m.id) AS movie_count,
    ROUND(SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes),
            2) AS actor_avg_rating
FROM
    movie m
        JOIN
    role_mapping rm ON m.id = rm.movie_id
        JOIN
    names n ON rm.name_id = n.id
        JOIN
    ratings r ON m.id = r.movie_id
WHERE
    m.country LIKE '%India%'
        AND rm.category = 'actor'
GROUP BY n.name
HAVING movie_count >= 5
)
SELECT *, 
       RANK() OVER (ORDER BY actor_avg_rating DESC) AS actor_rank
FROM top_actor;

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

WITH actress_rating AS(
SELECT 
    n.name AS actress_name,
    SUM(total_votes) AS total_votes,
    COUNT(m.id) AS movie_count,
    ROUND(SUM(avg_rating * total_votes) / SUM(total_votes),2) AS actress_avg_rating
FROM
    movie m
        INNER JOIN
    ratings r ON m.id = r.movie_id
        INNER JOIN
    role_mapping rm USING (movie_id)
        INNER JOIN
    names n ON rm.name_id = n.id
WHERE
    category = 'actress'
        AND m.country LIKE '%INDIA%'
        AND m.languages LIKE '%HINDI%'
GROUP BY n.name
HAVING movie_count >= 3
ORDER BY actress_avg_rating DESC
)
SELECT *,
RANK() OVER(ORDER BY actress_avg_rating DESC) AS actress_rank
FROM actress_rating
LIMIT 5;

-- Top five actresses in Hindi movies released in India based on their average ratings are Taapsee Pannu, Kriti Sanon, Divya Dutta, Shraddha Kapoor, Kriti Kharbanda

/* Taapsee Pannu tops with average rating 7.74. 
Now let us divide all the thriller movies in the following categories and find out their numbers.*/


/* Q24. Select thriller movies as per avg rating and classify them in the following category: 

			Rating > 8: Superhit movies
			Rating between 7 and 8: Hit movies
			Rating between 5 and 7: One-time-watch movies
			Rating < 5: Flop movies
--------------------------------------------------------------------------------------------*/
-- Type your code below:

WITH thriller_movies as (
SELECT 
    title,
    CASE
        WHEN avg_rating > 8 THEN 'Superhit movies'
        WHEN avg_rating BETWEEN 7 AND 8 THEN 'Hit movies'
        WHEN avg_rating BETWEEN 5 AND 7 THEN 'One-time-watch movies'
        WHEN avg_rating < 5 THEN 'Flop movies'
    END AS Category
FROM
    movie m
        JOIN
    genre g ON m.id = g.movie_id
        JOIN
    ratings r ON m.id = r.movie_id
WHERE
    g.genre = 'Thriller')

SELECT 
    Category, COUNT(title) AS 'No of Thriller Movies'
FROM
    thriller_movies
GROUP BY category
ORDER BY COUNT(title) DESC;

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

SELECT g.genre , round(avg(m.duration),2) as avg_duration,
	SUM(round(avg(m.duration),2)) over (order by g.genre rows unbounded preceding) as running_total_duration,
    AVG(round(avg(m.duration),2)) over (order by g.genre rows unbounded preceding) as moving_avg_duration
FROM movie m
INNER JOIN genre g
ON m.id = g.movie_id
GROUP BY g.genre
ORDER BY g.genre;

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
WITH top_gengre AS (
		SELECT genre,
        COUNT(m.id) as movie_count,
		RANK() OVER(ORDER BY COUNT(m.id) DESC) as genre_rank
FROM movie m
		INNER JOIN genre g
			ON m.id=g.movie_id
GROUP BY genre
LIMIT 3),
-- dollar conversion 
grossamount AS(
SELECT id,
		worlwide_gross_income,
		CASE WHEN worlwide_gross_income like '%$%' then CAST(replace(worlwide_gross_income,'$ ','') AS decimal(10))
			 WHEN worlwide_gross_income like '%INR%' then CAST(ROUND(replace(worlwide_gross_income,'INR ','')/82,0) AS decimal(10))
             WHEN worlwide_gross_income is null then 0
		END AS worlwide_gross_income_updated
FROM movie
order by worlwide_gross_income_updated DESC
),
top_movie AS(
		SELECT genre,
			year,
            title as movie_name,
             m.worlwide_gross_income,         
            DENSE_RANK() OVER(PARTITION BY year ORDER BY gm.worlwide_gross_income_updated DESC) as movie_rank
		FROM movie m
		INNER JOIN genre g
			ON m.id=g.movie_id
		INNER JOIN top_gengre
			USING (genre)
		INNER JOIN grossamount gm
			on m.id=gm.id
-- 	GROUP BY genre
 --	ORDER BY year,genre
)
SELECt * FROM top_movie
WHERE movie_rank <=5;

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
WITH production_company_rank AS (
	SELECT production_company,
			COUNT(id) as movie_count
	FROM movie m INNER JOIN ratings r
		ON m.id=r.movie_id
	WHERE  production_company IS NOT NULL AND
			median_rating >=8 AND
			POSITION(',' IN languages) >0
	GROUP BY production_company
    ORDER BY movie_count DESC
)
SELECT *,
		DENSE_RANK() OVER(ORDER BY movie_count DESC) AS prod_comp_rank
        FROM production_company_rank
        LIMIT 2;

-- Star Cinema and Twentieth Century Fox are the top two production houses that have produced the highest number of hits among multilingual movies.
-- Star Cinema has producted 7 and Twentieth Century Fox has producted 4 hit multilingual movies.

-- Multilingual is the important piece in the above question. It was created using POSITION(',' IN languages)>0 logic
-- If there is a comma, that means the movie is of more than one language

-- Q28. Who are the top 3 actresses based on number of Super Hit movies (average rating >8) in drama genre?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |actress_avg_rating	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Laura Dern	|			1016	|	       1		  |	   9.60			     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
WITH actress_ranking AS (
SELECT name AS actress_name,
		SUM(total_votes) AS total_votes,
        COUNT(r.movie_id) AS movie_count,
        ROUND(SUM(avg_rating*total_votes)/SUM(total_votes),2) AS actress_avg_rating
FROM names n INNER JOIN role_mapping rm
		ON n.id=rm.name_id
        INNER JOIN movie m
        ON rm.movie_id=m.id
        INNER JOIN genre g
        USING (movie_id)
        INNER JOIN ratings r
        using (movie_id)
WHERE rm.category='ACTRESS' AND
		r.avg_rating >8 AND
        genre = 'DRAMA'
GROUP BY actress_name
)
SELECT *,
		RANK() OVER(ORDER BY movie_count DESC) AS actress_rank
        FROM actress_ranking
        LIMIT 3;
	
-- Top 3 actresses based on number of Super Hit movies are Parvathy Thiruvothu, Susan Brown and Amanda Lawrence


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


WITH diff_days_between_movies AS (
    SELECT 
        n.id AS director_id,
        DATEDIFF(m.date_published, LAG(m.date_published, 1) OVER (PARTITION BY n.id ORDER BY m.date_published)) AS diff_days
    FROM movie m
    INNER JOIN director_mapping dm ON m.id = dm.movie_id
    INNER JOIN names n ON n.id = dm.name_id
),
avg_inter_in_days AS (
    SELECT 
        director_id, 
        ROUND(AVG(diff_days), 0) AS avg_inter_movie_days
    FROM diff_days_between_movies
    GROUP BY director_id
),
final_output_table AS (
    SELECT 
        dm.name_id AS director_id, 
        n.name AS director_name,
        COUNT(m.id) AS number_of_movies,      
        ROUND(avg_inter_movie_days) AS avg_inter_movie_days,
        ROUND(SUM(avg_rating * total_votes) / SUM(total_votes), 2) AS avg_rating,
        SUM(total_votes) AS total_votes,
        MIN(avg_rating) AS min_rating,
        MAX(avg_rating) AS max_rating,
        SUM(duration) AS total_duration
    FROM movie m
    INNER JOIN director_mapping dm ON m.id = dm.movie_id
    INNER JOIN names n ON n.id = dm.name_id
    INNER JOIN ratings r ON r.movie_id = m.id
    JOIN avg_inter_in_days AS a ON a.director_id = dm.name_id
    GROUP BY dm.name_id, n.name
    ORDER BY COUNT(m.id) DESC
)
SELECT * 
FROM final_output_table
LIMIT 9;


-- END -- 



