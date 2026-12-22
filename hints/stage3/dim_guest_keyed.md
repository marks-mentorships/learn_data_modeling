## Hint 1

A window function can number the rows: which one gives 1, 2, 3 with no gaps? And how do you put one extra row under a query result?

## Hint 2

`row_number() OVER (ORDER BY u.email) AS guest_key` makes the key. `UNION ALL SELECT -1, NULL, 'Unknown', 'Unknown'` adds the row.

## Hint 3

Replace the first `u.id AS guest_key` with `row_number() OVER (ORDER BY u.email) AS guest_key`, remove the `;` after the join, and add `UNION ALL SELECT -1, NULL, 'Unknown', 'Unknown';`.
