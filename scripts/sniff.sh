#!/bin/sh
set -eu

DIR="/captures/${SCENARIO}"
FILE="${SCENARIO}_${VARIANT}_$(date +%Y-%m-%d_%H-%M-%S).pcap"

mkdir -p "${DIR}"
ln -sf "${SCENARIO}/${FILE}" /captures/latest.pcap
exec tcpdump -i "${INTERFACE}" -U -Z root -w "${DIR}/${FILE}"
