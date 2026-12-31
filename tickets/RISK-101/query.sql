-- RISK-101: Baseline fraud numbers for the full payment history
-- Warehouse: Neon PostgreSQL, database "payments", schema "core"

-- 1. Overall baseline
select count(*) as total_transactions from core.transactions;

select count(*) filter (where is_fraud) as total_fraud_transactions from core.transactions;

select sum(amount) as total_amount from core.transactions;

select sum(amount) as fraud_amount from core.transactions where is_fraud;

select min(payment_date) as start_date, max(payment_date) as end_date from core.transactions; 

select count(*) filter (where is_fraud)::numeric/count(*) as fraud_rate from core.transactions;

-- 2. Average payment size: fraud vs legitimate

select round(avg(amount),2) as avg_payment_size from core.transactions;
select round(avg(amount) filter (where is_fraud),2) as avg_fraud_payment_size from core.transactions;

-- 3. Fraud by category
select count(*) as fraud_count,m.category_name from core.transactions t join core.merchants m on t.merchant_id=m.merchant_id where t.is_fraud group by m.category_name order by fraud_count desc;

-- 4. Sanity check: category totals vs overall total

with category_totals as (
    select count(*) as total_transactions, m.category_name from core.transactions t join core.merchants m on t.merchant_id=m.merchant_id group by m.category_name
)
select sum(total_transactions) as total_transactions from category_totals;

select count(*) as total_transactions from core.transactions;
