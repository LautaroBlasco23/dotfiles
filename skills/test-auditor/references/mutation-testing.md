# Mutation Testing

Mutation testing is an optional verification mechanism for evaluating whether
tests detect introduced defects. Use it to gather evidence when it is available
and safe; never treat it as a mandatory step or as automatic proof about a
specific test.

## Concepts

- **Killed mutant:** at least one test fails when the mutation is applied, so
  the suite detects the introduced defect.
- **Survived mutant:** the mutation is executed but no test fails, indicating
  potential insufficient regression protection in that area.
- **No coverage:** no test executes the mutated code.

## Integration procedure

1. **Prefer existing evidence.** Check for existing mutation-testing reports,
   CI artifacts, or configured mutation tooling before running anything.
2. **Inspect configuration.** Identify scope, mutators, test runner, and
   whether the tool requires repository changes or dependency installation. Do
   not install dependencies without authorization.
3. **Use the project's existing tooling where available.** If mutation testing
   is not configured and the user authorizes running a tool, Stryker
   (https://stryker-mutator.io/) is the recommended reference tool.
4. **Never leave repository changes.** Mutation testing must not permanently
   alter production code or test configuration. If a tool requires temporary
   changes, only proceed when the process is safe, reversible, and authorized,
   and leave the repository clean. Prefer report-only or dry-run options.
5. **Map results to behavior.** Associate survived mutants with the production
   code path, relevant tests, and the missing assertion or missed edge case.
6. **Integrate into findings.** Use mutation evidence in the Verification and
   Reporting phase to support `SUSPICIOUS` or `USEFUL` classifications and
   recommendations.

## How to use evidence

- A survived mutant is a signal to investigate the tests covering that code
  path: what behavior is unasserted, and whether a requirement is untested.
- A killed mutant is evidence that some test protects that behavior, but not
  necessarily that every related test is valuable.
- Absence of coverage points to untested code, not automatically to a useless
  test.
- Report the tool, scope, and result summary so findings are traceable.

## Restrictions and interpretation limits

- A surviving mutant does not automatically prove a specific test is useless.
- Never auto-delete or modify tests based on mutation scores.
- Never make permanent production-code changes to run mutation testing.
- Clearly distinguish mutation evidence from AI hypotheses and static-analysis
  observations.
- Do not present a mutation score as an overall test-quality score without
  sufficient evidence.
- If mutation testing is unavailable or not run, state that limitation in the
  report.
