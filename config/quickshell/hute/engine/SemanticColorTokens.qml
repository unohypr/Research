// engine/SemanticColorTokens.qml
pragma Singleton

import QtQuick

/**
 * @brief 의미론적 색상 토큰 시스템
 *
 * Material Design 3와 KDE KColorScheme 호환 색상 스킴
 * 모든 테마 엔진의 "진실의 원천(Source of Truth)"
 */
Singleton {
    id: root

    // ==========================================================
    // Material Design 3 Core Tokens
    // ==========================================================

    /// 주요 브랜드 색상 - 가장 눈에 띄는 UI 요소에 사용
    property color primary: "#6750A4"

    /// Primary 색상 위에 표시되는 텍스트/아이콘
    property color onPrimary: "#FFFFFF"

    /// Primary 색상의 컨테이너 배경
    property color primaryContainer: "#EADDFF"

    /// PrimaryContainer 위 텍스트
    property color onPrimaryContainer: "#21005D"

    /// 보조 색상 - 덜 눈에 띄는 강조 요소
    property color secondary: "#625B71"

    /// Secondary 위 텍스트
    property color onSecondary: "#FFFFFF"

    /// Secondary 컨테이너
    property color secondaryContainer: "#E8DEF8"

    /// SecondaryContainer 위 텍스트
    property color onSecondaryContainer: "#1D192B"

    /// 3차 강조 색상
    property color tertiary: "#7D5260"

    /// Tertiary 위 텍스트
    property color onTertiary: "#FFFFFF"

    /// Tertiary 컨테이너
    property color tertiaryContainer: "#FFD8E4"

    /// TertiaryContainer 위 텍스트
    property color onTertiaryContainer: "#31111D"

    /// 오류 상태 색상
    property color error: "#B3261E"

    /// Error 위 텍스트
    property color onError: "#FFFFFF"

    /// Error 컨테이너
    property color errorContainer: "#F9DEDC"

    /// ErrorContainer 위 텍스트
    property color onErrorContainer: "#410E0B"

    /// 메인 배경 색상
    property color background: "#FFFBFE"

    /// Background 위 텍스트
    property color onBackground: "#1C1B1F"

    /// Surface 색상 (카드, 시트 등)
    property color surface: "#FFFBFE"

    /// Surface 위 텍스트
    property color onSurface: "#1C1B1F"

    /// Surface 변형 (약간 다른 톤)
    property color surfaceVariant: "#E7E0EC"

    /// SurfaceVariant 위 텍스트
    property color onSurfaceVariant: "#49454F"

    /// Outline 색상 (테두리)
    property color outline: "#79747E"

    /// Outline 변형 (더 연한 테두리)
    property color outlineVariant: "#CAC4D0"

    /// 그림자 색상
    property color shadow: "#000000"

    /// Scrim 색상 (오버레이)
    property color scrim: "#000000"

    /// Inverse Surface (대비)
    property color inverseSurface: "#313033"

    /// InverseSurface 위 텍스트
    property color onInverseSurface: "#F4EFF4"

    /// Inverse Primary
    property color inversePrimary: "#D0BCFF"

    // ==========================================================
    // KDE/Desktop Extended Tokens
    // ==========================================================

    /// 윈도우 배경
    property color window: background

    /// 윈도우 텍스트
    property color windowText: onBackground

    /// 입력 필드 배경 (Base)
    property color base: surface

    /// 입력 필드 텍스트
    property color baseText: onSurface

    /// 교대 행 배경 (테이블 등)
    property color alternateBase: surfaceVariant

    /// 툴팁 배경
    property color tooltipBase: inverseSurface

    /// 툴팁 텍스트
    property color tooltipText: onInverseSurface

    /// 링크 색상
    property color link: primary

    /// 방문한 링크
    property color linkVisited: tertiary

    /// 비활성 상태 색상
    property color disabled: Qt.rgba(onSurface.r, onSurface.g, onSurface.b, 0.38)

    // ==========================================================
    // Hyprland Specific Tokens
    // ==========================================================

    /// 활성 윈도우 테두리 (RGBA 형식)
    property string activeBorder: `rgba(${hexToRgba(primary, 1.0)})`

    /// 비활성 윈도우 테두리
    property string inactiveBorder: `rgba(${hexToRgba(outline, 0.5)})`

    /// 윈도우 그림자
    property string windowShadow: `rgba(${hexToRgba(shadow, 0.6)})`

    // ==========================================================
    // State Colors (Hover, Pressed, Focus)
    // ==========================================================

    /// Hover 상태 오버레이
    property color hoverOverlay: Qt.rgba(onSurface.r, onSurface.g, onSurface.b, 0.08)

    /// Pressed 상태 오버레이
    property color pressedOverlay: Qt.rgba(onSurface.r, onSurface.g, onSurface.b, 0.12)

    /// Focus 상태 오버레이
    property color focusOverlay: Qt.rgba(primary.r, primary.g, primary.b, 0.12)

    /// Hover 상태 primary
    property color primaryHover: Qt.lighter(primary, 1.1)

    /// Pressed 상태 primary
    property color primaryPressed: Qt.darker(primary, 1.1)

    // ==========================================================
    // Utility Functions
    // ==========================================================

    /**
     * @brief Hex 색상을 RGBA 문자열로 변환
     * @param color Qt color 객체
     * @param alpha 투명도 (0.0 ~ 1.0)
     * @returns "R,G,B,A" 형식 문자열
     */
    function hexToRgba(color, alpha = 1.0) {
        const r = Math.round(color.r * 255)
        const g = Math.round(color.g * 255)
        const b = Math.round(color.b * 255)
        const a = alpha.toFixed(2)
        return `${r},${g},${b},${a}`
    }

    /**
     * @brief Hex 색상을 ARGB 16진수로 변환 (Hyprland 형식)
     * @param color Qt color 객체
     * @param alpha 투명도 (0.0 ~ 1.0)
     * @returns "FFaabbcc" 형식 문자열
     */
    function hexToArgb(color, alpha = 1.0) {
        const a = Math.round(alpha * 255).toString(16).padStart(2, '0')
        const r = Math.round(color.r * 255).toString(16).padStart(2, '0')
        const g = Math.round(color.g * 255).toString(16).padStart(2, '0')
        const b = Math.round(color.b * 255).toString(16).padStart(2, '0')
        return `${a}${r}${g}${b}`
    }

    /**
     * @brief 색상을 밝게 조정
     */
    function lighten(color, factor = 0.2) {
        return Qt.lighter(color, 1 + factor)
    }

    /**
     * @brief 색상을 어둡게 조정
     */
    function darken(color, factor = 0.2) {
        return Qt.darker(color, 1 + factor)
    }

    /**
     * @brief 색상의 투명도 조정
     */
    function withAlpha(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha)
    }

    /**
     * @brief 두 색상 혼합
     */
    function blend(color1, color2, ratio = 0.5) {
        return Qt.rgba(
            color1.r * ratio + color2.r * (1 - ratio),
            color1.g * ratio + color2.g * (1 - ratio),
            color1.b * ratio + color2.b * (1 - ratio),
            color1.a * ratio + color2.a * (1 - ratio)
        )
    }

    /**
     * @brief 대비 색상 계산 (텍스트 가독성)
     * @param bgColor 배경 색상
     * @returns 검은색 또는 흰색 (대비가 높은 쪽)
     */
    function contrastColor(bgColor) {
        // 상대 휘도 계산 (WCAG 2.1)
        const luminance = 0.2126 * bgColor.r + 0.7152 * bgColor.g + 0.0722 * bgColor.b
        return luminance > 0.5 ? Qt.rgba(0, 0, 0, 1) : Qt.rgba(1, 1, 1, 1)
    }

    /**
     * @brief 모든 토큰을 JSON 형식으로 추출
     */
    function toJSON() {
        return {
            // Material Design 3
            primary: primary.toString(),
            onPrimary: onPrimary.toString(),
            primaryContainer: primaryContainer.toString(),
            onPrimaryContainer: onPrimaryContainer.toString(),

            secondary: secondary.toString(),
            onSecondary: onSecondary.toString(),
            secondaryContainer: secondaryContainer.toString(),
            onSecondaryContainer: onSecondaryContainer.toString(),

            tertiary: tertiary.toString(),
            onTertiary: onTertiary.toString(),
            tertiaryContainer: tertiaryContainer.toString(),
            onTertiaryContainer: onTertiaryContainer.toString(),

            error: error.toString(),
            onError: onError.toString(),
            errorContainer: errorContainer.toString(),
            onErrorContainer: onErrorContainer.toString(),

            background: background.toString(),
            onBackground: onBackground.toString(),

            surface: surface.toString(),
            onSurface: onSurface.toString(),
            surfaceVariant: surfaceVariant.toString(),
            onSurfaceVariant: onSurfaceVariant.toString(),

            outline: outline.toString(),
            outlineVariant: outlineVariant.toString(),

            shadow: shadow.toString(),
            scrim: scrim.toString(),

            inverseSurface: inverseSurface.toString(),
            onInverseSurface: onInverseSurface.toString(),
            inversePrimary: inversePrimary.toString(),

            // KDE Extended
            window: window.toString(),
            windowText: windowText.toString(),
            base: base.toString(),
            baseText: baseText.toString(),
            alternateBase: alternateBase.toString(),
            tooltipBase: tooltipBase.toString(),
            tooltipText: tooltipText.toString(),
            link: link.toString(),
            linkVisited: linkVisited.toString(),
            disabled: disabled.toString(),

            // Hyprland
            activeBorder: activeBorder,
            inactiveBorder: inactiveBorder,
            windowShadow: windowShadow,

            // State
            hoverOverlay: hoverOverlay.toString(),
            pressedOverlay: pressedOverlay.toString(),
            focusOverlay: focusOverlay.toString(),
            primaryHover: primaryHover.toString(),
            primaryPressed: primaryPressed.toString()
        }
    }

    /**
     * @brief JSON으로부터 토큰 로드
     */
    function fromJSON(jsonData) {
        for (const [key, value] of Object.entries(jsonData)) {
            if (root.hasOwnProperty(key) && typeof value === 'string') {
                // Hyprland RGBA 형식 제외
                if (!key.includes('Border') && !key.includes('Shadow')) {
                    root[key] = value
                } else {
                    root[key] = value
                }
            }
        }
    }

    Component.onCompleted: {
        console.log("SemanticColorTokens initialized")
        console.log(`  Primary: ${primary}`)
        console.log(`  Background: ${background}`)
        console.log(`  Total tokens: ${Object.keys(toJSON()).length}`)
    }
}
