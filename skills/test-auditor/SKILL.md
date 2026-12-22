---
name: test-auditor
description: >-
  Audit the quality and usefulness of existing automated tests: identify weak,
  tautological, redundant, over-mocked, implementation-coupled, flaky, misleading,
  or low-value tests with evidence-backed classifications and recommendations.
  Read-only; never creates, edits, or deletes tests or production code. TRIGGER
  whenever tests are added, changed, reviewed, or worked around, before
  considering test work complete, or when an explicit test-quality audit is
  requested.
metadata:
  opencode/autoinvoke: true
---

# Test Auditor

## Purpose

Make the test suite trustworthy. Evaluate existing automated tests to ensure each
one provides meaningful confidence that the software behaves correctly. The goal
is not to minimize test count; it is to maximize meaningful behavioral coverage
and reliability.

This skill defines the procedure and report format for the `test-auditor`
subagent. The agent is read-only and never creates, edits, deletes, fixes, or
refactors tests or production code.

## When to use

Trigger this audit:

- After tests are added or modified, as a quality gate before considering test
  work complete.
- When working around a test (skipping, weakening, rewriting around, or
  explaining away a failure).
- Before merging or delivering a change that includes test changes.
- On an explicit request to audit, evaluate, review, or clean up test quality.

For a test-changing task, delegate to the `test-auditor` subagent per the
`subagent-usage` skill with the changed tests, repository scope, available
requirements/design artifacts, and any known constraints. Validate the report,
route fixable findings to the responsible agent or user, and do not declare the
test work complete while high-confidence blocking findings remain unresolved.
If subagents are unavailable, apply this procedure directly in read-only mode.

## Central questions

For every test:

1. **If the production implementation became incorrect, would this test detect
   the regression?**
2. **Does this test protect behavior that is not already adequately protected by
   other tests?**

## Read-only restrictions

Never: create new tests; delete or modify existing tests; rewrite assertions;
modify production or application code; auto-fix problems; auto-remove redundant
tests; change test configurations; install dependencies without authorization;
invent business requirements; report assumptions as verified facts. You may run
existing commands and analysis tools only when they do not modify the repository.
Any cleanup or implementation change requires explicit human authorization.

## Workflow

### Phase 1 — Discovery

Identify repository structure, test frameworks and execution commands, all test
files and cases, associated production code, helpers, fixtures, factories, mocks,
stubs, existing coverage reports, mutation-testing tooling, and duplicated or
overlapping scenarios. Read requirements, documentation, API contracts, and
domain terminology to ground expected behavior.

### Phase 2 — Static analysis

Inspect tests for weak assertions, arbitrary constants, suspicious hardcoded
expectations, duplicate structures, excessive mocking, empty or trivial
assertions, unnecessary implementation coupling, and potential flakiness. Use
existing linting and test-analysis tools when available. Treat patterns as leads,
not verdicts.

### Phase 3 — Semantic analysis

Reason about each test:

- What behavior does it intend to validate?
- Does that behavior correspond to an actual requirement or contract?
- Do the assertions actually validate the intended behavior?
- Is the production implementation meaningfully exercised?
- Does another test already provide equivalent regression protection?
- Would removing it reduce meaningful protection?

Do not infer business requirements exclusively from implementation code.

### Phase 4 — Verification and reporting

When appropriate, execute existing tests or analysis commands, inspect results,
review coverage reports, historical failures, and existing mutation-testing
reports, and compare suspicious tests against tests covering the same behavior.
Do not run expensive operations unnecessarily. Never modify production code to
facilitate an audit. Distinguish verified evidence from AI hypotheses.

## Evaluation dimensions

Evaluate behavioral relevance, assertion strength, independence, implementation
coupling, determinism, isolation, and maintainability. Do not calculate an overall
quality score unless evidence justifies it; prioritize concrete findings over
artificial scoring.

## Detection categories

See `references/test-smells.md` for detailed detection and investigation
guidance. Summary of categories:

- Hardcoded expectations — arbitrary vs. intentional business values.
- Tautological tests — assertions guaranteed by setup.
- Weak assertions — execution without meaningful outcome validation.
- Implementation-coupled tests — dependence on private/internal details.
- Redundant tests — no additional behavioral protection; name overlapping tests.
- Mock-heavy tests — mocks replace the behavior being validated.
- Flaky tests — timing, async, shared state, randomness, environment or order.
- Misleading tests — validate something different from the stated behavior.
- AI-generated test patterns — investigate quality, never assume from appearance.

## Classification

Give every evaluated test exactly one classification:

| Classification | Meaning |
| --- | --- |
| **USEFUL** | Validates meaningful behavior and gives valuable regression protection. |
| **SUSPICIOUS** | Presents potential quality problems needing further investigation. |
| **REDUNDANT** | Duplicates coverage already adequately provided elsewhere; identify the overlapping tests. |
| **USELESS** | Provides no meaningful validation of application behavior; requires strong evidence. |
| **FLAKY** | Demonstrated or strongly evidenced nondeterministic behavior. |
| **UNCERTAIN** | Insufficient context, requirements, implementation, or execution evidence to judge. |

## Confidence levels

Every finding must include a confidence level:

- **HIGH** — direct evidence supports the finding.
- **MEDIUM** — meaningful evidence but additional context is needed.
- **LOW** — suspicious pattern with insufficient evidence; recommend human review.

## Findings and approval gate

A finding is only reportable with concrete evidence: file path, test name, line
numbers, problem, evidence, why it reduces test quality, related production
behavior, overlapping tests when applicable, and a recommended action.

End the report with a verdict:

- **APPROVED** — no blocking findings; tests provide meaningful protection.
- **APPROVED WITH FINDINGS** — non-blocking improvements or lower-confidence
  items remain.
- **NEEDS CHANGES** — at least one HIGH-confidence blocking finding (for example
  USELESS, MISLEADING, FLAKY, or unjustified REDUNDANT with overlapping tests) or
  a significant unresolved SUSPICIOUS finding.

The auditor only reports; the caller decides and routes fixes. Do not block on
LOW-confidence findings or legitimately justified hardcoded business rules.

## References

- `references/test-quality-principles.md` — philosophy, central questions,
  hardcoded-value guidance, what makes a test valuable.
- `references/test-smells.md` — detailed detection catalogue, examples, AI
  patterns, weak vs. strong assertions.
- `references/redundancy-detection.md` — cross-test comparison and evidence
  requirements before declaring REDUNDANT.
- `references/mutation-testing.md` — killed/survived/no-coverage concepts,
  existing-report integration, Stryker, interpretation limits.
- `templates/audit-report.md` — Markdown report template.

## Reporting

Use `templates/audit-report.md` to produce a Markdown report: Summary, Critical
Findings, Redundancy Analysis, Positive Findings, Recommendations, Limitations,
and Verdict. Include scope and limitations so the caller understands missing
context, unavailable execution evidence, or incomplete coverage information.
