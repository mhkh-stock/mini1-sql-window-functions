# Mini #1 — SQL Window Functions Pack: Full Documentation

I am Muhammad Hashir. I built this project to show, in plain SQL, the
window-function skills that entry-level data analyst tests ask for.
This document explains what I built, how each query works, what the
numbers are, and where the limits are.

All data in this project is SAMPLE / DEMO data. The shop is fictional.
The people are fictional. The orders are fictional. I do not claim any
of it as real client data or real business data.

## 1. Overview

This is a small, self-contained SQL project. It has one demo database
and ten query files. Each query file answers one business question.
Each file also teaches one window-function idea.

The ten ideas are:

- `RANK` and `DENSE_RANK` inside a category.
- `ROW_NUMBER` to pick the latest order per customer.
- A cumulative `SUM() OVER (...)` running total.
- `LAG` to measure days between repeat orders.
- A sliding three-month moving average with a `ROWS BETWEEN` frame.
- A CTE that totals customer spend before ranking it.
- Aggregating before joining, so a join cannot inflate a total.
- `SUM() OVER (PARTITION BY ...)` for share of category revenue.
- `NTILE(4)` to split customers into spend quartiles.
- `FIRST_VALUE` and `LAST_VALUE`, with the explicit frame that
  `LAST_VALUE` needs.

The project is for three kinds of reader. First, a hiring manager who
wants to see clean, runnable SQL. Second, a small shop owner who wants
to know what questions this kind of SQL can answer. Third, a learner
who wants one clear example of each function, with the result saved
next to the query.

There is no dashboard and no app. The deliverable is the SQL itself,
plus a saved output file for every query, plus one Python script that
rebuilds the database and checks every headline number.

## 2. Business problem

A shop's order data sits in tables. The owner asks questions that a
plain `GROUP BY` cannot answer on its own. For example:

- Which products earn the most inside each category, not just overall?
- What was each customer's most recent order, and what was it worth?
- How does revenue build up month by month through the year?
- How many days pass before a customer orders again?
- Is revenue really trending up, or was one month a spike?
- Who are the top customers, and how many orders did that take?
- What is each customer's true total, with no double counting?
- How much of its category does each product carry?
- Who sits in the top quarter of customers by spend?
- Did a customer's order value grow from the first order to the last?

Each question needs rows to be compared with other rows in the same
group, or with rows before and after them. That is exactly what window
functions do. They calculate across a set of rows without collapsing
those rows into one.

So the problem I set myself was simple. Take one small shop dataset.
Answer all ten questions in readable SQL. Prove every number.

## 3. What it delivers

The project delivers ten runnable queries, ten saved outputs, and one
verification script. The headline numbers, all verified from the code
and the data, are:

- 10 customers, 8 products, 32 orders, and 52 order lines.
- 81 units sold in total.
- Total revenue of PKR 346,800 for January to June 2026.
- Average order value of PKR 10,837.50. The smallest order is
  PKR 2,400 (order 21). The largest is PKR 20,400 (order 11).
- Monthly revenue from PKR 37,100 in January to PKR 94,200 in June.
  The running total ends at PKR 346,800, which matches the grand total.
- The top product in each category: Office Chair at PKR 72,000
  (Furniture), Dinner Set 24pc at PKR 58,000 (Kitchen), Mechanical
  Keyboard at PKR 51,000 (Electronics), and Notebook Set at
  PKR 31,200 (Stationery, the only product in that category).
- The top customer is Ayesha Khan, with PKR 56,700 over 4 orders.
  The top three customers together spend PKR 147,400. That is about
  42.5% of all revenue.
- Query 06 and query 07 give the same total for every customer. Their
  customer totals also sum to PKR 346,800.
- Product shares sum to 100.0% inside each of the four categories.
- The June three-month moving average is PKR 76,400, against June
  revenue of PKR 94,200. So June is strong, but the trend line is
  smoother than the single month.
- Repeat-order gaps run from 22 days to 102 days. There are 22 gaps,
  because 10 of the 32 orders are a customer's first order.
- Eight of the ten customers end with a larger last order than their
  first order. Two end smaller.

Every number above comes from running the queries on the demo data.
Section 11 gives the evidence in full. Section 9 explains the checks.

## 4. Data

The data is SAMPLE / DEMO data. I wrote it by hand in `data/seed.sql`.
It is not taken from any real shop.

The dataset covers:

- 10 customers in 5 cities. Karachi has 3, Lahore has 3, Islamabad
  has 2, and Faisalabad and Multan have 1 each.
- Signup dates from 2 November 2025 to 5 April 2026.
- 8 products in 4 categories. Electronics has 3 products. Furniture
  and Kitchen have 2 each. Stationery has 1.
- List prices from PKR 1,200 (Notebook Set) to PKR 18,000
  (Office Chair).
- 32 orders, from 8 January 2026 to 28 June 2026.
- 52 order lines. Fourteen orders have 1 line. Sixteen orders have
  2 lines. Two orders have 3 lines.
- All money is in PKR. All amounts are whole rupees.

The grain matters, so I state it plainly:

- One row in `customers` is one customer.
- One row in `products` is one product.
- One row in `orders` is one order.
- One row in `order_items` is one product line inside one order.

An order total is never stored. I always calculate it as
`SUM(quantity * unit_price_at_sale)` over the order's lines. That one
formula is the base of almost every query in the pack.

Two design points in the seed data are deliberate. First, every
customer orders more than once. That gives `LAG` in query 04 real gaps
to measure. Second, many orders have more than one line. That is what
makes the join-duplication lesson in query 07 real, even though the
trap itself is explained in comments, as section 12 explains.

One honest note. In this seed data, `unit_price_at_sale` always equals
the product's list price. I checked all 52 lines. There are no
discounts and no price changes in the demo. The column exists so the
queries use the price actually charged, which is the correct habit.
The demo just does not exercise a difference.

## 5. Architecture / pipeline

The pipeline is short, because the project is small. It has four steps.

First, define. `data/schema.sql` creates the four tables. It drops any
existing copies first, so a rebuild starts clean.

Second, load. `data/seed.sql` inserts the 10 customers, 8 products,
32 orders, and 52 order lines into those tables.

Third, store. The built database is `data/demo.db`, a single SQLite
file. It is a build product, not source. The `.gitignore` file ignores
`*.db`, so the built database is not uploaded to the repo. Anyone can
rebuild it from the schema and seed files.

Fourth, analyse. Each file in `sql/` is one query. I run it against
`data/demo.db`. The saved result of each query sits in `outputs/` as a
plain text table, one file per query.

There is also an automation step. `run_queries.py` does the whole
pipeline in one command. It deletes `data/demo.db`, rebuilds it from
the schema and seed, runs all ten queries, and checks the results. It
uses only the Python standard library. There is nothing to install.

So the flow is: schema, then seed, then SQLite database, then ten
queries, then ten saved outputs, with one script that rebuilds and
verifies the lot.

## 6. Database design

The database has four tables. It is a simple operational layout, not a
star schema. That is the right size for this project.

`customers` holds one row per customer:

- `customer_id` — integer primary key.
- `name` — text, not null.
- `city` — text, not null.
- `signup_date` — text, not null, in ISO `YYYY-MM-DD` form.

`products` holds one row per product:

- `product_id` — integer primary key.
- `name` — text, not null.
- `category` — text, not null.
- `unit_price` — integer, not null, with a check that it is above 0.
  This is the list price in PKR.

`orders` holds one row per order:

- `order_id` — integer primary key.
- `customer_id` — integer, not null, referencing `customers`.
- `order_date` — text, not null, in ISO `YYYY-MM-DD` form.

`order_items` holds one row per order line:

- `order_item_id` — integer primary key.
- `order_id` — integer, not null, referencing `orders`.
- `product_id` — integer, not null, referencing `products`.
- `quantity` — integer, not null, with a check that it is above 0.
- `unit_price_at_sale` — integer, not null, with a check above 0.
  This is the price actually charged, in PKR.

The relationships are the obvious ones. One customer has many orders.
One order has many lines. One product appears on many lines. The
foreign keys state those links in the schema.

Dates are stored as ISO text. That is a normal SQLite choice. ISO text
sorts in date order, and SQLite date functions such as `strftime` and
`julianday` read it directly. Queries 03, 04, and 05 rely on that.

Money is stored as whole-rupee integers. There are no paisa amounts in
this demo, so integers keep every total exact. Percentages and
averages are calculated in the queries, where I round them for display.

There are no extra indexes. With 52 order lines, the primary keys are
more than enough. I would add indexes on the foreign keys before using
this shape on a large real dataset.

## 7. Transformation & analysis logic

Every query starts from the same base measure. Line revenue is
`quantity * unit_price_at_sale`. Order revenue, product revenue,
customer spend, and monthly revenue are all sums of that measure at
different grains.

Most queries follow the same pattern. First a CTE aggregates to the
right grain. Then a window function ranks, compares, or accumulates
over that small result. Aggregating first is the habit this pack
teaches again and again.

Here is each query in turn.

Query 01, top products per category. A CTE sums revenue per product.
It left-joins from `products`, so a product with no sales still appears
at 0. Then `RANK()` and `DENSE_RANK()` run side by side, partitioned by
category, ordered by revenue descending. I keep rows with
`rank_no <= 3`. The result has 8 rows, not 12, because Furniture and
Kitchen have only 2 products each and Stationery has 1. No two products
tie on revenue inside a category in this data, so the two rank columns
agree on every row. The header comment explains how they would differ
on a tie: `RANK` skips after a tie (1, 2, 2, 4) and `DENSE_RANK` does
not (1, 2, 2, 3).

Query 02, latest order per customer. A CTE first builds one row per
order with its total. Then `ROW_NUMBER()` numbers each customer's
orders newest first, with `order_id` as the tie-breaker for same-day
orders. I keep row number 1 and left-join it back to `customers`. The
left join means a customer who never ordered would still appear, with
null order fields. In the demo, all 10 customers have ordered. The
newest latest order is Maryam Iqbal's order 29 on 28 June 2026, worth
PKR 18,000. The oldest latest order is Omar Sheikh's order 20 on
8 May 2026, worth PKR 19,200.

Query 03, running total of monthly revenue. A recursive CTE builds a
month spine from the first order month to the last. Monthly revenue
left-joins onto that spine, so a month with no sales shows as 0
instead of vanishing. Then `SUM(revenue) OVER (ORDER BY month)` gives
the cumulative total. The default window frame, from the first row to
the current row, is what makes it a running total. Revenue by month is
PKR 37,100, 50,000, 30,500, 62,100, 72,900, and 94,200. Orders by month
are 5, 6, 4, 5, 5, and 7. The running total ends at PKR 346,800.

Query 04, days between repeat orders. `LAG(order_date)` looks at the
previous order in the same customer's history. `julianday` turns the
two dates into a day count, cast to an integer. The first order of each
customer has no previous order, so its gap is null. That null is
correct. I do not fill it with 0, because 0 would claim the customer
came back the same day. The result has 32 rows and exactly 10 null
gaps. The 22 real gaps run from 22 days to 102 days. The longest is
Zainab Ali, from 12 February to 25 May 2026. The average gap is about
53.6 days and the median is 49.5 days. I calculated those two summary
figures from the query output. The query itself returns the per-order
rows, which is what a follow-up list needs.

Query 05, three-month moving average. It uses the same recursive month
spine as query 03, so zero months count as 0. The window is
`AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND
CURRENT ROW)`. That averages this month with the two months before it.
The first month averages one value and the second averages two. I say
so in the header comment, because those early rows are not full
three-month means. The moving average runs PKR 37,100, 43,550, 39,200,
47,533, 55,167, and 76,400. March dips to PKR 30,500, then revenue
climbs for three straight months. The moving average shows the climb
without letting June's PKR 94,200 overstate the trend.

Query 06, customer ranking with a CTE. The CTE totals each customer's
orders and spend. `COUNT(DISTINCT order_id)` counts orders, because
the join to order lines would otherwise count lines. Then `RANK()`
ranks customers by spend, highest first. A left join from `customers`
keeps a never-ordered customer in the list at 0. The ranking runs from
Ayesha Khan at PKR 56,700 down to Ali Nawaz at PKR 18,100. No two
customers tie, so the ranks are a clean 1 to 10.

Query 07, correct totals when a join would duplicate rows. The trap is
this. Joining `orders` to `order_items` gives one row per line, not per
order. Summing an order-level value across that join counts it once per
line. The fix is to aggregate before joining. So the query builds order
totals in a CTE first, then joins customers to orders and to those
totals. Each order total enters the sum exactly once. The result
matches query 06 on every customer, and the totals sum to PKR 346,800.
This dataset has no order-level amount column, so the wrong pattern has
nothing to inflate here. The header comment shows the wrong pattern and
says plainly not to run it. The fix pattern is the lesson, and query 06
is the cross-check.

Query 08, share of category revenue. A CTE sums revenue per product,
again left-joining so unsold products show at 0. Then
`SUM(revenue) OVER (PARTITION BY category)` gives each product its own
category total on the same row. The share is
`100.0 * revenue / category total`, rounded to one decimal place. A
`NULLIF` guard stops a divide-by-zero if a whole category has no sales.
Office Chair carries 68.2% of Furniture. Dinner Set 24pc carries 54.7%
of Kitchen. Mechanical Keyboard carries 49.0% of Electronics. Notebook
Set is 100.0% of Stationery because it is the only product there.
Category revenue is PKR 106,000 for Kitchen, PKR 105,600 for Furniture,
PKR 104,000 for Electronics, and PKR 31,200 for Stationery.

Query 09, customer spend quartiles. The CTE totals spend per customer.
Then `NTILE(4)` splits the ranked list into four buckets as evenly as
possible. With 10 customers, the bucket sizes are 3, 3, 2, and 2.
Quartile 1 is the highest spenders, because the window orders by spend
descending. Quartile 1 holds Ayesha Khan, Bilal Ahmed, and Fatima Noor.
Quartile 4 holds Sana Malik at PKR 23,600 and Ali Nawaz at PKR 18,100.

Query 10, first and last order value. A CTE builds order totals. Then
`FIRST_VALUE` takes the first order total in each customer's history,
and `LAST_VALUE` takes the last. `LAST_VALUE` needs care. With the
default frame it returns the current row's value, not the last row's.
So I set the frame explicitly to `ROWS BETWEEN UNBOUNDED PRECEDING AND
UNBOUNDED FOLLOWING`. A `ROW_NUMBER` filter then keeps one row per
customer. Ayesha Khan goes from PKR 11,800 to PKR 12,000. Sana Malik
goes from PKR 2,500 to PKR 18,700. Bilal Ahmed goes down, from
PKR 7,000 to PKR 5,000, and Usman Tariq goes down from PKR 7,400 to
PKR 7,000. The other eight customers go up.

## 8. Outputs

There are ten output files, one per query. Each is the plain text table
that `sqlite3 -header -column` prints for that query. I keep them in
the repo so a reader can see the result without running anything.

- `outputs/01_top_products_per_category.txt` — 8 rows. Category,
  product, revenue, rank, and dense rank for the top products in each
  category. Office Chair leads the whole list at PKR 72,000.
- `outputs/02_latest_order_per_customer.txt` — 10 rows, one per
  customer. Customer, latest order id, date, and order total, newest
  first. Maryam Iqbal's 28 June 2026 order sits at the top.
- `outputs/03_running_total_monthly_revenue.txt` — 6 rows, one per
  month. Month, revenue, order count, and running total. The last
  running total is PKR 346,800.
- `outputs/04_days_between_repeat_orders.txt` — 32 rows, one per order.
  Customer, order, date, previous order date, and gap in days. Ten
  rows have a blank gap, one first order per customer.
- `outputs/05_three_month_moving_average.txt` — 6 rows, one per month.
  Month, revenue, and the three-month moving average. June shows
  PKR 94,200 of revenue against a PKR 76,400 average.
- `outputs/06_customer_ranking_cte.txt` — 10 rows. Customer, city,
  order count, total spend, and spend rank. Ayesha Khan is rank 1.
- `outputs/07_correct_totals_join_duplication.txt` — 10 rows. Customer,
  order count, and true total spend. It matches query 06 customer by
  customer.
- `outputs/08_share_of_category_revenue.txt` — 8 rows, one per product.
  Category, product, revenue, and percentage of category revenue. The
  percentages sum to 100.0% inside each category.
- `outputs/09_customer_spend_quartiles.txt` — 10 rows. Customer, total
  spend, and quartile from 1 to 4. Quartile 1 has three names.
- `outputs/10_first_and_last_order_value.txt` — 10 rows. Customer,
  first order value, and last order value, in name order.

The README also carries a summary table. It gives each file, its
business question, the skill it teaches, and its verified output in one
line. `run_queries.py` prints a pass or fail line for every check when
it runs, and ends with the count of passed checks.

## 9. Data-quality checks

There is no separate `checks.py` in this project. The checks live inside
`run_queries.py`, which is the right size for a mini project. It runs
33 checks. All 33 pass.

The checks fall into six groups.

Base data, 6 checks. The table counts are exactly 10 customers,
8 products, 32 orders, and 52 lines. Total revenue is PKR 346,800. The
monthly sum is PKR 346,800. The customer sum is PKR 346,800. No order
is without lines. No order line is an orphan. Those three revenue
figures agreeing is the core reconciliation of the project.

Row counts, 10 checks. Each query returns the row count the README
claims: 8, 10, 6, 32, 6, 10, 10, 8, 10, and 10 rows for queries 01 to
10. A wrong join grain would break these counts first.

Headline values, 9 checks. Query 01's three named category tops are
PKR 72,000, PKR 58,000, and PKR 51,000. Query 03 starts at PKR 37,100
and ends at PKR 346,800. Query 04 has exactly 10 null gaps. Query 05's
June average is PKR 76,400 against PKR 94,200. Query 06's number one is
Ayesha Khan with 4 orders and PKR 56,700. Query 08's shares sum to
100% in every category. Query 09's quartile 1 is Ayesha Khan, Bilal
Ahmed, and Fatima Noor, with bucket sizes 3, 3, 2, and 2. Query 10 has
Ayesha Khan going from PKR 11,800 to PKR 12,000.

Cross-query agreement, 2 checks. Query 07 matches query 06 on every
customer's orders and spend. Query 07's totals sum to PKR 346,800. Two
different routes to the same total is a stronger proof than either
route alone.

Variant regressions, 4 checks. These run on a changed copy of the data,
in memory. I delete all March 2026 orders, add a customer who never
ordered, and add an unsold product in a new category. Then I check four
things. Query 03 keeps March as a real 0 month. Query 05 counts that 0
in April's moving average, giving PKR 37,367, which is
(50,000 + 0 + 62,100) / 3 rounded. The never-ordered customer appears
in queries 02, 06, 07, 09, and 10, taking each to 11 rows. The unsold
new-category product appears in queries 01 and 08 at revenue 0. These
checks prove the left joins and the month spine do their job, not just
that the demo numbers are right.

Repo hygiene, 2 checks. The `.gitignore` file must ignore `*.db` and
must not carry an exception that un-ignores `data/demo.db`. That backs
the README promise that the built database is never uploaded. The last
check is a floor on the suite size, so checks cannot silently go
missing in a later edit.

That is 6 + 10 + 9 + 2 + 4 + 2, which is 33 checks in total. The
script prints one PASS line per check, and its own count is the
authority.

One limit to state here. The checks pin the demo numbers. They prove
this dataset and these queries agree. They are not a general test suite
for a client's data, and they would fail, correctly, if the seed data
changed without the expected values changing too.

## 10. How to run / reproduce

You need SQLite 3.25 or newer, because window functions arrived in that
version. I verified the project on SQLite 3.45.1. For the one-command
route you also need Python 3. There are no packages to install.

From a fresh clone, in four steps:

1. `cd mini1-sql-window-functions`
2. `rm -f data/demo.db && sqlite3 data/demo.db < data/schema.sql`
3. `sqlite3 data/demo.db < data/seed.sql`
4. Run any query, for example
   `sqlite3 -header -column data/demo.db < sql/01_top_products_per_category.sql`

Or verify everything in one command:

```bash
python3 run_queries.py
```

That rebuilds `data/demo.db` from the schema and seed, runs all ten
queries, and prints the 33 checks. It exits with a failure code if any
check fails. It does not rewrite the files in `outputs/`. Those are the
saved record, and I verified them byte-identical against a fresh
`sqlite3 -header -column` run of each query.

One warning. `run_queries.py` deletes and rebuilds `data/demo.db` every
time it runs. That is safe here, because the database is built only
from the schema and seed files. Do not point it at a database you care
about.

## 11. Results

Here are the results with the evidence behind them. All figures are
SAMPLE / DEMO figures from the fictional dataset.

The shop in the demo sells 81 units for PKR 346,800 over six months.
Revenue grows across the period, with one dip. January brings
PKR 37,100 from 5 orders. February brings PKR 50,000 from 6 orders.
March dips to PKR 30,500 from 4 orders. April recovers to PKR 62,100
from 5 orders. May reaches PKR 72,900 from 5 orders. June is the best
month, PKR 94,200 from 7 orders. June alone is about 27.2% of the
half-year revenue. The running total after each month is PKR 37,100,
87,100, 117,600, 179,700, 252,600, and 346,800.

The three-month moving average tells the trend story more calmly. It
falls to PKR 39,200 in March, because March is weak and January is
still in the window. Then it climbs to PKR 47,533 in April, PKR 55,167
in May, and PKR 76,400 in June. The trend is genuinely up. June is not
a one-month spike on its own, because April and May were already
rising. But June revenue sits well above its own moving average, so I
would not budget July at PKR 94,200 on this evidence alone.

By category, the money is spread almost evenly across three
categories. Kitchen earns PKR 106,000 from 19 units. Furniture earns
PKR 105,600 from 12 units. Electronics earns PKR 104,000 from 24 units.
Stationery earns PKR 31,200 from 26 units. So Stationery sells the most
units and earns the least money. Furniture earns nearly the same as
Kitchen from far fewer units, because the Office Chair costs
PKR 18,000.

By product, the Office Chair is the single biggest earner at
PKR 72,000 from 4 units. The Dinner Set 24pc is next at PKR 58,000 from
4 units. The Mechanical Keyboard earns PKR 51,000 from 6 units. At the
other end, the Laptop Stand earns PKR 18,000 from 4 units. It is the
weakest product in Electronics, with 17.3% of its category.

Inside categories, concentration is high in Furniture. The Office Chair
is 68.2% of Furniture revenue, so Furniture stands or falls with one
product. Kitchen is more balanced, at 54.7% and 45.3%. Electronics is
the most spread, at 49.0%, 33.7%, and 17.3%.

By customer, Ayesha Khan leads with PKR 56,700 over 4 orders. Bilal
Ahmed follows at PKR 46,600 over 4 orders. Fatima Noor is third at
PKR 44,100 over 4 orders. Those three are quartile 1, and together they
are about 42.5% of revenue. The bottom customer, Ali Nawaz, spends
PKR 18,100 over 2 orders. Every customer orders at least twice, so this
demo has no one-time buyers.

Repeat timing is slow and uneven. The 22 gaps average about 53.6 days.
The median gap is 49.5 days. The fastest returns are 22 days, by Fatima
Noor and by Omar Sheikh. The slowest is Zainab Ali at 102 days. A shop
using this for real would set a follow-up point well before 102 days.

First-to-last order value mostly rises. Eight customers end higher
than they started. The biggest rise is Sana Malik, from PKR 2,500 to
PKR 18,700. Maryam Iqbal rises from PKR 4,500 to PKR 18,000. Only Bilal
Ahmed and Usman Tariq end lower, and both falls are small. With only
two to four orders per customer, I read this as a direction to watch,
not as proof of a trend.

The reconciliation behind all of this is exact. Line revenue sums to
PKR 346,800. Monthly revenue sums to PKR 346,800. Customer spend sums
to PKR 346,800. Query 06 and query 07 agree on every customer. Category
shares sum to 100.0% four times over.

## 12. Limitations & honest notes

I keep this section plain. These are the real limits of the project.

The data is SAMPLE / DEMO data. It is fictional, small, and clean. Ten
customers and 32 orders can teach a technique. They cannot support a
real business decision.

No revenue tie exists inside any category. So query 01 shows `RANK` and
`DENSE_RANK` side by side, but it cannot show how they differ. The
difference is explained in the file's header comment. I do not claim a
tie was demonstrated.

Query 07's trap is shown in comments only. This dataset has no
order-level amount column, so the wrong pattern has nothing to
over-count. What the query proves is the fix pattern, and its totals
are checked against query 06.

The README introduction names `LEAD` alongside `LAG`. No query in the
pack actually uses `LEAD`. Query 04 uses `LAG` only. The skill list is
one function wider than the code.

Query 10's header comment says it uses `DISTINCT` to keep one row per
customer. The code does not use `DISTINCT`. It uses a `ROW_NUMBER`
filter. The result is correct. The comment is stale.

Three customers place their first order before their signup date in
the seed data. Zainab Ali signs up on 3 February 2026 but orders on
19 January. Omar Sheikh signs up on 10 March but orders on 30 January.
Sana Malik signs up on 22 March but orders on 8 February. No query uses
`signup_date`, so no result is affected. It is still a seed-data
inconsistency, and I note it rather than hide it.

`unit_price_at_sale` always equals the list price in this data. So the
pack does not demonstrate discounts or price changes, even though the
column is built for them.

Some ordering choices are only partly pinned down. Query 07 orders by
total spend with no tie-breaker, so tied customers could swap places
between runs. Query 09's `NTILE` has no secondary sort, so customers
tied at a quartile boundary could land in either bucket. Query 02 sorts
the final list by latest order date only. None of this bites in the
demo, because there are no ties. On real data I would add a name or id
tie-breaker to each.

Query 01 keeps `rank_no <= 3`. With a tie at rank 3, a category would
return more than three products. That is correct `RANK` behaviour, but
a reader expecting exactly three rows per category should know it.

Query 04 returns only customers who have ordered, because it starts
from `orders`. A customer who never ordered has no gap to measure, so
that is the right grain. But it also means query 04 alone cannot list
customers who have gone quiet since signup. Query 02's left join covers
the never-ordered case.

The month spine in queries 03 and 05 runs from the first order month to
the last order month. It does not extend before or after the data. If
there were no orders at all, both queries would return no rows.

The schema has no date-validity check and no unique constraint on names
or categories. City and category are free text, so a spelling variant
would create a false group. Foreign keys are declared, and the schema
turns enforcement on for its own session. But if the seed is loaded in
a separate `sqlite3` session, as in the four-step run, enforcement is
off by default in that session. The orphan checks in `run_queries.py`
are what actually prove the links are clean.

The checks pin the demo numbers. Change the seed and the checks fail
until the expected values are updated. That is deliberate for a demo,
but it means the script verifies this dataset, not any dataset.

`run_queries.py` rebuilds `data/demo.db` in place. It deletes the file
first. That is safe for this project and unsafe as a habit anywhere
else. It also does not regenerate `outputs/`. If a query changed, the
saved outputs would go stale without the script noticing. I checked
them by hand against a fresh run.

Finally, this is SQLite SQL. Window functions exist in PostgreSQL,
MySQL 8, and SQL Server too, and most of these queries would port with
small changes. But `strftime`, `julianday`, and the recursive month
spine are SQLite-flavoured. I have not tested the pack on another
database, and I do not claim it runs there unchanged.

## 13. File structure

Every file in the project, one line each.

- `README.md` — project summary, run steps, query table, and limits.
- `DOCUMENTATION.md` — this full documentation.
- `LICENSE` — proprietary licence, all rights reserved.
- `.gitignore` — keeps the built database and local files out of git.
- `run_queries.py` — rebuilds the database, runs all ten queries, and
  runs the 33 checks. Python standard library only.
- `data/README.md` — data dictionary for the four tables.
- `data/schema.sql` — creates the four tables, with keys and checks.
- `data/seed.sql` — inserts the SAMPLE / DEMO data.
- `data/demo.db` — the built SQLite database. It is generated locally
  and ignored by git, so it is not in the repo.
- `sql/01_top_products_per_category.sql` — `RANK` vs `DENSE_RANK` per
  category, top three products each.
- `sql/02_latest_order_per_customer.sql` — `ROW_NUMBER` picks each
  customer's most recent order.
- `sql/03_running_total_monthly_revenue.sql` — cumulative monthly
  revenue over a recursive month spine.
- `sql/04_days_between_repeat_orders.sql` — `LAG` and `julianday` give
  the gap before each repeat order.
- `sql/05_three_month_moving_average.sql` — sliding three-month average
  of monthly revenue.
- `sql/06_customer_ranking_cte.sql` — CTE totals per customer, then
  `RANK` by spend.
- `sql/07_correct_totals_join_duplication.sql` — aggregate before
  joining, so totals cannot inflate.
- `sql/08_share_of_category_revenue.sql` — each product's percentage of
  its category revenue.
- `sql/09_customer_spend_quartiles.sql` — `NTILE(4)` spend quartiles.
- `sql/10_first_and_last_order_value.sql` — `FIRST_VALUE` and
  `LAST_VALUE` order values per customer.
- `outputs/01_top_products_per_category.txt` — saved result of query 01,
  8 rows.
- `outputs/02_latest_order_per_customer.txt` — saved result of
  query 02, 10 rows.
- `outputs/03_running_total_monthly_revenue.txt` — saved result of
  query 03, 6 rows.
- `outputs/04_days_between_repeat_orders.txt` — saved result of
  query 04, 32 rows.
- `outputs/05_three_month_moving_average.txt` — saved result of
  query 05, 6 rows.
- `outputs/06_customer_ranking_cte.txt` — saved result of query 06,
  10 rows.
- `outputs/07_correct_totals_join_duplication.txt` — saved result of
  query 07, 10 rows.
- `outputs/08_share_of_category_revenue.txt` — saved result of
  query 08, 8 rows.
- `outputs/09_customer_spend_quartiles.txt` — saved result of query 09,
  10 rows.
- `outputs/10_first_and_last_order_value.txt` — saved result of
  query 10, 10 rows.

That is the whole project. Ten questions, ten queries, ten saved
answers, and one script that proves the numbers.
