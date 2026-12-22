CREATE OR REPLACE TABLE history_problems AS
WITH ordered AS (SELECT *, lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS next_from FROM app.listing_changes)
SELECT DISTINCT listing_id, 'gap' AS problem FROM ordered WHERE next_from IS NOT NULL;
