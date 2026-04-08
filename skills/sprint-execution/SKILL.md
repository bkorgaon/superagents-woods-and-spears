---
name: sprint-execution
description: "Sprint execution toolkit — plan sprints with capacity and dependencies, run retrospectives (Start/Stop/Continue, 4Ls, Sailboat), write test scenarios from user stories, generate release notes from tickets, summarize meetings into structured notes, and create dummy datasets for testing. Use when planning a sprint, running a retro, writing test cases, creating changelogs, processing meeting transcripts, or generating test data. Trigger on: sprint planning, sprint plan, retrospective, retro, test scenarios, test cases, QA, release notes, changelog, meeting notes, meeting summary, dummy data, test data, mock data."
---

# Sprint Execution Toolkit

Day-to-day PM execution: planning sprints, running retros, writing tests, shipping releases, and documenting decisions.

---

## 1. Sprint Planning

### Process
1. **Estimate capacity**: Team members × availability − PTO/meetings/on-call. Historical velocity (last 3 sprints avg). Reserve 15-20% buffer for unexpected work.
2. **Select stories**: Pull from prioritized backlog (highest priority first). Verify Definition of Ready (clear AC, estimated, no blockers). Stop when capacity reached.
3. **Map dependencies**: Identify story-to-story and external dependencies. Sequence dependent stories. Flag external owners. Identify critical path.
4. **Identify risks**: High uncertainty stories, external dependencies, knowledge concentration (bus factor). Suggest mitigations.
5. **Define sprint goal**: Single clear sentence capturing the sprint's primary value delivery.

**Output**: Sprint goal, duration, capacity, committed stories with points/owners/dependencies, risks with mitigations.

---

## 2. Sprint Retrospective

### Formats (choose based on context)

**Start / Stop / Continue**: Start doing, Stop doing, Keep doing.

**4Ls**: Liked, Learned, Lacked, Longed For.

**Sailboat**: Wind (propels us), Anchor (holds back), Rocks (risks), Island (goal).

### Process
1. If raw feedback provided, group into themes, identify frequency and sentiment patterns
2. Analyze sprint performance: goal achieved? velocity vs commitment? blockers?
3. Generate **2-3 prioritized action items** (more won't get done):

| Priority | Action Item | Owner | Deadline | Success Metric |
|---|---|---|---|---|
| 1 | [Specific, actionable] | [Name] | [Date] | [How we'll know] |

4. Reference previous retro actions — were they completed?

Keep tone constructive. Goal is improvement, not blame.

---

## 3. Test Scenarios

Create comprehensive test scenarios from user stories.

**Template per scenario:**
- **Test Scenario**: Clear name
- **Test Objective**: What this validates
- **Starting Conditions**: System state, data setup, permissions
- **User Role**: Who performs the test
- **Test Steps**: Step-by-step actions with expected result after each
- **Expected Outcomes**: Observable results, performance criteria

Cover happy path, edge cases, error scenarios, boundary conditions.

---

## 4. Release Notes

Transform technical tickets/changelogs into user-facing release notes.

### Process
1. Extract from tickets: what changed, who it affects, why it matters
2. Categorize: New Features, Improvements, Bug Fixes, Breaking Changes, Deprecations
3. Write each entry: lead with user benefit, plain language, 1-3 sentences

**Example transformation:**
- Technical: "Implemented Redis caching layer for dashboard API endpoints"
- User-facing: "Dashboards now load up to 3× faster, so you spend less time waiting and more time analyzing."

### Format
```
# [Product] — [Version / Date]
## New Features
- **[Feature name]**: [What it does and why it matters]
## Improvements
- **[Area]**: [What got better and how it helps]
## Bug Fixes
- Fixed [issue in user terms]
## Breaking Changes (if any)
- **Action required**: [What users need to do]
```

Adjust tone to product voice (professional B2B, friendly consumer, developer-focused API).

---

## 5. Meeting Summary

Structured notes from transcripts or recordings.

**Template:**
```
## Meeting Summary
**Date & Time**: [Date, start/end]
**Participants**: [Names and roles]
**Topic**: [Short title]

**Summary**
- Point 1: [Key discussion or decision]
- Point 2: ...

**Action Items**
| Due Date | Owner | Action |
|---|---|---|
| [Date] | [Name] | [What needs to happen] |

**Decisions Made**
- [Decision 1]

**Open Questions**
- [Unresolved question 1]
```

Be objective. Highlight what affects the roadmap. Make action items crystal clear.

---

## 6. Dummy Dataset Generation

Generate realistic test data with customizable columns, constraints, and formats.

**Process:**
1. Identify dataset type and domain
2. Define columns: names, data types, value ranges
3. Set row count and output format (CSV, JSON, SQL, Python script)
4. Apply realistic patterns and business constraints
5. Generate or script the data

For large datasets, output an executable Python script using csv/json/random/datetime. For small datasets, generate data directly.

---

## Process
1. Gather context (backlogs, transcripts, tickets, feedback)
2. Select the right execution tool
3. Keep output practical and actionable
4. Save as markdown

## Further Reading
- [How Meta Uses Pre-Mortems](https://www.productcompass.pm/p/how-to-run-pre-mortem-template)
- [How to Write User Stories](https://www.productcompass.pm/p/how-to-write-user-stories)
