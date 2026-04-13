# Amazon Brasil: Closing the Seller Network Gap

A SQL-based market strategy analysis identifying where Amazon should recruit sellers to close its 15-point gap with MercadoLibre in Brazil's $69B e-commerce market.

## Business Context

Brazil is one of the fastest-growing e-commerce markets in the world, expanding at nearly 17% annually. Amazon entered the country in 2011, has invested 33 billion BRL, and currently holds 20% market share. MercadoLibre holds 35%.

The gap is not a pricing problem or a brand problem. It is a seller network problem. MercadoLibre dominates because it has the deepest seller network and the broadest geographic coverage. Amazon's sellers are overwhelmingly concentrated in São Paulo, leaving most of Brazil underserved, which drives up freight costs, increases delivery times, and pushes customers toward the competitor.

Walmart Brazil made this mistake at scale: 23 years of operations, 558 stores, a $4.5 billion exit loss, and never more than 2.5% market share. They expanded without understanding the Brazilian consumer state by state. This analysis ensures Amazon does not repeat that.

The central question driving this project: **which Brazilian states have the largest gap between customer demand and seller supply, and how can Amazon close it?**

## Dataset

The analysis runs on five tables from the Walmart Brazil marketplace dataset, covering transaction-level data across customers, orders, order items, payments, and sellers.

| Table | Description |
|---|---|
| `customers` | Registered buyers, including state-level location |
| `orders` | Full order lifecycle from purchase to delivery |
| `order_items` | One row per product per order, linking buyers to sellers |
| `payments` | Payment method and installment data per order |
| `sellers` | Registered marketplace sellers and their state location |

The `order_items` table is the key bridge: it resolves the many-to-many relationship between orders and sellers and is what makes it possible to measure the demand/supply gap at the state level.

The schema was normalized to third normal form, ensuring every non-key attribute depends only on its primary key. This keeps queries clean and results non-redundant.

## Queries and Findings

**Q1: Customers per state** — SP leads with 25,915 customers, nearly three times RJ at 8,047. This is the demand baseline.

**Q2: Sellers per state** — SP holds 1,849 of 3,095 total sellers (60%). Most states have fewer than 20. Placed next to Q1, the gap becomes impossible to ignore.

**Q3: Average freight cost per state** — MA averages R$53.83 per shipment. MG averages R$15. The seller gap has a direct, measurable financial cost for Brazilian consumers.

**Q4: High demand, low seller states** — BA (2,093 customers / 19 sellers), DF (1,350 / 30), ES (1,263 / 23), GO (1,216 / 40), PE (1,028 / 9). These are Amazon's priority recruitment targets. Proven demand exists. Seller supply has not responded.

**Q5: Revenue per state** — RJ generates the highest total revenue. Several mid-tier states show significant revenue with very few sellers. The money is already there; the infrastructure to capture more of it is not.

**Q6: Late delivery rate by state** — AL and PI show 100% late delivery rates. BA hits 20.8%. These are the same states with the fewest sellers. Packages are traveling further. Amazon closes this gap through local seller recruitment, not better logistics from distant warehouses.

**Q7: Payment methods per state** — Credit card dominates nationally at 74%, but UPI represents 19% and voucher usage is concentrated in northeastern states. Payment preference is not uniform across Brazil. Walmart ignored this. This query ensures Amazon does not.

**Q8: Freight above national average** — A subquery calculates the national freight baseline and flags every state above it. These are Amazon's most urgent markets. The measurable KPI: bring each flagged state's average freight below the national average within 12 months of seller recruitment.

**Q9: Top sellers by order volume** — Almost every top-performing seller is in São Paulo. No top sellers exist in the high-gap states. The profile of a top SP seller becomes the recruitment template for underserved markets.

**Q10: Above-average orders, below-average sellers** — The final strategic deliverable. This query isolates the exact states where the imbalance is most severe. Amazon leadership can take this list directly into seller recruitment campaigns and regional investment decisions.

## Repository Structure

```
amazon-brasil-seller-gap/
│
├── amazon_brasil_analysis.sql    # All 10 queries with inline documentation
└── README.md
```

## How to Run

The queries are written in standard MySQL and run against a relational database with the five tables described above. Load the dataset into MySQL Workbench or any compatible client, then execute `amazon_brasil_analysis.sql` in sequence. Each query is self-contained and includes a comment block explaining its purpose and findings.

## Possible Extensions

Given more time, six additions would significantly strengthen this analysis. Real-time geospatial mapping would visualize the seller gap on an interactive Brazil map as it evolves. Predictive demand modeling using machine learning would allow Amazon to recruit sellers before demand peaks in a given state. Integrating MercadoLibre's public data would turn the analysis from internal to directly competitive. A seller performance scoring model would rank candidates for onboarding by combining order volume, delivery reliability, and freight performance. NLP on Trustpilot reviews would surface specific pain points by theme and state. Finally, connecting these queries to a live Tableau or Power BI dashboard would give Amazon's strategy team real-time visibility into the gap and its financial impact.

## Tech Stack

MySQL, MySQL Workbench

## Context

This was a database management project completed at the **UC Irvine Paul Merage School of Business**.

**Team:** Manaal Fatima, Jonathan Lee, Vanessa Rodriguez
