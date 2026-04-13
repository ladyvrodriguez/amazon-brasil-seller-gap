-- ============================================================
-- Amazon Brasil: Closing the Seller Network Gap
-- SQL Analysis on Walmart Brazil Marketplace Data
-- 
-- Course: Database Management | UC Irvine, Paul Merage School of Business
-- Team: Manaal Fatima, Jonathan Lee, Vanessa Rodriguez
-- Date: 2026
--
-- Business Question:
-- Which Brazilian states have the largest gap between customer
-- demand and seller supply, and how can Amazon close that gap
-- to capture market share from MercadoLibre?
--
-- Dataset: 5 tables from the Walmart Brazil marketplace
--   customers, orders, order_items, payments, sellers
-- ============================================================


-- ============================================================
-- Q1: How many customers does each state have?
--
-- Establishes the demand baseline by state.
-- SP leads with 25,915 customers, nearly 3x RJ (8,047).
-- This tells Amazon exactly how many buyers are waiting in
-- each state before a single seller decision is made.
-- ============================================================

SELECT
    customer_state,
    COUNT(DISTINCT customer_id) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;


-- ============================================================
-- Q2: How many sellers does each state have?
--
-- Maps the supply side of the seller gap.
-- SP holds 1,849 of 3,095 total sellers (60%).
-- Most states have fewer than 20 sellers.
-- Side by side with Q1, this is where the gap becomes clear.
-- ============================================================

SELECT
    seller_state,
    COUNT(DISTINCT seller_id) AS total_sellers
FROM sellers
GROUP BY seller_state
ORDER BY total_sellers DESC;


-- ============================================================
-- Q3: What is the average freight cost per state?
--
-- Quantifies the financial cost of the seller gap.
-- MA averages R$53.83 per shipment, GO R$25.51, MG R$15.01.
-- Amazon can use this to pitch sellers: locate in underserved
-- states, face less competition, serve guaranteed demand at
-- lower freight costs.
-- ============================================================

SELECT
    c.customer_state,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight_cost
FROM customers AS c
    INNER JOIN orders AS o ON c.customer_id = o.customer_id
    INNER JOIN order_items AS oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY avg_freight_cost DESC;


-- ============================================================
-- Q4: Which states have more than 1,000 customers but fewer
--     than 50 sellers?
--
-- The actionable recruitment list.
-- These states have proven buyer demand but seller supply
-- has not responded. BA: 2,093 customers / 19 sellers.
-- DF: 1,350 customers / 30 sellers. ES: 1,263 / 23. 
-- Amazon can walk into each of these states with thousands
-- of unserved buyers as a pitch to attract new sellers.
-- ============================================================

SELECT
    cust.customer_state,
    cust.total_customers,
    sell.total_sellers
FROM (
    SELECT customer_state, COUNT(DISTINCT customer_id) AS total_customers
    FROM customers
    GROUP BY customer_state
) AS cust
INNER JOIN (
    SELECT seller_state, COUNT(DISTINCT seller_id) AS total_sellers
    FROM sellers
    GROUP BY seller_state
) AS sell ON cust.customer_state = sell.seller_state
WHERE cust.total_customers > 1000
  AND sell.total_sellers < 50
ORDER BY cust.total_customers DESC;


-- ============================================================
-- Q5: What is the total revenue and average order value
--     per state?
--
-- RJ generates the highest total revenue (R$1,254.39) but
-- several mid-tier states show significant revenue with very
-- few sellers. The money is there; the infrastructure to
-- capture more of it is not.
-- ============================================================

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id)       AS total_orders,
    ROUND(SUM(p.payment_value), 2)   AS total_revenue,
    ROUND(AVG(p.payment_value), 2)   AS avg_order_value
FROM customers AS c
    INNER JOIN orders AS o ON c.customer_id = o.customer_id
    INNER JOIN payments AS p ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY total_revenue DESC;


-- ============================================================
-- Q6: Which states have a late delivery rate above 10%?
--
-- The states with the worst delivery rates are the same
-- states with the fewest sellers. AL and PI have 100% late
-- rates. BA hits 20.8%. Packages travel further, driving up
-- both cost and time. Amazon closes this gap by recruiting
-- local sellers first, not by improving logistics from
-- distant warehouses.
-- ============================================================

SELECT
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN 1 ELSE 0
    END) AS late_orders,
    ROUND(
        SUM(CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(o.order_id), 1
    ) AS late_pct
FROM customers AS c
    INNER JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING late_pct > 10
ORDER BY late_pct DESC;


-- ============================================================
-- Q7: What is the most common payment method per state?
--
-- Credit card dominates nationally (74%) but UPI is
-- significant at 19%, and voucher usage is highest in
-- northeastern states. Payment preference varies by region.
-- Walmart failed in part by not adapting to Brazilian payment
-- culture. This query ensures Amazon does not repeat
-- that mistake.
-- ============================================================

SELECT
    c.customer_state,
    p.payment_type,
    COUNT(p.payment_type) AS payment_count
FROM customers AS c
    INNER JOIN orders AS o ON c.customer_id = o.customer_id
    INNER JOIN payments AS p ON o.order_id = p.order_id
GROUP BY c.customer_state, p.payment_type
ORDER BY c.customer_state, payment_count DESC;


-- ============================================================
-- Q8: Which states have average freight costs above the
--     national average?
--
-- Uses a subquery to calculate a national freight baseline
-- and flags every state above it. MA (R$53.83) and GO
-- (R$25.51) are Amazon's most urgent markets.
-- Measurable KPI: bring each flagged state's average freight
-- below the national average within 12 months of seller
-- recruitment.
-- ============================================================

SELECT
    c.customer_state,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight_cost
FROM customers AS c
    INNER JOIN orders AS o ON c.customer_id = o.customer_id
    INNER JOIN order_items AS oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
HAVING AVG(oi.freight_value) > (
    SELECT AVG(freight_value)
    FROM order_items
)
ORDER BY avg_freight_cost DESC;


-- ============================================================
-- Q9: Which sellers fulfill the highest number of orders?
--
-- Almost every top performer is in SP. No top sellers exist
-- in the high-gap states. The profile of a top seller in SP
-- becomes the criteria for identifying and onboarding the
-- right sellers in underserved states.
-- ============================================================

SELECT
    s.seller_id,
    s.seller_state,
    s.seller_city,
    COUNT(oi.order_id)           AS total_orders_fulfilled,
    ROUND(SUM(oi.price), 2)      AS total_revenue_generated
FROM sellers AS s
    INNER JOIN order_items AS oi ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_state, s.seller_city
ORDER BY total_orders_fulfilled DESC;


-- ============================================================
-- Q10: Which states have above-average order count but
--      below-average seller count?
--
-- The final strategic deliverable. Isolates the exact states
-- where the gap is most critical: proven demand, structurally
-- insufficient supply. Amazon leadership can take this list
-- directly into seller recruitment campaigns, logistics
-- planning, and regional investment decisions.
-- ============================================================

SELECT
    customer_state,
    total_orders,
    total_sellers
FROM (
    SELECT
        c.customer_state,
        COUNT(o.order_id)    AS total_orders,
        COUNT(s.seller_id)   AS total_sellers
    FROM customers AS c
        INNER JOIN orders AS o ON c.customer_id = o.customer_id
        INNER JOIN order_items AS oi ON o.order_id = oi.order_id
        INNER JOIN sellers AS s ON oi.seller_id = s.seller_id
    GROUP BY c.customer_state
) AS state_summary
WHERE total_orders > (
    SELECT AVG(total_orders)
    FROM (
        SELECT COUNT(order_id) AS total_orders
        FROM orders
        GROUP BY customer_id
    ) AS order_avg
)
AND total_sellers < (
    SELECT AVG(total_sellers)
    FROM (
        SELECT COUNT(seller_id) AS total_sellers
        FROM sellers
        GROUP BY seller_state
    ) AS seller_avg
)
ORDER BY total_orders DESC;
