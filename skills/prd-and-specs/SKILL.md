---
name: prd-and-specs
description: "Write product requirements documents (PRDs) using an 8-section template, create user stories (3 C's + INVEST), job stories (JTBD format), and WWA backlog items. Use when writing a PRD, feature spec, user stories, job stories, backlog items, acceptance criteria, or breaking features into work items. Trigger on: PRD, product requirements, feature spec, user story, job story, backlog item, acceptance criteria, INVEST, WWA format."
---

# PRD & Specification Writing

Produce clear specifications from strategic PRDs down to individual backlog items.

---

## 1. Product Requirements Document (8-Section PRD)

1. **Summary** (2-3 sentences): What is this document about?
2. **Contacts**: Name, role, comment for key stakeholders
3. **Background**: Context, why now, what changed or became possible
4. **Objective**: What's the objective? How does it align with vision/strategy? Key Results (SMART OKR format)
5. **Market Segment(s)**: For whom? Constraints? (Markets = people's problems, not demographics)
6. **Value Proposition(s)**: Customer jobs/needs, gains, pains solved, competitive advantage. Consider Value Curve.
7. **Solution**: 7.1 UX/Prototypes, 7.2 Key Features, 7.3 Technology (optional), 7.4 Assumptions
8. **Release**: Timeline (relative, not exact dates), first version vs. future versions

Write for accessibility. Be data-driven. Flag assumptions. Save as `PRD-[product-name].md`.

---

## 2. User Stories (3 C's + INVEST)

**Format:** As a [user role], I want to [action], so that [benefit].

**3 C's:** Card (title + one-liner), Conversation (detailed intent), Confirmation (acceptance criteria)

**INVEST:** Independent, Negotiable, Valuable, Estimable, Small, Testable

**Template:**
- **Title**: Feature name
- **Description**: As a [role], I want to [action], so that [benefit]
- **Design**: Link to Figma/Miro
- **Acceptance Criteria** (4-6): Clear, testable, observable behavior, edge cases, performance/accessibility

Size for one sprint. Stories should be independent and developable in any order.

---

## 3. Job Stories (JTBD Format)

**Format:** When [situation], I want to [motivation], so I can [outcome].

Focus on the job context, not the user role. Identify situations that trigger the need.

**Template:**
- **Title**: Job outcome
- **Description**: When [situation], I want to [motivation], so I can [outcome]
- **Design**: Link to design files
- **Acceptance Criteria** (6-8): Situation recognized, system enables motivation, progress visible, outcome achieved, edge cases handled

---

## 4. Why-What-Acceptance (WWA) Backlog Items

For teams that prefer strategic context in their backlog items.

**Template:**
- **Title**: What will be delivered
- **Why**: 1-2 sentences connecting to strategic context and team objectives
- **What**: Short description + design link. A reminder of discussion, not detailed spec. 1-2 paragraphs max.
- **Acceptance Criteria** (4): Observable, verifiable outcomes

Items should be independent, valuable, testable, and sized for one sprint.

---

## Choosing the Right Format

| Format | Best For |
|---|---|
| **PRD** | New features or products needing full alignment |
| **User Stories** | Standard agile backlog, role-based actions |
| **Job Stories** | Context-driven work, JTBD-oriented teams |
| **WWA** | Teams wanting strategic context in every item |

---

## Process

1. Gather context (files, designs, strategy docs)
2. Clarify the feature/product scope
3. Select the appropriate format
4. Write clearly — aim for primary school readability
5. Save as markdown

## Further Reading

- [How to Write a Product Requirements Document?](https://www.productcompass.pm/p/prd-template)
- [How to Write User Stories: The Ultimate Guide](https://www.productcompass.pm/p/how-to-write-user-stories)
