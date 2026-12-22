## Hint 1

The query has one copy of `dim_date`, tied to the booking day. You need a second copy tied to the check-in day.

## Hint 2

Join `dim_date` again under another alias, on `f.check_in_date_key`. Take `month` and `year` from the first copy and `is_weekend` from the second.

## Hint 3

`JOIN dim_date AS booked ON booked.date_key = f.booked_date_key JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key`, then select `booked.month` and `check_in.is_weekend` and group by both.
