## Hint 1

The query has one copy of `dim_date`, tied to the booking day. The weekend flag has to describe a different day.

## Hint 2

Join `dim_date` again under another alias, on `f.check_in_date_key`. Take `month` and `year` from the booking copy and `is_weekend` from the check-in copy.

## Hint 3

Use these joins:

```sql
JOIN dim_date AS booked   ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key
```

Then select `booked.month` and `check_in.is_weekend`, filter on `booked.year`, and group by both selected columns.
