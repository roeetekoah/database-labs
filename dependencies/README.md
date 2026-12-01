# Can a title determine a book's attributes?

The exercise models one book per title and observes entries across several annual bestseller lists. Under the proposed dependencies, each title determines its author, rating, review count, price and genre. The model deliberately treats each of these as stable so that changes become visible. For example, a price change can be a genuine observation even though it violates that model.

In the original 550 entries, nine titles had multiple prices. One of those titles also had multiple ratings and review counts. No title had multiple authors or genres. The witness query returned **32 distinct title–author–year tuples** belonging to the nine conflicting titles. These counts describe the supplied dataset; real catalogues can have unrelated books with the same title.

[The witness query](witnesses.sql) keeps a row if another entry for the same title disagrees on any tested attribute. The release version uses PostgreSQL's `IS DISTINCT FROM` to treat a missing value and a populated value as different. The original submitted comparison used `<>`. The [demo](demo.sql) exercises both a price change and a missing-to-known rating transition, with a stable title as a control.
