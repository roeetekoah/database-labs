# PostgreSQL database labs

A movie-rating query took **100.8 seconds** because it scanned the same 42,468 rows once for each movie. Computing the maximum vote count once per rating and joining the winners back to their titles cut execution to **12.1 milliseconds** in the recorded run. The output still included every title tied for first place.

| Study | Question | Evidence |
| --- | --- | --- |
| [Query planning](query-planning/README.md) | Can a different query shape or a composite index remove repeated work? | Three execution plans, timings and a two-way result check |
| [Functional dependencies](dependencies/README.md) | Which attributes of a book stay constant across annual bestseller lists? | Row-level witnesses and counts of conflicting titles |

## Run the labs

With PostgreSQL and its `psql` client available, run these commands from the repository root. Set `PGDATABASE` to a database where your role can connect and create temporary tables, or supply `-d your_database`.

```sh
psql -X -f query-planning/demo.sql
psql -X -f dependencies/demo.sql
```

Both scripts create their own sample data and roll back at the end. The first prints live query plans and checks equivalence, including duplicates, ties and nulls. The second checks known contradictions in a small book catalogue. Both were tested on PostgreSQL 14.24. The measurements in the study pages come from the original course datasets.

Roee Tekoah · Databases coursework, Hebrew University of Jerusalem.
