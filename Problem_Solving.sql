-- Advance SQL Project -- Spotify Dataset

-- create table
DROP TABLE IF EXISTS spotify;

CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

-- EDA --

SELECT COUNT(*) FROM spotify ;
-- 
-- 
SELECT COUNT(DISTINCT artist) FROM spotify ;

SELECT COUNT(DISTINCT album) FROM spotify ;

SELECT COUNT(DISTINCT album_type) FROM spotify ;
-- 
-- 
SELECT MAX(duration_min) FROM spotify ;

SELECT MIN(duration_min) FROM spotify ;

SELECT * FROM spotify 
WHERE duration_min = 0 ;

DELETE FROM spotify 
WHERE duration_min = 0 ;

SELECT * FROM spotify 
WHERE duration_min = 0 ;
-- 
-- 
SELECT DISTINCT channel FROM spotify ;

SELECT COUNT(DISTINCT channel) FROM spotify ;
-- 
-- 

-- -------------------------------------------
-- Data Analysis  - Section 1 --
-- -------------------------------------------

-- 1.Retrieve the names of all tracks that have more than 1 billion streams.

SELECT 
	track,
	album,
	stream
FROM spotify
WHERE stream >= 1000000000;


-- 2.List all albums along with their respective artists.


SELECT
	DISTINCT album, artist
FROM spotify ;


-- 3.Get the total number of comments for tracks where licensed = TRUE.


SELECT 
	 SUM(comments) AS total_comments
FROM spotify 
WHERE licensed = true ;

-- 4.Find all tracks that belong to the album type single.

SELECT DISTINCT track, album_type 
FROM spotify 
WHERE album_type = 'single' ;


-- 5.Count the total number of tracks by each artist.

SELECT 
	artist, 
	COUNT(*) AS total_songs
FROM spotify
GROUP BY artist
ORDER BY total_songs DESC;

-- -------------------------------------------
-- Intermediate Level Questions ---
-- -------------------------------------------

-- 6.Calculate the average danceability of tracks in each album.

SELECT  
	album,
	AVG(danceability) AS avg_danceability
FROM spotify 
GROUP BY 1
ORDER BY 2 DESC;


-- 7.Find the top 5 tracks with the highest energy values.

SELECT 
	track,
	MAX(energy) AS energy_levels
FROM spotify
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

-- 8.List all tracks along with their views and likes where official_video = TRUE.

SELECT
	track,
	SUM(views) AS total_views,
	SUM(likes) AS total_like
FROM spotify
WHERE official_video = true
GROUP BY 1 
ORDER BY 2 DESC;

-- 9.For each album, calculate the total views of all associated tracks.

SELECT
	album,
	SUM(VIEWS) AS total_views
FROM spotify
GROUP BY 1
ORDER BY 2 DESC;

-- 10.Retrieve the track names that have been streamed on Spotify more than YouTube.

SELECT *
FROM (
    SELECT
        track,

        COALESCE(
            SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END),
            0
        ) AS streamed_on_youtube,

        COALESCE(
            SUM(CASE WHEN most_played_on = 'Spotify' THEN stream END),
            0
        ) AS streamed_on_spotify

    FROM spotify
    GROUP BY track
) AS tl
WHERE streamed_on_spotify > streamed_on_youtube
  AND streamed_on_youtube != 0;

-- -------------------------------------------
-- Advanced Level ---
-- -------------------------------------------

-- 11.Find the top 3 most-viewed tracks for each artist using window functions.

WITH artist_rank
AS
(SELECT
	artist,
	track,
	SUM(views) AS total_views,
	DENSE_RANK() OVER(PARTITION BY artist ORDER BY SUM(views) DESC) AS ranks
FROM spotify
GROUP BY 1, 2
ORDER BY 1,3 DESC
)

SELECT * FROM artist_rank
WHERE ranks <= 3 ;


-- 12.Write a query to find tracks where the liveness score is above the average.

SELECT 
	track,
	liveness
FROM spotify
WHERE LIVENESS < (SELECT
	AVG(liveness)
FROM spotify) ;

-- 13.Use a WITH clause to calculate the difference between the highest and lowest 
-- energy values for tracks in each album.

WITH CTE_energy
AS
(SELECT
	album,
	MAX(energy) AS highest,
	MIN(energy) AS lowest
FROM spotify 
GROUP BY 1)

SELECT *, 
	(highest - lowest) AS diff
FROM CTE_energy 
ORDER BY diff DESC;

-- 14.Find tracks where the energy-to-liveness ratio is greater than 1.2.

SELECT
    track,
    artist,
    energy / NULLIF(liveness, 0) AS energy_liveness_ratio
FROM spotify
WHERE energy / NULLIF(liveness, 0) > 1.2;

-- 15.Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.

SELECT
    track,
    views,
    likes,
    SUM(likes) OVER (ORDER BY views DESC) AS cumulative_likes
FROM spotify
ORDER BY views DESC;

-- END --




