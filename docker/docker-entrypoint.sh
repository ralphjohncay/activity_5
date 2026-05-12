#!/bin/bash
set -euo pipefail

echo "Waiting for MySQL at platform_docker-db..."
for _ in $(seq 1 60); do
    if php bin/console dbal:run-sql "SELECT 1" >/dev/null 2>&1; then
        echo "Database is reachable."
        break
    fi
    sleep 2
done

php bin/console doctrine:schema:update --force --no-interaction

exec docker-php-entrypoint "$@"
