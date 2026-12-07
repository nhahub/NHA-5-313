DataCo Supply Chain – SQL Analysis

The SQL file contains 14 queries covering the overall order profile, order status, monthly trend, products, categories, markets, customer segments and delivery performance. Each query has a matching CSV result in the `results` folder.

The queries use the supplied SQLite model. `fact_order_items` is at order-item level; `dim_order` is at order level. Delivery counts and delivery rates are calculated from `dim_order`, so an order with several items is counted once.

Sales totals in the product, market and customer analyses are limited to orders with status `COMPLETE`. The order-status query includes all statuses so the difference can be seen. The source does not specify a currency.

A few source fields need care when interpreting the results:

- The name `Electronics` belongs to two category IDs, so the category ID is kept in the results.
- `late_delivery_risk` matches the recorded delivery outcome in this file. It is not suitable as an independent predictor of that outcome.
- `order_profit_per_order` changes between items belonging to the same order. Sums of this field are shown as reported values and should not be called verified accounting profit without clarification.
- Discount comparisons show differences between groups; they do not establish that the discount caused the difference.

The dataset contains no supplier, purchase-order, stock-balance or production-capacity information.
