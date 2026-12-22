-- Exercise: find the grain of five tables
--
-- Goal: name the columns that identify one row in each table.
--
-- Task:
--   Replace each '?' with the column, or the columns separated by a comma,
--   that identify one row by meaning. Do not answer with the column id: it is
--   unique, but it does not tell you what a row is.
--   Use as few columns as you can. If a code and a name would both work,
--   answer with the code.
--
-- Tip: open the tables with  python play.py find_the_grain  and test an idea:
--   SELECT listing_id, count(*) FROM app.listing_hosts GROUP BY ALL HAVING count(*) > 1;
--
-- Check it: press v.

CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES
  ('countries',         '?'),
  ('listing_hosts',     '?'),
  ('listing_amenities', '?'),
  ('listing_changes',   '?'),
  ('reviews',           '?')
) AS t (table_name, key_columns);
