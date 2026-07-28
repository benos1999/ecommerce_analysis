--Multiple queries to analyze the impact of promotions on user behavior and conversion rates.

WITH promo_figures AS (
SELECT  
  SUM(CASE WHEN did_view_promotion=0 AND did_view=1 THEN 1 ELSE 0 END) AS did_not_see_promo,
  SUM(CASE WHEN did_select_promotion=0 AND did_view=1 THEN 1 ELSE 0 END) AS did_not_use_promo,
  SUM(CASE WHEN did_view_promotion=0 AND did_purchase=1 THEN 1 ELSE 0 END) AS purchased_without_promo,
  SUM(CASE WHEN did_view_promotion=1 AND did_view=1 THEN 1 ELSE 0 END) AS saw_promo,
  SUM(CASE WHEN did_select_promotion=1 AND did_view=1 THEN 1 ELSE 0 END) AS used_promo,
  SUM(CASE WHEN did_view_promotion=1 AND did_purchase=1 THEN 1 ELSE 0 END) AS purchased_with_promo,
FROM `funnelanalysis-503415.eCommerce.session_rollup`)
SELECT * FROM promo_figures
UNPIVOT(users FOR status IN (did_not_see_promo,did_not_use_promo,purchased_without_promo, saw_promo, used_promo, purchased_with_promo));

SELECT
  event_count,
  CASE
    WHEN did_select_promotion = 1 THEN 'clicked promo'
    WHEN did_view_promotion   = 1 THEN 'saw, not clicked'
    ELSE                               'no promo'
  END                                             AS promo_engagement, 
  COUNT(*)                                        AS sessions,
  COUNTIF(did_purchase = 1)                       AS purchasers,
  ROUND(COUNTIF(did_purchase = 1) / COUNT(*), 4)  AS conv_rate
FROM `funnelanalysis-503415.eCommerce.session_rollup`
GROUP BY 1, promo_engagement
ORDER BY 1, promo_engagement;

SELECT
  CASE
    WHEN did_select_promotion = 1 THEN 'clicked promo'
    WHEN did_view_promotion   = 1 THEN 'saw, not clicked'
    ELSE                               'no promo'
  END                                             AS promo_engagement, 
  user_session_number,
  COUNT(*)                                        AS sessions,
  COUNTIF(did_purchase = 1)                       AS purchasers,
  ROUND(COUNTIF(did_purchase = 1) / COUNT(*), 4)  AS conv_rate
FROM `funnelanalysis-503415.eCommerce.session_rollup`
GROUP BY user_session_number, promo_engagement
ORDER BY user_session_number, promo_engagement;
