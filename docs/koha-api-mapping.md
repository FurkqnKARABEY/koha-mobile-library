# Koha API Mapping (Planned)

This document describes how the backend endpoints are expected to map to Koha REST API calls once real Koha integration is enabled.

Notes:

- Flutter will remain unchanged and will continue to call only the backend.
- Koha credentials/config will remain in `backend/.env` only (never in the APK).
- Until real Koha access is available, the backend runs in mock mode (`USE_MOCK_DATA=true`).

| Backend Endpoint | Purpose | Future Koha API Mapping | Status |
|---|---|---|---|
| `GET /api/books` | List available books | Koha bibliographic/item listing endpoint (map to app `Book` shape) | mock implemented / Koha mapping pending |
| `GET /api/books/search?q=` | Search books | Koha search endpoint (query by title/author/ISBN) | mock implemented / Koha mapping pending |
| `GET /api/books/:id` | Book details | Koha biblio/item details endpoint by id | mock implemented / Koha mapping pending |
| `GET /api/me/loans` | Patron loans/checkouts | Koha patron checkouts endpoint (requires auth context) | mock implemented / Koha mapping pending |
| `GET /api/me/notifications` | Patron notifications | Koha notices/holds/overdue reminders mapping | mock implemented / Koha mapping pending |
| `POST /api/books/:id/reserve` | Place a hold/reservation | Koha holds/reservations endpoint (map app `bookId` → Koha identifiers) | mock implemented / Koha mapping pending |

