#!/usr/bin/env bash
# Uji migrasi di Postgres sementara. Butuh initdb, pg_ctl, psql di PATH.
# Pakai: bash supabase/uji/jalankan.sh
set -euo pipefail
cd "$(dirname "$0")/.."
data=$(mktemp -d)
port=54999
trap 'pg_ctl -D "$data" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$data"' EXIT
initdb -D "$data" -U postgres -A trust -E UTF8 --locale=C >/dev/null
pg_ctl -D "$data" -o "-p $port -h 127.0.0.1" -l "$data/log" start >/dev/null
jalan() { PGCLIENTENCODING=UTF8 psql -q -v ON_ERROR_STOP=1 -h 127.0.0.1 -p $port -U postgres -d postgres -o /dev/null "$@"; }
jalan -f uji/tiruan_supabase.sql
for f in migrations/*.sql; do jalan -1 -f "$f"; done
jalan -f uji/rls.sql
