\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP TABLE best_sellers_books (
    name text NOT NULL, author text, userrating numeric, reviews integer,
    price numeric, year integer NOT NULL, genre text
);
INSERT INTO best_sellers_books VALUES
    ('Atlas', 'Stein', 4.4, 50, 10, 2020, 'Maps'),
    ('Atlas', 'Stein', 4.4, 50, 12, 2021, 'Maps'),
    ('Shore', 'Ira',  NULL, 70, 15, 2020, 'Fiction'),
    ('Shore', 'Ira',   4.6, 70, 15, 2021, 'Fiction'),
    ('Reed',  'Liu',   4.2, 30, 11, 2020, 'Poetry'),
    ('Reed',  'Liu',   4.2, 30, 11, 2021, 'Poetry');

\ir witnesses.sql
TABLE conflicts;
CREATE TEMP TABLE expected (name text, author text, year integer);
INSERT INTO expected VALUES
    ('Atlas', 'Stein', 2020), ('Atlas', 'Stein', 2021),
    ('Shore', 'Ira', 2020), ('Shore', 'Ira', 2021);
CREATE TEMP TABLE checks (test text, passed boolean NOT NULL CHECK (passed));
INSERT INTO checks SELECT 'All and only the expected witnesses', NOT EXISTS (
    (TABLE conflicts EXCEPT ALL TABLE expected)
    UNION ALL
    (TABLE expected EXCEPT ALL TABLE conflicts)
);
TABLE checks;
ROLLBACK;
