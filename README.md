# kollector-scrum

kollector-scrum is a music collection web app used to catalogue a user's music collection.

## Running the app

The UI and API run on your own machine. The database is hosted by Supabase, and cover art is
stored in Cloudflare R2. Nothing is deployed to a server.

First-time setup:

1. Copy `.env.example` to `.env` and fill in `KOLLECTOR_PROD_DB_URL`, the `R2_PROD__*` values and
   the `Google__*` values.
2. Create `frontend/.env.local`:

   ```
   NEXT_PUBLIC_API_BASE_URL=http://localhost:5072
   NEXT_PUBLIC_GOOGLE_CLIENT_ID=<same value as Google__ClientId>
   ```

3. Install the frontend dependencies: `npm --prefix frontend ci`

Then start everything from the repo root:

```bash
./start-local.sh
```

Open http://localhost:3000. Press Ctrl+C to stop both servers.

This uses the live database, so any change you make in the app is real. To work against a local
PostgreSQL database instead, run `./backend/scripts/run-api-local.sh --local` and
`npm --prefix frontend run dev` in separate terminals.

See [documentation/Getting Started.md](documentation/Getting%20Started.md) for more detail.

Security note: do not commit your real `.env`.
