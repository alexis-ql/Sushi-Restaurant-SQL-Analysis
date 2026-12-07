-- How has the restaurant's annual revenue and operating profit changed from 2015 through 2024?

SELECT year,
				SUM(gross_revenue) AS year_gross_revenue,
				SUM(operating_profit) AS year_operating_profit
FROM sushi_daily_pnl
GROUP BY year
ORDER BY year DESC;

/* 
FINDINGS:
2023 has the highest annual revenue ($1,320,097.50) and operating profit ($369, 526.28).
2020 experienced a significant decline in both revenue and operating profit compared to the prevois year, generating only $5,811.50 in operating profit.
2015 was the onlu year with a negative operating profit (-$47,068.54)
*/

-- Which menu categories generate the highest total gross profit?

SELECT category, SUM(gross_profit) AS total_gross_profit
FROM sushi_order_items
GROUP BY category
ORDER BY total_gross_profit DESC;

/* 
FINDINGS:
Rolls are the biggest gross profit contributor ($2,787,746).
Nigiri ranks second ($1,113,591.98), but its total gross profit is less than half of that of rolls.
Desserts generate the lowest total gorss profit (248,537.98).
*/


-- Which 5 individual menu items generate the highest total gross profit?

SELECT item, category, SUM(gross_profit) AS total_gross_profit
FROM sushi_order_items
GROUP BY item, category
ORDER BY total_gross_profit DESC
LIMIT 5;

/* 
FINDINGS:
California Roll generated the highest gross profit ($953,506.08).
Spicy Tuna Roll ranked second ($804,648.08).
3 of the top 5 items belong to the roll category.
*/


-- Which customer segments generate the most total revenue?

SELECT customer_segment, SUM(revenue) AS total_revenue
FROM sushi_orders
GROUP BY customer_segment
ORDER BY total_revenue DESC;

/*
FINDINGS:
Regular customers generated the highest revenue ($4,687,352.50).
Occasional customers ranked second ($3,839,547).
One-time customers generated the lowest revenue ($722,766).
*/


-- Which customer segments generate more than $1 million in revenue, and how many orders and unique customers contribute to that revenue?

SELECT c.segment,
				 COUNT(o.order_id) AS total_orders,
				 COUNT(DISTINCT o.customer_id) AS total_distinct_customers,
				 SUM(o.revenue) AS total_revenue,
				 ROUND(AVG(o.revenue), 2) AS average_order_revenue
FROM sushi_customers c
INNER JOIN sushi_orders o ON c.customer_id = o.customer_id
GROUP BY c.segment
HAVING total_revenue > 1000000
ORDER BY total_revenue DESC;

/*
FINDINGS:
Despite having fewer unique customers, regaular customers generate approximately $858,000 more revenue than occasional customers.
Occasional customers have a higher average order revnue, $110,92 comapred to 109.75.
Regular customers place significantly more orders per customer comapred to occasional ones, 129 appx. compared to 46 appx.
*/


-- Do customers who typically drink alcohol spend more per order than customers who don't?

SELECT COUNT(DISTINCT o.customer_id) AS total_distinct_customers,
				COUNT(order_id) AS total_orders,
				c.drinks_alcohol,
				SUM(o.revenue) AS total_revenue,
				ROUND(AVG(o.revenue), 2) AS average_order_revenue
FROM sushi_customers c
INNER JOIN sushi_orders o ON c.customer_id = o.customer_id
GROUP BY c.drinks_alcohol
HAVING total_distinct_customers >= 100;

/*
FINDINGS:
Customers who drink alcohol spend an average of $110.63 per order, compared with $110.00 for customers who do not.
Non-drinking customers generate more total revenue, $5.47 million compared to $3.78 million.
NON-drinking customers place more orders. Theu account for 49,697 orders versus 34,193.
*/


-- Which menu items have an average gross profit per order-item entry higher than the overall average gross profit per order-item entry?

SELECT item,
				category,
				ROUND(AVG(gross_profit), 2) AS average_gross_profit
FROM sushi_order_items
GROUP BY item, category
HAVING AVG(gross_profit) > (
				SELECT AVG(gross_profit)
				FROM sushi_order_items)
ORDER BY average_gross_profit DESC;


/*
FINDINGS:
9 menu items have average gross profit above the overall menu-item average.
4 of the 9 qualifying items belong to the roll category.
Omakase Set (15pc) has the highest average gross profit at $34.94.
*/


-- Which order channels generate the highest average customer ratings, and how much revenue do those channels generate?

SELECT r.channel,
				COUNT(r.order_id) AS total_reviews,
				ROUND(AVG(r.rating), 2) AS average_rating,
				SUM(o.revenue) AS total_revenue,
				ROUND(AVG(o.revenue), 2) AS average_order_revenue
FROM sushi_reviews r
INNER JOIN sushi_orders o ON r.order_id = o.order_id
GROUP BY r.channel
HAVING COUNT(r.order_id) >= 1000
ORDER BY average_rating DESC;


/*
FINDINGS:
Takeaway has the highest average rating at 3.72.
Dine-in generates the most revenue at approximately $1.28 million.
Delivery has the highest average order revenue ($117), but the lowest average customer rating (3.51).
*/

-- Which menu categories generate the most gross profit among regular and occasional customers?

SELECT o.customer_segment,
				i.category,
				SUM(i.gross_profit) AS total_gross_profit,
				COUNT(i.order_id) AS total_order_item_entries, 
				ROUND(AVG(i.gross_profit), 2) AS average_gross_profit
FROM sushi_orders o
INNER JOIN sushi_order_items i ON o.order_id = i.order_id
INNER JOIN sushi_customers c ON o.customer_id = c.customer_id
WHERE o.customer_segment = 'regular' OR o.customer_segment = 'occasional'
GROUP BY o.customer_segment, i.category
HAVING COUNT(i.item) >= 1000
ORDER BY total_gross_profit DESC;

/*
FINDINGS:
Rolls are the biggest gross profit contributor for both segments.
Regular customers generate more gross profit across all 7 categories.
*/


-- Which days of the week bring in the most revenue and operating profit? How does the restaurant's operating profit margin differ between days?

SELECT day_of_week,
				 COUNT(date) AS total_days,
				 SUM(gross_revenue) AS total_revenue,
				 SUM(operating_profit) AS total_operating_profit,
				 ROUND(AVG(operating_profit), 2) AS average_daily_operating_profit,
				 ROUND(SUM(operating_profit) * 100.0 / SUM(gross_revenue), 2) AS operating_margin_percentage
FROM sushi_daily_pnl d
GROUP BY day_of_week
ORDER BY total_operating_profit DESC;

/*
FINDINGS:
Saturday generates the highest operating profit, approximately $836,371, with the highest operating margin at 38.22%, thus for every $100 in revenue, approximately $38.22 remained as operating profit
Sunday is the second most profitable day, generating approximately $735,524 in operating profit.
Tuesday is the only day with negative operating profit, -1.18%, thus for every $100 in revenue, the company spent $101.18 in operating costs.
*/
