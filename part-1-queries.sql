-- part-1-queries.sql
-- Write your SQL query below each prompt.
--
-- Setup: run the seed file first to create music_db.
--   Mac:     psql -f part-1-setup.sql
--   Windows: sudo -u postgres psql -f part-1-setup.sql
--
-- Then connect to the database:
--   Mac:     psql music_db
--   Windows: sudo -u postgres psql music_db
--
-- You can also open this file in TablePlus and run queries from there.

-- ============================================================
-- Part 1: SELECT — Basic Reads
-- ============================================================

-- 1. Select all columns from all artists.
SELECT * FROM artists;


-- 2. Select only the title and release_year from all albums.

SELECT title, release_year FROM albums;

-- 3. Select all columns from all albums, ordered by release_year from newest to oldest.

SELECT * FROM albums ORDER BY release_year DESC;

-- ============================================================
-- Part 2: WHERE — Filtering Data
-- ============================================================

-- 4. Select all albums released after 2015.
SELECT * FROM albums WHERE release_year > 2015;


-- 5. Select all artists from 'USA'.

SELECT * FROM artists WHERE country = 'USA';

-- ============================================================
-- Part 3: INSERT, UPDATE, DELETE — Modifying Data
-- ============================================================

-- 6. Insert a new artist with name 'Beyoncé' and country 'USA'.
INSERT INTO artists (name, country) VALUES ('Beyoncé', 'USA');


-- 7. Update the title of the album with album_id = 9 to
--    'El Último Tour Del Mundo (Deluxe)'.

UPDATE albums SET title = 'El Último Tour Del Mundo (Deluxe)' WHERE album_id = 9;

-- 8. Delete the genre with genre_id = 6.

DELETE FROM genres WHERE genre_id = 6;

-- ============================================================
-- Part 4: Aggregates — COUNT, GROUP BY, HAVING
-- ============================================================

-- 9. Count the total number of albums in the table.
--    Name the result column total_albums.
SELECT COUNT(*) AS total_albums FROM albums;


-- 10. Count how many albums each artist has released.
--     Show artist_id and the count. Name the count column album_count.

SELECT artist_id, COUNT(*) AS album_count FROM albums GROUP BY artist_id;

-- 11. Show only the artist_id values for artists who have released
--     more than 2 albums. Include the album count.
--     Name the count column album_count.
SELECT artist_id, COUNT(*) AS album_count
FROM albums
GROUP BY artist_id
HAVING COUNT(*) > 2;

-- 12. Find the average number of albums per artist across ALL artists
--     (including artists who have released zero albums).
--     Round to 2 decimal places. Name the column avg_albums_per_artist.
--
--     Hint: you will need a subquery. Wrap your GROUP BY query as a
--     derived table and call AVG() on the count column.
SELECT ROUND(AVG(album_count), 2) AS avg_albums_per_artist
FROM (
  SELECT a.artist_id, COUNT(al.album_id) AS album_count
  FROM artists a
  LEFT JOIN albums al ON a.artist_id = al.artist_id
  GROUP BY a.artist_id
) AS counts;

-- ============================================================
-- Part 5: JOIN Queries
-- ============================================================

-- 13. Show each album's title and its artist's name.
--     Only include albums that have a matching artist (use INNER JOIN).
--     Show title and name.
SELECT al.title, ar.name
FROM albums al
INNER JOIN artists ar ON al.artist_id = ar.artist_id;


-- 14. Show all artists and their album count, including artists who have
--     released zero albums (use LEFT JOIN).
--     Show name and album_count. Order by album_count descending.
SELECT ar.name, COUNT(al.album_id) AS album_count
FROM artists ar
LEFT JOIN albums al ON ar.artist_id = al.artist_id
GROUP BY ar.name
ORDER BY album_count DESC;

-- 15. Show the name of every genre associated with the album titled
--     'good kid, m.A.A.d city'.
--     Show only the genre name column.
SELECT g.name
FROM genres g
INNER JOIN album_genres ag ON g.genre_id = ag.genre_id
INNER JOIN albums al ON ag.album_id = al.album_id
WHERE al.title = 'good kid, m.A.A.d city';

-- 16. Show the title and artist name of every album in the 'reggaeton' genre.
--     Show title and name.
SELECT al.title, ar.name
FROM albums al
INNER JOIN artists ar ON al.artist_id = ar.artist_id
INNER JOIN album_genres ag ON al.album_id = ag.album_id
INNER JOIN genres g ON ag.genre_id = g.genre_id
WHERE g.name = 'reggaeton';

-- 17. Show each genre name and how many albums use it.
--     Name the count column album_count.
--     Order by album_count from highest to lowest.
SELECT g.name, COUNT(ag.album_id) AS album_count
FROM genres g
INNER JOIN album_genres ag ON g.genre_id = ag.genre_id
GROUP BY g.name
ORDER BY album_count DESC;

-- 18. Show the title of every album that has no genres.
--     Hint: use a LEFT JOIN on album_genres and filter for NULL.
SELECT al.title
FROM albums al
LEFT JOIN album_genres ag ON al.album_id = ag.album_id
WHERE ag.album_id IS NULL;