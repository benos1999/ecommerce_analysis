-- Average Order Value (AOV) queries grouped by different dimensions. 

SELECT
  SUM(orders)                                     AS orders,
  ROUND(SUM(revenue), 2)                          AS revenue,
  ROUND(SUM(revenue) / SUM(orders), 2)            AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
WHERE did_purchase = 1;

SELECT
  device_type,
  SUM(orders)                                     AS orders,
  ROUND(SUM(revenue), 2)                          AS revenue,
  ROUND(SUM(revenue) / SUM(orders), 2)            AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
WHERE did_purchase = 1
GROUP BY 1;

SELECT
  country,
  SUM(orders)                                     AS orders,
  ROUND(SUM(revenue), 2)                          AS revenue,
  ROUND(SUM(revenue) / SUM(orders), 2)            AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
WHERE did_purchase = 1
GROUP BY 1;

SELECT
  session_date,
  SUM(orders)                                     AS orders,
  ROUND(SUM(revenue), 2)                          AS revenue,
  ROUND(SUM(revenue) / NULLIF(SUM(orders),0), 2)            AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
WHERE did_purchase = 1
GROUP BY 1;

SELECT
  hour,
  SUM(orders)                                     AS orders,
  ROUND(SUM(revenue), 2)                          AS revenue,
  ROUND(SUM(revenue) / NULLIF(SUM(orders),0), 2)            AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
WHERE did_purchase = 1
GROUP BY 1;

SELECT
  CASE
    WHEN did_select_promotion = 1 THEN '3: clicked promo'
    WHEN did_view_promotion   = 1 THEN '2: saw, not clicked'
    ELSE                               '1: no promo'
  END                                             AS promo_engagement, 
  SUM(orders)                                     AS orders,
  ROUND(SUM(revenue), 2)                          AS revenue,
  ROUND(SUM(revenue) / SUM(orders), 2)            AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
WHERE did_purchase = 1
GROUP BY 1;

SELECT
  country,
  COUNT(*)                                        AS sessions,
  COUNTIF(did_purchase = 1)                        AS purchasers,
  SUM(orders)                                      AS orders,
  ROUND(SUM(revenue), 2)                           AS revenue,
  ROUND(COUNTIF(did_purchase=1) / COUNT(*), 4)     AS conv_rate,
  ROUND(SUM(revenue) / NULLIF(SUM(orders), 0), 2)  AS aov
FROM `funnelanalysis-503415.eCommerce.session_rollup`
GROUP BY country
ORDER BY revenue DESC;