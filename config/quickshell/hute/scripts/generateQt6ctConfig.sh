#!/bin/bash
# generateQt6ctConfig.sh
# Qt6ct 색상 스킴 생성기

set -e

# 인자 파싱
TOKENS_FILE=""
OUTPUT_FILE=""
PROFILE_NAME=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --tokens-file)
            TOKENS_FILE="$2"
            shift 2
            ;;
        --output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        --profile)
            PROFILE_NAME="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# 필수 인자 확인
if [[ -z "$TOKENS_FILE" || -z "$OUTPUT_FILE" || -z "$PROFILE_NAME" ]]; then
    echo "Usage: $0 --tokens-file FILE --output FILE --profile NAME"
    exit 1
fi

# 토큰 파일 로드
if [[ ! -f "$TOKENS_FILE" ]]; then
    echo "Error: Tokens file not found: $TOKENS_FILE"
    exit 1
fi

# Helper: Hex to RGB
hex_to_rgb() {
    local hex=$1
    hex=${hex#\#}  # Remove #
    printf "%d, %d, %d" 0x${hex:0:2} 0x${hex:2:2} 0x${hex:4:2}
}

# 색상 추출 및 변환
WINDOW=$(jq -r '.surface // "#FFFBFE"' "$TOKENS_FILE")
WINDOW_TEXT=$(jq -r '.onSurface // "#1C1B1F"' "$TOKENS_FILE")
BASE=$(jq -r '.background // "#FFFBFE"' "$TOKENS_FILE")
BASE_TEXT=$(jq -r '.onBackground // "#1C1B1F"' "$TOKENS_FILE")
ALT_BASE=$(jq -r '.alternateBase // "#F5F5F5"' "$TOKENS_FILE")
BUTTON=$(jq -r '.surfaceVariant // "#E7E0EC"' "$TOKENS_FILE")
BUTTON_TEXT=$(jq -r '.onSurfaceVariant // "#49454F"' "$TOKENS_FILE")
BRIGHT_TEXT=$(jq -r '.onPrimary // "#FFFFFF"' "$TOKENS_FILE")
HIGHLIGHT=$(jq -r '.primary // "#6750A4"' "$TOKENS_FILE")
HIGHLIGHT_TEXT=$(jq -r '.onPrimary // "#FFFFFF"' "$TOKENS_FILE")
LINK=$(jq -r '.link // "#6750A4"' "$TOKENS_FILE")
LINK_VISITED=$(jq -r '.linkVisited // "#7D5260"' "$TOKENS_FILE")
TOOLTIP_BASE=$(jq -r '.tooltipBase // "#313033"' "$TOKENS_FILE")
TOOLTIP_TEXT=$(jq -r '.tooltipText // "#F4EFF4"' "$TOKENS_FILE")
DISABLED=$(jq -r '.disabled // "#999999"' "$TOKENS_FILE")

# 출력 디렉토리 생성
mkdir -p "$(dirname "$OUTPUT_FILE")"

# Qt6ct 색상 파일 생성 (INI 형식)
cat > "$OUTPUT_FILE" << EOF
[ColorScheme]
active_colors=$(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$WINDOW"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$BRIGHT_TEXT"), $(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$WINDOW"), $(hex_to_rgb "$BUTTON_TEXT"), $(hex_to_rgb "$HIGHLIGHT"), $(hex_to_rgb "$HIGHLIGHT_TEXT"), $(hex_to_rgb "$LINK"), $(hex_to_rgb "$LINK_VISITED"), $(hex_to_rgb "$ALT_BASE"), $(hex_to_rgb "$TOOLTIP_BASE"), $(hex_to_rgb "$TOOLTIP_TEXT")

disabled_colors=$(hex_to_rgb "$DISABLED"), $(hex_to_rgb "$WINDOW"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$DISABLED"), $(hex_to_rgb "$DISABLED"), $(hex_to_rgb "$DISABLED"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$WINDOW"), $(hex_to_rgb "$DISABLED"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$DISABLED"), $(hex_to_rgb "$LINK"), $(hex_to_rgb "$LINK_VISITED"), $(hex_to_rgb "$ALT_BASE"), $(hex_to_rgb "$TOOLTIP_BASE"), $(hex_to_rgb "$TOOLTIP_TEXT")

inactive_colors=$(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$WINDOW"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$BRIGHT_TEXT"), $(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$BASE"), $(hex_to_rgb "$WINDOW"), $(hex_to_rgb "$BUTTON_TEXT"), $(hex_to_rgb "$BUTTON"), $(hex_to_rgb "$WINDOW_TEXT"), $(hex_to_rgb "$LINK"), $(hex_to_rgb "$LINK_VISITED"), $(hex_to_rgb "$ALT_BASE"), $(hex_to_rgb "$TOOLTIP_BASE"), $(hex_to_rgb "$TOOLTIP_TEXT")
EOF

echo "Qt6ct color scheme generated: $OUTPUT_FILE"
