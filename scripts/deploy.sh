
#!/bin/sh
set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$PROJECT_DIR"

IMAGE="ghcr.io/malkigu/apples-app:latest"
APP_REPLICAS=3
ATTEMPTS=30

echo "=================================="
echo " Deploying Apples Application"
echo "=================================="

echo "[1/3] Pulling latest Docker image..."
docker pull "$IMAGE"

echo "[2/3] Updating application..."
docker compose up -d \
    --no-build \
    --no-deps \
    --scale app="$APP_REPLICAS" \
    app

echo "[3/3] Checking application health..."

while [ "$ATTEMPTS" -gt 0 ]; do
    APP_IDS="$(docker compose ps -q app)"
    APP_COUNT="$(printf '%s\n' "$APP_IDS" | awk 'NF {count++} END {print count+0}')"

    ALL_HEALTHY=true

    if [ "$APP_COUNT" -ne "$APP_REPLICAS" ]; then
        ALL_HEALTHY=false
    else
        for ID in $APP_IDS; do
            STATUS="$(docker inspect \
                --format '{{.State.Health.Status}}' "$ID" 2>/dev/null || true)"

            if [ "$STATUS" != "healthy" ]; then
                ALL_HEALTHY=false
                break
            fi
        done
    fi

    if [ "$ALL_HEALTHY" = true ]; then
        echo "Application deployed successfully!"
        echo "All $APP_REPLICAS replicas are healthy."
        echo "URL: http://localhost"
        exit 0
    fi

    ATTEMPTS=$((ATTEMPTS - 1))
    sleep 2
done

echo "ERROR: Application failed to become healthy"
docker compose ps
docker compose logs --tail=100 app
exit 1
