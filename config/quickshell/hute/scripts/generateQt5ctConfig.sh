#!/bin/bash
# generateQt5ctConfig.sh
# Qt5ct 색상 스킴 생성기 (Qt6ct와 동일한 형식)

set -e

# Qt6ct 스크립트 재사용
SCRIPT_DIR="$(dirname "$0")"
exec "$SCRIPT_DIR/generateQt6ctConfig.sh" "$@"
