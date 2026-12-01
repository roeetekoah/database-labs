# Finding the most-voted films at each rating

For each distinct average rating, return the title, average and vote count of every film with the highest vote count in that group. Multiple films can tie. The result is ordered by rating descending; the order among ties is unspecified.

## Three plans on the same 42,468 movie records

| Query | Work observed in the recorded plan | Execution time |
| --- | --- | ---: |
| [Correlated maximum](correlated.sql) | An aggregate over a filtered sequential scan for each outer movie | 100,820.9 ms |
| Correlated maximum with an index on `(vote_average, vote_count)` | A backward index-only scan finds the largest count within the current rating, with zero heap fetches in this run | 247.786 ms |
| [Group, then join](grouped.sql) | One scan computes 92 group maxima and a second finds the matching titles with a hash join | 12.109 ms |

The composite index speeds up each lookup. The grouped query removes the repeated lookups. Its two sequential scans accounted for 640 shared-buffer hits. The unindexed correlated plan recorded about 13.59 million hits, so the repeated work remained expensive even with the table cached. [Read the two archived plans for the grouped and indexed queries.](recorded-plans.txt)

These are individual, archived execution times. Planning added 0.277 ms, 0.095 ms and 0.130 ms respectively. Machine configuration and the original PostgreSQL version were not recorded for this edition. The small demo is for examining plans and result semantics; its timings will differ.

## Why the result survives the rewrite

The aggregate returns one maximum per rating. Joining on both rating and count retrieves every matching input row, including ties and duplicate rows. A null rating cannot match the equality predicate in either query. A group with only null vote counts yields a null maximum and therefore no winner.

On the original course data both queries returned 101 rows. A release check on PostgreSQL 14.24 reproduced that count and found zero differences in either direction using `EXCEPT ALL`, which also checks duplicate multiplicity. The [demo](demo.sql) repeats the check on generated data and compares the edge cases with explicit expected winners. Run it with `psql -X -f query-planning/demo.sql` to see all three plans.
