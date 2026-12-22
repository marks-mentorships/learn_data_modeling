CREATE OR REPLACE TABLE bridge_listing_host AS SELECT listing_id, host_id, 1 / count(*) OVER (PARTITION BY listing_id) AS weight FROM app.listing_hosts;
CREATE OR REPLACE TABLE host_revenue AS
SELECT o.host_name, sum(f.amount_vnd * weight) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key)
JOIN bridge_listing_host x ON x.listing_id = h.listing_id JOIN app.hosts o ON o.id = x.host_id WHERE f.state = 'checked_out' GROUP BY ALL;
