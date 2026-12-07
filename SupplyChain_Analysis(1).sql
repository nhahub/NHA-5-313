-- DataCo Supply Chain analysis (SQLite)
-- Detail table: fact_order_items, one row per order item.
-- dim_order contains one row per order; use it for delivery counts and rates.
-- Sales results use COMPLETE orders unless a query says otherwise.
-- Category ID is shown with category name because some names are not unique.
-- The source does not state a currency. The profit field needs confirmation
-- before it is treated as an accounting measure.

-- 01. Overall figures
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders_all_statuses,
    COUNT(*) AS total_order_lines_all_statuses,
    COUNT(DISTINCT o.customer_id) AS unique_customers_all_statuses,
    COUNT(DISTINCT f.product_card_id) AS products_ordered,
    SUM(f.order_item_quantity) AS units_all_statuses,
    ROUND(SUM(f.sales), 2) AS gross_sales_all_statuses,
    ROUND(SUM(f.order_item_discount), 2) AS discounts_all_statuses,
    ROUND(SUM(f.order_item_total), 2) AS net_order_value_all_statuses,
    COUNT(DISTINCT CASE WHEN o.order_status = 'COMPLETE' THEN o.order_id END) AS completed_orders,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.sales ELSE 0 END), 2) AS gross_sales_completed,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_item_discount ELSE 0 END), 2) AS discounts_completed,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_item_total ELSE 0 END), 2) AS net_sales_completed,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_profit_per_order ELSE 0 END), 2) AS source_reported_profit_sum_completed,
    ROUND(
      SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_item_total ELSE 0 END) /
      NULLIF(COUNT(DISTINCT CASE WHEN o.order_status = 'COMPLETE' THEN o.order_id END), 0), 2
    ) AS average_completed_order_value
FROM dim_order o
JOIN fact_order_items f ON f.order_id = o.order_id;

-- 02. Order status
SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(f.order_item_id) AS order_line_count,
    SUM(f.order_item_quantity) AS units,
    ROUND(SUM(f.sales), 2) AS gross_sales_value,
    ROUND(SUM(f.order_item_discount), 2) AS discount_value,
    ROUND(SUM(f.order_item_total), 2) AS net_order_value,
    ROUND(SUM(f.order_profit_per_order), 2) AS source_reported_profit_sum
FROM dim_order o
JOIN fact_order_items f ON f.order_id = o.order_id
GROUP BY o.order_status
ORDER BY order_count DESC;

-- 03. Monthly trend
SELECT
    substr(o.order_date, 1, 7) AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders_all_statuses,
    COUNT(DISTINCT CASE WHEN o.order_status = 'COMPLETE' THEN o.order_id END) AS completed_orders,
    SUM(f.order_item_quantity) AS units_all_statuses,
    SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_item_quantity ELSE 0 END) AS completed_units,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.sales ELSE 0 END), 2) AS completed_gross_sales,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_item_total ELSE 0 END), 2) AS completed_net_sales,
    ROUND(SUM(CASE WHEN o.order_status = 'COMPLETE' THEN f.order_profit_per_order ELSE 0 END), 2) AS completed_source_reported_profit_sum
FROM dim_order o
JOIN fact_order_items f ON f.order_id = o.order_id
GROUP BY substr(o.order_date, 1, 7)
ORDER BY order_month;

-- 04. Product categories
SELECT
    p.product_category_id,
    p.category_name,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    COUNT(f.order_item_id) AS completed_order_lines,
    SUM(f.order_item_quantity) AS completed_units,
    ROUND(SUM(f.sales), 2) AS gross_sales,
    ROUND(SUM(f.order_item_discount), 2) AS discount_value,
    ROUND(SUM(f.order_item_total), 2) AS net_sales,
    ROUND(SUM(f.order_profit_per_order), 2) AS source_reported_profit_sum,
    ROUND(SUM(f.order_profit_per_order) / NULLIF(SUM(f.order_item_total), 0), 4) AS source_profit_to_net_sales_ratio
FROM fact_order_items f
JOIN dim_order o ON o.order_id = f.order_id
JOIN dim_product p ON p.product_card_id = f.product_card_id
WHERE o.order_status = 'COMPLETE'
GROUP BY p.product_category_id, p.category_name
ORDER BY net_sales DESC;

-- 05. Markets
SELECT
    o.market,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(f.order_item_quantity) AS units_sold,
    ROUND(SUM(f.sales), 2) AS gross_sales,
    ROUND(SUM(f.order_item_discount), 2) AS discount_value,
    ROUND(SUM(f.order_item_total), 2) AS net_sales,
    ROUND(SUM(f.order_profit_per_order), 2) AS source_reported_profit_sum,
    ROUND(SUM(f.order_profit_per_order) / NULLIF(SUM(f.order_item_total), 0), 4) AS source_profit_to_net_sales_ratio
FROM dim_order o
JOIN fact_order_items f ON f.order_id = o.order_id
WHERE o.order_status = 'COMPLETE'
GROUP BY o.market
ORDER BY net_sales DESC;

-- 06. Top products
SELECT
    p.product_card_id,
    p.product_name,
    p.category_name,
    p.product_category_id,
    SUM(f.order_item_quantity) AS units_sold,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    ROUND(SUM(f.sales), 2) AS gross_sales,
    ROUND(SUM(f.order_item_discount), 2) AS discount_value,
    ROUND(SUM(f.order_item_total), 2) AS net_sales,
    ROUND(SUM(f.order_profit_per_order), 2) AS source_reported_profit_sum
FROM fact_order_items f
JOIN dim_order o ON o.order_id = f.order_id
JOIN dim_product p ON p.product_card_id = f.product_card_id
WHERE o.order_status = 'COMPLETE'
GROUP BY p.product_card_id, p.product_name, p.category_name, p.product_category_id
ORDER BY net_sales DESC
LIMIT 10;

-- 07. Customer segments
SELECT
    c.customer_segment,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(f.order_item_quantity) AS units_sold,
    ROUND(SUM(f.order_item_total), 2) AS completed_net_sales,
    ROUND(SUM(f.order_profit_per_order), 2) AS source_reported_profit_sum,
    ROUND(
      SUM(f.order_item_total) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2
    ) AS average_completed_order_value,
    ROUND(
      SUM(f.order_item_total) / NULLIF(COUNT(DISTINCT o.customer_id), 0), 2
    ) AS completed_net_sales_per_customer
FROM dim_order o
JOIN dim_customer c ON c.customer_id = o.customer_id
JOIN fact_order_items f ON f.order_id = o.order_id
WHERE o.order_status = 'COMPLETE'
GROUP BY c.customer_segment
ORDER BY completed_net_sales DESC;

-- 08. Delivery status
SELECT
    delivery_status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dim_order), 2) AS percent_of_all_orders,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipping_real END), 2) AS avg_actual_shipping_days,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipment_scheduled END), 2) AS avg_scheduled_shipping_days,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipping_real - days_for_shipment_scheduled END), 2) AS avg_delay_vs_schedule_days
FROM dim_order
GROUP BY delivery_status
ORDER BY order_count DESC;

-- 09. Shipping mode
SELECT
    shipping_mode,
    COUNT(*) AS all_orders,
    SUM(CASE WHEN delivery_status <> 'Shipping canceled' THEN 1 ELSE 0 END) AS non_canceled_orders,
    SUM(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS late_orders,
    SUM(CASE WHEN delivery_status = 'Shipping on time' THEN 1 ELSE 0 END) AS on_time_orders,
    SUM(CASE WHEN delivery_status = 'Advance shipping' THEN 1 ELSE 0 END) AS advance_orders,
    SUM(CASE WHEN delivery_status = 'Shipping canceled' THEN 1 ELSE 0 END) AS shipping_canceled_orders,
    ROUND(
      100.0 * SUM(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) /
      NULLIF(SUM(CASE WHEN delivery_status <> 'Shipping canceled' THEN 1 ELSE 0 END), 0), 2
    ) AS late_rate_pct_excluding_shipping_canceled,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipping_real END), 2) AS avg_actual_shipping_days,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipment_scheduled END), 2) AS avg_scheduled_shipping_days
FROM dim_order
GROUP BY shipping_mode
ORDER BY late_rate_pct_excluding_shipping_canceled DESC;

-- 10. Check the late-delivery risk field
WITH classified AS (
  SELECT
    CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END AS actual_late,
    CASE WHEN late_delivery_risk = 1 THEN 1 ELSE 0 END AS predicted_late
  FROM dim_order
  WHERE delivery_status <> 'Shipping canceled'
), counts AS (
  SELECT
    SUM(CASE WHEN actual_late = 1 AND predicted_late = 1 THEN 1 ELSE 0 END) AS true_positive,
    SUM(CASE WHEN actual_late = 0 AND predicted_late = 1 THEN 1 ELSE 0 END) AS false_positive,
    SUM(CASE WHEN actual_late = 1 AND predicted_late = 0 THEN 1 ELSE 0 END) AS false_negative,
    SUM(CASE WHEN actual_late = 0 AND predicted_late = 0 THEN 1 ELSE 0 END) AS true_negative
  FROM classified
)
SELECT
    true_positive,
    false_positive,
    false_negative,
    true_negative,
    ROUND(1.0 * (true_positive + true_negative) / NULLIF(true_positive + false_positive + false_negative + true_negative, 0), 4) AS accuracy,
    ROUND(1.0 * true_positive / NULLIF(true_positive + false_positive, 0), 4) AS precision,
    ROUND(1.0 * true_positive / NULLIF(true_positive + false_negative, 0), 4) AS recall
FROM counts;

-- 11. Discount bands
SELECT
    CASE
      WHEN order_item_discount_rate = 0 THEN '0%'
      WHEN order_item_discount_rate <= 0.05 THEN '>0%-5%'
      WHEN order_item_discount_rate <= 0.10 THEN '>5%-10%'
      WHEN order_item_discount_rate <= 0.15 THEN '>10%-15%'
      ELSE '>15%-25%'
    END AS discount_band,
    COUNT(*) AS order_lines,
    SUM(order_item_quantity) AS units,
    ROUND(SUM(sales), 2) AS gross_sales,
    ROUND(SUM(order_item_discount), 2) AS discount_value,
    ROUND(SUM(order_item_total), 2) AS net_sales,
    ROUND(AVG(order_item_profit_ratio), 4) AS avg_line_profit_ratio,
    ROUND(SUM(order_profit_per_order), 2) AS source_reported_profit_sum
FROM fact_order_items f
JOIN dim_order o ON o.order_id = f.order_id
WHERE o.order_status = 'COMPLETE'
GROUP BY discount_band
ORDER BY MIN(order_item_discount_rate);

-- 12. Regions
SELECT
    o.order_region,
    o.market,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    SUM(f.order_item_quantity) AS units_sold,
    ROUND(SUM(f.order_item_total), 2) AS completed_net_sales,
    ROUND(SUM(f.order_profit_per_order), 2) AS source_reported_profit_sum
FROM dim_order o
JOIN fact_order_items f ON f.order_id = o.order_id
WHERE o.order_status = 'COMPLETE'
GROUP BY o.order_region, o.market
ORDER BY completed_net_sales DESC;

-- 13. Delivery performance by market
SELECT
    market,
    COUNT(*) AS order_count,
    SUM(CASE WHEN delivery_status = 'Shipping canceled' THEN 1 ELSE 0 END) AS shipping_canceled_orders,
    SUM(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS late_orders,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipping_real END), 2) AS avg_actual_shipping_days,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipment_scheduled END), 2) AS avg_scheduled_shipping_days,
    ROUND(AVG(CASE WHEN delivery_status <> 'Shipping canceled' THEN days_for_shipping_real - days_for_shipment_scheduled END), 2) AS avg_delay_days,
    ROUND(
      100.0 * SUM(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) /
      NULLIF(SUM(CASE WHEN delivery_status <> 'Shipping canceled' THEN 1 ELSE 0 END), 0), 2
    ) AS late_rate_pct_excluding_shipping_canceled
FROM dim_order
GROUP BY market
ORDER BY late_rate_pct_excluding_shipping_canceled DESC;

-- 14. Top customers
SELECT
    c.customer_id,
    c.customer_segment,
    c.customer_city,
    c.customer_country,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    SUM(f.order_item_quantity) AS units_sold,
    ROUND(SUM(f.order_item_total), 2) AS completed_net_sales
FROM dim_customer c
JOIN dim_order o ON o.customer_id = c.customer_id
JOIN fact_order_items f ON f.order_id = o.order_id
WHERE o.order_status = 'COMPLETE'
GROUP BY c.customer_id, c.customer_segment, c.customer_city, c.customer_country
ORDER BY completed_net_sales DESC
LIMIT 20;
