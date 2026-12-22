# Olist Brazilian E-Commerce Analysis (MySQL & Power BI)

End-to-end analysis of **96,467 delivered orders** across the Brazilian Olist e-commerce dataset (2016–2018), focused on revenue trends, late delivery impact on customer reviews, seller concentration, and freight costs.

## Key Insights
- **Total Revenue:** BRL 15.42M across 96,467 delivered orders (AOV: **BRL 159.83**)
- **Late Delivery Impact:** **8.1%** of delivered orders arrived late. Average review scores drop from **4.29** (on-time) to **2.57** (late), and **1.7** when delayed 8+ days.
- **1-Star Review Driver:** **37.9%** of all 1-star reviews came from late deliveries.
- **Seller Concentration:** The top **10% of active sellers** generate **66.3%** of total item revenue.
- **Freight Share:** Freight accounts for **14.3%** of total order value (highest in `furniture_decor` at 19.10%, lowest in `watches_gifts` at 7.81%).
- **Payment Mix:** Credit cards lead with **BRL 12.1M**, followed by boleto (**BRL 2.8M**), voucher (**BRL 0.3M**), and debit card (**BRL 0.2M**).

## Tech Stack
- **SQL (MySQL 8.0):** Schema design, indexing, data quality profiling, orphan/translation checks, and 7 analytical views (`v_orders_clean`, `v_order_items_clean`, `v_dim_products`, `v_dim_sellers`, `v_payments_clean`, `v_dim_zip_geo`).
- **Power BI:** Star schema modeling, custom `DateTable`, 14 DAX measures, and a 3-page interactive dashboard.

## Dashboard Pages
1. **Executive Overview:** Headline KPIs, monthly revenue & order volume trend, late delivery % trend, top 10 categories, and top 10 states.
2. **Delivery & Review Impact:** Review score drop by delay bucket, on-time vs. late review score mix, top 10 slowest states, and delivery time vs. review score scatter plot by category.
3. **Sellers, Categories & Payments:** Top 10% seller revenue concentration, top 20 sellers table, payment value by method, and freight % of order value by category.

*(See `Olist.pdf` for the full 3-page dashboard export.)*

## Author
**Anirudh Gandhi** — [Portfolio](https://anirudh7537.github.io) | [GitHub](https://github.com/anirudh7537)