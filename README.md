# Algohire QA Engineer Take-home Assessment

This repository contains my QA assessment work for the Shady Meadows B&B website, the Restful-booker API and the supplied PostgreSQL booking dataset.

## Scope

| System | Coverage |
| --- | --- |
| [Shady Meadows B&B](https://automationintesting.online) | Public room browsing and booking, contact journey, and `/admin` room, booking and message workflows |
| [Restful-booker API](https://restful-booker.herokuapp.com/apidoc/index.html) | Positive, negative, edge, authentication, permission and documentation-behaviour checks |
| PostgreSQL dataset | Query validation, booking/room availability logic, data-quality audit and API comparison |

## Test environment

| Item | Details |
| --- | --- |
| Test date | 06 December 2026 (IST) |
| Device and OS | Windows 10 64-bit desktop |
| Browsers | Google Chrome 158 and Playwright Chromium |
| Database runner | [dbfiddle.uk](https://dbfiddle.uk), PostgreSQL |
| Test data | Made-up data only; shared public environments may reset without notice |

## Deliverables index

| Assessment part | Deliverable |
| --- | --- |
| Part 1 - Product understanding | [Product brief](report/part-1-product-understanding.md) |
| Part 2 - Exploratory testing | [Exploratory-session report](report/part-2-exploratory-testing.md) and [captured website/API response](evidence/P2-API-ROOM-001-response.json) |
| Part 3 - Test case design | [35 test cases and automation priorities](test%20cases/test-cases.xlsx) |
| Part 4 - API testing | [Full Postman collection](api/collection.json), [Runner lifecycle collection](api/Chained%20Booking%20Lifecycle/collection.json), [API-test findings](report/part-4-api-testing.md) and [run summary](evidence/P4-api-run-summary.md) |
| Part 5 - SQL data verification | [SQL queries and explanations](sql/queries.sql), [SQL findings](report/part-5-sql-findings.md) and [dbfiddle evidence](evidence/P5-dbfiddle-results.md) |
| Part 6 - Bug reports | [Bug-report document](report/part-6-bug-reports.docx) |
| Part 7 - Test strategy and improvements | [Strategy document](report/part-7-test-strategy.docx) |
| Bonus - Automation | [Playwright project and run instructions](automation/README.md) |

## Automation

The Playwright suite automates three high-priority end-to-end scenarios selected from the spreadsheet: default room availability, booking-context hand-off to a reservation, and authenticated admin access to room management. Credentials are loaded only from a local `automation/.env`, which is excluded from version control. See the [automation README](automation/README.md) for setup, execution and report instructions.

## Walkthrough video

https://www.loom.com/share/5fa92b3540f24e28a7dc34aecf4b2766

## AI-use note

AI tools assisted with drafting and organising the deliverables and with the Playwright project scaffold.
I independently exercised the website and API, reviewed the observed responses, ran the SQL queries, and reran the Playwright tests.
All findings, priorities and submitted evidence were checked against the tested environments before inclusion.
