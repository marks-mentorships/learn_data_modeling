## Hint 1

You have done both lookups before: the guest in Stage 3, the listing version in Stage 6. Only the date column has another name.

## Hint 2

`LEFT JOIN dim_guest` on `guest_id` with `coalesce(..., -1)`, and join `dim_listing_history` on `listing_id` plus the two date conditions on `opened_at::DATE`.

## Hint 3

Copy the joins from `point_in_time`, change `b.` to `t.`, `created_at` to `opened_at`, and select `strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key`.
