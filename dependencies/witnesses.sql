CREATE TEMP VIEW conflicts AS
SELECT DISTINCT entry.name, entry.author, entry.year
FROM best_sellers_books AS entry
WHERE EXISTS (
    SELECT 1
    FROM best_sellers_books AS peer
    WHERE peer.name = entry.name
      AND (peer.author, peer.userrating, peer.reviews, peer.price, peer.genre)
          IS DISTINCT FROM
          (entry.author, entry.userrating, entry.reviews, entry.price, entry.genre)
)
ORDER BY entry.name, entry.year, entry.author;
