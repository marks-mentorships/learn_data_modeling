CREATE OR REPLACE TABLE bad_history AS
SELECT * FROM (VALUES
  (1, DATE '2020-01-01', DATE '9999-12-31', true),
  (2, DATE '2020-01-01', DATE '2020-02-10', false),
  (2, DATE '2020-02-10', DATE '9999-12-31', true),
  (3, DATE '2020-01-01', DATE '2020-02-10', false),
  (3, DATE '2020-02-05', DATE '9999-12-31', true),
  (4, DATE '2020-01-01', DATE '2020-03-01', false),
  (4, DATE '2020-03-15', DATE '9999-12-31', true),
  (5, DATE '2020-01-01', DATE '9999-12-31', true),
  (5, DATE '2020-04-01', DATE '9999-12-31', true),
  (6, DATE '2020-01-01', DATE '2020-02-01', false),
  (6, DATE '2020-02-01', DATE '2020-05-01', false),
  (6, DATE '2020-05-01', DATE '9999-12-31', true)
) AS t (listing_id, valid_from, valid_to, is_current);

CREATE OR REPLACE TABLE history_problems AS
WITH ordered AS (
  SELECT listing_id, valid_from, valid_to, is_current,
         lead(valid_from) OVER (PARTITION BY listing_id ORDER BY valid_from) AS next_from
  FROM bad_history
)
SELECT DISTINCT listing_id, 'overlap' AS problem
FROM ordered
WHERE next_from < valid_to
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
