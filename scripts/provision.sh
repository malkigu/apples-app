
#!/bin/sh

set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

cd "$PROJECT_DIR"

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

docker compose up -d

echo "[4/4] Waiting for services to become healthy..."

ATTEMPTS=30

while [ "$ATTEMPTS" -gt 0 ]; do
    if docker compose ps --format json | grep -q '"Health":"unhealthy"'; then
        echo "ERROR: A service is unhealthy"
        docker compose ps
        exit 1
    fi

    if [ "$(docker inspect --format '{{.State.Health.Status}}' apples-app)" = "healthy" ] &&
       [ "$(docker inspect --format '{{.State.Health.Status}}' apples-mongodb)" = "healthy" ] &&
       [ "$(docker inspect --format '{{.State.Health.Status}}' apples-nginx)" = "healthy" ]; then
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
