# Python analysis results

## Dataset used

The analysis uses the cleaned Week 1 dataset. It contains 180,519 order-item rows, 65,752 distinct orders, 20,652 customers and 118 products. Order dates run from 1 January 2015 to 31 January 2018. Amounts are in the source dataset's monetary units; the currency is not stated.

Each row is an order item. Delivery counts are therefore calculated from one row per order. Sales figures described as completed sales use `COMPLETE` orders only.

## Main analysis findings

- There are 21,716 completed orders. Their net sales total 10,859,271.73, with 126,624 units across 59,491 order-item rows.
- Fan Shop is the largest department by completed net sales at 5,014,712.00 (46.2% of completed net sales).
- Fishing (category ID 45) is the leading product category by completed net sales at 2,027,782.20. The category ID is retained because `Electronics` appears under two IDs in the source.
- Europe leads the markets by completed net sales at 3,264,250.97. Consumer customers lead the segments at 5,651,022.25.
- Among orders with a delivery outcome, 57.31% are marked `Late delivery`. The rate differs by shipping mode: First Class 100.0%, Second Class 80.0%, Same Day 48.4% and Standard Class 39.8%. These are observed differences, not evidence of cause.
- 44.7% of customers with completed orders have more than one completed order. The top 10 customers account for 0.46% of completed net sales, so completed sales are not concentrated in a small group of customers.
- Average item profit ratios are close across the discount bands. This comparison is descriptive and does not establish that discounts cause changes in profit.

## Change in order structure

The average number of order-item rows per order is about 3.00 before October 2017 and about 1.02 from October 2017 onward (using orders other than `CANCELED` and `SUSPECTED_FRAUD`). The number of orders does not fall in the same way. Because of this change, the forecast uses daily distinct order count rather than item rows or units. The extract does not explain why the order structure changes.

## Daily order-count forecast

The target is the number of distinct orders per day after excluding statuses `CANCELED` and `SUSPECTED_FRAUD`. The final 90 days are held out chronologically, and the test is evaluated one day at a time using actual prior-day history for lag features.

| Model | MAE | RMSE | MAPE |
|---|---:|---:|---:|
| Seven-day seasonal-naive benchmark | 2.29 | 2.82 | 3.50% |
| Random forest | 1.59 | 1.97 | 2.42% |

The random forest performs better than the seven-day benchmark on this rolling one-day-ahead test. Average orders by weekday are tightly grouped, from about 55.5 to 56.0 per day across the full series. The latest 90 days average 65.5 orders per day, compared with 58.4 in the preceding 90 days (12.2% higher). When refitted to all available history and run recursively, the model forecasts 1,973 orders over 1 February to 2 March 2018, or about 65.8 orders per day. This is an illustrative forecast based on a historical extract ending in January 2018, not a current operational forecast. Multi-day recursive estimates carry more uncertainty than the one-day-ahead test.

## Late-delivery classification

The unit of analysis is one order. `Late delivery` is the positive class; `Advance shipping` and `Shipping on time` are the non-late class. `Shipping canceled` orders are excluded because they do not have a delivery outcome.

The model uses order information that could be available when the order is placed, including shipping mode, scheduled shipping days, market, region, customer segment, transaction type, product mix and order value. It does not use actual shipping days, shipping date, delivery status or `late_delivery_risk`. The last field matches the delivery outcome in this extract and would leak the answer.

The chronological split uses 50,317 earlier orders for training and 12,580 later orders for testing. The test period starts on 10 July 2017.

| Model | ROC AUC | Average precision | Balanced accuracy | Precision | Recall |
|---|---:|---:|---:|---:|---:|
| Random forest | 0.744 | 0.836 | 0.722 | 0.885 | 0.539 |
| Logistic regression | 0.742 | 0.836 | 0.723 | 0.887 | 0.538 |
| Majority-class baseline | 0.500 | 0.574 | 0.500 | 0.574 | 1.000 |

The two fitted models are very close. At the 0.50 threshold, the random forest identifies 3,893 of 7,227 late orders in the test set and misses 3,334. Among orders it flags as late, 88.5% are late. It may be useful for prioritising orders for review, but it should not be treated as a final delivery decision. Lowering the threshold would usually catch more late orders at the cost of more false alarms.

Shipping mode has the largest permutation importance in the test set; scheduled shipping days are next. This is a predictive association, not proof that shipping mode itself causes the delay. The 100% late rate recorded for First Class should be reviewed with the shipping operation before any policy change.

## What this dataset cannot answer

The source has no supplier records, purchase orders, stock balances, warehouse inventory, raw-material usage, bills of materials or production capacity. It cannot support direct inventory replenishment, supplier performance or factory-capacity calculations. `order_profit_per_order` also changes across order items within many multi-item orders, so it has not been treated as a verified accounting profit measure.
