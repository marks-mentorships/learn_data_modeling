# What is dimensional modeling?

A homestay app saves each booking as one small row. That is good for the app. It is slow and easy to get wrong when somebody asks a question about all bookings.

A **dimensional model** is a copy of the same data, arranged so that questions are short to write and hard to get wrong. The method comes from Ralph Kimball.

![On the left, booking 44 is spread over the app tables bookings, users, listings, cities and countries. On the right, the same booking is one row of fct_bookings, joined to dim_guest, dim_listing_history and dim_date.](../../images/stage0/what_is_modeling/01_app_to_star.png)

## One booking in the app tables

Here is booking 44:

```sql
SELECT id, user_id, listing_id, nights, amount_vnd
FROM app.bookings
WHERE id = 44;
```

```
┌───────┬─────────┬────────────┬────────┬────────────┐
│  id   │ user_id │ listing_id │ nights │ amount_vnd │
│ int32 │  int32  │   int32    │ int32  │   int64    │
├───────┼─────────┼────────────┼────────┼────────────┤
│    44 │       5 │          2 │      1 │    1500000 │
└───────┴─────────┴────────────┴────────┴────────────┘
```

The row holds ids, not names. To say "a guest from Singapore booked a home in Hanoi", you must look up the user, the listing, the city and the country.

## Facts and dimensions

A dimensional model has two kinds of table:

- A **fact table** says what happened, with numbers. One row per booking, for example.
- A **dimension** says who, what, where or when. One row per guest, for example.

## Common mistakes

- **Asking the app tables every time.** Each person writes the same joins again, and each person can get them wrong.
- **Thinking the model replaces the app database.** It is a copy. The app keeps its own tables.

Press `n` to move on.
