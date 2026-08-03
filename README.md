# eCommerce Funnel & Promotion Analysis

A SQL analysis of the [GA4 obfuscated ecommerce sample dataset](https://console.cloud.google.com/marketplace/product/bigquery-public-data/ga4-obfuscated-sample-ecommerce) in BigQuery - Google Merchandise Store web traffic, Nov 2020 – Jan 2021, with findings presented in Tableau dashboards below.

## Aims

The primary goal is to find where users drop out of the purchase funnel. Further investigations into demographic factors and whether on-site promotions actually move conversion and order value may also prove valuable.

Questions:

- Where does the funnel leak most — browse, cart, checkout, or payment?
- How segmented is the audience by country?
- Do users who see (or click) a promotion convert at a higher rate?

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

Data is presented at a per-event level, with a psuedo user id which allows us to track individual users across sessions and devices. Over 100 individual fields are given per event, with the most data-rich covering geo information, item details, and event information such as source. 

Full column reference in [sql/schema.sql](sql/schema.sql).

Funnel steps are measured at **user** level rather than session level, because the journey from first view to purchase routinely spans several visits, so measuring per session understates conversion.

## Findings

Funnel analysis reveals a customer journey in line with industry norms with good user retention, but slightly below-benchmark conversion rates. The data showed conversion rate of 1.35% of sessions, which we would hope to increase to 1.5-2.8% as per apparel ecommerce benchmarks. A cart abandonment rate of 69.1% is healthy as well, which often sits around 70%. Not shown in the dashboard, the number of users who never even viewed an item is 208,902 - 3.41x those that did. Possible explainations could bot activity or users who only have to view the home page, depending on what was available on the site at the time. A bounce rate of about 50% is to be expected, but 67.5% is definitely high and shouldbe reviewed.

Analysis by country reveals a heavy dominance by and reliance on US customers. Diversifying the customer base offers protection from single-market influences, but also presents opportunities to exploit underrepresented markets. Countries such as Turkey, Japan, and France all rank in the top 10 revenue share by country, and also show a higher average conversion rate than the USA and India. These are strong candidates for targeted marketing campaigns towards dedicated, high-converting customers in other countries.

Revenue split by weekday and the revenue time-series tell quite typical stories - lower spend on the weekend and a seasonal uptick over the holidays before a January slump is to be expected. However, the time-series suggests that the BFCM shows a less dramatic peak than may have been expected, and a separate review into this should be commissioned.

[Dashboard 1 - Customer Behaviour Overview](https://public.tableau.com/views/eCommerce_17852733115960/Dashboard1?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![alt text](<Dashboard 1 (1).png>)

The efficacy of a promotion is essential to understand as to avoid unnecessary lost revenues. As this is a sample dataset and I do not have access to the internal mechanisms of the store, the technicalities of the promotion needed elucidating. Plotting conversion rate against users shown the promotion grouped by total events reveals that in most cases, the minimum number of events needed before a user converts is around 20. Therefore, it is probable that the promotion is shown to users after they have completed a certain number of events. Users with fewer than 20 events are excluded from this analysis, as they would not have had the chance to be shown the promotion.

The split funnel analysis reveals 2 primary effects of the promotion. Firstly, the overall conversion rate (of users included) increased from 4.34% to 16.44%. However, this increase is exceptionally large, and is likely to be influenced by other factors, such as mentioned above, that users shown the promotion are already more engaged users, and therefore more likely to purchase. Secondly, the more significant finding is the effect on customer retention through the funnel. The add-to-cart rate is similar, but the drop off from adding to cart to checkout is hugely reduced. From then on there is a small improvement in drop off rate, but the greater volume of users reaching checkout carries the improvement of the abandoned cart rate from 82.0% to 55.3%.

This also suggests that the promotion is shown to users after they add an item to cart. Experimenting with timing of the promotion to other points of the funnel could yield improved retention. Worth noting is that the sample size of 4,469 vs 25,688 users may introduce a skew and be an imperfectly representative sample. Also, the number of users with fewer than 20 events and therefore not shown the promotion was over 29,280. This drop off could also be targeted with a promotion earlier in the customer journey.

[Dashboard 2 - Promotion Behaviour](https://public.tableau.com/views/eCommerce_17852733115960/Dashboard2?:language=en-GB&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![alt text](<Dashboard 2.png>)

Analysis was performed on the effect of device, traffic source, and time of day, but results were deemed either insignificant or the data resolution was too poor to produce reliable findings.

## Suggestions

Based off of these findings, I recommend the following actions:

- Investigate and target non-view users with conversion techniques. This could include calls to action, landing page structure, featured product promotion, and earlier introduction of promotions.
- Targeted marketing campaigns for high-potential countries such as Japan, France, and Turkey. Further audience segmentation within these countries could help to understand audiences better, against the standard of currently high-performing countries like USA, India, and Canada.
- Detailed investigation into the BFCM strategy.
- A/B testing of the timing of the promotion offer to users, as earlier retention will have greater knock-on effects on conversion.


