#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "Usage: $0 <scenario> [variant]" >&2
    exit 1
fi

SCENARIO="$1"
VARIANT="${2:-default}"

cd "$(dirname "$0")/.."

SCENARIO_FILE="scenarios/${SCENARIO}/docker-compose.${SCENARIO}"
COMPOSE_FILES=(-f docker-compose.yml)

if [ "$VARIANT" != "default" ]; then
    COMPOSE_FILES+=(-f docker-compose.secure.yml)
fi

COMPOSE_FILES+=(-f "${SCENARIO_FILE}.yml")

if [ "$VARIANT" != "default" ] && [ "$VARIANT" != "secure" ]; then
    COMPOSE_FILES+=(-f "${SCENARIO_FILE}.${VARIANT}.yml")
fi

exec docker compose "${COMPOSE_FILES[@]}" up --force-recreate
