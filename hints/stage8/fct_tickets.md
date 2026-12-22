## Hint 1

You have done both lookups before: the guest in Stage 3, the listing version in Stage 6. Only the date column has another name.

## Hint 2

`LEFT JOIN dim_guest` on `guest_id` and use `coalesce(..., -1)`. Join `dim_listing_history` on `listing_id` plus two date conditions on `opened_at::DATE`. The date key is `opened_at` formatted as `%Y%m%d`.

## Hint 3

The guest, listing and date parts look like this:

```sql
SELECT t.id AS ticket_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key,
       t.topic
FROM app.tickets t
LEFT JOIN dim_guest g ON g.guest_id = t.user_id
JOIN dim_listing_history h
  ON  h.listing_id = t.listing_id
  AND t.opened_at::DATE >= h.valid_from
  AND t.opened_at::DATE <  h.valid_to;
```
