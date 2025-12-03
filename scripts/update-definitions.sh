#!/bin/bash
set -e

DEFS_DIR="/tmp/clamav"

mkdir -p $DEFS_DIR

/usr/bin/freshclam --datadir=$DEFS_DIR --config-file=/dev/null
