# Agent Spears & Agent Woods

**Two AI agents that turn Claude Code into a CXO-grade engineering and product team.**

- **Agent Spears** (Brit/Britney) — Your engineering orchestrator. Plans, builds, tests, deploys, and explains everything in plain English.
- **Agent Woods** (Elle) — Your product & business orchestrator. Strategy, market analysis, pricing, GTM, PRDs, metrics, and everything between idea and execution.

They coordinate: Woods defines *what* to build and *why*; Spears figures out *how* and ships it.

---

## Quick Start

```bash
# Clone the repo
git clone https://github.com/YOUR-USERNAME/agent-spears-and-woods.git
cd agent-spears-and-woods

# Install all 52 skills (Mac/Linux)
chmod +x install.sh && ./install.sh

# Or on Windows PowerShell
.\install.ps1
```

Then customize your CLAUDE.md:
```bash
cp CLAUDE-TEMPLATE.md ~/.claude/CLAUDE.md    # Mac/Linux
# or
Copy-Item CLAUDE-TEMPLATE.md "$env:USERPROFILE\.claude\CLAUDE.md"   # Windows
```

Open the file and fill in your role, industry, and preferences.

---

## Prerequisites

### Claude Code (required)

You need [Claude Code](https://docs.anthropic.com/en/docs/claude-code/overview) — the CLI/desktop/IDE tool from Anthropic. This is NOT the same as claude.ai chat.

Requires an Anthropic API key or Claude Max subscription.

### MCP Servers (optional, recommended)

The agents work better with these connected:

| MCP Server | What It Enables |
|-----------|----------------|
| Google Calendar | Woods can check schedules, find meeting times, create events |
| Gmail | Woods can search emails, draft replies, read threads |
| Google Drive | Woods can search for existing strategy docs and prior work |
| GitHub | Spears can create PRs, manage issues, review code |
| Browser automation | Both agents can research competitors, check live products |

See: [MCP Server docs](https://docs.anthropic.com/en/docs/claude-code/mcp-servers)

---

## What's Included

### Orchestrator Agents (2)

| Skill | Description |
|-------|-------------|
| `agent-spears` | Master engineering orchestrator — scans all engineering/workflow/security skills and assembles the right combination for any build task |
| `agent-woods` | Master product & business orchestrator — scans all PM/strategy/market skills and assembles the right combination for any business task |

### Workflow Skills (12)

| Skill | Description |
|-------|-------------|
| `brainstorming` | Explore intent, requirements, and design before implementation |
| `writing-plans` | Create multi-step implementation plans for approval |
| `executing-plans` | Execute plans with review checkpoints |
| `test-driven-development` | Write tests first, then implementation |
| `systematic-debugging` | Structured bug diagnosis before proposing fixes |
| `verification-before-completion` | Evidence before "done" claims |
| `requesting-code-review` | Verify completed work meets requirements |
| `receiving-code-review` | Handle review feedback with technical rigor |
| `dispatching-parallel-agents` | Run independent tasks simultaneously |
| `subagent-driven-development` | Execute plans with parallel agents |
| `using-git-worktrees` | Isolated feature workspaces |
| `finishing-a-development-branch` | Merge, PR, or cleanup decisions |

### Product & Business Skills (20)

| Skill | Description |
|-------|-------------|
| `product-strategy` | Vision, strategy canvas, lean canvas, BMC, Ansoff growth matrix |
| `value-proposition` | JTBD templates, segment-specific messaging |
| `market-analysis` | SWOT, Porter's Five Forces, PESTLE |
| `market-sizing-segmentation` | TAM/SAM/SOM, beachhead selection |
| `user-research` | Personas, interview scripts, journey maps |
| `product-discovery` | Opportunity Solution Trees, ideation |
| `assumption-testing` | Risk matrices, experiment design |
| `pricing-and-monetization` | Pricing models, WTP analysis |
| `gtm-strategy` | GTM plans, growth loops, ICP definition |
| `competitive-battlecard` | Sales-ready competitive analysis |
| `prioritization` | RICE, ICE, Kano, backlog ranking |
| `prd-and-specs` | PRDs, user stories, job stories |
| `create-prd` | Comprehensive PRD template |
| `metrics-and-analytics` | North Star Metric, dashboards, A/B tests |
| `okrs-and-planning` | OKRs, outcome-focused roadmaps |
| `sprint-execution` | Sprint planning, retros, release notes |
| `pm-toolkit` | Stakeholder maps, pre-mortems, NDAs |
| `cohort-analysis` | Retention curves, feature adoption |
| `ab-test-analysis` | Statistical significance analysis |
| `sql-queries` | Natural language to SQL |

### Engineering Domain Skills (10)

| Skill | Description |
|-------|-------------|
| `architecture` | ADRs, technology decisions |
| `system-design` | APIs, data models, service boundaries |
| `code-review` | Security, performance, correctness |
| `debug` | Reproduce, isolate, diagnose, fix |
| `testing-strategy` | Test plans and coverage design |
| `tech-debt` | Identify and prioritize refactoring |
| `documentation` | READMEs, runbooks, API docs |
| `deploy-checklist` | Pre-deployment verification |
| `incident-response` | Triage, communicate, postmortem |
| `standup` | Generate standup updates |

### Security Skills (4)

| Skill | Description |
|-------|-------------|
| `secure-coding` | OWASP Top 10 prevention |
| `secure-architecture` | Zero-trust, SOC2, NIST design |
| `secure-auth-secrets` | Auth, OAuth, API key management |
| `secure-ops-compliance` | CI/CD security, compliance controls |

### File Format Skills (4)

| Skill | Description |
|-------|-------------|
| `pdf` | Read, create, merge, split PDFs |
| `xlsx` | Spreadsheets and data analysis |
| `pptx` | Presentations and pitch decks |
| `docx` | Word documents and reports |

---

## Usage

### Invoking the Agents

Use their names naturally:

- **"Spears, build me a dashboard for monitoring grid capacity"**
- **"Elle, what's our go-to-market strategy for this product?"**
- **"Brit, fix the API timeout bug"**
- **"Woods, create a PRD for the energy trading feature"**

### Coordinating Both Agents

1. Start with **Woods** to define what to build: *"Elle, help me spec out an energy portfolio optimizer"*
2. Hand off to **Spears** to build it: *"Brit, build what Woods just spec'd"*

### Tips

1. **Be specific about outcomes, not implementations.** Say "I need to understand if this market is worth entering" — not "run a Porter's Five Forces analysis."
2. **Let them brainstorm first.** The brainstorming phase catches 80% of bad assumptions.
3. **Trust their skill assembly.** If Woods pulls 4 skills for a simple question, she has a reason.
4. **Give them your context.** The more they know about your industry and constraints, the better.
5. **Correct them once, and they remember.** Feedback gets stored and applied going forward.

---

## Customization

### Adding Your Industry Context

Add to your `~/.claude/CLAUDE.md`:

```markdown
## Industry Context
- We operate in [industry segment]
- Our customers are [customer description]
- Key regulatory frameworks: [e.g., FERC, NERC CIP, EPA, state PUCs]
- Competitive landscape: [brief description]
- Our differentiator: [what makes you different]
```

### Adding a Third Agent

Create `~/.claude/skills/your-agent/SKILL.md` following the same pattern:

1. A `description` in frontmatter with trigger words
2. A skills matrix listing which skills it uses
3. An orchestration protocol for sequencing work
4. Coordination rules for working with the other agents

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Agent doesn't activate | Check the SKILL.md is at `~/.claude/skills/agent-name/SKILL.md` |
| "Skill not found" errors | Run `install.sh` / `install.ps1` again — all 52 folders must be in `~/.claude/skills/` |
| Generic output | Add more context to CLAUDE.md — industry, role, preferences |
| Agent ignores corrections | Add explicit rules to CLAUDE.md: "Never do X, always do Y" |
| Both agents activate | Use the agent's name at the start of your request |

---

## Repo Structure

```
agent-spears-and-woods/
  README.md              — This file
  CLAUDE-TEMPLATE.md     — Customizable CLAUDE.md template
  install.sh             — Mac/Linux one-command installer
  install.ps1            — Windows one-command installer
  skills/                — 52 skill folders (flat, mirrors ~/.claude/skills/)
    agent-spears/
    agent-woods/
    brainstorming/
    product-strategy/
    architecture/
    secure-coding/
    pdf/
    ... (52 total)
```

---

Built by a CPO who got tired of context-switching between strategy and shipping.
Shared because every executive deserves an AI team that actually works.
