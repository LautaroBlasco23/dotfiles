---
name: default-software-development
description: >-
  Default multi-agent architecture for software development objectives, following
  a five-stage SDLC reference lifecycle (Planning, Requirements Analysis, Design,
  Development, Testing) with an orchestrator, specialized stage agents, a
  synthesizer, and a final Agent Reviewer phase. Reusable for features,
  applications, systems, refactors, and other development initiatives.
type: workflow
version: 1
agents:
  - orchestrator
  - planning-agent
  - requirements-analysis-agent
  - design-agent
  - development-agent
  - testing-agent
  - test-auditor
  - synthesizer
  - agent-reviewer
skills: []
---

# Default Software Development Workflow

This is the default architecture for completing software development tasks. It
uses the Software Development Life Cycle (SDLC) as a reference: five primary
stages with dedicated specialized agents, coordinated by an orchestrator and
validated by a synthesizer and final Agent Reviewer. It is a generic, reusable
workflow, not a task-specific skill.

## Architecture

```text
                  User Objective
                        |
                        v
              Software Development
                  Orchestrator
                        |
                        v
                1. Planning Agent
                        |
                        v
           2. Requirements Analysis Agent
                        |
                        v
                 3. Design Agent
                        |
                        v
               4. Development Agent
                        |
                        v
                 5. Testing Agent
                        |
                        v
          Synthesizer
                        |
                        v
                 Final Validation
                        |
                        v
                 Agent Reviewer
                        |
                        v
                  Final Delivery
```

The default lifecycle is sequential. The Orchestrator may coordinate parallel
execution within a stage when dependencies and task boundaries allow it.

## Agents

Agent definitions live in the dotfiles `agents/` directory and are installed into
the agent environments:

- `orchestrator` — owns lifecycle execution, scaling,
  delegation, context transfer, remediation, and ordering.
- `planning-agent` — stage 1: objective, feasibility, scope, risks, milestones,
  and initial strategy.
- `requirements-analysis-agent` — stage 2: verifiable requirements and SRS.
- `design-agent` — stage 3: HLD/LLD, interfaces, data models, and trade-offs.
- `development-agent` — stage 4: implementation, unit tests, integrated changes.
- `testing-agent` — stage 5: independent evaluation, test execution, defects, and
  quality assessment.
- `test-auditor` — read-only test quality audit: classifies existing tests and
  reports evidence-backed findings; triggered when tests are added or modified.
- `synthesizer` — cross-stage coherence and final delivery
  validation.
- `agent-reviewer` — final phase: evaluates agent execution and captures reusable
  AI-setup knowledge.

## Stages

### Stage 1 — Planning

- **Agent:** `planning-agent`
- **Input:** user objective, initial constraints/context.
- **Responsibilities:** understand the objective, evaluate feasibility, define
  scope/boundaries, identify constraints/dependencies/risks, estimate effort and
  resources, identify approaches, establish milestones/priorities, and decide
  whether the full SDLC or a reduced lifecycle is appropriate.
- **Output artifact:** `execution/planning.md`
- **Boundary:** must not prematurely define detailed technical requirements or
  architecture; those belong to later stages.
- **Gate:** scope, feasibility, risk, resource/agent allocation, high-level
  milestones, execution strategy.

### Stage 2 — Requirements Analysis

- **Agent:** `requirements-analysis-agent`
- **Input:** original objective, `planning.md`.
- **Responsibilities:** identify functional and non-functional requirements,
  business rules, actors/interactions, constraints/assumptions, edge cases, and
  acceptance criteria; resolve ambiguities with the Orchestrator or user.
- **Output artifact:** `execution/requirements/SRS.md`
- **Gate:** SRS is clear, testable, and traceable, with assumptions and unresolved
  questions explicit.

### Stage 3 — Design

- **Agent:** `design-agent`
- **Input:** objective, planning context, `requirements/SRS.md`.
- **Responsibilities:** define HLD and LLD, modules/services/boundaries,
  interfaces/contracts, data models/persistence, architectural patterns,
  scalability/security/performance/maintainability, error handling/observability,
  UI/UX when relevant, and technical risks/trade-offs.
- **Output artifacts:** `execution/design/HLD.md`, `execution/design/LLD.md`
- **Gate:** design satisfies the SRS and documents architectural decisions,
  rationale, implementation recommendations, and trade-offs.

### Stage 4 — Development

- **Agent:** `development-agent`
- **Input:** `requirements/SRS.md`, `design/HLD.md`, `design/LLD.md`, repository
  conventions.
- **Responsibilities:** translate design into implementation tasks, write
  production-quality code, follow repository conventions, implement components
  and integrations, write unit tests, review quality, integrate changes, handle
  implementation defects, and maintain consistency with requirements/design. When
  tests are added or modified, invoke the read-only `test-auditor` and address
  blocking findings before considering test work complete.
- **Output artifact:** `execution/development.md` plus the implemented code and
  unit tests in the task workspace.
- **Delegation:** may delegate bounded implementation tasks to specialized
  subagents with explicit ownership, context, completion criteria, and conflict
  avoidance; validate contributions before integration.
- **Gate:** implemented source, unit tests audited by `test-auditor` (report or
  explicit no-blocking-findings result), integrated components, summary of work
  and known limitations.

### Stage 5 — Testing

- **Agent:** `testing-agent`
- **Input:** objective, `requirements/SRS.md`, design artifacts, implementation
  and development summary.
- **Responsibilities:** review implementation against the SRS and design; execute
  unit, integration, system, and UAT tests where applicable; identify functional
  defects and regressions; evaluate non-functional requirements; verify edge cases
  and failure scenarios; report coverage and unresolved issues. When tests are
  added or modified, ensure the read-only `test-auditor` audits them and include
  its findings and verdict in the quality assessment.
- **Output artifact:** `execution/testing.md`
- **Gate:** test strategy/results, defect reports, requirements-to-test
  traceability, regression findings, coverage where available, test-auditor
  findings, final quality assessment.
- **Feedback loops:** defects are routed by the Orchestrator to the responsible
  stage (Development, Design, or Requirements Analysis), then affected downstream
  stages are revisited.

## Orchestration rules

- Interpret the objective and choose lifecycle scope. Do not blindly execute all
  five full stages: a small bug fix may use reduced planning, implementation, and
  testing; a new feature may use the complete lifecycle; a major application may
  require extensive stages.
- Invoke stage agents in order and provide relevant previous-stage outputs.
- Track stage completion and required deliverables; validate before advancing.
- Resolve cross-stage inconsistencies and coordinate remediation/iteration.
- Parallelize only independent work with explicit ownership and clear boundaries.
- Escalate important ambiguities or blockers to the user.
- Invoke the Synthesizer after stage completion and route any remediation it finds.
- Invoke the Agent Reviewer after final synthesis, then deliver the result.
- The Orchestrator coordinates and validates; stage work belongs to specialized
  agents. It does not store project execution artifacts in global memory.

## Synthesis and final validation

The Synthesizer reviews all stage outputs and independently checks that:

- Requirements, design, implementation, and testing are consistent.
- Required deliverables exist and contradictions are resolved or escalated.
- Implementation satisfies the original objective.
- Testing adequately validates the requirements.
- Traceability holds from objective → requirements → design → implementation →
  tests → validation.

It produces `execution/synthesis.md` with the final delivery report, residual
risks, and unresolved items. It declares completion only when relevant stages
produced sufficient evidence; otherwise it coordinates remediation with the
Orchestrator.

## Agent Reviewer phase

After the Synthesizer completes final validation, invoke `agent-reviewer` with
the full lifecycle evidence: planning decisions, requirements analysis, design
decisions, development delegation and implementation, testing results,
orchestration decisions, iterations/remediation, synthesizer findings, and user
feedback if available.

The Reviewer evaluates the workflow itself, including whether the lifecycle was
unnecessarily complex for the objective, whether all five agents were necessary,
whether stage responsibilities were well defined, whether agents received
sufficient context, whether stage transitions were effective, whether delegation
was effective, whether the Synthesizer identified inconsistencies, whether Testing
caught problems earlier stages should have prevented, whether a different topology
could help, whether additional validation checkpoints are needed, and whether
individual agents can improve.

It saves reusable observations in `.memory/observations/` and actionable pending
proposals in the appropriate `.memory/suggestions/` categories. It must not modify
this workflow or its agents.

## Execution artifacts and context transfer

Each stage produces structured outputs subsequent agents consume. Use explicit
artifact references rather than relying exclusively on conversation history.
Logical artifacts:

```text
execution/
├── planning.md
├── requirements/
│   └── SRS.md
├── design/
│   ├── HLD.md
│   └── LLD.md
├── development.md
├── testing.md
└── synthesis.md
```

These are logical execution artifacts, not permanent global memory. Store them in
the appropriate task context or working location according to the execution
environment; do not commit project-specific artifacts into `.memory/`. Agents
receive only the relevant context required for their responsibilities, including
references to upstream artifacts. Maintain traceability between objectives,
requirements, design decisions, implementation tasks, tests, and final validation.

## Flexibility

The SDLC is the default reference architecture, not an inflexible constraint.
The Orchestrator may skip irrelevant stages, reduce stage depth, revisit previous
stages, execute independent development tasks in parallel, invoke specialized
subagents within stages, request user clarification, and adapt the lifecycle to
objective complexity and risk. It must preserve the core separation of
responsibilities between planning, requirements, design, development, and testing.
Other task-specific skills can reuse this architecture with reduced or tailored
stage depth.

## Invocation

Read this workflow definition and follow it. In environments with subagent
support, the main agent spawns `orchestrator` with the user objective; the
Orchestrator scales the lifecycle and delegates to the defined agents. In
environments without automatic workflow discovery, pass this definition path and
the relevant agent definitions explicitly.
