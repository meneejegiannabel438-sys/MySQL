# SwiftCart Nigeria — E-Commerce Customer Retention & Churn Analysis

## Project overview
This project analyses customer purchasing behaviour and repeat-purchase patterns for SwiftCart Nigeria. The objective is to translate transactional and customer data into actionable retention insights.

## Business question
What customer behaviours and characteristics are associated with customer retention, and what can SwiftCart do to improve repeat purchasing?

## Tools
- MySQL 8.0
- SQL (CTEs, CASE, COALESCE, joins, subqueries, aggregations)
- Excel / reporting workflow

## Analysis scope
1. Database exploration and data quality checks
2. Delivered-order customer base
3. Purchase frequency and customer segmentation
4. Revenue and customer value
5. Product category performance
6. Acquisition channel analysis
7. Age-group comparison
8. Customers without delivered orders
9. Support ticket analysis
10. Retention summary

## Key findings
| Metric | Result |
|---|---:|
| Customers with at least one delivered purchase | 961 |
| Repeat customers | 714 |
| Repeat customer rate | 74.3% |
| One-time customers | 247 |
| One-time customer rate | 25.7% |
| Revenue | ₦220,689,540 |
| Fashion category revenue | ₦75,873,150 |
| Fashion units sold | 931 |
| Purchase frequency range | 1–12 |
| Highest-spending customer | Customer 271 |
| Highest customer spend | ₦139,439 |

## Business insights
- Repeat customers represent 74.3% of customers with delivered purchases, demonstrating a strong repeat-purchase segment.
- The 247 one-time customers represent a clear re-engagement opportunity.
- Fashion is the leading category by revenue, contributing ₦75,873,150 from 931 units.
- Customer purchase frequency ranges from one to twelve delivered purchases, showing variation in engagement and customer value.
- Customer-level revenue analysis identifies Customer 271 as the highest spender, with ₦139,439 in spend.

## Recommendations
1. Build a reactivation campaign for one-time customers using relevant product recommendations and time-bound incentives.
2. Introduce loyalty rewards for repeat customers and high-frequency buyers.
3. Use category-level purchase patterns to personalise cross-selling and product recommendations.
4. Review acquisition-channel performance alongside repeat-purchase behaviour to prioritise channels that attract valuable customers.
5. Analyse support-ticket patterns against purchase frequency to identify service issues associated with weaker engagement.
6. Track repeat-purchase rate, one-time customer rate, purchase frequency and revenue by customer segment monthly.

## Repository structure
- `SwiftCart_Analysis.sql` — SQL analysis script
- `SwiftCart_Customer_Retention_Report.pdf` — business-facing project report
- `README.md` — project documentation

## SQL environment
The SQL script is written for MySQL 8.0 and uses the `swiftcart` database. The analysis references the `customers`, `orders`, `products`, and `support_tickets` tables.

## Author
Annabel Mene Ejegi
Data Analytics Portfolio
