#!/bin/bash
# Run the API and UI on this machine, using the hosted Supabase database.
#
#   ./start-local.sh          API on http://localhost:5072, UI on http://localhost:3000
#
# Press Ctrl+C to stop both. The database is the live production one: changes are real.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_PORT=5072
UI_PORT=3000

fail() { echo "Error: $1" >&2; exit 1; }

[[ -f "$ROOT_DIR/.env" ]] || fail ".env is missing. Copy .env.example to .env and fill it in."
[[ -f "$ROOT_DIR/frontend/.env.local" ]] || fail "frontend/.env.local is missing. See README.md."
[[ -d "$ROOT_DIR/frontend/node_modules" ]] || fail "Run 'npm --prefix frontend ci' first."

for port in "$API_PORT" "$UI_PORT"; do
  if (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null; then
    fail "Port $port is already in use. Is the app already running?"
  fi
done

# Give each server its own process group so that stopping also ends its children.
set -m
PIDS=()
stop() {
  trap - EXIT INT TERM
  for pid in "${PIDS[@]}"; do kill -TERM -- "-$pid" 2>/dev/null || true; done
  wait 2>/dev/null || true
}
trap stop EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Live data is behind this API, so only accept browser calls from the local UI and
# switch off the development-only bootstrap endpoint.
export Frontend__Origins="http://localhost:$UI_PORT"
export Features__EnableBootstrapEndpoint=false

"$ROOT_DIR/backend/scripts/run-api-local.sh" --production --port "$API_PORT" &
PIDS+=("$!")

echo "Waiting for the API (the first build can take a minute)..."
for _ in $(seq 1 120); do
  curl -fs -o /dev/null --max-time 5 "http://localhost:$API_PORT/health" && break
  kill -0 "${PIDS[0]}" 2>/dev/null || fail "The API stopped while starting. See the output above."
  sleep 1
done
curl -fs -o /dev/null --max-time 10 "http://localhost:$API_PORT/health" \
  || fail "The API is not healthy. Check that the Supabase project is active."

npm --prefix "$ROOT_DIR/frontend" run dev -- --hostname localhost --port "$UI_PORT" &
PIDS+=("$!")

echo "Kollector Scum: http://localhost:$UI_PORT (Ctrl+C to stop)"
wait -n || true
echo "One of the servers stopped; shutting down the other." >&2
exit 1
