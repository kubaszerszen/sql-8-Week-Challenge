
- Ex. 1 What is the total amount each customer spent at the restaurant?
SELECT s.customer_id , SUM(m.price) FROM dannys_diner.sales AS s
INNER JOIN dannys_diner.menu m on s.product_id = m.product_id
GROUP BY s.customer_id;

-- Ex. 2 How many days has each customer visited the restaurant?
SELECT customer_id, COUNT(DISTINCT order_date) AS days_visited FROM dannys_diner.sales
GROUP BY customer_id;

-- Ex. 3 What was the first item from the menu purchased by each customer?

with ranked AS (
    SELECT
        customer_id,
        order_date,
        product_id,
        DENSE_RANK() OVER(
            PARTITION BY sales.customer_id
            ORDER BY sales.order_date
            ) AS rnk
    FROM dannys_diner.sales
)

SELECT DISTINCT customer_id, order_date, product_name FROM ranked
INNER JOIN menu on ranked.product_id = menu.product_id
WHERE rnk = 1
ORDER BY customer_id;
-- Ex. 4 What is the most purchased item on the menu and how many times was it purchased by all customers?

SELECT menu.product_name, COUNT(*) AS times_ordered
FROM sales
INNER JOIN menu ON sales.product_id = menu.product_id
GROUP BY menu.product_name
ORDER BY times_ordered DESC
LIMIT 1;

-- Ex. 5 Which item was the most popular for each customer?

with ranked AS (
    SELECT customer_id,
           product_id,
           COUNT(*) AS times_ordered,
           DENSE_RANK() OVER(PARTITION BY customer_id ORDER BY COUNT(*) DESC) AS rnk
               FROM sales
               GROUP BY customer_id, product_id
)
SELECT * FROM ranked
WHERE rnk = 1
ORDER BY customer_id;

-- Ex 6 Which item was purchased first by the customer after they became a member?

WITH ranked AS (SELECT sales.customer_id,
                       sales.product_id,
                       sales.order_date,
                       DENSE_RANK() OVER(PARTITION BY sales.customer_id ORDER BY order_date) AS rnk
                FROM sales
                         INNER JOIN members ON sales.customer_id = members.customer_id
                WHERE sales.order_date >= members.join_date)

SELECT * FROM ranked
WHERE rnk = 1;

--Ex 7 Which item was purchased just before the customer became a member?

WITH ranked AS (SELECT sales.customer_id,
                       sales.product_id,
                       sales.order_date,
                       DENSE_RANK() OVER(PARTITION BY sales.customer_id ORDER BY order_date DESC) AS rnk
                FROM sales
                         INNER JOIN members ON sales.customer_id = members.customer_id
                WHERE sales.order_date < members.join_date)

SELECT * FROM ranked
WHERE rnk = 1;

-- Ex 8 What is the total items and amount spent for each member before they became a member?

WITH ranked AS (SELECT sales.customer_id,
                       COUNT(*) AS total_items,
                       SUM(price) AS total_price
                FROM sales
                         INNER JOIN members ON sales.customer_id = members.customer_id
                         INNER JOIN menu ON sales.product_id = menu.product_id
                WHERE sales.order_date < members.join_date
                GROUP BY sales.customer_id)

SELECT * FROM ranked;

--Ex 9 If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?


SELECT customer_id,
       SUM(CASE
           WHEN product_name = 'sushi' THEN price * 20
           ELSE price * 10
       END) AS points
FROM sales
INNER JOIN menu ON sales.product_id = menu.product_id
GROUP BY customer_id
ORDER BY points DESC;

-- Ex 10 In the first week after a customer joins the program (including their join date)
-- they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?

SELECT sales.customer_id,
       SUM(CASE
           WHEN order_date >= join_date AND order_date <= join_date + 6 THEN price * 20
           WHEN product_name = 'sushi' THEN price * 20
           ELSE price * 10
       END) AS points
FROM sales
INNER JOIN menu ON sales.product_id = menu.product_id
INNER JOIN members ON sales.customer_id = members.customer_id
WHERE order_date < '2021-02-01'
GROUP BY sales.customer_id
ORDER BY points DESC;


-- BONUS QUESTIONS

SELECT sales.customer_id,
       order_date,
       product_name,
       price,
       CASE
           WHEN order_date >= join_date THEN 'Y'
           ELSE 'N'
       END AS member
FROM sales
FULL JOIN members ON members.customer_id = sales.customer_id
INNER JOIN menu ON menu.product_id = sales.product_id
ORDER BY customer_id,order_date,product_name ASC

-- WITH ranking
WITH joined AS
    (
SELECT sales.customer_id,
       order_date,
       product_name,
       price,
       CASE
           WHEN order_date >= join_date THEN 'Y'
           ELSE 'N'
       END AS member
FROM sales
FULL JOIN members ON members.customer_id = sales.customer_id
INNER JOIN menu ON menu.product_id = sales.product_id)


SELECT *,
       CASE
           WHEN member = 'Y' THEN DENSE_RANK() OVER(
               PARTITION BY customer_id, member
               ORDER BY order_date) END AS ranking

FROM joined
ORDER BY customer_id, order_date, product_name