# Koha Integration Plan (High level)

## Phase 1 (current)

- Flutter app calls the backend mock API (`ApiService`)
- Backend serves mock API endpoints from JSON files

## Phase 2

- Flutter service layer switches from mock to backend calls
- Add typed DTOs and error handling

## Phase 3

- Implement Koha adapter in `backend/src/services/kohaService.js`
- Read Koha config from environment variables:
  - `KOHA_BASE_URL`
  - `KOHA_CLIENT_ID`
  - `KOHA_CLIENT_SECRET`
  - `KOHA_USERNAME`
  - `KOHA_PASSWORD`

## Phase 4

- Add authentication strategy
- Add authorization checks
- Add rate limiting, logging, and auditing

## Step-by-step (future)

1. Install or get access to a Koha instance.
2. Enable Koha REST API (and confirm reachable base URL).
3. Create OAuth/API credentials if required by the Koha setup.
4. Add the Koha values to `backend/.env` (keep placeholders out).
5. Set `USE_MOCK_DATA=false` in `backend/.env`.
6. Start backend and confirm `/api/health` shows `mode: "koha"` and `kohaConfigured: true`.
7. Test `GET /api/books` and `GET /api/books/search?q=...` and verify mapping to the app `Book` JSON shape.
8. Test patron endpoints:
   - `GET /api/me/loans`
   - `GET /api/me/notifications`
9. Test reservation endpoint:
   - `POST /api/books/:id/reserve`
10. Keep Flutter unchanged (Flutter talks only to the backend).
