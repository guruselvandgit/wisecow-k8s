
#!/bin/bash

# Application Health Checker

URL="$1"
LOG_FILE="$HOME/app-health.log"

if [ -z "$URL" ]; then
    echo "Usage: ./app-health-check.sh https://example.com"
    exit 1
fi

echo "Checking application: $URL"

HTTP_CODE=$(curl -sS -o /dev/null \
    -w "%{http_code}" \
    --connect-timeout 5 \
    --max-time 10 \
    "$URL")

CURL_STATUS=$?

if [ "$CURL_STATUS" -eq 0 ] &&
   [ "$HTTP_CODE" -ge 200 ] &&
   [ "$HTTP_CODE" -lt 400 ]; then

    MESSAGE="UP: Application is responding. HTTP Status: $HTTP_CODE"

else
    MESSAGE="DOWN: Application is unavailable. HTTP Status: ${HTTP_CODE:-000}"
fi

echo "$MESSAGE"

echo "$(date): $MESSAGE" >> "$LOG_FILE"
