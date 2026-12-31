# QamarPay warehouse: data dictionary

**Database:** `payments` on Neon (PostgreSQL), the company warehouse.
**Data:** simulated. The source is **BankSim**, a synthetic card-payments dataset generated from statistics of real Spanish card payments (594,643 payments, 4,112 customers, 50 merchants, 180 days).
**Loaded by:** `load_warehouse.py`. The chargeback table and the merchant risk table are derived by the fixed rules below.

## Overview

| Schema.table | One row is | Rows | Key |
| --- | --- | --- | --- |
| `raw.banksim_payments` | One payment, exactly as in `banksim.csv` | 594,643 | none |
| `core.customers` | One customer (cardholder) | 4,112 | `customer_id` |
| `core.merchants` | One merchant (shop or website) | 50 | `merchant_id` |
| `core.transactions` | One card payment | 594,643 | `transaction_id` |
| `core.chargebacks` | One dispute raised by a customer | 24,053 | `chargeback_id` |
| `core.merchant_risk` | One merchant, with totals | 50 | `merchant_id` |
| `public.transactions` | Day 1 practice sample (unchanged) | 1,000 | none |

```
core.customers 1 ──< core.transactions >── 1 core.merchants
                          │ 1
                          │
                          0..1 core.chargebacks

core.merchants 1 ── 1 core.merchant_risk
```

## raw.banksim_payments

| Column | Type | Meaning |
| --- | --- | --- |
| `step` | integer | Simulation day, 0 to 179 |
| `customer` | text | Customer ID, e.g. `C1093826151` |
| `age` | text | Age band code: 0 = 18 or younger, 1 = 19-25, 2 = 26-35, 3 = 36-45, 4 = 46-55, 5 = 56-65, 6 = over 65, U = unknown |
| `gender` | text | F = female, M = male, E = enterprise (a company card), U = unknown |
| `zipcode_ori` | text | Customer postal code; always 28007 |
| `merchant` | text | Merchant ID, e.g. `M348934600` |
| `zip_merchant` | text | Merchant postal code; always 28007 |
| `category` | text | Merchant business type as in the source, e.g. `es_food` |
| `amount` | numeric(12,2) | Payment amount in euros |
| `fraud` | smallint | 1 = fraud, 0 = legitimate |

## core.customers

| Column | Type | Meaning |
| --- | --- | --- |
| `customer_id` | text | Primary key. Customer ID |
| `age_band` | text | Age band code from the source (see above) |
| `age_band_label` | text | Readable age band, e.g. `26-35` |
| `gender` | text | Gender code from the source |
| `gender_label` | text | Readable gender: Female, Male, Enterprise, Unknown |

Each customer has exactly one age band and gender in the source.

## core.merchants

| Column | Type | Meaning |
| --- | --- | --- |
| `merchant_id` | text | Primary key. Merchant ID |
| `category` | text | Source category code, e.g. `es_transportation` |
| `category_name` | text | Readable category, e.g. `Transportation` |

Each merchant has exactly one category. The 15 categories are: Transportation, Food, Health, Wellness and beauty, Fashion, Bars and restaurants, Hypermarkets, Sports and toys, Tech, Home, Hotel services, Other services, Digital content, Travel, Leisure.

## core.transactions

| Column | Type | Meaning |
| --- | --- | --- |
| `transaction_id` | bigint | Primary key. Row number in `banksim.csv`, starting at 1 |
| `day_no` | smallint | Day number from the source (`step`), 0 to 179 |
| `payment_date` | date | Calendar date = 1 July 2026 + `day_no`. Range: 1 Jul 2026 to 27 Dec 2026. The source has no time of day |
| `customer_id` | text | Foreign key to `core.customers` |
| `merchant_id` | text | Foreign key to `core.merchants` |
| `amount` | numeric(12,2) | Payment amount in euros. 52 payments have amount 0 |
| `is_fraud` | boolean | `true` = the payment was labelled as fraud |

Note: the category is **not** stored here. Join `core.merchants` to get it.

## core.chargebacks

A **chargeback** is a customer asking their bank to reverse a payment.

| Column | Type | Meaning |
| --- | --- | --- |
| `chargeback_id` | integer | Primary key |
| `transaction_id` | bigint | Foreign key to `core.transactions`. Unique: a payment has at most one chargeback |
| `opened_date` | date | Day the dispute was opened, 3 to 45 days after the payment |
| `reason` | text | One of: `Fraudulent transaction`, `Goods or services not received`, `Duplicate charge`, `Incorrect amount` |
| `status` | text | `Open` = still being investigated; `Won` = decided for the merchant (merchant keeps the money); `Lost` = decided for the customer (money returned to the customer) |
| `resolved_date` | date | Day the dispute was decided, 7 to 30 days after opening. `NULL` while `Open` |
| `amount` | numeric(12,2) | Disputed amount in euros, equal to the payment amount |

**How it was derived (fixed rules, same result on every load):**

1. A fraudulent payment gets a chargeback with 85% probability, always with reason `Fraudulent transaction`.
2. A legitimate payment gets a chargeback with 3% probability, with reason `Goods or services not received` (40%), `Duplicate charge` (30%) or `Incorrect amount` (30%).
3. Status for fraud chargebacks: Lost 80%, Won 10%, Open 10%. For other chargebacks: Lost 35%, Won 20%, Open 45%.
4. The "random" choices come from a hash of the payment, so they never change between runs.

Result after loading: 24,053 chargebacks (6,083 on fraudulent payments, 17,970 on legitimate payments).

## core.merchant_risk

| Column | Type | Meaning |
| --- | --- | --- |
| `merchant_id` | text | Primary key, foreign key to `core.merchants` |
| `category_name` | text | Readable category |
| `payments` | integer | Number of payments to this merchant |
| `fraud_payments` | integer | Number of those payments labelled fraud |
| `total_amount` | numeric(14,2) | Sum of all payment amounts (EUR) |
| `fraud_amount` | numeric(14,2) | Sum of amounts of fraudulent payments (EUR) |
| `fraud_rate_pct` | numeric(6,2) | 100 × fraud_payments ÷ payments |
| `chargebacks` | integer | Number of chargebacks on this merchant's payments |
| `chargeback_amount` | numeric(14,2) | Sum of disputed amounts (EUR) |
| `chargebacks_lost` | integer | Chargebacks with status `Lost` |

## public.transactions (Day 1 sample)

Your first table from 30 Dec 2026: 1,000 sample payments with columns `step`, `customer`, `merchant`, `category`, `amount`, `fraud` (integer 0/1). It has more fraud than the full data (50 of 1,000). It is kept unchanged so your first dashboard still works. Use `core` tables for company work.

## Key figures (full data)

| Figure | Value |
| --- | --- |
| Payments | 594,643 |
| Fraudulent payments | 7,200 (1.211%) |
| Total amount | EUR 22,531,103.73 |
| Fraud amount | EUR 3,822,671.17 |
| Average payment | EUR 37.89 |
| Average fraudulent payment | EUR 530.93 |
| Average legitimate payment | EUR 31.85 |
| Merchants with at least one fraud | 30 of 50 |
