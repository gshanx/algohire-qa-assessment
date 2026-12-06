# Part 4 - API testing

## Environment and method

- API: `https://restful-booker.herokuapp.com`
- Documentation: `/apidoc/index.html`, reviewed 6 December 2026 IST
- Client: low-volume HTTPS requests equivalent to Postman; the importable Postman collection is `api/collection.json`.
- Test data: `QATest ApiFlow` / `QATest InverseDate`. Both created test bookings (IDs 3781 and 3838) were deleted and each returned 404 afterward.

## Chained flow result

The collection implements a 6+ request chain: create token -> create booking -> read -> PUT -> PATCH -> delete -> confirm 404. It uses `{{token}}` and `{{bookingId}}`, verifies status, response body/content type where applicable, and includes a response-time assertion on the health check. Exported collection variables are blank, so no token is committed.

| Request | Observed result |
|---|---|
| GET `/ping` | 201 `Created` in 2,007 ms |
| POST `/auth` with valid credentials | 200 and token |
| POST `/booking` with valid test body and `Accept: application/json` | 200; created ID 3781 |
| GET `/booking/3781` | 200; returned the created values |
| PUT and PATCH `/booking/3781` with Basic auth | 200; updated data returned |
| DELETE `/booking/3781` with Basic auth | 201 `Created` |
| GET `/booking/3781` after deletion | 404 |

## Authentication findings

The API accepts two authentication mechanisms for protected PUT/PATCH/DELETE operations: a `Cookie: token=<token>` obtained from `/auth`, and HTTP Basic authentication. In the observed PowerShell client, the Cookie request was rejected with 403, while the documented Basic credentials succeeded; this is recorded as a client/header-handling limitation, not an API defect.

Missing authentication returned 403. A deliberately wrong token also returned 403. Wrong credentials at `/auth` returned **200** with `{"reason":"Bad credentials"}` rather than an HTTP authentication error. Therefore, clients must inspect the response body before treating a 200 auth response as success.

## Documentation differences with evidence

1. The booking documentation describes `Accept` as defaulting to `application/json`. Without `Accept`, `GET /booking/1` and `POST /booking` returned **418** in the observed client; adding `Accept: application/json` produced the documented successful behaviour. The client should send the header explicitly.
2. The `PartialUpdateBooking` section labels the operation PATCH but its shown curl command uses `-X PUT`. A live PATCH with Basic authentication returned 200 and changed only `firstname`, demonstrating the correct method is PATCH.
3. The Delete section has a “Success 200” heading but its example says 201. The live DELETE returned **201 Created**, so the heading/status description is inconsistent with the service.
4. The authentication documentation does not describe failed-credential behaviour. The live request returns 200 with a `reason` field, which is risky for integrations that only evaluate the status code.

## Data-validation finding

`POST /booking` accepted `checkin: 2026-12-25` and `checkout: 2026-12-20`, returning 200 and booking ID 3838. That record was deleted successfully. The API therefore permits the same inverse-date integrity problem found in the supplied SQL data; it should reject `checkout <= checkin` with a 4xx response.

## Website/API comparison

The B&B website is a separate service from Restful-booker. Replaying its read-only room request, `GET https://automationintesting.online/api/room`, returned rooms 101, 102 and 103, while the tested public homepage displayed only rooms 101 and 102. This corroborates Part 2 finding P2-B05: UI and its own API disagree about public inventory. No mutation was sent to the website API.
