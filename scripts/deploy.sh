
#!/bin/sh
set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$PROJECT_DIR"

IMAGE="ghcr.io/malkigu/apples-app:latest"

echo "=================================="
echo " Deploying Apples Application"
echo "=================================="

echo "[1/3] Pulling latest Docker image..."
docker pull "$IMAGE"

echo "[2/3] Updating application..."
docker compose up -d --no-build --no-deps app

echo "[3/3] Checking application health..."

ATTEMPTS=30

while [ "$ATTEMPTS" -gt 0 ]; do
    STATUS=$(docker inspect \
        --format '{{.State.Health.Status}}' apples-app 2>/dev/null || true)

    if [ "$STATUS" = "healthy" ]; then
        echo "Application deployed successfully!"
        echo "URL: http://localhost"
        exit 0
    fi

    ATTEMPTS=$((ATTEMPTS - 1))
    sleep 2
done

echo "ERROR: Application failed to become healthy"
docker compose logs app
exit 1
