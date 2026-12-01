CREATE TEMP VIEW correlated_winners AS
SELECT movie.title, movie.vote_average, movie.vote_count
FROM movies_votes AS movie
WHERE movie.vote_count = (
    SELECT max(peer.vote_count)
    FROM movies_votes AS peer
    WHERE peer.vote_average = movie.vote_average
)
ORDER BY movie.vote_average DESC;
