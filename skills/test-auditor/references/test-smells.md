# Test Smells

A catalogue of patterns to detect during a read-only test audit. A smell is a
signal for investigation, not a verdict. Report each with file path, test name,
line numbers, concrete evidence, and confidence.

## Detection catalogue

### Hardcoded expectations

Arbitrary expected values with no meaningful relationship to the expected
behavior.

```js
// Suspicious: where does 42 come from?
expect(calculateSomething(input)).toBe(42);
```

**Investigate:** Is the value an intentional business rule, contract, or
documented outcome? Does it merely mirror an implementation constant?

```js
// Acceptable: 21% is an intentional tax rule
expect(calculateTax(100)).toBe(21);
```

Hardcoded expectations are acceptable when intentional and documented.
Otherwise classify `SUSPICIOUS` or `UNCERTAIN` with the missing context.

### Tautological tests

Assert what the setup already guarantees; the test never exercises meaningful
production behavior.

```js
mockGateway.fetch.mockResolvedValue(true);
const result = await mockGateway.fetch();
expect(result).toBe(true); // validates the mock, not the application
```

**Investigate:** Does the test call production code? Could it fail if the
production logic were broken? If no production behavior is involved, classify
`USELESS` when evidence is direct.

### Weak assertions

Execute functionality but fail to validate a meaningful outcome.

```js
const result = createUser(input);
expect(result).toBeDefined(); // would pass for an empty or corrupt object
```

Common forms: `toBeDefined`, `toBeTruthy`, `not.toBeNull`, non-empty checks
with no content validation.

**Investigate:** What is the contract? If the contract only promises existence,
the assertion may be sufficient. Otherwise it is `SUSPICIOUS` and the finding
should explain what outcome was left unvalidated.

### Implementation-coupled tests

Depend unnecessarily on private methods, internal variables, internal
execution sequences, specific structures, incidental calls, or internal state
outside the contract.

```js
expect(service._cache.size).toBe(1); // internal detail, not contract
```

**Investigate:** Would a legitimate refactor with unchanged external behavior
break this test? Prefer tests over observable behavior. Report the coupling and
the behavior it obscures.

### Redundant tests

Provide no meaningful additional behavioral coverage. See
`redundancy-detection.md` for the full procedure. Never classify as redundant
solely because names or structures are similar; identify the overlapping tests
and compare inputs, preconditions, expected outcomes, assertions, production
code paths, business requirements, and edge cases.

### Mock-heavy tests

Excessive mocking removes or replaces the behavior being validated.

```js
const repo = { save: jest.fn() };
const service = new UserService(repo);
await service.register(input);
expect(repo.save).toHaveBeenCalled(); // validates mock interaction only
```

**Investigate:** Does the unit under test actually execute? Are important
dependencies replaced unnecessarily? Do mocks reproduce the expected result?
Do assertions validate mock interactions instead of application behavior?
Mocks are acceptable when they isolate external dependencies such as network,
clock, or filesystem without replacing the behavior under test.

### Flaky tests

Nondeterministic behavior from timing dependencies, uncontrolled async, shared
mutable state, external services, uncontrolled randomness, environment
dependencies, execution order, or incomplete cleanup.

**Investigate:** Look for sleeps, real clocks, random seeds, shared fixtures,
global state, test ordering assumptions, and network calls. Use historical
execution or CI failure data when available. Use `FLAKY` only with demonstrated
or strongly evidenced nondeterminism; otherwise report `SUSPICIOUS` or
`UNCERTAIN`.

### Misleading tests

Appear to validate a feature but validate something different: wrong business
assumptions, mocked responses, outcomes inconsistent with the production
contract, or tests that pass despite important regressions.

**Investigate:** Compare the test title, inputs, and assertions against docs,
specs, API contracts, and domain terminology. Explain the mismatch and which
regression would slip through.

## AI-generated test patterns

Investigate these patterns without assuming a test is bad merely because it
looks AI-generated:

- arbitrary hardcoded expected values
- assertions disconnected from stated requirements
- tests reproducing the implementation logic
- excessive mocking
- existence or non-null assertions
- trivial always-pass tests
- invented or incorrect requirements
- duplicated scenarios
- unnecessary validation of internal details

For each pattern, identify the underlying behavior and whether any production
contract is actually exercised and asserted.

## Weak vs strong assertion guidance

Weak assertions check only that something exists, runs, or is truthy. Strong
assertions verify specific observable outcomes that match the contract.

| Weak | Strong |
| --- | --- |
| `expect(user).toBeDefined()` | `expect(user.email).toBe("a@example.com")` |
| `expect(result).toBeTruthy()` | `expect(result.total).toBe(105)` |
| `expect(save).toHaveBeenCalled()` | `expect(await loadUser(id)).toEqual(expected)` |
| `expect(items).not.toBeNull()` | `expect(items.map(i => i.id)).toEqual([1, 2])` |

Explaining a specific expected value, comparing structured results, or
checking the documented error contract yields stronger regression protection.
A weak assertion is not automatically incorrect: evaluate it against the
actual contract and explain the gap with evidence.
