#!/bin/sh
set -eu

FILE="${SCENARIO}_${VARIANT}_$(date +%Y-%m-%d_%H-%M-%S).pcap"

ln -sf "$FILE" /captures/latest.pcap
exec tcpdump -i "$INTERFACE" -U -Z root -w "/captures/$FILE"
