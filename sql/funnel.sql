-- Funnel analysis table, with optional promo exposure filter. Collated at the user level, sue to multi-session behaviour.

WITH funnel AS (
  SELECT
    ever_view_promo AS saw_promo,
    SUM(ever_view)     AS view_item,
    SUM(ever_cart)     AS add_to_cart,
    SUM(ever_checkout) AS begin_checkout,
    SUM(ever_payment)  AS add_payment_info,
    SUM(ever_purchase) AS purchase
  FROM `funnelanalysis-503415.eCommerce.user_rollup`
  WHERE events > 20
  GROUP BY 1
)
SELECT
  CASE stage
    WHEN 'view_item' THEN 1
    WHEN 'add_to_cart' THEN 2
    WHEN 'begin_checkout' THEN 3
    WHEN 'add_payment_info' THEN 4
    WHEN 'purchase'  THEN 5
  END AS step_order,
  saw_promo,
  stage,
  users
FROM funnel
UNPIVOT(users FOR stage IN (view_item, add_to_cart, begin_checkout, add_payment_info, purchase))
ORDER BY step_order;