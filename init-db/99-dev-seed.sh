#!/bin/sh
# Demo accounts with known passwords: only docker-compose.dev.yml mounts /dev-seed
if [ -d /dev-seed ]; then
    for f in /dev-seed/*.sql; do
        psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f "$f"
    done
fi
