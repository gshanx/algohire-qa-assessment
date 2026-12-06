# Playwright automation

This project automates three high-priority cases from `test-cases/test-cases.xlsx`:

1. `TC-FN-001` - default availability exposes bookable rooms.
2. `TC-FN-005` - the selected room carries booking dates into the reservation page.
3. `TC-FN-009` - an authenticated administrator reaches room management.

## Prerequisites

- Node.js 20 or later
- Internet access to `https://automationintesting.online`

## Setup

From this `automation` directory:

```bash
npm install
npx playwright install chromium
copy .env.example .env
```

## Run

```bash
npx playwright test
```

To watch the browser:

```bash
npx playwright test --headed
```

The admin test skips itself if credentials are absent. The public booking tests still run.

## Report

The configuration writes Playwright's HTML report without automatically opening it. Open it after a run with:

```bash
npx playwright show-report
```

On failure, Playwright stores a screenshot. On the first retry, it records a trace. Both are kept out of version control.
