set -a
source infra/ports.env
KAFKA_BOOTSTRAP="127.0.0.1:$KAFKA_PORT"
set +a
K="$PWD/.runtime/kafka_2.13-4.4.0/bin"
PY="$PWD/.venv/bin/python"
export KAFKA_HEAP_OPTS="-Xms256m -Xmx512m"

# --- S3 : PostgreSQL et API (Mac / Homebrew) ---
PG_BIN="${PG_BIN:-/opt/homebrew/opt/postgresql@18/bin}"
export PG_BIN
export PATH="$PG_BIN:$PATH"
export PGHOST=127.0.0.1
export PGPORT="$PG_PORT"
export PGDATABASE=novamarket
export PGUSER=nova_app
export API_URL="http://127.0.0.1:$API_PORT"
