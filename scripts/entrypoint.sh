#!/bin/bash
set -e

source "${ROS_WS}/src/communication_comparison/install/setup.bash" --

exec "$@"
