#!/bin/bash
set -e

source "${ROS_WS}/src/${PROJECT_NAME}/install/setup.bash" --

exec "$@"
