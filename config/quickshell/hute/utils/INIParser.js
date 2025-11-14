// utils/INIParser.js
/**
 * @file INI 파일 파서 및 생성기
 * @description KDE .colors 파일 및 kdeglobals 파싱/생성
 */

/**
 * @brief INI 형식 문자열을 객체로 파싱
 * @param {string} content - INI 파일 내용
 * @returns {Object} {섹션: {키: 값, ...}, ...} 형식 객체
 */
function parseINI(content) {
    const lines = content.split('\n')
    const result = {}
    let currentSection = ''

    for (let line of lines) {
        // 주석 및 빈 줄 제거
        line = line.trim()
        if (!line || line.startsWith('#') || line.startsWith(';')) {
            continue
        }

        // 섹션 헤더 확인 [SectionName]
        if (line.startsWith('[') && line.endsWith(']')) {
            currentSection = line.slice(1, -1).trim()
            if (!result[currentSection]) {
                result[currentSection] = {}
            }
            continue
        }

        // 키=값 파싱
        const equalIndex = line.indexOf('=')
        if (equalIndex > 0 && currentSection) {
            const key = line.substring(0, equalIndex).trim()
            const value = line.substring(equalIndex + 1).trim()
            result[currentSection][key] = value
        }
    }

    return result
}

/**
 * @brief 객체를 INI 형식 문자열로 변환
 * @param {Object} data - {섹션: {키: 값}} 형식 객체
 * @param {string} header - 파일 헤더 주석 (선택)
 * @returns {string} INI 형식 문자열
 */
function generateINI(data, header = '') {
    let result = ''

    if (header) {
        result += `# ${header}\n\n`
    }

    for (const [section, entries] of Object.entries(data)) {
        result += `[${section}]\n`

        for (const [key, value] of Object.entries(entries)) {
            result += `${key}=${value}\n`
        }

        result += '\n'
    }

    return result
}

/**
 * @brief KDE .colors 파일에서 색상 추출
 * @param {string} content - .colors 파일 내용
 * @returns {Object} {섹션_키: RGB값} 형식
 */
function parseKDEColors(content) {
    const ini = parseINI(content)
    const colors = {}

    // Colors:* 섹션만 추출
    for (const [section, entries] of Object.entries(ini)) {
        if (section.startsWith('Colors:')) {
            const colorGroup = section.replace('Colors:', '')

            for (const [key, value] of Object.entries(entries)) {
                // RGB 값 파싱 (예: "255,255,255")
                const parts = value.split(',').map(v => parseInt(v.trim()))

                if (parts.length >= 3) {
                    colors[`${colorGroup}_${key}`] = {
                        r: parts[0],
                        g: parts[1],
                        b: parts[2]
                    }
                }
            }
        }
    }

    return colors
}

/**
 * @brief 의미론적 토큰을 KDE .colors INI 형식으로 변환
 * @param {Object} tokens - SemanticColorTokens.toJSON() 반환값
 * @param {string} schemeName - 색상 스킴 이름
 * @returns {Object} INI 데이터 객체
 */
function tokensToKDEColorsINI(tokens, schemeName) {
    // Qt.rgba() 문자열을 "R,G,B" 형식으로 변환
    function parseColor(colorStr) {
        // "#RRGGBB" 형식
        if (colorStr.startsWith('#')) {
            const r = parseInt(colorStr.slice(1, 3), 16)
            const g = parseInt(colorStr.slice(3, 5), 16)
            const b = parseInt(colorStr.slice(5, 7), 16)
            return `${r},${g},${b}`
        }

        // "rgba(r, g, b, a)" 또는 유사 형식 (기본값)
        return "128,128,128"
    }

    return {
        "General": {
            "ColorScheme": schemeName,
            "Name": schemeName
        },
        "Colors:View": {
            "BackgroundNormal": parseColor(tokens.background),
            "BackgroundAlternate": parseColor(tokens.alternateBase),
            "ForegroundNormal": parseColor(tokens.onBackground),
            "ForegroundInactive": parseColor(tokens.disabled),
            "ForegroundActive": parseColor(tokens.onSurface),
            "ForegroundLink": parseColor(tokens.link),
            "ForegroundVisited": parseColor(tokens.linkVisited),
            "DecorationHover": parseColor(tokens.primaryHover),
            "DecorationFocus": parseColor(tokens.primary)
        },
        "Colors:Window": {
            "BackgroundNormal": parseColor(tokens.surface),
            "BackgroundAlternate": parseColor(tokens.surfaceVariant),
            "ForegroundNormal": parseColor(tokens.onSurface),
            "ForegroundInactive": parseColor(tokens.onSurfaceVariant),
            "ForegroundActive": parseColor(tokens.primary),
            "ForegroundLink": parseColor(tokens.link),
            "DecorationHover": parseColor(tokens.hoverOverlay),
            "DecorationFocus": parseColor(tokens.focusOverlay)
        },
        "Colors:Button": {
            "BackgroundNormal": parseColor(tokens.surfaceVariant),
            "BackgroundAlternate": parseColor(tokens.surface),
            "ForegroundNormal": parseColor(tokens.onSurfaceVariant),
            "ForegroundInactive": parseColor(tokens.disabled),
            "ForegroundActive": parseColor(tokens.onSurface),
            "DecorationHover": parseColor(tokens.primaryHover),
            "DecorationFocus": parseColor(tokens.primary)
        },
        "Colors:Selection": {
            "BackgroundNormal": parseColor(tokens.primary),
            "BackgroundAlternate": parseColor(tokens.primaryContainer),
            "ForegroundNormal": parseColor(tokens.onPrimary),
            "ForegroundInactive": parseColor(tokens.onPrimaryContainer),
            "ForegroundActive": parseColor(tokens.onPrimary),
            "DecorationHover": parseColor(tokens.primaryHover),
            "DecorationFocus": parseColor(tokens.primary)
        },
        "Colors:Tooltip": {
            "BackgroundNormal": parseColor(tokens.tooltipBase),
            "BackgroundAlternate": parseColor(tokens.inverseSurface),
            "ForegroundNormal": parseColor(tokens.tooltipText),
            "ForegroundInactive": parseColor(tokens.onInverseSurface),
            "ForegroundActive": parseColor(tokens.tooltipText),
            "DecorationHover": parseColor(tokens.inversePrimary),
            "DecorationFocus": parseColor(tokens.inversePrimary)
        },
        "Colors:Complementary": {
            "BackgroundNormal": parseColor(tokens.secondary),
            "BackgroundAlternate": parseColor(tokens.secondaryContainer),
            "ForegroundNormal": parseColor(tokens.onSecondary),
            "ForegroundInactive": parseColor(tokens.onSecondaryContainer),
            "ForegroundActive": parseColor(tokens.onSecondary),
            "DecorationHover": parseColor(tokens.secondary),
            "DecorationFocus": parseColor(tokens.secondary)
        },
        "WM": {
            "activeBackground": parseColor(tokens.primary),
            "activeForeground": parseColor(tokens.onPrimary),
            "inactiveBackground": parseColor(tokens.surface),
            "inactiveForeground": parseColor(tokens.onSurface),
            "activeBlend": parseColor(tokens.primary),
            "inactiveBlend": parseColor(tokens.outline)
        }
    }
}

/**
 * @brief KDE 색상을 의미론적 토큰으로 변환
 * @param {Object} kdeColors - parseKDEColors() 반환값
 * @returns {Object} SemanticColorTokens 호환 객체
 */
function kdeColorsToTokens(kdeColors) {
    function rgbToHex(rgb) {
        const r = rgb.r.toString(16).padStart(2, '0')
        const g = rgb.g.toString(16).padStart(2, '0')
        const b = rgb.b.toString(16).padStart(2, '0')
        return `#${r}${g}${b}`
    }

    return {
        // M3 토큰 매핑
        primary: rgbToHex(kdeColors.Selection_BackgroundNormal || {r: 103, g: 80, b: 164}),
        onPrimary: rgbToHex(kdeColors.Selection_ForegroundNormal || {r: 255, g: 255, b: 255}),
        primaryContainer: rgbToHex(kdeColors.Selection_BackgroundAlternate || {r: 234, g: 221, b: 255}),

        secondary: rgbToHex(kdeColors.Complementary_BackgroundNormal || {r: 98, g: 91, b: 113}),
        onSecondary: rgbToHex(kdeColors.Complementary_ForegroundNormal || {r: 255, g: 255, b: 255}),

        background: rgbToHex(kdeColors.View_BackgroundNormal || {r: 255, g: 251, b: 254}),
        onBackground: rgbToHex(kdeColors.View_ForegroundNormal || {r: 28, g: 27, b: 31}),

        surface: rgbToHex(kdeColors.Window_BackgroundNormal || {r: 255, g: 251, b: 254}),
        onSurface: rgbToHex(kdeColors.Window_ForegroundNormal || {r: 28, g: 27, b: 31}),

        surfaceVariant: rgbToHex(kdeColors.Button_BackgroundNormal || {r: 231, g: 224, b: 236}),
        onSurfaceVariant: rgbToHex(kdeColors.Button_ForegroundNormal || {r: 73, g: 69, b: 79}),

        outline: rgbToHex(kdeColors.Window_ForegroundInactive || {r: 121, g: 116, b: 126}),

        link: rgbToHex(kdeColors.View_ForegroundLink || {r: 103, g: 80, b: 164}),

        disabled: rgbToHex(kdeColors.View_ForegroundInactive || {r: 128, g: 128, b: 128}),

        tooltipBase: rgbToHex(kdeColors.Tooltip_BackgroundNormal || {r: 49, g: 48, b: 51}),
        tooltipText: rgbToHex(kdeColors.Tooltip_ForegroundNormal || {r: 244, g: 239, b: 244}),

        // WM 색상
        activeBorder: rgbToHex(kdeColors.WM_activeBackground || {r: 103, g: 80, b: 164}),
        inactiveBorder: rgbToHex(kdeColors.WM_inactiveBlend || {r: 121, g: 116, b: 126})
    }
}
