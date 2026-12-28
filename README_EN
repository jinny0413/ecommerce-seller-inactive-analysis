**[English](./README_EN.md) | [한국어](./README_KR.md)**

# Root Cause Analysis of 50.8% Early Seller Inactivity & Onboarding/CS Strategy

- **Dataset:** Brazilian E-Commerce Public Dataset (2017.01 – 2018.08)
- **Tech Stack:** SQL, Python (pandas, scipy, KoNLPy), Statistical Testing (Welch's t-test, Mann-Whitney U)
- **Portfolio PDF:** [View Full Presentation Slides (PDF)](./04_olist_portfolio_final.pdf)

---


### 00. Business Model & Hypothesis Context
Olist operates as an integrated **Store-in-Store** marketplace where products are listed under the unified Olist brand rather than individual seller storefronts. As a result, a single seller's operational issue directly impacts the entire platform's search ranking and revenue. Managing individual seller quality is therefore a core driver of platform growth and retention.


### 01. Problem Definition
While over 200 new sellers join the platform each month, average revenue per seller dropped by **~33%** (from R$ 1,000 to R$ 670). The top 25% of sellers (25+ orders) generate **80.7%** of total revenue, whereas the bottom 33.8% (1–3 orders) contribute only **2.7%** of revenue with an average rating of **3.78**, well below the platform average (**4.03**).

### 02. Core Hypothesis
Revenue stagnation despite steady seller acquisition is likely driven by early seller inactivity.
- **Hypothesis:** Early inactive sellers caused customer dissatisfaction within their first 1–3 orders; the resulting negative reviews lowered algorithmic visibility and cut off follow-up sales. This was tested through customer review analysis of early inactive sellers.
- **Retention Milestone:** Cohort retention analysis revealed that **50.2%** of sellers received no follow-up order within 30 days of their first sale. Assuming this 30-day gap creates psychological pressure and drives churn, the 30-day mark was defined as the critical threshold for seller survival vs. inactivity and validated statistically below.

### 03. Hypothesis Testing
- **Group Definitions:**
  - *Early Active Sellers:* Received a follow-up order within 30 days of the first sale.
  - *Early Inactive Sellers:* Received zero follow-up orders within 30 days of the first sale.
- **Validation:** Tested differences in revenue, order volume, and review ratings between the two groups.
- **Rating Difference Results:**
  - **Parametric Test (Welch's t-test):** Active sellers averaged **4.08** vs. Inactive sellers **3.87** (mean difference: **+0.21**, t = 6.13, p < 0.001, 95% CI: [+0.14, +0.28]).
  - **Non-parametric Test (Mann-Whitney U):** After confirming non-normality via Shapiro-Wilk (p < 0.05), rank-sum testing confirmed a statistically significant difference in rating distributions (p = 0.033).

### 04. Key Findings & Action Plan
Extracted and categorized customer reviews specifically from early inactive sellers using KoNLPy (morpheme extraction → topic categorization → priority review analysis). The primary bottlenecks were **Delivery (5,414 mentions, avg. 3.06)** and **Communication (613 mentions; 402 response-related reviews, avg. 1.78)**. Rather than delivery delays alone, the lack of a clear resolution process with sellers—and customers' lack of visibility into how to resolve issues—emerged as the higher-priority problem.

**Actionable Strategies:**
- **Core KPI:** Establish **"First-Order + 30-Day Seller Activation"** as a key retention KPI.
- **Automated Real-Time CS & Paid CS Add-on:** Build a real-time Store–Olist Platform–Seller response workflow and propose a paid tier-1 customer support add-on service.
- **Tiered Shipping & "Slow Save Products" Option:** Let customers choose between shipping speed and cost to align delivery expectations with actual experience.
- **Proactive Rating Defense:** Deploy instant refunds, discount coupons, or store credits during delivery delays to protect platform ratings.

### 05. Data Limitations
Text-based cause analysis focused on the **~41%** of orders containing written reviews, which may overrepresent dissatisfied customers. To mitigate bias, broad trends were validated first using full-dataset rating hypothesis tests before applying text mining for qualitative root-cause exploration.

---

### Repository Structure
- `01_cohort_analysis.sql` — SQL queries for seller cohort revenue and rating aggregation
- `02_statistical_hypothesis.ipynb` — Welch's t-test and Mann-Whitney U hypothesis testing
- `03_review_text_keyword.ipynb` — KoNLPy review text mining and keyword categorization
- `04_Olist_Analysis_KR.pdf` — Project presentation slides (13 pages)
- `05_README_EN.md`
- `06_Olist_Analysis_EN.pdf` — Project presentation slides (13 pages)
