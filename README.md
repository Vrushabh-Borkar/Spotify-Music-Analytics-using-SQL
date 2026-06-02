## Spotify Music Analytics and Advanced SQL Reporting Project (PostgreySQL)

## Overview

The Spotify Music Analytics Project is an SQL-based data analysis project focused on extracting meaningful insights from a large-scale music streaming dataset. The project leverages SQL to analyze artist performance, track popularity, album metrics, audience engagement, and streaming trends across multiple platforms.

The dataset consists of over 20,000 music records containing information related to artists, albums, tracks, views, streams, likes, comments, audio features, and platform-specific performance indicators.

The primary objective of this project was to demonstrate how SQL can be used not only for querying data but also for performing business-oriented analytics, trend analysis, ranking, and performance measurement.

## Project Objectives

The key objectives of this project are:

• Analyze music streaming performance across artists and tracks.
• Identify top-performing songs and albums.
• Evaluate audience engagement through views, likes, comments, and streams.
• Compare platform-specific streaming behavior.
• Apply advanced SQL techniques for analytical reporting.
• Build practical experience in handling real-world datasets using SQL.

## Data Preparation & Cleaning

Before performing analysis, several data validation and cleaning steps were carried out:

**Data Validation Activities**

• Verified total row count.
• Identified distinct artists and albums.
• Examined album categories.
• Checked track duration consistency.
• Removed records with invalid durations.
• Validated platform-related attributes.
• Reviewed channel-level information.

**Data Quality Checks**

• Missing duration values identified.
• Invalid records removed.
• Data types verified for numerical and categorical fields.
• Duplicate analysis performed where necessary.

```sql
-- create table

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

SELECT * FROM spotify ;
```
## Project Steps

### 1. Data Exploration
Before diving into SQL, it’s important to understand the dataset thoroughly. The dataset contains attributes such as:
- `Artist`: The performer of the track.
- `Track`: The name of the song.
- `Album`: The album to which the track belongs.
- `Album_type`: The type of album (e.g., single or album).
- Various metrics such as `danceability`, `energy`, `loudness`, `tempo`, and more.

### 4. Querying the Data
After the data is inserted, various SQL queries can be written to explore and analyze the data. Queries are categorized into **easy**, **medium**, and **advanced** levels to help progressively develop SQL proficiency.

#### Easy Queries
- Simple data retrieval, filtering, and basic aggregations.
  
#### Medium Queries
- More complex queries involving grouping, aggregation functions, and joins.
  
#### Advanced Queries
- Nested subqueries, window functions, CTEs, and performance optimization.

### 5. Query Optimization
In advanced stages, the focus shifts to improving query performance. Some optimization strategies include:
- **Indexing**: Adding indexes on frequently queried columns.
- **Query Execution Plan**: Using `EXPLAIN ANALYZE` to review and refine query performance.
  
---

## 15 Practice Questions

### Easy Level
1. Retrieve the names of all tracks that have more than 1 billion streams.
```sql
SELECT 
	track,
	album,
	stream
FROM spotify
WHERE stream >= 1000000000;
```
2. List all albums along with their respective artists.
```sql
SELECT
	DISTINCT album, artist
FROM spotify ;
```
3. Get the total number of comments for tracks where `licensed = TRUE`.
```sql
SELECT 
	 SUM(comments) AS total_comments
FROM spotify 
WHERE licensed = true ;
```
4. Find all tracks that belong to the album type `single`.
```sql
SELECT DISTINCT track, album_type 
FROM spotify 
WHERE album_type = 'single' ;
```
5. Count the total number of tracks by each artist.
```sql
SELECT 
	artist, 
	COUNT(*) AS total_songs
FROM spotify
GROUP BY artist
ORDER BY total_songs DESC;
```
### Medium Level

6. Calculate the average danceability of tracks in each album.
```sql
SELECT  
	album,
	AVG(danceability) AS avg_danceability
FROM spotify 
GROUP BY 1
ORDER BY 2 DESC;
```
7. Find the top 5 tracks with the highest energy values.
```sql
SELECT 
	track,
	MAX(energy) AS energy_levels
FROM spotify
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;
```
8. List all tracks along with their views and likes where `official_video = TRUE`.
```sql
SELECT
	track,
	SUM(views) AS total_views,
	SUM(likes) AS total_like
FROM spotify
WHERE official_video = true
GROUP BY 1 
ORDER BY 2 DESC;
```
9. For each album, calculate the total views of all associated tracks.
```sql
SELECT
	album,
	SUM(VIEWS) AS total_views
FROM spotify
GROUP BY 1
ORDER BY 2 DESC;
```
10. Retrieve the track names that have been streamed on Spotify more than YouTube.
```sql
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
```
### Advanced Level
11. Find the top 3 most-viewed tracks for each artist using window functions.
```sql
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
```
12. Write a query to find tracks where the liveness score is above the average.
```sql
SELECT 
	track,
	liveness
FROM spotify
WHERE LIVENESS < (SELECT
	AVG(liveness)
FROM spotify) ;
```
13. **Use a `WITH` clause to calculate the difference between the highest and lowest energy values for tracks in each album.**
```sql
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
```   
14. Find tracks where the energy-to-liveness ratio is greater than 1.2.
```sql
SELECT
    track,
    artist,
    energy / NULLIF(liveness, 0) AS energy_liveness_ratio
FROM spotify
WHERE energy / NULLIF(liveness, 0) > 1.2;
```
15. Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.
```sql
SELECT
    track,
    views,
    likes,
    SUM(likes) OVER (ORDER BY views DESC) AS cumulative_likes
FROM spotify
ORDER BY views DESC;
```



## Key Insights Generated

The analysis provided insights into:

**Artist Performance**
• Most productive artists
• Highest viewed tracks
• Top streaming performers

**Album Analysis**
• Most viewed albums
• Album-level engagement
• Energy distribution across albums

**Audience Engagement**
• Likes and comments analysis
• Official video performance
• Licensed content engagement

**Streaming Trends**
• Billion-stream tracks
• Spotify vs YouTube consumption patterns
• Platform-specific listening behavior

**Audio Feature Analysis**
• Danceability trends
• Energy levels
• Liveness comparisons
• Energy-to-liveness relationships

## How to Run the Project
1. Install PostgreSQL and pgAdmin (if not already installed).
2. Set up the database schema and tables using the provided normalization structure.
3. Insert the sample data into the respective tables.
4. Execute SQL queries to solve the listed problems.
5. Explore query optimization techniques for large datasets.

---

## Next Steps
- **Visualize the Data**: Use a data visualization tool like **Tableau** or **Power BI** to create dashboards based on the query results.
- **Expand Dataset**: Add more rows to the dataset for broader analysis and scalability testing.
- **Advanced Querying**: Dive deeper into query optimization and explore the performance of SQL queries on larger datasets.


## Conclusion

The Spotify Music Analytics Project demonstrates how SQL can be used to analyze streaming data, evaluate artist and album performance, and generate meaningful business insights from large datasets.

By combining exploratory analysis, intermediate reporting, and advanced SQL techniques, the project highlights practical data analytics skills applicable to real-world business intelligence and decision-making scenarios.
