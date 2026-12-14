# Retail Sales Analysis | PostgreSQL Analysis

**Sales Performance, Profitability, and Business Insights (2022–2025)**

## By: Paolo Ignacio
### Date: December 2026
### Tools: PostgreSQL | Windows Function | Common Table Expressions - CTEs
### Focus: Data Cleaning | Exploratory Data Analysis | Data Visualization 
### Dataset Source: https://www.kaggle.com/datasets/danielsowah123/retail-sales-dataset

## Project Overview
This project explores a sales transactions dataset to identify business trends, understand customer purchasing behavior, and evaluate sales and profitability performance. 

Using data analysis and visualization techniques, the project investigates transaction patterns, customer demographics, product preferences, and business performance across different periods and regions.

The analysis is guided by seven key business questions designed to transform raw transaction data into meaningful insights and support data-driven decision-making:


# At a Glance Data Descrption

| KPI | Reported result |
|---|---:|
| Original dataset | 18,045 rows × 36 columns |
| Cleaned dataset | 17,625 rows × 29 columns |
| Unique transactions | 17,625 |
| Total sales | **$8,071,077.56** |
| Total profit | **$1,613,740.84** |
| Average transaction | $457.93 |
| Median transaction | $168.93 |
| Standard deviation | $854.53 |
| Highest-revenue age group | **35–44: $2,907,909.26** |
| Most frequently purchased category | **Electronics** |

**Dataset:** [Retail Sales Dataset by Daniel Sowah on Kaggle](https://www.kaggle.com/datasets/danielsowah123/retail-sales-dataset). This is **synthetically generated** retail/B2B data for education and analytics practice, not actual company performance.

## Business Questions

1. Transaction Value Distribution: How are transaction values distributed, and what do the average, median, and standard deviation reveal about purchasing patterns?

2. Sales by Customer Age Group: Which customer age groups contribute the most to total sales revenue?

3. Customer Product Preferences: How do product preferences vary across different customer age groups?

4. Category Performance: Which product categories generate the highest sales revenue and profit?

5. Sales and Profit Trends: How do sales revenue and profit change over time, and what trends can be identified?

6. Customer Acquisition Cohorts: How do customer acquisition cohorts, based on their first observed transaction, evolve over time?

7. Regional and Discount Analysis: Which regions, stores, and discount levels show patterns or anomalies that deserve further investigation?


**Analysis coverage:** The supplied SQL results directly answer questions 1–3, cohort size in question 6, and daily/cumulative **sales** in question 5. Product-level profitability, profit trends, geographic comparisons, discount effects, and measured retention rates remain follow-up analyses.

## Analysis & Findings

### 1 | Sales Profiling: A Wide, Right-Skewed Distribution

| Measure | Value |
|---|---:|
| Mean | $457.93 |
| Median | $168.93 |
| Standard deviation | $854.53 |
| Minimum / maximum | $16.68 / $14,303.07 |
| Q1 / Q3 | $78.35 / $473.14 |

**Observation:** The mean is approximately **2.71×** the median, while the standard deviation is about **1.87×** the mean. Three-quarters of transaction amounts are at or below approximately $473.14, yet the largest transaction exceeds $14,000.

**Interpretation:** Sales amounts are strongly dispersed, with a long upper tail. The median better represents the center of a typical transaction than the mean. A high standard deviation signals variability; it does not, by itself, prove that a specific number of transactions are erroneous or that a few customers dominate revenue.

**Business implication:** Report both mean and median transaction values. Segment high-value transactions, investigate their product mix, and measure the share of revenue contributed by the top 5% of transactions before making concentration claims.

**Suggested visual:** Box plot with a separate zoomed view for the lower 95% of sales, plus a histogram of transaction amounts.

### 2 | Customer Segmentation: Ages 35–44 Lead Revenue

| Age group | Total sales | Approx. share |
|---|---:|---:|
| 35–44 | $2,907,909.26 | 36.0% |
| 25–34 | $2,075,796.53 | 25.7% |
| 45–54 | $1,721,829.56 | 21.3% |
| Under 25 | $748,405.16 | 9.3% |
| Over 55 | $617,137.05 | 7.6% |

**Observation:** Customers aged **25–54 contribute approximately 83.1%** of recorded sales. The 35–44 group alone generates about **$2.91 million**.

**Interpretation:** These are the largest revenue-contributing demographic groups in the analyzed transactions. However, higher total revenue may reflect **more customers**, **more purchases per customer**, **larger transactions**, or a combination. Age alone does not explain the difference.

**Business implication:** Compare **revenue per customer**, **transactions per customer**, and **profit per customer** before targeting campaigns solely on total revenue. Consider tailored acquisition efforts for underrepresented segments.

**Suggested visual:** Horizontal bar chart sorted by total revenue, with revenue share labels.

### 3 | Product Preference: Electronics Leads Across Age Groups

Counts below represent **sales transaction rows**, not necessarily individual units or distinct orders.

| Age group | Electronics | Office Supplies | Furniture | Appliances |
|---|---:|---:|---:|---:|
| Under 25 | 733 | 433 | 319 | 171 |
| 25–34 | 2,003 | 1,083 | 825 | 508 |
| 35–44 | 2,928 | 1,569 | 1,137 | 710 |
| 45–54 | 1,738 | 1,020 | 678 | 403 |
| Over 55 | 623 | 320 | 278 | 146 |

**Observation:** Electronics ranks first for all five age groups, followed by Office Supplies. The 35–44 group records the largest count in each category, while Appliances has the lowest count.

**Interpretation:** Category popularity appears broadly consistent by age in **absolute counts**. This does not establish a stronger *relative preference* for a category until each age group's counts are normalized to percentages.

**Business implication:** Prioritize a closer look at Electronics inventory and profitability, but compare **units sold**, **sales revenue**, **gross profit**, and **category share within each age group** before changing stock levels.

**Suggested visual:** Grouped bars for absolute purchases plus a 100% stacked bar chart for within-age category shares.

### 4 | Cohort Size: First-Observed Customer Acquisition Declines

**Observation:** The reported cohort plot shows roughly **200–275** first-observed customers per month in stronger periods of 2022, versus approximately **30–60** in many months of 2024–2025.

**Interpretation:** Fewer customers are first observed in later months. Because the data only covers 2022–2025, a customer's first recorded purchase is not necessarily their first purchase ever. A declining cohort-size chart is **not** a retention-rate chart.

**Business implication:** Calculate monthly cohort retention and repeat-purchase rates, alongside marketing or acquisition activity if available. This helps distinguish lower acquisition from stronger or weaker repeat engagement.

**Suggested visual:** Cohort-size line chart and a separate retention heatmap once retention rates are computed.

### 5 | Time Series: Volatile Daily Sales, Accumulating Revenue

**Observation:** The reported daily-sales plot has substantial fluctuations, often around **$2,000–$10,000**, with occasional larger peaks. The cumulative-sales line reaches approximately **$8.07 million** by the end of 2025.

**Interpretation:** A cumulative total rises as positive sales are added, so its upward slope alone does **not** demonstrate accelerating growth or improving profitability. The daily chart shows volatility; seasonality is a hypothesis requiring month-by-month or year-over-year comparison.

**Business implication:** Add monthly revenue and profit, rolling averages, and month-over-month growth rates. Investigate unusually high-sales dates using order mix, quantities, and discounts rather than attributing spikes to promotions without evidence.

**Suggested visual:** Daily sales line chart, monthly rolling average, and cumulative revenue line chart.

## Actionable Recommendations

| Priority | Recommended next step | Evidence / question to validate |
|---|---|---|
| High | Measure average spend and profit per customer by age group | Does the 35–44 group lead after adjusting for group size? |
| High | Analyze Electronics revenue, margin and inventory turnover | Does the most purchased category also generate the most profit? |
| High | Investigate top-value transactions | What fraction of revenue comes from the top 5% of transactions? |
| Medium | Build a monthly retention heatmap | Are smaller new-customer cohorts offset by repeat purchasing? |
| Medium | Compare monthly sales and profit | Is business performance improving, beyond cumulative totals? |
| Medium | Evaluate store/region and discount performance | Which locations and discount levels contribute to margin? |

## Conclusions

The project demonstrates how PostgreSQL can turn a cleaned, normalized sales dataset into interpretable business metrics. The strongest supported findings are **high transaction-value dispersion**, **large revenue contribution from ages 25–54**, **Electronics' leading transaction frequency**, **smaller later first-purchase cohorts**, and **substantial cumulative revenue** over 2022–2025. These findings are useful starting points for business decisions, but profitability, retention, and causality should be evaluated with additional measures rather than inferred from these charts alone.


## Diagrams
![alt text](image.png)
![alt text](image-2.png)
![alt text](image-1.png)
![alt text](image-3.png)
![alt text](image-4.png)
![alt text](image-5.png)
![alt text](image-6.png)

