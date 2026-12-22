-- one row per ticket
CREATE OR REPLACE TABLE fct_tickets AS
SELECT t.id AS ticket_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key,
       t.topic
FROM app.tickets t
LEFT JOIN dim_guest g ON g.guest_id = t.user_id
JOIN dim_listing_history h
  ON  h.listing_id = t.listing_id
  AND t.opened_at::DATE >= h.valid_from
  AND t.opened_at::DATE <  h.valid_to;
