## Hint 1

Run the scaffold and look at which listings come back. What do the missing ones have in `valid_to`?

## Hint 2

Split `BETWEEN` into two tests: `valid_from <=` the day, and the day before `valid_to`. The second one must also accept `valid_to IS NULL`.

## Hint 3

`WHERE valid_from <= DATE '2020-03-01' AND (valid_to > DATE '2020-03-01' OR valid_to IS NULL)`. Mind the brackets around the OR.
