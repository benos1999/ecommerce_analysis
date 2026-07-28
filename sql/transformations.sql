
-- Flatten the nested eCommerce dataset to create a view that contains event-level observations for analysis.
CREATE OR REPLACE VIEW `funnelanalysis-503415.eCommerce.flattened_events` AS
SELECT
  PARSE_DATE('%Y%m%d', event_date)                                             AS event_date,
  EXTRACT(HOUR FROM TIMESTAMP_MICROS(event_timestamp))                         AS hour_of_day,
  event_name,
  user_pseudo_id,
  (SELECT value.int_value    FROM UNNEST(event_params) WHERE key='ga_session_id') AS session_id,
  (SELECT value.int_value    FROM UNNEST(event_params) WHERE key='ga_session_number') AS user_session_number,
  (SELECT value.string_value FROM UNNEST(event_params) WHERE key='page_location') AS page_location,
  (SELECT value.string_value FROM UNNEST(event_params) WHERE key='source')                      AS source,
  (SELECT value.string_value FROM UNNEST(event_params) WHERE key='medium')         AS medium,
  ecommerce.purchase_revenue_in_usd                                             AS purchase_revenue,
  ecommerce.transaction_id                                                      AS transaction_id,
  device.category AS device_type,
  geo.country AS country,
  geo.city AS city
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
;

-- Flatten to session-level with binary event triggers for each event type. Used for drilling into event behavior.
CREATE OR REPLACE VIEW `funnelanalysis-503415.eCommerce.session_rollup` AS
SELECT
  CONCAT(user_pseudo_id, '-', CAST(session_id AS STRING)) AS session_key,
  MIN(event_date)                                              AS session_date,
  MIN(hour_of_day)                                             AS hour,
  MAX(device_type)                                             AS device_type,
  MAX(country)                                                 AS country,
  MAX(CASE WHEN event_name = 'page_view'      THEN 1 ELSE 0 END) AS did_page_view,
  MAX(CASE WHEN event_name = 'user_engagement'      THEN 1 ELSE 0 END) AS did_user_engagement,
  MAX(CASE WHEN event_name = 'scroll'      THEN 1 ELSE 0 END) AS did_scroll,
  MAX(CASE WHEN event_name = 'view_item'      THEN 1 ELSE 0 END) AS did_view,
  MAX(CASE WHEN event_name = 'session_start'      THEN 1 ELSE 0 END) AS did_session_start,
  MAX(CASE WHEN event_name = 'view_promotion'      THEN 1 ELSE 0 END) AS did_view_promotion,
  MAX(CASE WHEN event_name = 'add_to_cart'      THEN 1 ELSE 0 END) AS did_add_to_cart,
  MAX(CASE WHEN event_name = 'begin_checkout' THEN 1 ELSE 0 END) AS did_checkout,
  MAX(CASE WHEN event_name = 'select_item'    THEN 1 ELSE 0 END) AS did_select_item,
  MAX(CASE WHEN event_name = 'view_search_results'    THEN 1 ELSE 0 END) AS did_view_search_results,
  MAX(CASE WHEN event_name = 'add_shipping_info'    THEN 1 ELSE 0 END) AS did_add_shipping_info,
  MAX(CASE WHEN event_name = 'add_payment_info'    THEN 1 ELSE 0 END) AS did_add_payment_info,
  MAX(CASE WHEN event_name = 'select_promotion'    THEN 1 ELSE 0 END) AS did_select_promotion,
  MAX(CASE WHEN event_name = 'purchase'       THEN 1 ELSE 0 END) AS did_purchase,
  MAX(CASE WHEN event_name = 'click'    THEN 1 ELSE 0 END) AS did_click,
  MAX(CASE WHEN event_name = 'view_item_list'    THEN 1 ELSE 0 END) AS did_view_item_list,
  MAX(user_session_number) AS user_session_number,
  COUNT(*)                                                     AS event_count,
  COUNT(DISTINCT transaction_id)                              AS orders,
  SUM(purchase_revenue)                                       AS revenue
FROM `funnelanalysis-503415.eCommerce.flattened_events`
GROUP BY session_key;

-- Flatten table to user-levelm used for longer term analysis of user behavior and conversion funnel.
CREATE OR REPLACE VIEW `funnelanalysis-503415.eCommerce.user_rollup` AS
SELECT
  user_pseudo_id,
  MIN(event_date) AS first_seen,
  MAX(event_date) AS last_seen,
  COUNT(event_name) AS events,
  COUNT(DISTINCT CONCAT(user_pseudo_id,'-',CAST(session_id AS STRING))) AS sessions,
  MAX(CASE WHEN event_name='view_item'        THEN 1 ELSE 0 END) AS ever_view,
  MAX(CASE WHEN event_name='view_promotion'   THEN 1 ELSE 0 END) AS ever_view_promo,
  MAX(CASE WHEN event_name='select_promotion'   THEN 1 ELSE 0 END) AS ever_select_promo,

  MAX(CASE WHEN event_name='add_to_cart'      THEN 1 ELSE 0 END) AS ever_cart,
  MAX(CASE WHEN event_name='begin_checkout'   THEN 1 ELSE 0 END) AS ever_checkout,
  MAX(CASE WHEN event_name='add_payment_info' THEN 1 ELSE 0 END) AS ever_payment,
  MAX(CASE WHEN event_name='purchase'         THEN 1 ELSE 0 END) AS ever_purchase,
  COUNT(DISTINCT CASE WHEN event_name='purchase' THEN transaction_id END) AS orders,
  SUM(purchase_revenue) AS revenue
FROM `funnelanalysis-503415.eCommerce.flattened_events`
GROUP BY user_pseudo_id;









-- Extract product-level information from the nested items array to create a view that contains item-level observations for analysis.
CREATE OR REPLACE VIEW `funnelanalysis-503415.eCommerce.item_events` AS
SELECT
  PARSE_DATE('%Y%m%d', event_date) AS event_date,
  event_name,
  user_pseudo_id,
  device.category AS device_type,
  geo.country,
  it.item_id,
  it.item_name,
  it.item_category,
  it.quantity,
  it.item_revenue_in_usd AS item_revenue,
  it.price_in_usd        AS item_price
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
     UNNEST(items) AS it;