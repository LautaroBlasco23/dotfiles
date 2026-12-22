# Test Audit Report

**Repository:** `<repo>`
**Scope:** `<paths, suites, commit/branch>`
**Date:** `<YYYY-MM-DD>`
**Auditor:** `<agent/session>`

**Verdict:** `<APPROVED | APPROVED WITH FINDINGS | NEEDS CHANGES>`
**Rationale:** `<one-sentence justification for the verdict>`

## Summary

- Total tests inspected: `<n>`
- Useful: `<n>`
- Suspicious: `<n>`
- Redundant: `<n>`
- Useless: `<n>`
- Flaky: `<n>`
- Uncertain: `<n>`
- Scope and limitations: `<what was inspected and what was not>`

## Critical Findings

Repeat this block for each finding, ordered by severity.

### Finding `<n>`: `<short title>`

- **Classification:** `<USEFUL | SUSPICIOUS | REDUNDANT | USELESS | FLAKY | UNCERTAIN>`
- **Confidence:** `<HIGH | MEDIUM | LOW>`
- **File path:** `<path>`
- **Test name:** `<test name>`
- **Line numbers:** `<start>-<end>`
- **Problem description:** `<what is wrong>`
- **Concrete evidence:** `<assertions, setup, code path, command output, or report reference>`
- **Why it reduces test quality:** `<impact on regression protection>`
- **Related production behavior:** `<behavior/code the test should protect>`
- **Overlapping-coverage tests:** `<tests or none>`
- **Recommended action:** `<advisory next step; no changes were made>`

## Redundancy Analysis

| Tests involved | Behavioral overlap | Inputs / assertions comparison | Distinct requirements or edge cases | Removal impact | Classification / confidence |
| --- | --- | --- | --- | --- | --- |
| `<test A, line>` vs `<test B, line>` | `<shared behavior>` | `<comparison>` | `<none or list>` | `<reduces protection?>` | `<REDUNDANT, MEDIUM>` |

## Positive Findings

- `<test name, path:line>` — `<valuable regression protection provided>`

## Recommendations

Prioritized by impact and confidence:

1. **`<priority>`** — `<recommendation>` (`<related finding IDs>`, confidence `<HIGH | MEDIUM | LOW>`)
2. **`<priority>`** — `<recommendation>` (`<related finding IDs>`, confidence `<HIGH | MEDIUM | LOW>`)

## Limitations

- `<missing requirements or specs>`
- `<unavailable execution results or historical failures>`
- `<incomplete coverage or mutation-testing information>`
- `<other limitations>`

---

Read-only audit: no tests, production code, or configuration were created,
modified, or deleted. Any cleanup requires explicit human authorization.
