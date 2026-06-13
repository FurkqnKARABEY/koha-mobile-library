# Backend API

This folder contains a simple Express API between the mobile client and Koha.

By default it serves mock JSON data from `backend/src/data/`. For local Koha testing, it can also read public catalog pages from the Koha OPAC through the VirtualBox NAT forwarded port.

Do not put secrets in code. Keep local configuration in `.env`.

## Run (Windows)

From `backend/`:

1. `npm install`
2. If `backend/.env` does not exist, create it by running: `copy .env.example .env`
3. `npm run dev`

## Modes

- `USE_MOCK_DATA=true` (default/safe): backend serves mock JSON from `backend/src/data/`.
- `USE_MOCK_DATA=false`: backend searches the real Koha OPAC configured by:
  - `KOHA_OPAC_BASE_URL=http://127.0.0.1:8080`
  - `KOHA_OPAC_HOST_HEADER=library.local`
  - `KOHA_STAFF_BASE_URL=http://127.0.0.1:8081`

## Real Koha OPAC test

From `backend/`:

1. `copy .env.example .env`
2. Edit `.env` and set `USE_MOCK_DATA=false`
3. `npm run dev`
4. In another terminal:
   - `curl "http://localhost:3000/api/health"`
   - `curl "http://localhost:3000/api/books?q=Introduction"`

## Test endpoints

- Health (PowerShell): `Invoke-RestMethod http://localhost:3000/api/health`
- Search (PowerShell): `Invoke-RestMethod "http://localhost:3000/api/books?q=Introduction"`
- Reserve (PowerShell): `Invoke-RestMethod -Method Post http://localhost:3000/api/books/B001/reserve`
