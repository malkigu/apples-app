
#!/bin/sh
set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$PROJECT_DIR"

APP_REPLICAS=3
ATTEMPTS=30

echo "=================================="
echo " Starting Apples Infrastructure"
echo "=================================="

echo "[1/4] Checking Docker..."
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker is not running"
    exit 1
fi

echo "[2/4] Building application image..."
docker compose build

echo "[3/4] Starting containers..."
docker compose up -d --scale app="$APP_REPLICAS"

echo "[4/4] Waiting for services to become healthy..."

while [ "$ATTEMPTS" -gt 0 ]; do
    APP_IDS="$(docker compose ps -q app)"
    APP_COUNT="$(printf '%s\n' "$APP_IDS" | awk 'NF {count++} END {print count+0}')"

    ALL_HEALTHY=true

    if [ "$APP_COUNT" -ne "$APP_REPLICAS" ]; then
        ALL_HEALTHY=false
    else
        for ID in $APP_IDS; do
            STATUS="$(docker inspect --format '{{.State.Health.Status}}' "$ID" 2>/dev/null || true)"
            if [ "$STATUS" != "healthy" ]; then
                ALL_HEALTHY=false
                break
            fi
        done
    fi

    for SERVICE in mongodb nginx; do
        ID="$(docker compose ps -q "$SERVICE")"
        if [ -z "$ID" ]; then
            ALL_HEALTHY=false
            continue
        fi

        STATUS="$(docker inspect --format '{{.State.Health.Status}}' "$ID" 2>/dev/null || true)"
        if [ "$STATUS" != "healthy" ]; then
            ALL_HEALTHY=false
        fi
    done

    if [ "$ALL_HEALTHY" = true ]; then
        echo "All services are healthy!"
        break
    fi

    ATTEMPTS=$((ATTEMPTS - 1))
    sleep 2
done

if [ "$ATTEMPTS" -eq 0 ]; then
    echo "ERROR: Timeout waiting for services"
    docker compose ps
    exit 1
fi

echo "=================================="
echo " Infrastructure is ready!"
echo "=================================="
echo "Application: http://localhost"
echo "Application replicas: $APP_REPLICAS"
