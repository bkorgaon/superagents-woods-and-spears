---
name: metrics-and-analytics
description: "Product metrics and data analytics toolkit — define North Star Metrics and input metric constellations, design metrics dashboards, analyze A/B test results with statistical rigor, perform cohort retention analysis, and generate SQL queries from natural language. Use when choosing metrics, setting up dashboards, evaluating experiments, analyzing retention, writing SQL, or doing any product analytics work. Trigger on: North Star metric, metrics, KPI, dashboard, A/B test, experiment results, cohort analysis, retention, SQL query, analytics."
---

# Metrics & Analytics Toolkit

## 1. North Star Metric & Input Metrics

### Step 1: Classify the Business Game
- **Attention**: How much time do customers spend? (Facebook, Spotify)
- **Transaction**: How many transactions occur? (Amazon, Uber)
- **Productivity**: How efficiently can they achieve goals? (Canva, Notion)

### Step 2: Define North Star Metric
Must meet 7 criteria: Easy to understand, Customer-centric, Sustainable value, Vision-aligned, Quantitative, Actionable, Leading indicator.

**NSM is NOT**: multiple metrics, a revenue metric, an OKR, or a strategy.
**NSM IS**: a single customer-centric KPI reflecting value delivered, leading indicator of business success.

### Step 3: Define 3-5 Input Metrics
Levers that drive the North Star. Each should be easier to move short-term and directly contribute to the NSM.

---

## 2. Metrics Dashboard Design

**4 criteria for a good metric** (Ben Yoskovitz): Understandable, Comparative, Ratio/Rate, Behavior-changing.

### Dashboard Layers
- **North Star**: Single metric + trend
- **Input Metrics** (3-5): Levers that drive the NSM
- **Health Metrics**: Guardrails (latency, error rate, NPS)
- **Business Metrics**: Revenue, CAC, LTV, churn

For each metric: Definition (exact calculation), Data source, Visualization type, Target, Alert threshold.

**Review cadence**: Daily (operational health), Weekly (input metrics), Monthly (NSM + business), Quarterly (strategic recalibration).

---

## 3. A/B Test Analysis

### Validation Checklist
- Sample size adequate? n = (Z²α/2 × 2 × p × (1-p)) / MDE²
- Duration covers 1-2 business cycles?
- Sample ratio mismatch (SRM)?
- Novelty/primacy effects washed out?

### Statistical Analysis
- Conversion rates for control and variant
- Relative lift: (variant - control) / control × 100
- p-value (two-tailed z-test or chi-squared)
- 95% confidence interval
- Practical significance (meaningful for business?)
- Guardrail metric check

### Decision Framework

| Outcome | Recommendation |
|---|---|
| Significant positive, no guardrail issues | **Ship it** |
| Significant positive, guardrail concerns | **Investigate** |
| Not significant, positive trend | **Extend the test** |
| Not significant, flat | **Stop the test** |
| Significant negative | **Don't ship** |

Generate Python scripts for calculations if raw data provided.

---

## 4. Cohort Analysis & Retention

### Process
1. Read and validate data (CSV, Excel, JSON)
2. Calculate retention rates and engagement trends by cohort
3. Create visualizations (retention heatmaps, line charts, adoption curves)
4. Identify patterns: early churn, late-stage changes, feature adoption clusters, seasonal trends
5. Suggest follow-up research: targeted interviews, feature surveys, session replays, A/B tests

---

## 5. SQL Query Generation

Transform natural language to optimized SQL. Supports BigQuery, PostgreSQL, MySQL, Snowflake.

### Process
1. Understand database schema (from files or description)
2. Clarify data needs and SQL dialect
3. Generate optimized query with comments
4. Explain logic, suggest performance optimizations
5. Optionally generate test scripts

---

## Process

1. Gather context (data files, strategy docs, schemas)
2. Select the right analytics tool
3. Think step by step; generate Python/SQL scripts when data is provided
4. Save output as markdown

## Further Reading

- [The North Star Framework 101](https://www.productcompass.pm/p/the-north-star-framework-101)
- [A/B Testing 101](https://www.productcompass.pm/p/ab-testing-101-for-pms)
- [The Product Analytics Playbook](https://www.productcompass.pm/p/the-product-analytics-playbook-aarrr)
- [Are You Tracking the Right Metrics?](https://www.productcompass.pm/p/are-you-tracking-the-right-metrics)
