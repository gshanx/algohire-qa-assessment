# Part 4 execution evidence

Captured 6 December 2026 UTC against Restful-booker.

| Check | Observed status | Evidence |
|---|---:|---|
| `GET /ping` | 201 | `Created`; 2,007 ms |
| `POST /auth` valid | 200 | Returned a token; token omitted from repository |
| `POST /auth` wrong password | 200 | `{"reason":"Bad credentials"}` |
| `GET /booking/1` without `Accept` | 418 | Empty body |
| `POST /booking` with `Accept: application/json` | 200 | Created booking 3781 |
| `GET /booking/3781` | 200 | Returned the submitted booking data |
| `PUT /booking/3781` with Basic auth | 200 | Returned updated booking data |
| `PATCH /booking/3781` with Basic auth | 200 | Updated only `firstname` |
| `DELETE /booking/3781` with Basic auth | 201 | `Created` |
| `GET /booking/3781` after deletion | 404 | Empty body |
| Inverse-date `POST /booking` | 200 | Created booking 3838, then deleted; follow-up GET 404 |

The record IDs above are evidence only; both test records were cleaned up.
