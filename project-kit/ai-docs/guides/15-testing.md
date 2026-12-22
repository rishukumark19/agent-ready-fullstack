# 15. Testing

When an agent writes the code and the owner cannot fully review the backend, tests are how the owner knows it works. A test is a statement of intent that a machine can check. It is also the best instruction you can give an agent: a clear pass or fail target to iterate against ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)).

## Rules for the AI

1. Tests come from the spec's acceptance criteria and the permission matrix, not from the implementation. Do not write a test by reading the code and asserting whatever it currently does.
2. For logic with clear inputs and outputs, write the test first, run it and see it fail, then implement. Do not modify the test to make it pass ([Anthropic](https://www.anthropic.com/research/claude-code-best-practices)).
3. Never delete, skip, weaken or mark a failing test as expected to get green. If the test is wrong, explain why and ask.
4. Every server entry point has at least: success, invalid input, signed out, wrong user.
5. Test behaviour that a user or caller can observe. Do not test private functions, CSS classes or framework internals.
6. Do not mock the thing under test. Mock only what you do not control: third-party APIs, time, randomness, email.
7. Tests are deterministic and independent. No reliance on order, on shared state or on fixed sleeps.
8. Run the tests and paste the result. "Tests should pass" is not evidence.
9. Tests never run against production services or data.

## What to test, and how much

| Layer | Tool | What belongs here | Amount |
| --- | --- | --- | --- |
| Static | TypeScript strict, ESLint | Types, unused code, obvious mistakes | Always on |
| Unit | [Vitest](https://github.com/vitest-dev/vitest) | Pure logic: validation schemas, price and date calculations, permission helpers, formatters | Many, fast |
| Integration | Vitest against a local database | Server actions, route handlers and queries with real Postgres and real RLS | The core of confidence for a full-stack app |
| Database policies | SQL tests or integration tests as different users | Every row of the permission matrix | One test per rule |
| Component | Vitest with [Testing Library](https://github.com/testing-library/react-testing-library), or Vitest browser mode | Complex interactive components: forms, tables with filters | Where logic lives in the UI |
| End to end | [Playwright](https://github.com/microsoft/playwright) | The critical user journeys through the real app | Few, valuable |
| Accessibility | `@axe-core/playwright` | Key pages and states | Inside e2e |
| Visual | Playwright screenshots | Pages where layout regressions are costly | Optional |

Priority when time is short: authorization tests first, then payments and other money paths, then the main user journey end to end, then everything else.

Vitest 5 is the current major and browser mode has been stable since Vitest 4 ([Vitest 5](https://vitest.dev/blog/vitest-5), [Vitest 4](https://vitest.dev/blog/vitest-4)). The Angular CLI's default test setup is fine for Angular projects.

## Authorization tests (the most important ones)

For each resource in the permission matrix, with a real local database:

```
as signed-out visitor: cannot read, create, update, delete
as user A:             can do what the matrix allows on own records
as user A:             cannot read, update or delete user B's records
as user A:             cannot change protected fields (role, owner, status, price)
as staff / admin:      can do exactly what the matrix allows, no more
```

Create the users in test setup, sign in as each, and call the same data functions the app uses. With Supabase, run these against the local stack (`supabase start`) so real RLS policies are exercised. Mocking the database in these tests proves nothing.

## End-to-end tests with Playwright

From the [Playwright best practices](https://playwright.dev/docs/best-practices):

- Test user-visible behaviour.
- Locate elements the way users do: `getByRole('button', { name: 'Book now' })`, `getByLabel('Email')`. Avoid CSS and XPath selectors tied to the DOM structure.
- Use web-first assertions that wait and retry: `await expect(page.getByText('Booking confirmed')).toBeVisible()`. Never fixed sleeps.
- Each test is isolated, with its own storage, cookies and data.
- Do not test third-party sites; intercept those requests and return a controlled response.
- Run on every pull request in CI; collect traces on the first retry of a failure rather than for every test.

Journeys worth an end-to-end test in most products:

- Sign up, verify, sign in, sign out.
- The single most important action (book, buy, submit an enquiry) from landing page to confirmation.
- Payment in the provider's test mode, including a failed payment.
- A signed-out visitor is redirected away from a protected page.
- A form shows validation errors and keeps the user's input.
- Key pages have no accessibility violations and no console errors.

Keep authentication fast by signing in once in a setup step and reusing the stored session.

## Test data

- Factories create exactly what a test needs; tests clean up after themselves or run against a database that is reset.
- Seed data is fake. Never copy production data into tests.
- Freeze time in tests that depend on dates. Time zones and month ends are classic bugs: test them.
- Third-party services: use the provider's test or sandbox mode in e2e; mock the HTTP boundary ([MSW](https://github.com/mswjs/msw)) in integration tests.
- Webhooks: unit-test signature verification with valid, invalid and missing signatures, and replay the same event twice to prove idempotency.

## How AI-written tests go wrong

| Failure | How to spot it |
| --- | --- |
| Asserts what the code does, not what it should do | The test was written after the code and passes first time; compare it with the acceptance criteria |
| Mocks so much that nothing real runs | The database, auth and the function under test are all mocked |
| Asserts nothing meaningful | `expect(result).toBeDefined()`, snapshot of everything |
| Only the happy path | No test for invalid input, signed out or wrong user |
| Test edited until green | The diff changes expectations instead of code |
| Flaky timing | `waitForTimeout`, `setTimeout`, order-dependent tests |
| Tautology | Expected value computed with the same logic as the code |

A useful check: break the code on purpose (remove the ownership filter, flip a comparison). If no test fails, the tests are not protecting you.

## Manual testing still matters

Before each release, on a real phone and a desktop browser: complete the main journey as a new user, try to break forms with empty, huge and strange input, use the back button and refresh mid-flow, and go offline once. Agents can drive a browser through the [Playwright MCP server](https://github.com/microsoft/playwright-mcp) to do part of this and show screenshots.

Further reading: [JavaScript testing best practices](https://github.com/goldbergyoni/javascript-testing-best-practices).

## How to verify

- [ ] `pnpm test` and `pnpm test:e2e` pass locally and in CI, with output shown.
- [ ] Every permission-matrix row has a test.
- [ ] Every server entry point has success, invalid, signed-out and wrong-user tests.
- [ ] Removing an authorization check makes a test fail.
- [ ] No skipped tests without a linked task.
