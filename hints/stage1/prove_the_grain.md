## Hint 1

Copy the first SELECT twice and change the table and the key. `UNION ALL` puts the three results under each other.

## Hint 2

The key of the third claim has two columns, so count pairs: `count(DISTINCT (booking_id, event))`. Only the last statement ends with `;`.

## Hint 3

Add `UNION ALL SELECT 'reviews', count(*), count(DISTINCT booking_id), count(*) = count(DISTINCT booking_id) FROM app.reviews`, then the same for `app.booking_events` with the pair.
