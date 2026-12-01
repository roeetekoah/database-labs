\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP TABLE movies_votes (title text, vote_average numeric, vote_count numeric);
INSERT INTO movies_votes
SELECT 'Fixture film ' || i, (i % 61) / 10.0, (i * 37) % 241
FROM generate_series(1, 2500) AS series(i);

-- Ratings above 6 belong exclusively to the following edge cases.
INSERT INTO movies_votes VALUES
    ('Tied A',       9, 180), ('Tied B',       9, 180), ('Tied B', 9, 180),
    ('Lower count',  9, 150), ('Missing vote', 9, NULL),
    ('Unknown max',  8, NULL), ('No rating', NULL, 300);
ANALYZE movies_votes;

\ir correlated.sql
\ir grouped.sql

\echo 'Correlated maximum'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM correlated_winners;
\echo 'Grouped maximum and join'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM grouped_winners;
CREATE INDEX movie_votes_by_rating ON movies_votes (vote_average, vote_count);
\echo 'Correlated maximum after indexing'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM correlated_winners;

CREATE TEMP TABLE checks (test text, passed boolean NOT NULL CHECK (passed));
INSERT INTO checks SELECT 'Same output and multiplicity in both directions', NOT EXISTS (
    (TABLE correlated_winners EXCEPT ALL TABLE grouped_winners)
    UNION ALL
    (TABLE grouped_winners EXCEPT ALL TABLE correlated_winners)
);
CREATE TEMP VIEW edge_winners AS
SELECT * FROM grouped_winners WHERE vote_average > 6 OR vote_average IS NULL;
CREATE TEMP TABLE expected (LIKE movies_votes);
INSERT INTO expected VALUES ('Tied A', 9, 180), ('Tied B', 9, 180), ('Tied B', 9, 180);
INSERT INTO checks SELECT 'Ties, duplicates, missing ratings and missing counts', NOT EXISTS (
    (TABLE edge_winners EXCEPT ALL TABLE expected)
    UNION ALL
    (TABLE expected EXCEPT ALL TABLE edge_winners)
);
TABLE checks;
ROLLBACK;
