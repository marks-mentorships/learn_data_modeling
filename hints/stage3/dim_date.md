## Hint 1

Look up what `range` does with its end value. Then add one column per line. Most functions have nearly the same name as the column.

## Hint 2

`generate_series` includes the end date. For the weekend, `isodow` returns 6 for Saturday and 7 for Sunday.

## Hint 3

Change `range` to `generate_series`. Then select these columns:

```sql
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key,
       full_date,
       year(full_date)             AS year,
       quarter(full_date)          AS quarter,
       month(full_date)            AS month,
       monthname(full_date)        AS month_name,
       dayname(full_date)          AS day_name,
       isodow(full_date) IN (6, 7) AS is_weekend
FROM days;
```
