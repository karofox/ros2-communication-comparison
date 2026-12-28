#!/bin/sh
set -e

if [ -n "$1" ]; then
    cd "$1"
fi

SYMLINK_FLAG=""

if [ "$2" = "--symlink-install" ]; then
    SYMLINK_FLAG="--symlink-install"
fi

colcon build ${SYMLINK_FLAG} --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=1
