---
name: prioritization
description: "Reference guide to 9 prioritization frameworks (RICE, ICE, Kano, MoSCoW, Opportunity Score, and more) with formulas and templates, plus hands-on feature backlog prioritization with top-5 recommendations. Use when selecting a prioritization method, comparing frameworks like RICE vs ICE, ranking product ideas, making scope decisions, or prioritizing a feature backlog. Trigger on: prioritize, prioritization, RICE, ICE, Kano, MoSCoW, Opportunity Score, backlog, ranking, what to build first."
---

# Prioritization Frameworks & Backlog Ranking

## Core Principle
Never allow customers to design solutions. Prioritize **problems (opportunities)**, not features.

## Key Frameworks

### Opportunity Score (Recommended for problems)
Survey customers on Importance and Satisfaction (normalize to 0-1):
- **Opportunity Score** = Importance × (1 − Satisfaction)
- High Importance + Low Satisfaction = best opportunities
- Plot on Importance vs Satisfaction chart; upper-left quadrant is the sweet spot

### ICE (Recommended for quick initiative scoring)
- **I** (Impact) = Opportunity Score × # Customers affected
- **C** (Confidence) = 1-10
- **E** (Ease) = 1-10
- **Score** = I × C × E

### RICE (For larger teams needing granularity)
- **R** (Reach) = # Customers affected
- **I** (Impact) = Opportunity Score per customer
- **C** (Confidence) = 0-100%
- **E** (Effort) = Person-months
- **Score** = (R × I × C) / E

### All 9 Frameworks Overview

| Framework | Best For | Key Insight |
|---|---|---|
| Eisenhower Matrix | Personal tasks | Urgent vs Important |
| Impact vs Effort | Quick triage | Simple 2×2, not rigorous for strategy |
| Risk vs Reward | Initiatives | Like Impact/Effort but accounts for uncertainty |
| **Opportunity Score** | Customer problems | **Recommended.** Importance × (1 − Satisfaction) |
| Kano Model | Understanding expectations | Must-be, Performance, Attractive, Indifferent, Reverse |
| Weighted Decision Matrix | Multi-factor decisions | Assign weights, score each option |
| **ICE** | Ideas/initiatives | Quick scoring, recommended |
| **RICE** | Ideas at scale | Adds Reach to ICE |
| MoSCoW | Requirements | Must/Should/Could/Won't |

**OKRs, KPIs, and NSM are interconnected — not alternatives.** Key Results always refer to quantitative metrics. KPIs = key metrics tracked over time. NSM = single customer-centric KPI as leading indicator.

---

## Feature Backlog Prioritization

When given a backlog to prioritize:

1. **Confirm product objective** and success metrics
2. **Evaluate each feature** against: Impact (Opportunity Score if data available), Effort, Risk, Strategic alignment
3. **Recommend top 5** with: Clear ranking, brief rationale, key trade-offs, what was deprioritized and why
4. **Present as prioritization table** if helpful

---

## Templates
- [Opportunity Score intro (PDF)](https://drive.google.com/file/d/1ENbYPmk1i1AKO7UnfyTuULL5GucTVufW/view)
- [ICE Template (Google Sheets)](https://docs.google.com/spreadsheets/d/1LUfnsPolhZgm7X2oij-7EUe0CJT-Dwr-/edit)
- [RICE Template (Google Sheets)](https://docs.google.com/spreadsheets/d/1S-6QpyOz5MCrV7B67LUWdZkAzn38Eahv/edit)

## Further Reading
- [The Product Management Frameworks Compendium](https://www.productcompass.pm/p/the-product-frameworks-compendium)
- [Kano Model](https://www.productcompass.pm/p/kano-model-how-to-delight-your-customers)
