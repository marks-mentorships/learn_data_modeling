-- Exercise: share revenue between hosts
--
-- Goal: some listings have two or three hosts who share the income.
--
-- fct_bookings and dim_listing_history exist already. app.listing_hosts has
-- one row per listing and host, with share_pct from 1 to 100.
--
-- Task:
--   1. Create the table bridge_listing_host with the columns
--        listing_id
--        host_id
--        weight        the share as a fraction: 60 percent is 0.6
--   2. Create the table host_revenue for bookings with state 'checked_out',
--      with one row per host and the columns
--        host_name
--        revenue_vnd   the host's own share of the revenue
--
-- Check it: press v. The revenue of all hosts adds up to 993,750,000.

CREATE OR REPLACE TABLE bridge_listing_host AS
SELECT listing_id,
       host_id
FROM app.listing_hosts;
-- TODO: add the weight

CREATE OR REPLACE TABLE host_revenue AS
SELECT o.host_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
JOIN bridge_listing_host x ON x.listing_id = h.listing_id
JOIN app.hosts o           ON o.id = x.host_id
WHERE f.state = 'checked_out'
GROUP BY o.host_name;
-- TODO: each host gets the full amount now
