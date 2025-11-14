#!/bin/bash
# generateKvantumConfig.sh
# Kvantum 테마 설정 파일 생성기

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

# jq로 색상 추출
PRIMARY=$(jq -r '.primary // "#6750A4"' "$TOKENS_FILE")
ON_PRIMARY=$(jq -r '.onPrimary // "#FFFFFF"' "$TOKENS_FILE")
SECONDARY=$(jq -r '.secondary // "#625B71"' "$TOKENS_FILE")
BACKGROUND=$(jq -r '.background // "#FFFBFE"' "$TOKENS_FILE")
SURFACE=$(jq -r '.surface // "#FFFBFE"' "$TOKENS_FILE")
ON_SURFACE=$(jq -r '.onSurface // "#1C1B1F"' "$TOKENS_FILE")
SURFACE_VARIANT=$(jq -r '.surfaceVariant // "#E7E0EC"' "$TOKENS_FILE")
OUTLINE=$(jq -r '.outline // "#79747E"' "$TOKENS_FILE")
ERROR=$(jq -r '.error // "#B3261E"' "$TOKENS_FILE")

# 출력 디렉토리 생성
mkdir -p "$(dirname "$OUTPUT_FILE")"

# Kvantum 설정 파일 생성
cat > "$OUTPUT_FILE" << EOF
[%General]
author=HUTE
comment=Auto-generated theme for $PROFILE_NAME
x11drag=menubar_and_primary_toolbar
alt_mnemonic=true
left_tabs=true
attach_active_tab=true
mirror_doc_tabs=true
group_toolbar_buttons=true
toolbar_item_spacing=0
toolbar_interior_spacing=2
spread_progressbar=true
composite=true
menu_shadow_depth=7
tooltip_shadow_depth=6
splitter_width=1
scroll_width=12
scroll_arrows=false
scroll_min_extent=60
slider_width=6
slider_handle_width=16
slider_handle_length=16
center_toolbar_handle=true
check_size=16
textless_progressbar=false
progressbar_thickness=2
menubar_mouse_tracking=true
toolbutton_style=0
double_click=false
translucent_windows=true
blurring=true
popup_blurring=false
vertical_spin_indicators=false
spin_button_width=16
fill_rubberband=false
merge_menubar_with_toolbar=true
small_icon_size=16
large_icon_size=32
button_icon_size=16
toolbar_icon_size=16
combo_as_lineedit=true
animate_states=true
button_contents_shift=false
combo_menu=true
hide_combo_checkboxes=true
combo_focus_rect=true
groupbox_top_label=true
inline_spin_indicators=true
joined_inactive_tabs=true

[GeneralColors]
window.color=$BACKGROUND
base.color=$SURFACE
alt.base.color=$SURFACE_VARIANT
button.color=$SURFACE_VARIANT
light.color=$SURFACE
mid.light.color=$SURFACE_VARIANT
dark.color=$OUTLINE
mid.color=$SURFACE_VARIANT
highlight.color=$PRIMARY
inactive.highlight.color=$SURFACE_VARIANT
text.color=$ON_SURFACE
window.text.color=$ON_SURFACE
button.text.color=$ON_SURFACE
disabled.text.color=$OUTLINE
tooltip.text.color=$ON_SURFACE
highlight.text.color=$ON_PRIMARY
link.color=$PRIMARY
link.visited.color=$SECONDARY

[Hacks]
transparent_ktitle_label=true
transparent_dolphin_view=true
transparent_pcmanfm_sidepane=true
blur_translucent=true
transparent_menutitle=true
respect_darkness=true
kcapacitybar_as_progressbar=true
force_size_grip=true
iconless_pushbutton=true
iconless_menu=false
disabled_icon_opacity=70
lxqtmainmenu_iconsize=22
normal_default_pushbutton=true
single_top_toolbar=true
tint_on_mouseover=0
transparent_pcmanfm_view=false
EOF

echo "Kvantum config generated: $OUTPUT_FILE"
