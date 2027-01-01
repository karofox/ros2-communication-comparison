#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

DEFAULT_TIMEOUT=30

usage() {
    cat <<EOF
Usage: ./scripts/run_scenario.sh -s <scenario> [options]

Run a scenario and save its traffic to captures/<scenario>/.

Options:
  -s, --scenario <name>     scenario to run (required)
  -v, --variant <name>      variant of the scenario (default: default)
  -t, --timeout [seconds]   stop automatically after the given time
                            (${DEFAULT_TIMEOUT} seconds if no value is given);
                            without this option, stop with Ctrl+C
  -h, --help                show this help message

Variants:
  default                   run without SROS2
  secure                    run with SROS2 on the talker and the listener
  <other>                   secure variant with changes specific to the scenario

Scenarios:
$(ls scenarios | sed 's/^/  /')

Example:
  ./scripts/run_scenario.sh -s unauthorized-subscription -v secure -t 30
EOF
}

fail() {
    echo "Error: $1" >&2
    echo "Use --help to see the available options." >&2
    exit 1
}

SCENARIO=""
VARIANT="default"
TIMEOUT=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--scenario)
            [[ -n "${2:-}" ]] || fail "$1 requires a value"
            SCENARIO="$2"
            shift
            shift
            ;;
        -v|--variant)
            [[ -n "${2:-}" ]] || fail "$1 requires a value"
            VARIANT="$2"
            shift
            shift
            ;;
        -t|--timeout)
            TIMEOUT="${DEFAULT_TIMEOUT}"
            shift
            if [[ "${1:-}" =~ ^[1-9][0-9]*$ ]]; then
                TIMEOUT="$1"
                shift
            fi
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            fail "unknown argument: $1"
            ;;
    esac
done

[[ -n "${SCENARIO}" ]] || fail "--scenario is required"

SCENARIO_FILE="scenarios/${SCENARIO}/docker-compose.${SCENARIO}"
COMPOSE_FILES=(-f docker-compose.yml)

if [[ "${VARIANT}" != "default" ]]; then
    COMPOSE_FILES+=(-f docker-compose.secure.yml)
fi

COMPOSE_FILES+=(-f "${SCENARIO_FILE}.yml")

if [[ "${VARIANT}" != "default" && "${VARIANT}" != "secure" ]]; then
    COMPOSE_FILES+=(-f "${SCENARIO_FILE}.${VARIANT}.yml")
fi

for file in "${COMPOSE_FILES[@]}"; do
    [[ "${file}" == "-f" || -f "${file}" ]] || fail "file not found: ${file}"
done

mkdir -p "captures/${SCENARIO}"

if [[ -n "${TIMEOUT}" ]]; then
    (sleep "${TIMEOUT}" && docker compose "${COMPOSE_FILES[@]}" stop) &
    STOP_PID=$!
    trap 'kill "${STOP_PID}" 2>/dev/null || true' EXIT
fi

docker compose "${COMPOSE_FILES[@]}" up --force-recreate --remove-orphans

CAPTURE_FILE="captures/$(readlink captures/latest.pcap)"
LOG_FILE="${CAPTURE_FILE%.pcap}.log"

docker compose "${COMPOSE_FILES[@]}" logs --no-color --timestamps \
    | sed 's/\x1b\[[0-9;]*m//g' > "${LOG_FILE}"

echo "Capture: ${CAPTURE_FILE}"
echo "Log: ${LOG_FILE}"
