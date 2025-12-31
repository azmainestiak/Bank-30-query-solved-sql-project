create table bank_customers
(
	customer_id serial primary key,
	full_name varchar(30),
	age int,
	gender varchar(10),
	city varchar(20),
	account_type varchar(30),
	account_balance numeric(10,2),
	account_open_date date
);

CREATE TABLE bank_transactions (
    transaction_id INT PRIMARY KEY,
    customer_id INT,
    transaction_date DATE,
    transaction_type VARCHAR(20),
    amount NUMERIC(12,2),
    channel VARCHAR(20),
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES bank_customers(customer_id)
);


select * from bank_customers;

select * from bank_transactions;

--🟢 BASIC LEVEL (1–10)


--1. List all distinct cities where customers live

select distinct city
from bank_customers;

--2. Count total number of bank customers

select count(*) as total_customers
from bank_customers;


--3. Find average account balance

select avg(account_balance) as average_account_balance
from bank_customers;


--4. Customers with balance above 10,000

select * from bank_customers
where account_balance > 10000;



--5. Count customers by account type

select account_type, count(*)
from bank_customers
group by account_type;



--6. Find all failed transactions

SELECT *
FROM bank_transactions
WHERE status = 'Failed';


--7. List distinct transaction types


select distinct transaction_type
from bank_transactions;



--8. Count total number of transactions

select count(*) as total_transactions
from bank_transactions;


--9. Find oldest account opening date

select min(account_open_date) as oldest_account
from bank_customers;



--10. Customers aged above 60

select * from bank_customers
where age > 60;



--11. Total transaction amount by transaction type

select transaction_type, sum(amount) as total_transaction
from bank_transactions
group by transaction_type;




--12. Average transaction amount per channel.

select channel, avg(amount) as avg_transaction
from bank_transactions
group by channel;



--13. Number of transactions per city

select c.city, count(t.transaction_id) as transaction_count
from bank_customers c
join
bank_transactions t
On c.customer_id = t.customer_id
group by c.city;


--14. Customers who never made any transaction


select c.customer_id, c.full_name
from bank_customers c
left join
bank_transactions t
on c.customer_id = t.customer_id
where t.transaction_id is null;



--15. Total deposits vs withdrawals

SELECT transaction_type, SUM(amount) AS total_amount
FROM bank_transactions
WHERE transaction_type IN ('Deposit', 'Withdrawal')
GROUP BY transaction_type;




select * from bank_customers;

select * from bank_transactions;

--16. Top 10 customers by total transaction amount

select c.customer_id, c.full_name, sum(t.amount) as total_spend
from bank_customers c
join
bank_transactions t
On c.customer_id = t.customer_id
group by c.customer_id, c.full_name
order by total_spend desc limit 10;



--17. Monthly transaction volume trend

select date_trunc('month', transaction_date) as month,
count(*) as transaction_count
from bank_transactions
group by month
order by month;




--18. Average account balance by city

select city, avg(account_balance) as avg_act_balance_per_city
from bank_customers
group by city;



--19. Customers with more than 10 transactions

SELECT customer_id, COUNT(*) AS txn_count
FROM bank_transactions
GROUP BY customer_id
HAVING COUNT(*) > 10;


--20. Transaction success rate (%)

SELECT
    100.0 * COUNT(*) FILTER (WHERE status = 'Success') / COUNT(*) AS success_rate
FROM bank_transactions;



--21. Rank customers by total transaction amount

select c.customer_id, c.full_name,

sum(t.amount) as total_amount,

	RANK () over (order by sum(t.amount)DESC) as rank
	from bank_customers c
	join
	bank_transactions t
	ON c.customer_id = t.customer_id
	group by c.customer_id, c.full_name;





--22. Highest-spending customer per city
WITH city_spending AS (
    SELECT c.city,
           c.customer_id,
           c.full_name,
           SUM(t.amount) AS total_amount
    FROM bank_customers c
    JOIN bank_transactions t
    ON c.customer_id = t.customer_id




--23. Percentage contribution of each transaction type

SELECT transaction_type,
       SUM(amount) AS total_amount,
       100.0 * SUM(amount) / SUM(SUM(amount)) OVER () AS percentage
FROM bank_transactions
GROUP BY transaction_type;


--24. Detect unusually high transactions (outliers)

SELECT *
FROM bank_transactions
WHERE amount >
(
    SELECT AVG(amount) + 2 * STDDEV(amount)
    FROM bank_transactions
);



--25. Moving average of daily transaction amounts (7-day)
SELECT transaction_date,
       SUM(amount) AS daily_total,
       AVG(SUM(amount)) OVER (
           ORDER BY transaction_date
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) AS moving_avg_7_days
FROM bank_transactions
GROUP BY transaction_date
ORDER BY transaction_date;






--26. Inactive customers (no transactions in last 6 months)

SELECT c.customer_id, c.full_name
FROM bank_customers c
LEFT JOIN bank_transactions t
ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.full_name
HAVING MAX(t.transaction_date) < CURRENT_DATE - INTERVAL '6 months'
   OR MAX(t.transaction_date) IS NULL;



--27. Monthly growth rate of transaction amounts

WITH monthly_revenue AS (
    SELECT DATE_TRUNC('month', transaction_date) AS month,
           SUM(amount) AS total_amount
    FROM bank_transactions
    GROUP BY month
)
SELECT month,
       total_amount,
       LAG(total_amount) OVER (ORDER BY month) AS previous_month,
       ROUND(
           100.0 * (total_amount - LAG(total_amount) OVER (ORDER BY month))
           / LAG(total_amount) OVER (ORDER BY month), 2
       ) AS growth_rate_percent
FROM monthly_revenue;



--28. Top transaction channel per city
WITH channel_usage AS (
    SELECT c.city,
           t.channel,
           COUNT(*) AS txn_count
    FROM bank_customers c
    JOIN bank_transactions t
    ON c.customer_id = t.customer_id
    GROUP BY c.city, t.channel
)
SELECT *
FROM (
    SELECT *,
           RANK() OVER (PARTITION BY city ORDER BY txn_count DESC) AS rnk
    FROM channel_usage
) ranked
WHERE rnk = 1;


--29. Customer lifetime value (total transaction amount)

SELECT c.customer_id,
       c.full_name,
       SUM(t.amount) AS lifetime_value
FROM bank_customers c
JOIN bank_transactions t
ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.full_name;


--30. Bank analytics summary view (dashboard-ready)

CREATE VIEW bank_analytics_dashboard AS
SELECT
    c.city,
    c.account_type,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_transaction_amount,
    AVG(c.account_balance) AS avg_account_balance
FROM bank_customers c
LEFT JOIN bank_transactions t
ON c.customer_id = t.customer_id
GROUP BY c.city, c.account_type;

