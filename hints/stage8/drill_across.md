## Hint 1

Do not join the two facts to each other. Make two small results with the same columns, city and month, and join those.

## Hint 2

Copy the CTE `b` to a CTE `t` that reads `fct_tickets` and joins `dim_date` on `opened_date_key`. Join with `FULL JOIN ... USING (city_name, month)`, because either side can have a month the other does not.

## Hint 3

`SELECT city_name, month, coalesce(b.bookings, 0) AS bookings, coalesce(t.tickets, 0) AS tickets, coalesce(t.tickets, 0) / nullif(b.bookings, 0) AS tickets_per_booking FROM b FULL JOIN t USING (city_name, month)`.
