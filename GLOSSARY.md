# Glossary

Words used in this course. The words every course shares (stage, item, lesson, exercise) are in the [engine glossary](https://github.com/marks-mentorships/learn_engine/blob/main/GLOSSARY.md).

## Tables

**Dimensional model**:
A copy of an app's data arranged into fact tables and dimensions, so that questions are short to write and hard to get wrong.

**Source table**:
A table copied from the app. In this course the source tables are in the schema `app`.

**Grain**:
What one row of a table stands for. Say it as "one row per ...".

**Fact table**:
A table of things that happened, with numbers and keys to the dimensions. Its name starts with `fct_`.

**Dimension**:
A table that describes who, what, where or when. Its name starts with `dim_`.

**Measure**:
A number in a fact table that you add up or average, such as `amount_vnd`.

**Attribute**:
A column that describes something and that you filter or group by. Most live in a dimension, such as `room_type`. Some stay on the fact, such as `platform` and `state`.

**Star schema**:
One fact table joined directly to its dimensions.

**Snowflake schema**:
A star in which a dimension keeps its chain of smaller tables, such as listings, cities and countries. It has nothing to do with the product Snowflake.

**Degenerate dimension**:
An id or label that stays in the fact table and has no dimension table of its own, such as `booking_id`.

**One big table**:
A star already joined into one wide table. Its name starts with `obt_`.

## Keys and dates

**Natural key**:
The id that comes from the app, such as `listing_id`.

**Surrogate key**:
A key that the model makes for each row of a dimension, such as `guest_key`. It has no meaning outside the model.

**Foreign key**:
A column that points at a row in another table.

**Referential integrity**:
Every foreign key has a matching row in the table it points at.

**Unknown member**:
A dimension row with key `-1` for facts whose guest or listing is missing. It keeps those facts in every join.

**Date dimension**:
A table with one row per calendar day, including days on which nothing happened.

**Role-playing dimension**:
One dimension joined to a fact more than once, each time with another meaning, such as booking date and check-in date.

## Adding up

**Fan-out**:
A join that repeats rows because one row matches many. Sums after it are too high.

**Additive measure**:
A measure you can add up over every dimension, such as revenue.

**Semi-additive measure**:
A measure you can add up over some dimensions but not over time, such as the reviews a listing has received up to the end of a month.

**Non-additive measure**:
A number you cannot add up at all, such as a rate. Add up its parts, then divide.

## History

**Slowly changing dimension (SCD)**:
A dimension whose attributes sometimes change, such as the price of a listing.

**Type 1**:
Overwrite the old value. The history is lost.

**Type 2**:
Add a new row for each change, with the dates between which it was true.

**Version**:
One row of a type 2 dimension.

**Half-open range**:
A range that includes its start and leaves out its end: `valid_from <= d AND d < valid_to`.

**Point-in-time join**:
A join that finds the version that was true on the day of the fact.

## More kinds of table

**Transaction fact**:
A fact table with one row per event.

**Periodic snapshot**:
A fact table with one row per thing and period, such as one row per listing and month.

**Accumulating snapshot**:
A fact table with one row per process, such as a booking, and a date column for each step. The row is updated as steps happen.

**Conformed dimension**:
A dimension that several fact tables share, with the same keys and the same meaning.

**Drilling across**:
Adding up each fact table on its own to the same columns, then joining the results.

**Bridge table**:
A table between two things that match many to many, such as listings and amenities. Its name starts with `bridge_`.

**Weight**:
The share of a fact that each row of a bridge gets. The weights of one fact add up to 1, so totals stay right.
