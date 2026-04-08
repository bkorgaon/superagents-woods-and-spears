---
name: assumption-testing
description: "Identify, prioritize, and test risky assumptions — for both existing features and new products. Covers Value/Usability/Viability/Feasibility risks (plus Ethics/GTM/Strategy/Team for new products), Impact×Risk prioritization matrix, and experiment design (prototypes, A/B tests, pretotypes, lean startup methods). Use when stress-testing ideas, doing risk assessment, planning experiments, validating assumptions, creating pretotypes, or testing market demand. Trigger on: assumptions, risks, experiments, validate, pretotype, hypothesis, test idea, XYZ hypothesis, risk assessment."
---

# Assumption Testing & Experiment Design

Identify what could go wrong, prioritize what to test, and design experiments to validate fast.

---

## 1. Identify Assumptions

### For Existing Products (4 risk areas)
Think from PM, Designer, and Engineer perspectives about why this feature might fail:
- **Value**: Will it create value? Does it solve a real problem?
- **Usability**: Will users figure it out? Is the learning curve acceptable?
- **Viability**: Can marketing, sales, finance, and legal support it?
- **Feasibility**: Can it be built? Are there integration risks?

### For New Products (extend to 8 risk areas)
Add four critical categories for new ventures:
- **Ethics**: Should we do it? Ethical considerations? Risk to customers?
- **Go-to-Market**: Can we market it? Right channels? Right messaging? Right timing?
- **Strategy & Objectives**: Are our assumptions sound? Can others copy our strategy? PESTLE factors?
- **Team**: Right people? Right tools? Will the team stay long enough?

For each assumption: What specifically could go wrong, confidence level (H/M/L), suggested test.

---

## 2. Prioritize Assumptions (Impact × Risk Matrix)

For each assumption, evaluate:
- **Impact** = Value created × Number of customers affected (use Opportunity Score: Importance × (1 − Satisfaction))
- **Risk** = (1 − Confidence) × Effort

**Matrix:**
| | Low Risk | High Risk |
|---|---|---|
| **High Impact** | Proceed to implementation | **Design an experiment** |
| **Low Impact** | Defer testing | Reject the idea |

Focus experiments on High Impact × High Risk assumptions first.

---

## 3. Design Experiments (Existing Products)

Methods to consider:
- First-click testing or task completion with prototype
- Feature stubs or fake door tests
- Technical spikes
- A/B tests on production (with risk mitigation)
- Wizard of Oz approaches
- Behavioral survey validation

**For each experiment specify:**

| Field | Description |
|---|---|
| Assumption | What do we believe? |
| Experiment | What will we do? |
| Metric | What will be measured? |
| Success threshold | Expected value if we're right |

**Key principles:** Measure behavior, not opinions. Test responsibly. Maximum learning, minimal effort.

---

## 4. Design Lean Startup Experiments (New Products)

### XYZ Hypothesis
"At least X% of Y will do Z"
- X% = expected engagement rate
- Y = specific target market
- Z = how they'll engage

### Pretotype Methods (Alberto Savoia, *The Right It*)
- **Landing Page**: Measure sign-ups or clicks
- **Explainer Video**: Measure engagement
- **Email Campaign**: Measure response and CTR
- **Pre-Order/Waitlist**: Test willingness to pay (skin-in-the-game)
- **Concierge/Manual MVP**: Deliver service manually to test value

**Savoia's principles:**
- **Skin-in-the-Game**: Real commitment (time, money, reputation) is the only reliable signal
- **Your Own Data (YODA)**: Collect your own data through experiments. "The market for your idea does not care about the market for someone else's idea."

---

## Process

1. Gather context (PRDs, research, designs)
2. Identify assumptions from multiple perspectives
3. Prioritize using Impact × Risk matrix
4. Design targeted experiments for highest-priority assumptions
5. Present in clear tables; save as markdown

## Further Reading

- [Assumption Prioritization Canvas](https://www.productcompass.pm/p/assumption-prioritization-canvas)
- [Testing Product Ideas: The Ultimate Validation Experiments Library](https://www.productcompass.pm/p/the-ultimate-experiments-library)
- [How to Build the Right Product with Alberto Savoia](https://www.productcompass.pm/p/how-to-build-the-right-product-with)
