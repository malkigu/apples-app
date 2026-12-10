
#!/bin/sh

set -eu

URL="http://localhost/api/apples"

echo "Testing Apples API..."

RESPONSE=$(curl -fsS "$URL")

echo "Response: $RESPONSE"

echo "$RESPONSE" | grep -q '"name":"apples"' || {
    echo "FAIL: Apple name is incorrect"
    exit 1
}

echo "$RESPONSE" | grep -q '"qty":5' || {
    echo "FAIL: Apple quantity is incorrect"
    exit 1
}

echo "PASS: Apples API test succeeded"
