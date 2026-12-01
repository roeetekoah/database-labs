CREATE TEMP VIEW grouped_winners AS
SELECT movie.title, movie.vote_average, movie.vote_count
FROM movies_votes AS movie
JOIN (
    SELECT vote_average, max(vote_count) AS max_votes
    FROM movies_votes
    GROUP BY vote_average
) AS winners
  ON movie.vote_average = winners.vote_average
 AND movie.vote_count = winners.max_votes
ORDER BY movie.vote_average DESC;
