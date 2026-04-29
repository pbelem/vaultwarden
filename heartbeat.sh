#!/bin/bash

URL="https://YOUR-TAILSCALE.HERE.ts.net/alive"
HEARTBEAT_URL="https://uptime.betterstack.com/api/v1/heartbeat/YOUR-HEARTBEAT-HERE"

if /usr/bin/curl -fsS "$URL" > /dev/null; then
    /usr/bin/curl -fsS "$HEARTBEAT_URL" > /dev/null
fi
