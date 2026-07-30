# eCommerce Funnel & Promotion Analysis

A SQL analysis of the [GA4 obfuscated ecommerce sample dataset](https://console.cloud.google.com/marketplace/product/bigquery-public-data/ga4-obfuscated-sample-ecommerce) in BigQuery - Google Merchandise Store web traffic, Nov 2020 – Jan 2021.

## Aims

The primary goal is to find where users drop out of the purchase funnel. Further investigations into demographic factors and whether on-site promotions actually move conversion and order value may also prove valuable.

Questions:

- Where does the funnel leak most — browse, cart, checkout, or payment?
- Do users who see (or click) a promotion convert at a higher rate?
- How does average order value vary by device, country, time of day, and promo exposure?

## Files

```
sql/
  schema.sql           column reference for the source table and all views
  transformations.sql  builds the four views
  funnel.sql           funnel stages, split by promo exposure
  aov.sql              AOV by device, country, date, hour, promo engagement
  promo.sql            promo engagement vs. conversion rate
```

Query results are exported as CSVs in the project root and charted from there.

## Data model

The raw GA4 export is heavily nested, so everything is flattened into four views first:

| View | Grain |
| --- | --- |
| `flattened_events` | one row per event |
| `session_rollup` | one row per session, with 0/1 event flags |
| `user_rollup` | one row per user, with lifetime flags |
| `item_events` | one row per item per event |

Full column reference in [sql/schema.sql](sql/schema.sql).

Funnel steps are measured at **user** level rather than session level, because the journey from first view to purchase routinely spans several visits — measuring per session understates conversion.

## Findings

[Dashboard 1 - Customer Behaviour Overview](https://public.tableau.com/views/eCommerce_17852733115960/Dashboard1?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![alt text](<Dashboard 1 (1).png>)

[Dashboard 2 - Promotion Behaviour](https://public.tableau.com/views/eCommerce_17852733115960/Dashboard2?:language=en-GB&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![alt text](<Dashboard 2.png>)

## Notes

- Revenue is USD; the dataset is obfuscated, so absolute figures are illustrative - the comparisons between groups are the point.
- `user_pseudo_id` is device-scoped, so cross-device users count more than once.
