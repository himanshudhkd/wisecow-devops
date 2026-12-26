#!/bin/bash

# Application Health Checker

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_FILE="$PROJECT_DIR/logs/application_health.log"

APP_URL="$1"
TIMEOUT=10

if [ -z "$APP_URL" ]; then
    echo "Usage: $0 <application-url>"
    exit 1
fi

mkdir -p "$PROJECT_DIR/logs"

RESULT=$(curl -sS -o /dev/null \
    -w "%{http_code} %{time_total}" \
    --connect-timeout "$TIMEOUT" \
    --max-time "$TIMEOUT" \
    "$APP_URL" 2>/dev/null)

HTTP_CODE=$(echo "$RESULT" | awk '{print $1}')
RESPONSE_TIME=$(echo "$RESULT" | awk '{print $2}')

if [[ "$HTTP_CODE" =~ ^[0-9]{3}$ ]] && [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 400 ]; then
    STATUS="UP"
    MESSAGE="[OK] Application is UP"
    EXIT_CODE=0
else
    STATUS="DOWN"
    MESSAGE="[ALERT] Application is DOWN"
    EXIT_CODE=1
fi

{
    echo "======================================"
    echo "APPLICATION HEALTH REPORT"
    echo "Date: $(date)"
    echo "URL: $APP_URL"
    echo "HTTP Status: ${HTTP_CODE:-No Response}"
    echo "Response Time: ${RESPONSE_TIME:-N/A} seconds"
    echo "Status: $STATUS"
    echo "$MESSAGE"
    echo "======================================"
    echo
} | tee -a "$LOG_FILE"

exit "$EXIT_CODE"
