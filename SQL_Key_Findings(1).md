# SQL Results – Main Points

The figures below come from the 14 queries in `SupplyChain_Analysis.sql`.

## Orders and sales

- Orders in the file: **65,752**.
- Completed orders: **21,716**.
- Net value across all order statuses: **33,054,402.38** source units. This includes orders that are not complete.
- Net sales for completed orders: **10,859,271.73** source units.
- Average net value per completed order: **500.06** source units.

## Leading groups in completed sales

- Market: **Europe** (3,264,250.97 source units).
- Product category: **Fishing**, category ID **45** (2,027,782.20 source units).
- Customer segment: **Consumer** (5,651,022.25 source units).

## Delivery

- Orders marked `Late delivery`: **36,048**.
- Late deliveries as a share of all orders: **54.82%**.
- Excluding `Shipping canceled`, the late-delivery rate is **57.31%**.
- The `late_delivery_risk` flag matches the recorded late / not-late classification in the non-canceled records (**0 mismatches**). Do not use it as an input to predict the same delivery outcome.

## Points to check before presenting

- The source does not specify a currency, so all amounts are shown in source units.
- The field `order_profit_per_order` varies between order-item rows within 45,902 multi-item orders. Its total is not presented here as verified accounting profit.
- `Electronics` appears under two category IDs (13 and 37); show the ID with the name.
- The data supports sales, order, product, customer and delivery analysis. It does not include stock balances, suppliers, purchase orders, bills of materials or production capacity.
