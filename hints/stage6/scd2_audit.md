## Hint 1

The scaffold already gives you each version's end and the start of the next one. A gap is the same comparison the other way round.

## Hint 2

A gap is `next_from > valid_to`. For the third problem, count the current rows of each listing with `GROUP BY` and `HAVING`.

## Hint 3

Remove the `;` after `WHERE next_from < valid_to`, then add this below it.

```sql
UNION ALL
SELECT DISTINCT listing_id, 'gap'
FROM ordered
WHERE next_from > valid_to
UNION ALL
SELECT listing_id, 'two current'
FROM bad_history
WHERE is_current
GROUP BY listing_id
HAVING count(*) > 1;
```
