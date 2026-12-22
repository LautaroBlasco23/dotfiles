# Redundancy Detection

Redundant tests provide no meaningful additional behavioral coverage.
Redundancy is a comparative finding: it requires identifying the overlapping
tests and showing why one does not add protection beyond the other.

Never classify a test as `REDUNDANT` solely because its name, structure, or
setup resembles another test.

## Procedure

1. **Identify candidate pairs or groups.** Use symbols under test, fixtures,
   similar test names, or identical assertions to find candidates. Also check
   tests that cover the same behavior through different layers (unit vs.
   integration), which may or may not overlap meaningfully.
2. **Map what each test protects.** For every candidate record:
   - inputs and preconditions
   - expected outcome and assertions
   - production code path and branches exercised
   - business requirement or contract validated
   - edge cases or error paths covered
3. **Compare behavior, not text.** Two tests are candidates for redundancy only
   when they exercise effectively the same behavior under effectively equivalent
   conditions with assertions that enforce equivalent contracts.
4. **Look for differentiating value.** Check for differences in inputs,
   boundary cases, error handling, side effects, configuration, integrations,
   or documented requirements. Any distinct behavioral protection means the
   test is not redundant.
5. **Assess removal impact.** Ask whether removing one test would reduce
   meaningful regression protection. If the answer is no, and another test
   adequately protects the same behavior, classify `REDUNDANT` and name the
   overlapping test(s).
6. **Record confidence.** Use `MEDIUM` when equivalence is strong but business
   purposes are unclear; use `LOW` when evidence is suggestive only.

## Evidence required before REDUNDANT

A `REDUNDANT` finding must include:

- the specific overlapping test(s) with file path and line numbers
- the shared behavior and production code path
- comparison of inputs/preconditions, assertions/expected outcomes, and edge
  cases
- the business requirement or contract both tests protect
- an explanation of why removing one would not reduce meaningful protection
- confidence level and any context limitations

If any of these cannot be established, classify `SUSPICIOUS` or `UNCERTAIN`
and state what investigation is needed.

## Avoid false positives

- **Similar look, different requirement:** identical assertions may encode
  different business rules or separate edge cases.
- **Different layers:** a unit test and an integration test can both cover the
  same code path while testing different risks (logic vs. wiring). Do not call
  either redundant without showing the other provides equivalent protection.
- **Different inputs or boundaries:** tests sharing a helper or template may
  still probe distinct boundaries or error paths.
- **Error-path coverage:** a test that only differs in expected exception or
  rejection may be the sole protection for an error contract.
- **Missing context:** if requirements are unavailable, report `UNCERTAIN`
  instead of asserting redundancy.

## Reporting overlapping tests

In the audit report's Redundancy Analysis section, list for each group:

- tests involved (file, name, line numbers)
- behavioral overlap
- comparison of inputs and assertions
- distinct requirements or edge cases
- whether removing one would reduce meaningful protection
- classification, confidence, and recommended action for human review

Do not delete or modify tests. Recommendations are advisory and require
explicit human authorization before any cleanup.
