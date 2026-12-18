<div align="center">

# Retail Sales SQL Analysis

**Commercial performance, customer retention, and value segmentation for a multi-category retailer**

[![SQL](https://img.shields.io/badge/SQL-SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://www.sqlite.org/)
[![Domain](https://img.shields.io/badge/Domain-Retail%20Analytics-0F6E56?style=for-the-badge)](#what-this-project-answers)
[![Grain](https://img.shields.io/badge/Window-Jan%202025%20%E2%80%93%20Dec%202026-1F4B99?style=for-the-badge)](#dataset)

[![Orders](https://img.shields.io/badge/Orders-003B57?style=flat-square)](#dataset)
[![Products](https://img.shields.io/badge/Products-0F6E56?style=flat-square)](#dataset)
[![Payments](https://img.shields.io/badge/Payments-1F4B99?style=flat-square)](#02--commercial-performance)
[![Behavioural events](https://img.shields.io/badge/Behavioural%20events-0E7490?style=flat-square)](#03--growth-retention-and-customer-value)
[![Cohorts](https://img.shields.io/badge/Cohorts-6D28D9?style=flat-square)](#03--growth-retention-and-customer-value)
[![RFM](https://img.shields.io/badge/RFM-B45309?style=flat-square)](#metric-rules)
[![ABC](https://img.shields.io/badge/ABC-9F1239?style=flat-square)](#03--growth-retention-and-customer-value)

</div>

---

This project turns a six-table retail extract into a decision-ready SQL analysis. Revenue is limited to **delivered** orders. The work then asks where growth comes from, who comes back, which products carry the catalogue, and which customers are worth a different marketing treatment.

The SQL is written for **SQLite** (`STRFTIME`, `JULIANDAY`, `NTILE`, window functions).

## Contents

- [What this project answers](#what-this-project-answers)
- [Headline results](#headline-results)
- [Repository](#repository)
- [Dataset](#dataset)
- [Metric rules](#metric-rules)
- [01 · Data trust](#01--data-trust)
- [02 · Commercial performance](#02--commercial-performance)
- [03 · Growth, retention, and customer value](#03--growth-retention-and-customer-value)
- [How to run](#how-to-run)
- [Notes before you reuse a query](#notes-before-you-reuse-a-query)

## What this project answers

| # | Business question | Query file | Technique |
| --- | --- | --- | --- |
| — | Do order headers match their line items? | `Step-1-Sanity_Check.sql` | Reconciliation |
| 1 | What revenue did delivered orders produce? | `Step-2-Business_Queries.sql` | Filtered aggregation |
| 2 | Which products lead delivered sales? | `Step-2-Business_Queries.sql` | Join + rank |
| 3 | Who orders more than once, and from which city? | `Step-2-Business_Queries.sql` | `HAVING` |
| 4 | How do delivered sales move by month? | `Step-2-Business_Queries.sql` | Date bucket |
| 5 | What is the average delivered order value? | `Step-2-Business_Queries.sql` | `AVG` |
| 6 | How do customers pay, and how long until they order again? | `Step-2-Business_Queries.sql` | Mix + `LAG` |
| 7 | What share of revenue does each category hold? | `Step-2-Business_Queries.sql` | Window share |
| 8 | Where do users drop from login to purchase? | `Step-3-Business_Problem_Insights.sql` | Funnel flags |
| 9 | What share of a month’s buyers return the next month? | `Step-3-Business_Problem_Insights.sql` | Month-to-month retention |
| 10 | Do acquisition cohorts stay active in months 1–3? | `Step-3-Business_Problem_Insights.sql` | Cohort matrix |
| 11 | What is month-on-month growth and the running total? | `Step-3-Business_Problem_Insights.sql` | `LAG` + running sum |
| 12 | Is monthly volume new buyers or return orders? | `Step-3-Business_Problem_Insights.sql` | `ROW_NUMBER` |
| 13 | What share of buyers repeat, and what share look churned? | `Step-3-Business_Problem_Insights.sql` | 90-day churn |
| 14 | How sticky is the app or site (DAU / MAU)? | `Step-3-Business_Problem_Insights.sql` | Stickiness |
| 15 | Which products should be stocked and watched first? | `Step-3-Business_Problem_Insights.sql` | ABC (70 / 90) |
| 16 | Which customers are Champions, At Risk, Lost, or Regular? | `Step-3-Business_Problem_Insights.sql` | RFM quartiles |
| 17 | What have buyers spent and ordered so far? | `Step-3-Business_Problem_Insights.sql` | Observed LTV |

```mermaid
flowchart LR
    A[Six source tables] --> B[Step 1<br/>Trust the totals]
    B --> C[Step 2<br/>Revenue, mix, repeat]
    C --> D[Step 3<br/>Funnel, cohorts, RFM, ABC]
    D --> E[Assortment, retention,<br/>and campaign segments]
```

## Headline results

Figures below follow the same rules as the SQL: **delivered orders only**, unless a row says otherwise. Amounts in the files are unlabelled numerics; price points, UPI, COD, and Indian cities make rupees the right reading. Churn uses **18 December 2026** as “today”, which is what `JULIANDAY('now')` returns if the repeat-and-churn query is run on that date.

| | |
| --- | --- |
| **Delivered revenue** | ₹748,551 across **204** orders |
| **Average order value** | ₹3,669.37 |
| **Orders kept out of revenue** | 27 returned · 19 cancelled |
| **Buyers with a delivered order** | 90 of 100 registered users |
| **Repeat rate** | **71.1%** (64 buyers placed a second delivered order) |
| **Typical gap between delivered orders** | **164.5 days** |
| **90-day churn** | **66.7%** (60 of 90), as of 18 Dec 2026 |
| **Observed value per buyer** | ₹8,317 average spend · 2.27 orders |
| **Category leader** | Electronics, **32.0%** of delivered line revenue |
| **Class A catalogue** | **8 of 20** products account for the first 70% of product revenue |

**What the pattern says**

- Repeat purchase is common, but it is **not a next-month habit**. Next-month retention of delivered buyers runs from **0% to 30%** across the 24 months. A 71% lifetime repeat rate and a 164.5-day average gap describe the same customers on two different clocks.
- Later 2026 volume leans on people who already bought. June 2026 has **0** first-time delivered orders and **5** return orders. October 2026 is the peak delivered month in the series (₹61,213) and is still majority return orders (4 new, 11 return).
- Month-on-month delivered revenue swings hard: the weakest step is **−52.1%** (Feb 2026) and the strongest is **+120.7%** (Oct 2026). The running total closes at ₹748,551.
- **Smartwatch** is the top delivered SKU (₹108,469), ahead of Mixer Grinder and Winter Jacket. Category shares: Electronics 32.0%, Fashion 23.1%, Home 19.4%, Grocery 13.2%, Beauty 12.4%.
- The event funnel is **not** a session drop-off. Almost every tracked user eventually logs in, views, carts, and purchases (view → purchase **93.9%** on a user-ever basis). Use it as coverage of the event log. A session-level funnel would be a different question.
- Payment value, across **all** order statuses, is led by NetBanking (₹260,636), then COD, UPI, and Card. That query does not filter to delivered orders.

## Repository

```text
Retail_Sales_SQL_Analysis/
├── README.md
├── Step-1-Sanity_Check.sql              Data integrity
├── Step-2-Business_Queries.sql          Revenue, products, payments, repeat timing
├── Step-3-Business_Problem_Insights.sql Funnel through lifetime value
└── Datasets/
    ├── users.csv
    ├── products.csv
    ├── orders.csv
    ├── order_items.csv
    ├── payments.csv
    └── events.csv
```

There is no load script in the repo. [How to run](#how-to-run) creates a local SQLite database from the CSVs. Each SQL file is a sequence of statements separated for reading; run one statement at a time.

## Dataset

Practice retail extract: **100** customers, **20** products, **250** orders, **444** line items, **250** payments, **1,886** events.

| | |
| --- | --- |
| **Order window** | 1 Jan 2025 → 15 Dec 2026 (all 24 months present) |
| **Signup window** | 15 Feb 2024 → 22 Sep 2026 |
| **Event window** | 1 Jan 2025 → 15 Dec 2026 |
| **Order status** | Delivered 204 · Returned 27 · Cancelled 19 |
| **Categories** | Electronics, Fashion, Home, Grocery, Beauty (4 SKUs each) |
| **Cities** | Ahmedabad, Bengaluru, Chennai, Delhi, Hyderabad, Jaipur, Kolkata, Lucknow, Mumbai, Pune |
| **Acquisition** | Organic 23 · Facebook Ads 20 · Instagram 16 · Google Ads 14 · Email 14 · Referral 13 |
| **Payment methods** | COD 65 · Card 63 · NetBanking 62 · UPI 60 |
| **Events** | view 935 · login 400 · add_to_cart 320 · purchase 231 · 99 distinct users |

`users.acquisition_channel`, `users.signup_date`, and `products.cost` are in the extract. The current queries do not use them, so channel ROI and margin are not part of these results.

`users` includes name and email. They are synthetic (`@example.com`) and are only joined so repeat-buyer lists can show a name and city.

### Tables

```mermaid
erDiagram
    users ||--o{ orders : places
    users ||--o{ events : triggers
    orders ||--|{ order_items : contains
    orders ||--|| payments : "is paid by"
    products ||--o{ order_items : "is sold as"

    users {
        int user_id PK
        text name
        text email
        text city
        date signup_date
        text acquisition_channel
    }
    products {
        int product_id PK
        text product_name
        text category
        numeric price
        numeric cost
    }
    orders {
        int order_id PK
        int user_id FK
        date order_date
        text status
        numeric amount
    }
    order_items {
        int item_id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric amount
    }
    payments {
        int payment_id PK
        int order_id FK
        text payment_method
        numeric amount
        date paid_date
    }
    events {
        int event_id PK
        int user_id FK
        text event_name
        datetime event_time
    }
```

| Table | Grain | Rows | Role in the analysis |
| --- | --- | ---: | --- |
| `users` | One person | 100 | Name, city, signup, acquisition channel |
| `products` | One SKU | 20 | Name, category, list price, cost |
| `orders` | One order header | 250 | Date, status, header amount. Revenue source for order-level metrics |
| `order_items` | One line | 444 | Quantity and line amount. Source for product, category, and ABC |
| `payments` | One payment | 250 | Method, amount, paid date. One row per order in this extract |
| `events` | One action | 1,886 | `login`, `view`, `add_to_cart`, `purchase` |

**Keys.** `orders.user_id` → `users`. `order_items.order_id` → `orders`. `order_items.product_id` → `products`. `payments.order_id` → `orders`. `events.user_id` → `users`. Five registered users never appear on an order. Five more have orders, but none of those orders are delivered. Ninety-nine users appear in events.

## Metric rules

These definitions are what the queries implement. Read a number against this list before comparing it to a dashboard.

| Metric | Definition used here |
| --- | --- |
| **Revenue** | Sum of `orders.amount` where `status = 'Delivered'`. Returned and cancelled orders are excluded. |
| **Product and category revenue** | Sum of `order_items.amount` on delivered orders. Header and lines reconcile (see Step 1). |
| **Average order value** | Mean delivered header amount. |
| **Repeat buyer** | A user with more than one delivered order. |
| **Days between orders** | Mean gap between consecutive delivered orders for the same user. |
| **Month** | `YYYY-MM` from `order_date` or `event_time`. |
| **Next-month retention** | Distinct delivered buyers in month *t* who also have a delivered order in month *t+1*, divided by buyers in *t*. |
| **Cohort** | Month of a user’s **first delivered** order. M1 / M2 / M3 are the share of that cohort with any delivered order 1, 2, or 3 months later. |
| **New vs returnee** | The first delivered order (by date, then `order_id`) is new. Every later delivered order is a returnee **order**, not a distinct-user count. |
| **Repeat rate** | Delivered buyers with 2+ orders ÷ all delivered buyers. |
| **Churn** | Delivered buyers whose last delivered order is **more than 90 days** before the day the query runs. Confirm the window with the business before treating it as official churn. |
| **Stickiness** | Average daily active users ÷ monthly active users, from `events`. |
| **ABC** | Products ranked by delivered line revenue. **A** until cumulative revenue reaches 70%, **B** until 90%, **C** after that. |
| **RFM** | Quartiles (`NTILE(4)`) on delivered buyers. Score **4 is best**: most recent, most frequent, highest spend. |
| **LTV in this project** | Average **observed** delivered spend and average order count per buyer. It is not a predicted remaining lifetime. |

### RFM segments

| Segment | Rule |
| --- | --- |
| **Champion** | Recency, frequency, and monetary scores are all 3 or 4 |
| **At Risk** | Recency is 1 or 2, frequency is 3 or 4 |
| **Lost** | Recency is 1 or 2 and frequency is 1 or 2 |
| **Regular** | Everyone else, including recent buyers who are not yet frequent or high-spend |

Quartile ties break on `user_id`. With only 90 buyers, a one-point score move can change a segment. Use the segments to **prioritise a campaign list**, and check the underlying recency days, order count, and spend before spending media money.

---

## 01 · Data trust

**File:** [`Step-1-Sanity_Check.sql`](Step-1-Sanity_Check.sql)

The file counts `orders`, `products`, `order_items`, `users`, and `payments`, then checks a failure mode that silently breaks retail revenue: the order header total disagreeing with the sum of its lines.

The mismatch query groups each order with its lines and keeps rows where `orders.amount <> SUM(order_items.amount)`. If every order matches, it returns a single sentinel row (`0`) instead of an empty result, so a quick run still shows that the check executed.

**Result on this extract**

- Row counts match the table above.
- **0** header-versus-line mismatches.
- Every order has line items. Every order has a payment. No orphan lines or payments.

`events` is not in the row-count block. It is used from Step 3.

---

## 02 · Commercial performance

**File:** [`Step-2-Business_Queries.sql`](Step-2-Business_Queries.sql)

All order metrics in this file keep `status = 'Delivered'`, except the payment-method mix.

| Query | What you get | How it is built |
| --- | --- | --- |
| **1. Delivered revenue by order** | One row per delivered order and its header amount | Filter + `GROUP BY order_id`. Sum the column for company revenue (₹748,551). |
| **2. Top products** | Top 10 product name, category, and line revenue | `order_items` → `products` → `orders`, delivered only, `LIMIT 10` |
| **3. Repeat customers** | User, name, city, delivered order count, only where count > 1 | Blank cities would show as `Unknown` (`NULLIF` + `COALESCE`). This extract has no blank cities. |
| **4. Monthly sales** | `YYYY-MM` and delivered header revenue | `STRFTIME('%Y-%m', order_date)` |
| **5. Average order value** | One rounded figure | `ROUND(AVG(amount), 2)` on delivered orders → **3,669.37** |
| **6a. Payment mix** | Method, transaction count, amount | All payments, ordered by amount. Includes non-delivered orders. |
| **6b. Overall repurchase gap** | One average day-gap | `LAG(order_date)` per user on delivered orders |
| **6c. Gap by customer** | User, name, city, average day-gap | Same lag, then average per user. One-time buyers drop out because they have no previous date. |
| **7. Category comparison** | Category revenue and percent of total | Line revenue on delivered orders, share via `SUM(revenue) OVER ()` |

**Top delivered products**

| Product | Category | Revenue |
| --- | --- | ---: |
| Smartwatch | Electronics | ₹108,469 |
| Mixer Grinder | Home | ₹83,972 |
| Winter Jacket | Fashion | ₹65,980 |
| Wireless Earbuds | Electronics | ₹55,972 |
| Running Sneakers | Fashion | ₹52,479 |
| Bluetooth Speaker | Electronics | ₹47,481 |
| Eau de Parfum | Beauty | ₹44,970 |
| Whey Protein Powder | Grocery | ₹43,176 |
| Slim Fit Jeans | Fashion | ₹37,475 |
| Hair Dryer | Beauty | ₹31,176 |

---

## 03 · Growth, retention, and customer value

**File:** [`Step-3-Business_Problem_Insights.sql`](Step-3-Business_Problem_Insights.sql)

Each block states the business question in a comment, then answers it. Order-based blocks again keep delivered orders only. Funnel and stickiness read `events`.

### Funnel — where do users fall out?

For each user, the query flags whether they **ever** fired `login`, `view`, `add_to_cart`, and `purchase`. It then counts users at each step and three rates:

- view → cart
- cart → purchase
- view → purchase (overall)

On this extract those rates are **99.0%**, **94.9%**, and **93.9%**. The flags are not ordered inside a visit, so a purchase months after a view still counts. That is why the funnel looks almost flat.

### Retention — who is back next month?

Distinct delivered buyers by month, self-joined to the following calendar month. Output: month, active users, users retained next month, retention percent.

The base is small (often 4–13 buyers a month), so a single returning customer moves the rate by several points. December 2025 is the high month in this extract (**30%**, 3 of 10). Several months are **0%**.

### Cohorts — are new buyers still active in the next three months?

1. Cohort month = month of first delivered order.
2. Active months = every later delivered month for that user.
3. `month_no` = difference in calendar months.
4. Output: cohort size, plus M1, M2, and M3 as a percent of that size.

Month 0 is the cohort headcount, not a percentage. The first cohort, Jan 2025, has 6 buyers. June 2026 has no first delivered order, so it has no cohort. The last cohort, Dec 2026, has 1 buyer. Read M3 for the newest cohorts as incomplete, not as failure: those months are not fully observable inside a series that ends 15 Dec 2026.

### Growth — month on month and running total

Monthly delivered revenue, previous month via `LAG`, growth percent, and a running sum ordered by month. The first month has no growth rate. The series runs from ₹10,638 in Jan 2025 to a running total of ₹748,551.

### New vs returning — where is the growth coming from?

`ROW_NUMBER()` over each user’s delivered orders. Order number 1 is a new customer order. Order number 2+ is a returnee order. The split is by **orders in that month**, so one person cannot be counted as new twice.

Early 2025 is mostly first orders. From 2026 the returnee column is the larger one in most months. That is the practical reading of the 71% repeat rate: the book of business is increasingly people the store already knows.

### Repeat rate and churn — who bought again, and who has gone quiet?

One row: buyer count, repeat rate, churn rate.

- Repeat rate is stable. It does not depend on the run date. **71.1%** here.
- Churn **does** depend on the run date, because it compares `JULIANDAY('now')` with the last delivered order and uses a **90-day** cutoff. The comment in the SQL says to confirm that cutoff with the business. As of 18 Dec 2026 the rate is **66.7%**. Run the same query later, without new orders, and churn rises even though behaviour did not change.

A high repeat rate and a high 90-day churn rate fit together when the usual gap is **164.5 days**. Many repeat buyers are outside a 90-day window and still inside their normal cycle.

### DAU / MAU — how concentrated is daily use?

Daily distinct users and monthly distinct users from `events`, then average DAU ÷ MAU as a stickiness percent. This measures presence in the event stream, not delivered purchase.

See [Notes](#notes-before-you-reuse-a-query): the query buckets by month **number** and day **number**, so January 2025 and January 2026 fold together. A year-month stickiness read on this extract sits roughly in the **7% to 14%** range.

### ABC — what should merchandising focus on?

Delivered line revenue by `product_id`, ranked high to low, with a cumulative share of total product revenue.

| Class | Cumulative revenue | Products in this extract |
| --- | --- | ---: |
| **A** | Up to 70% | 8 |
| **B** | Above 70% through 90% | 6 |
| **C** | The rest | 6 |

Class A is the stocking and availability list. Class C is where range reviews start. The output is at `product_id` grain; join `products` when you need the name on a page.

### RFM — who gets which campaign?

For each delivered buyer:

- **R** — days since last delivered order, and a quartile of recency
- **F** — delivered order count, quartiled
- **M** — delivered spend, quartiled

The segment `CASE` maps those scores to Champion, At Risk, Lost, or Regular (rules in [Metric rules](#metric-rules)). Rows come out by spend descending so the highest-value names are first.

### Customer lifetime value — what has a buyer been worth so far?

Buyer count, average total delivered spend, average delivered orders. On this extract: **90** buyers, **₹8,317** average spend, **2.27** orders. Label it as value to date. It stops at the last order in the file and does not forecast the next one.

---

## How to run

You need SQLite 3. The statements use SQLite date functions and `LIMIT`.

**SQLite CLI**

```bash
sqlite3 retail.db

.mode csv
.import --skip 1 "Datasets/users.csv" users
.import --skip 1 "Datasets/products.csv" products
.import --skip 1 "Datasets/orders.csv" orders
.import --skip 1 "Datasets/order_items.csv" order_items
.import --skip 1 "Datasets/payments.csv" payments
.import --skip 1 "Datasets/events.csv" events
```

Imported columns land as text. That is enough for the joins and for `STRFTIME` on ISO dates. Cast or a typed `CREATE TABLE` if you want real numerics.

Then run the statements in order:

1. `Step-1-Sanity_Check.sql` — counts and the mismatch check
2. `Step-2-Business_Queries.sql`
3. `Step-3-Business_Problem_Insights.sql`

The files are meant to be read and executed **statement by statement**. A client that submits the whole file in one go will stop on the first result.

**Python, if the CLI is not installed**

```python
import sqlite3
from pathlib import Path

con = sqlite3.connect("retail.db")
datasets = Path("Datasets")
for table in ("users", "products", "orders", "order_items", "payments", "events"):
    with (datasets / f"{table}.csv").open(encoding="utf-8") as handle:
        header = handle.readline().strip().split(",")
        cols = ", ".join(header)
        con.execute(f"CREATE TABLE {table} ({cols})")
        con.executemany(
            f"INSERT INTO {table} VALUES ({', '.join('?' for _ in header)})",
            (line.strip().split(",") for line in handle),
        )
con.commit()
```

CSV fields in this extract are not quoted, so a simple split matches the files. Run the SQL through `con.execute` one statement at a time.

## Notes before you reuse a query

- **Dialect.** `STRFTIME`, `JULIANDAY`, and `LIMIT` are SQLite. On another engine, replace the date functions and the row limit, and quote identifiers the engine requires.
- **Churn moves with the calendar.** `JULIANDAY('now')` is the machine clock, not the last date in the extract (15 Dec 2026). Say which “as of” date you used when you quote the 66.7% figure, and agree the 90-day rule before it becomes a KPI.
- **Day gaps.** The business metric is the number of days between consecutive delivered orders (164.5 on average here, using real day differences). In SQLite, subtracting two ISO date strings does not return a day count, because the engine reads only the leading year. The gap queries should use `JULIANDAY(order_date) - JULIANDAY(prev_date)`.
- **Stickiness buckets.** Daily and monthly active users are grouped with `STRFTIME('%m')` and `STRFTIME('%d')` only, so the same calendar month in 2025 and 2026 is one bucket. Group by `YYYY-MM` (and full date for DAU) before publishing stickiness.
- **Two revenue grains.** Order-level metrics use `orders.amount`. Product, category, and ABC use `order_items.amount`. They match in total on this extract because Step 1 found no mismatches. Keep the filter on `orders.status` in both places.
- **Payments are wider than revenue.** The payment mix includes returned and cancelled orders.
- **Funnel is user-ever.** It answers “did this user ever do the step?”, not “did this session convert?”.
- **New vs returnee counts orders.** A month’s returnee number can exceed its distinct returning customers when someone orders twice.
- **ABC and RFM are relative.** Classes and quartiles are cut inside this catalogue and this buyer set. They will move if the product list or the window changes.
- **Small bases.** Many months have fewer than 15 delivered buyers. Percentages are real and noisy. Pair a rate with its count.

## Skills this repo shows

Window functions (`LAG`, `ROW_NUMBER`, `SUM() OVER`, `NTILE`) · cohort and retention design · funnel logic · ABC classification · RFM segmentation · revenue definitions that survive returns and cancellations · a reconciliation check before the business numbers.

<div align="center">

[![Retail Sales SQL Analysis](https://img.shields.io/badge/Retail%20Sales%20SQL%20Analysis-003B57?style=for-the-badge)](#retail-sales-sql-analysis)
[![Delivered revenue](https://img.shields.io/badge/Delivered%20revenue-0F6E56?style=for-the-badge)](#headline-results)
[![Retention](https://img.shields.io/badge/Retention-1F4B99?style=for-the-badge)](#03--growth-retention-and-customer-value)
[![Customer value](https://img.shields.io/badge/Customer%20value-6D28D9?style=for-the-badge)](#metric-rules)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://www.sqlite.org/)

</div>
