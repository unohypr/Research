# Hyprland Universal Theme Engine - Development Specification

## 🎯 Project Overview

**프로젝트명:** Hyprland Universal Theme Engine (HUTE)
**목표:** NibrasShell을 압도하는 AUR-free, 의미론적 색상 전파 기반 통합 테마 엔진
**통합 방식:** QuickShell 대시보드 위젯 형태 (플러그인 아키텍처)

### Core Philosophy

1. **진실의 원천 (Source of Truth):** KDE KColorScheme을 중심 색상 정의 시스템으로 사용
2. **의미론적 색상 토큰:** primary, secondary, surface, error 등 의미론적 색상을 모든 도구에 전파
3. **무한 확장성:** 템플릿 시스템을 통해 사용자가 원하는 모든 설정 파일에 색상 적용
4. **Zero AUR Dependency:** Extra 저장소 패키지만 사용
5. **KDE Native First:** KDE 도구를 최대한 활용하고 부족한 부분만 QML/Shell/JS로 보완

---

## 📦 Technology Stack

### Core Dependencies (Extra Repository Only)

#### KDE Ecosystem (Daemon-Free)
- `kconfig` - kwriteconfig6, kreadconfig6 (단발성 설정 도구)
- `qt6-declarative` - QML 엔진
- `kcolorchooser` - 색상 선택 도구 (단발성)
- `kdialog` - KDE 네이티브 다이얼로그 (단발성)

**제외된 의존성 (Sleek Design):**
- ~~plasma-workspace~~ - plasmashell 데몬 불필요
- ~~qt6-dbus~~ - DBus 신호 모니터링 미사용
- ~~kwin~~ - 윈도우 매니저 의존 제거
- ~~xdg-desktop-portal-kde~~ - 포털 데몬 불필요
- ~~kded~~ - KDE 데몬 프레임워크 불필요

#### Qt Theming Tools
- `kvantum` - Qt SVG 테마 엔진
- `qt5ct` - Qt5 설정 도구
- `qt6ct` - Qt6 설정 도구

#### GTK Support
- `adw-gtk-theme` - GTK4 Adwaita 테마
- `gtk-engine-murrine` - GTK2/3 테마 엔진

#### Utilities
- `quickshell` - QML 기반 쉘 프레임워크 (Extra에 최근 유입)
- `jq` - JSON 처리
- `bc` - 색상 계산
- `sed` / `awk` - 텍스트 처리

### Optional Dependencies
- `hyprland` - Wayland 컴포지터 (설정 파일 지원)
- `swww` - 월페이퍼 데몬

---

## 🏗️ Architecture Design

### 1. 레이어 구조

```
┌─────────────────────────────────────────────────────────┐
│           QuickShell Widget UI Layer                     │
│  (ColorPicker, ProfileManager, TemplateEditor)           │
└─────────────────────────────────────────────────────────┘
                         ↕
┌─────────────────────────────────────────────────────────┐
│           Theme Engine Core (QML + JS)                   │
│  - SemanticColorRegistry                                 │
│  - TemplateEngine                                        │
│  - ProfileManager                                        │
└─────────────────────────────────────────────────────────┘
                         ↕
┌─────────────────────────────────────────────────────────┐
│           KDE Integration Layer                          │
│  - KColorScheme Reader/Writer                           │
│  - QDBus6 Signal Handler                                │
│  - kdeglobals Sync                                       │
└─────────────────────────────────────────────────────────┘
                         ↕
┌─────────────────────────────────────────────────────────┐
│           Backend Propagation Layer (Shell Scripts)     │
│  - Kvantum Config Generator                             │
│  - Qt5/6ct Config Generator                             │
│  - GTK colors.css Generator                             │
│  - Hyprland.conf Generator                              │
│  - Custom Template Processor                            │
└─────────────────────────────────────────────────────────┘
```

### 2. 의미론적 색상 토큰 시스템

KDE KColorScheme 기반 확장 색상 시스템:

```javascript
// SemanticColorTokens.qml
{
  // Material Design 3 Compatible
  "primary": "#...",           // 주요 브랜드 색상
  "onPrimary": "#...",         // primary 위 텍스트
  "primaryContainer": "#...",  // primary 컨테이너
  "onPrimaryContainer": "#...",

  "secondary": "#...",
  "onSecondary": "#...",
  "secondaryContainer": "#...",
  "onSecondaryContainer": "#...",

  "tertiary": "#...",
  "onTertiary": "#...",

  "error": "#...",
  "onError": "#...",

  "background": "#...",
  "onBackground": "#...",
  "surface": "#...",
  "onSurface": "#...",
  "surfaceVariant": "#...",
  "onSurfaceVariant": "#...",

  "outline": "#...",
  "outlineVariant": "#...",

  // Extended for Desktop
  "window": "#...",
  "windowText": "#...",
  "base": "#...",
  "alternateBase": "#...",
  "tooltipBase": "#...",
  "tooltipText": "#...",

  // Hyprland Specific
  "activeBorder": "rgba(...)",
  "inactiveBorder": "rgba(...)",

  // State Colors
  "hover": "#...",
  "pressed": "#...",
  "disabled": "#...",
  "focus": "#..."
}
```

### 3. KDE Integration Implementation

#### 3.1 KColorScheme 읽기/쓰기

```qml
// kde/KColorSchemeManager.qml
pragma Singleton
import QtQuick
import Quickshell.Io

Singleton {
    id: root

    // KDE .colors 파일 경로
    readonly property string userSchemePath:
        StandardPaths.writableLocation(StandardPaths.GenericDataLocation) +
        "/color-schemes/"
    readonly property string systemSchemePath: "/usr/share/color-schemes/"

    // 현재 활성 스킴 파일
    property var currentScheme: null

    // .colors 파일 파싱 (INI 형식)
    function parseColorScheme(filePath) {
        // FileView로 읽기
        // INI 파싱 로직 (JS)
        // 의미론적 토큰으로 변환
    }

    // KColorScheme 생성
    function createColorScheme(profile) {
        const iniContent = generateINIFromProfile(profile)
        const filePath = `${userSchemePath}/${profile.name}.colors`

        // FileView로 쓰기
        colorSchemeFile.path = filePath
        colorSchemeFile.setText(iniContent)
    }

    // kdeglobals 직접 적용 (plasma-apply-colorscheme 대체)
    function applyColorScheme(profile) {
        // .colors 파일을 kdeglobals로 직접 복사/병합
        const colorsFile = `${userSchemePath}/${profile.name}.colors`

        // kwriteconfig6로 각 색상 개별 적용
        const tokens = profile.colorTokens

        // [Colors:View] 섹션
        updateKdeglobals('Colors:View', 'BackgroundNormal', tokens.background)
        updateKdeglobals('Colors:View', 'ForegroundNormal', tokens.onBackground)

        // [Colors:Window] 섹션
        updateKdeglobals('Colors:Window', 'BackgroundNormal', tokens.surface)
        updateKdeglobals('Colors:Window', 'ForegroundNormal', tokens.onSurface)

        // [Colors:Button] 섹션
        updateKdeglobals('Colors:Button', 'BackgroundNormal', tokens.surfaceVariant)
        updateKdeglobals('Colors:Button', 'ForegroundNormal', tokens.onSurfaceVariant)

        // [Colors:Selection] 섹션
        updateKdeglobals('Colors:Selection', 'BackgroundNormal', tokens.primary)
        updateKdeglobals('Colors:Selection', 'ForegroundNormal', tokens.onPrimary)

        // [General] 섹션
        updateKdeglobals('General', 'AccentColor', tokens.primary)
        updateKdeglobals('General', 'ColorScheme', profile.name)
    }

    // kdeglobals 개별 항목 수정
    function updateKdeglobals(section, key, value) {
        const command = [
            'kwriteconfig6',
            '--file', 'kdeglobals',
            '--group', section,
            '--key', key,
            value
        ]
        configProcess.command = command
        configProcess.running = true
    }

    FileView {
        id: colorSchemeFile
        watchChanges: false
    }

    Process {
        id: applyProcess
        stdout: SplitParser {
            onRead: data => console.log("Applied:", data)
        }
    }

    Process {
        id: configProcess
    }
}
```

#### 3.2 파일 감시 기반 변경 감지 (Daemon-Free)

```qml
// kde/ConfigFileMonitor.qml
import QtQuick
import Quickshell.Io

// DBus 대신 kdeglobals 파일 감시로 변경 감지
Item {
    id: root

    signal colorSchemeChanged(var colors)

    readonly property string kdeglobalsPath:
        StandardPaths.writableLocation(StandardPaths.ConfigLocation) +
        "/kdeglobals"

    FileView {
        id: kdeglobalsWatcher
        path: root.kdeglobalsPath
        watchChanges: true

        onLoaded: {
            console.log("kdeglobals changed, parsing new colors...")
            const colors = parseKdeglobals(this.text())
            root.colorSchemeChanged(colors)
        }
    }

    function parseKdeglobals(content) {
        // INI 파싱하여 [Colors:*] 섹션 추출
        // 의미론적 토큰으로 변환
        const lines = content.split('\n')
        let currentSection = ''
        let colors = {}

        for (const line of lines) {
            const trimmed = line.trim()

            if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
                currentSection = trimmed.slice(1, -1)
            } else if (trimmed && currentSection.startsWith('Colors:')) {
                const [key, value] = trimmed.split('=')
                if (key && value) {
                    colors[key.trim()] = value.trim()
                }
            }
        }

        return convertToSemanticTokens(colors)
    }

    function convertToSemanticTokens(kdeglobalsColors) {
        // kdeglobals 색상을 의미론적 토큰으로 변환
        return {
            primary: kdeglobalsColors.AccentColor || kdeglobalsColors.HighlightColor,
            onPrimary: kdeglobalsColors.HighlightedText,
            background: kdeglobalsColors.BackgroundNormal,
            onBackground: kdeglobalsColors.ForegroundNormal,
            // ... 나머지 매핑
        }
    }
}
```

### 4. Template Engine

#### 4.1 템플릿 정의 구조

```javascript
// templates/TemplateDefinition.js
// 사용자가 무한히 추가 가능한 템플릿 정의

const templateRegistry = {
    "hyprland.conf": {
        name: "Hyprland Configuration",
        targetPath: "~/.config/hypr/colors.conf",
        template: `
# Auto-generated by HUTE
# Source: {{profileName}}
# Generated: {{timestamp}}

general {
    col.active_border = {{activeBorder}}
    col.inactive_border = {{inactiveBorder}}
}

decoration {
    col.shadow = {{shadow}}
}

# Custom variables
$primary = {{primary}}
$secondary = {{secondary}}
$background = {{background}}
$surface = {{surface}}
        `,
        colorMappings: {
            "activeBorder": "primary",
            "inactiveBorder": "outline",
            "shadow": "shadow",
            "primary": "primary",
            "secondary": "secondary",
            "background": "background",
            "surface": "surface"
        }
    },

    "vscode-colors": {
        name: "VSCode Color Theme",
        targetPath: "~/.config/Code/User/settings.json",
        template: `{
    "workbench.colorCustomizations": {
        "editor.background": "{{background}}",
        "editor.foreground": "{{onBackground}}",
        "activityBar.background": "{{surface}}",
        "statusBar.background": "{{primary}}",
        "statusBar.foreground": "{{onPrimary}}"
    }
}`,
        colorMappings: {
            "background": "background",
            "onBackground": "onBackground",
            "surface": "surface",
            "primary": "primary",
            "onPrimary": "onPrimary"
        }
    },

    "obsidian-snippet": {
        name: "Obsidian CSS Snippet",
        targetPath: "~/.config/obsidian/snippets/theme-colors.css",
        template: `
/* Auto-generated by HUTE */
:root {
    --background-primary: {{background}};
    --background-secondary: {{surface}};
    --text-normal: {{onBackground}};
    --text-muted: {{onSurfaceVariant}};
    --interactive-accent: {{primary}};
}
        `,
        colorMappings: {
            "background": "background",
            "surface": "surface",
            "onBackground": "onBackground",
            "onSurfaceVariant": "onSurfaceVariant",
            "primary": "primary"
        }
    },

    "kvantum": {
        name: "Kvantum Theme",
        targetPath: "~/.config/Kvantum/{{profileName}}/{{profileName}}.kvconfig",
        generator: "shell:generateKvantumConfig"  // 복잡한 경우 스크립트 위임
    },

    "qt6ct": {
        name: "Qt6ct Color Scheme",
        targetPath: "~/.config/qt6ct/colors/{{profileName}}.conf",
        generator: "shell:generateQt6ctConfig"
    },

    "gtk-colors": {
        name: "GTK colors.css",
        targetPath: "~/.config/gtk-3.0/colors.css",
        generator: "shell:generateGtkColors"
    }
}
```

#### 4.2 템플릿 엔진 구현

```qml
// engine/TemplateEngine.qml
pragma Singleton
import QtQuick
import Quickshell.Io
import "root:/templates/TemplateDefinition.js" as Templates

Singleton {
    id: root

    // 현재 로드된 템플릿 레지스트리
    property var templates: Templates.templateRegistry

    // 사용자 커스텀 템플릿 경로
    readonly property string customTemplatesPath:
        StandardPaths.writableLocation(StandardPaths.ConfigLocation) +
        "/hute/templates/"

    // 템플릿 렌더링
    function renderTemplate(templateId, colorTokens, profileName) {
        const template = templates[templateId]
        if (!template) {
            console.error("Template not found:", templateId)
            return null
        }

        let output = template.template

        // 메타데이터 치환
        output = output.replace(/\{\{profileName\}\}/g, profileName)
        output = output.replace(/\{\{timestamp\}\}/g, new Date().toISOString())

        // 색상 토큰 치환
        for (const [placeholder, tokenName] of Object.entries(template.colorMappings)) {
            const colorValue = colorTokens[tokenName]
            const regex = new RegExp(`\\{\\{${placeholder}\\}\\}`, 'g')
            output = output.replace(regex, colorValue)
        }

        return output
    }

    // 템플릿 적용 (파일 쓰기)
    function applyTemplate(templateId, colorTokens, profileName) {
        const template = templates[templateId]
        let targetPath = template.targetPath

        // 경로 변수 치환
        targetPath = targetPath.replace(/\{\{profileName\}\}/g, profileName)
        targetPath = expandPath(targetPath)

        if (template.generator) {
            // 쉘 스크립트로 위임
            const [type, scriptName] = template.generator.split(':')
            if (type === 'shell') {
                executeGenerator(scriptName, colorTokens, targetPath, profileName)
            }
        } else {
            // 직접 렌더링
            const content = renderTemplate(templateId, colorTokens, profileName)
            writeFile(targetPath, content)
        }
    }

    // 모든 활성화된 템플릿 일괄 적용
    function applyAllTemplates(colorTokens, profileName, enabledTemplates) {
        for (const templateId of enabledTemplates) {
            applyTemplate(templateId, colorTokens, profileName)
        }
    }

    // 사용자 커스텀 템플릿 추가
    function addCustomTemplate(definition) {
        const templateId = `custom_${Date.now()}`
        templates[templateId] = definition
        saveCustomTemplate(templateId, definition)
        return templateId
    }

    // Helper functions
    function expandPath(path) {
        return path.replace(/^~/, StandardPaths.writableLocation(StandardPaths.HomeLocation))
    }

    function writeFile(path, content) {
        fileWriter.path = path
        fileWriter.setText(content)
    }

    function executeGenerator(scriptName, colorTokens, targetPath, profileName) {
        const scriptPath = `${customTemplatesPath}/${scriptName}.sh`
        const tokensJson = JSON.stringify(colorTokens)

        generatorProcess.command = [
            scriptPath,
            '--tokens', tokensJson,
            '--output', targetPath,
            '--profile', profileName
        ]
        generatorProcess.running = true
    }

    FileView {
        id: fileWriter
        watchChanges: false
    }

    Process {
        id: generatorProcess
        stdout: SplitParser {
            onRead: data => console.log("Generator:", data)
        }
        stderr: SplitParser {
            onRead: data => console.error("Generator error:", data)
        }
    }
}
```

### 5. Profile Management System

```qml
// engine/ProfileManager.qml
pragma Singleton
import QtQuick
import Quickshell.Io

Singleton {
    id: root

    readonly property string profilesPath:
        StandardPaths.writableLocation(StandardPaths.ConfigLocation) +
        "/hute/profiles/"

    property var currentProfile: null
    property var profileList: []

    Component.onCompleted: {
        loadProfileList()
    }

    // 프로필 구조
    // {
    //   name: "My Theme",
    //   timestamp: "2025-11-14T...",
    //   colorTokens: {...},
    //   enabledTemplates: ["hyprland.conf", "vscode-colors", ...],
    //   kdeColorScheme: "MyTheme",
    //   preview: { screenshot: "...", thumbnail: "..." }
    // }

    function createProfile(name, colorTokens, enabledTemplates) {
        const profile = {
            name: name,
            timestamp: new Date().toISOString(),
            colorTokens: colorTokens,
            enabledTemplates: enabledTemplates,
            kdeColorScheme: name.replace(/\s+/g, '')
        }

        saveProfile(profile)
        return profile
    }

    function saveProfile(profile) {
        const filePath = `${profilesPath}/${profile.name}.json`
        const content = JSON.stringify(profile, null, 2)

        profileFile.path = filePath
        profileFile.setText(content)

        // KDE Color Scheme도 생성
        KColorSchemeManager.createColorScheme(profile)

        loadProfileList()
    }

    function loadProfile(profileName) {
        const filePath = `${profilesPath}/${profileName}.json`
        profileFile.path = filePath
    }

    function loadProfileList() {
        // profiles 디렉토리 스캔
        scanProcess.command = ['ls', '-1', profilesPath]
        scanProcess.running = true
    }

    function applyProfile(profile) {
        currentProfile = profile

        // 1. KDE 색상 스킴 적용
        KColorSchemeManager.applyColorScheme(profile.kdeColorScheme)

        // 2. 모든 템플릿 적용
        TemplateEngine.applyAllTemplates(
            profile.colorTokens,
            profile.name,
            profile.enabledTemplates
        )

        // 3. 백엔드 도구 재시작 (필요시)
        reloadBackends()
    }

    function deleteProfile(profileName) {
        const filePath = `${profilesPath}/${profileName}.json`
        deleteProcess.command = ['rm', '-f', filePath]
        deleteProcess.running = true
    }

    function reloadBackends() {
        // Kvantum 새로고침
        Process {
            command: ['kvantummanager', '--set', currentProfile.kdeColorScheme]
            running: true
        }

        // Qt5ct/Qt6ct는 재시작 필요 없음 (파일 기반)
    }

    FileView {
        id: profileFile
        watchChanges: false

        onLoaded: {
            try {
                const profile = JSON.parse(this.text())
                root.currentProfile = profile
            } catch (e) {
                console.error("Failed to parse profile:", e)
            }
        }
    }

    Process {
        id: scanProcess
        stdout: SplitParser {
            onRead: data => {
                const files = data.trim().split('\n')
                root.profileList = files
                    .filter(f => f.endsWith('.json'))
                    .map(f => f.replace('.json', ''))
            }
        }
    }

    Process {
        id: deleteProcess
        onExited: loadProfileList()
    }
}
```

### 6. QuickShell Widget Interface

```qml
// widgets/ThemeEngineWidget.qml
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

import "root:/engine"
import "root:/kde"

// QuickShell 대시보드에 통합 가능한 위젯
M3GroupBox {
    id: root

    title: "Theme Engine"

    property var currentTokens: ({})
    property string currentProfileName: "Untitled"

    ColumnLayout {
        spacing: 8

        // 프로필 선택
        RowLayout {
            Controls.Label { text: "Profile:" }
            Controls.ComboBox {
                id: profileSelector
                Layout.fillWidth: true
                model: ProfileManager.profileList
                onCurrentTextChanged: {
                    if (currentText) {
                        ProfileManager.loadProfile(currentText)
                    }
                }
            }
            Controls.Button {
                text: "Apply"
                onClicked: {
                    ProfileManager.applyProfile(ProfileManager.currentProfile)
                }
            }
        }

        // 빠른 색상 편집
        Kirigami.Separator {}

        Controls.Label {
            text: "Quick Colors"
            font.bold: true
        }

        GridLayout {
            columns: 2
            Layout.fillWidth: true

            Repeater {
                model: ["primary", "secondary", "background", "surface"]

                RowLayout {
                    Controls.Label {
                        text: modelData + ":"
                        Layout.preferredWidth: 80
                    }

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 4
                        color: root.currentTokens[modelData] || "#000000"
                        border.width: 1
                        border.color: "#888"

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                openColorPicker(modelData)
                            }
                        }
                    }

                    Controls.TextField {
                        Layout.fillWidth: true
                        text: root.currentTokens[modelData] || ""
                        onEditingFinished: {
                            root.currentTokens[modelData] = text
                            updatePreview()
                        }
                    }
                }
            }
        }

        Kirigami.Separator {}

        // 템플릿 선택
        Controls.Label {
            text: "Enabled Templates"
            font.bold: true
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.preferredHeight: 120

            ColumnLayout {
                Repeater {
                    model: Object.keys(TemplateEngine.templates)

                    Controls.CheckBox {
                        text: TemplateEngine.templates[modelData].name
                        checked: true
                    }
                }
            }
        }

        Kirigami.Separator {}

        // 미리보기 영역
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            color: root.currentTokens.background || "#ffffff"
            border.width: 1
            border.color: "#ccc"
            radius: 8

            ColumnLayout {
                anchors.centerIn: parent

                Controls.Label {
                    text: "Preview"
                    color: root.currentTokens.onBackground || "#000000"
                }

                Controls.Button {
                    text: "Primary Button"
                    palette.button: root.currentTokens.primary || "#0000ff"
                    palette.buttonText: root.currentTokens.onPrimary || "#ffffff"
                }

                Controls.Button {
                    text: "Secondary Button"
                    palette.button: root.currentTokens.secondary || "#888888"
                    palette.buttonText: root.currentTokens.onSecondary || "#ffffff"
                }
            }
        }

        // 액션 버튼
        RowLayout {
            Layout.fillWidth: true

            Controls.Button {
                text: "Save As..."
                onClicked: saveProfileDialog.open()
            }

            Controls.Button {
                text: "Import KDE Scheme"
                onClicked: importKdeScheme()
            }

            Item { Layout.fillWidth: true }

            Controls.Button {
                text: "Apply to All"
                highlighted: true
                onClicked: applyToAll()
            }
        }
    }

    // Functions
    function openColorPicker(tokenName) {
        // KColorPicker 호출
        colorPickerProcess.tokenName = tokenName
        colorPickerProcess.command = ['kcolorchooser', '--print']
        colorPickerProcess.running = true
    }

    function updatePreview() {
        // 미리보기 갱신은 바인딩으로 자동
    }

    function saveProfileDialog() {
        // kdialog 사용
        const command = [
            'kdialog',
            '--title', 'Save Profile',
            '--inputbox', 'Profile Name:',
            root.currentProfileName
        ]
        saveDialogProcess.command = command
        saveDialogProcess.running = true
    }

    function importKdeScheme() {
        // 기존 KDE 색상 스킴 가져오기
        const command = [
            'kdialog',
            '--title', 'Select KDE Color Scheme',
            '--getopenfilename',
            KColorSchemeManager.userSchemePath,
            '*.colors|Color Schemes'
        ]
        importProcess.command = command
        importProcess.running = true
    }

    function applyToAll() {
        // 현재 토큰으로 프로필 생성 및 적용
        const enabledTemplates = getEnabledTemplates()
        const profile = ProfileManager.createProfile(
            root.currentProfileName,
            root.currentTokens,
            enabledTemplates
        )
        ProfileManager.applyProfile(profile)
    }

    function getEnabledTemplates() {
        // CheckBox 상태 수집
        return Object.keys(TemplateEngine.templates)
    }

    // Processes
    Process {
        id: colorPickerProcess
        property string tokenName

        stdout: StdioCollector {
            onStreamFinished: {
                const color = this.text.trim()
                if (color) {
                    root.currentTokens[colorPickerProcess.tokenName] = color
                    root.currentTokensChanged()
                }
            }
        }
    }

    Process {
        id: saveDialogProcess
        stdout: StdioCollector {
            onStreamFinished: {
                const profileName = this.text.trim()
                if (profileName) {
                    root.currentProfileName = profileName
                    applyToAll()
                }
            }
        }
    }

    Process {
        id: importProcess
        stdout: StdioCollector {
            onStreamFinished: {
                const filePath = this.text.trim()
                if (filePath) {
                    const tokens = KColorSchemeManager.parseColorScheme(filePath)
                    root.currentTokens = tokens
                }
            }
        }
    }
}
```

---

## 📋 Implementation Roadmap

### Phase 1: Foundation (Week 1-2)
- [x] 프로젝트 구조 분석
- [x] KDE 테마 메커니즘 조사
- [ ] 기본 디렉토리 구조 생성
  - `config/quickshell/hute/`
  - `config/quickshell/hute/engine/`
  - `config/quickshell/hute/kde/`
  - `config/quickshell/hute/templates/`
  - `config/quickshell/hute/widgets/`
  - `config/quickshell/hute/scripts/`
- [ ] SemanticColorTokens.qml 구현
- [ ] KColorSchemeManager.qml 구현
  - INI 파서 (JS)
  - .colors 파일 생성기
  - plasma-apply-colorscheme 래퍼

### Phase 2: Template Engine (Week 3-4)
- [ ] TemplateDefinition.js 기본 템플릿 정의
  - hyprland.conf
  - kvantum
  - qt6ct
  - gtk-colors
- [ ] TemplateEngine.qml 구현
  - 템플릿 렌더링 엔진
  - 파일 쓰기 로직
  - 쉘 스크립트 생성기 연동
- [ ] Shell Script Generators
  - `generateKvantumConfig.sh`
  - `generateQt6ctConfig.sh`
  - `generateGtkColors.sh`

### Phase 3: Profile Management (Week 5)
- [ ] ProfileManager.qml 구현
  - 프로필 CRUD 기능
  - JSON 직렬화/역직렬화
  - KDE 색상 스킴 연동
- [ ] Profile 마이그레이션 도구
  - NibrasShell 테마 → HUTE 프로필 변환

### Phase 4: Widget Interface (Week 6-7)
- [ ] ThemeEngineWidget.qml 기본 UI
  - 프로필 선택기
  - 색상 편집기 (KColorPicker 통합)
  - 템플릿 활성화 토글
  - 미리보기 영역
- [ ] AdvancedEditor.qml (선택적)
  - 전체 색상 토큰 편집
  - 커스텀 템플릿 추가 UI

### Phase 5: Integration & Testing (Week 8)
- [ ] NibrasShell 대시보드 통합
  - `windows/settings/ThemeEngine.qml` 추가
  - 기존 ColorsSettings.qml과 비교 테스트
- [ ] 다양한 환경 테스트
  - Qt5/Qt6 애플리케이션
  - GTK2/3/4 애플리케이션
  - Hyprland 설정 반영
  - VSCode, Obsidian 등 서드파티 앱
- [ ] 성능 최적화
- [ ] 버그 수정

### Phase 6: Documentation (Week 9)
- [ ] 사용자 문서 작성
  - 설치 가이드
  - 사용법
  - 커스텀 템플릿 작성 가이드
- [ ] 개발자 문서
  - API 레퍼런스
  - 아키텍처 설명
- [ ] 예제 프로필 제공
  - Material You Dark/Light
  - Catppuccin
  - Nord
  - Gruvbox

### Phase 7: Advanced Features (Week 10+)
- [ ] 동적 색상 추출 (월페이퍼 기반)
  - kde-material-you-colors 통합
- [ ] 색상 조화 알고리즘
  - 자동 보색 생성
  - 접근성 검증 (WCAG 대비율)
- [ ] 클라우드 프로필 공유
- [ ] 애니메이션 전환 효과

---

## 🔧 Implementation Guidelines

### Code Quality Standards

1. **Type Safety**
   - 모든 QML 프로퍼티는 명시적 타입 선언
   - JS 함수는 JSDoc 주석으로 타입 힌트

2. **Error Handling**
   - 모든 파일 I/O는 try-catch 또는 onLoadFailed 처리
   - Process 실행은 stderr 모니터링

3. **Performance**
   - 색상 계산은 캐싱
   - 파일 I/O는 비동기 처리
   - 대량 템플릿 적용은 배치 처리

4. **Modularity**
   - 각 컴포넌트는 독립적으로 테스트 가능
   - Singleton은 최소화 (필요한 경우만)

### Testing Strategy

1. **Unit Tests**
   - TemplateEngine 렌더링 로직
   - KColorScheme 파서
   - 색상 변환 함수

2. **Integration Tests**
   - KDE 색상 스킴 적용 → kdeglobals 검증
   - 템플릿 적용 → 파일 생성 검증
   - 프로필 저장 → 로드 검증

3. **Manual Tests**
   - 실제 애플리케이션에서 테마 확인
   - 다양한 KDE/GTK 앱 테스트
   - Hyprland 재시작 후 설정 유지 확인

### Debugging Tools

- `qdbus6` - DBus 신호 모니터링
- `kreadconfig6` - kdeglobals 읽기
- `journalctl` - Plasma/KDE 로그
- `console.log()` - QML 디버깅

---

## 🚀 Usage Example

### 기본 워크플로우

1. **프로필 생성**
   ```
   ThemeEngine Widget 열기
   → "Import KDE Scheme" 또는 수동 색상 선택
   → 템플릿 활성화 (Hyprland, VSCode, Obsidian 등)
   → "Save As" 클릭
   ```

2. **프로필 적용**
   ```
   프로필 선택
   → "Apply to All" 클릭
   → 모든 도구에 색상 전파
   → 필요시 애플리케이션 재시작
   ```

3. **커스텀 템플릿 추가**
   ```qml
   // ~/.config/hute/templates/custom/my-app.json
   {
       "name": "My Custom App",
       "targetPath": "~/.config/myapp/colors.conf",
       "template": "background={{background}}\nforeground={{onBackground}}",
       "colorMappings": {
           "background": "background",
           "onBackground": "onBackground"
       }
   }
   ```

---

## 📚 Reference Materials

### KDE Resources
- [KDE Color Scheme Format](https://develop.kde.org/docs/plasma/theme/theme-colors/)
- [plasma-integration GitHub](https://github.com/KDE/plasma-integration)
- [KColorScheme Documentation](https://api.kde.org/frameworks/kconfigwidgets/html/classKColorScheme.html)

### Qt Resources
- [QML DBus](https://doc.qt.io/qt-6/qml-qtdbus-dbusinterface.html)
- [Qt6ct](https://github.com/trialuser02/qt6ct)
- [Kvantum](https://github.com/tsujan/Kvantum)

### Existing Implementations
- [kde-material-you-colors](https://github.com/luisbocanegra/kde-material-you-colors)
- [wallust](https://codeberg.org/explosion-mental/wallust) (참고용)

---

## ⚠️ Known Limitations

1. **Hyprland 재시작**: 일부 설정은 Hyprland 재시작 필요
2. **GTK2 앱**: 수동 테마 설정 필요
3. **Flatpak 앱**: 별도 설정 필요 (`flatpak override`)
4. **실시간 동기화**: 일부 앱은 재시작해야 테마 반영

---

## 🤝 Development Workflow

### Daily Routine
1. 작업 시작 전 TODO 확인 및 업데이트
2. 코드 작성 시 주석 필수 (특히 복잡한 로직)
3. 테스트 후 커밋
4. 불확실한 사항은 웹검색 또는 코드베이스 참조

### Commit Messages
```
feat: Add KColorScheme parser
fix: Template rendering with special characters
docs: Update CLAUDE.md with Phase 2 progress
refactor: Extract color conversion to utils
```

### Branch Strategy
- `claude/hyprland-theme-engine-01Md7zckmtbJHw11EMyAXUkd` - 메인 개발 브랜치

---

## 📞 Support & Community

- GitHub Issues: 버그 리포트 및 기능 요청
- Discord: 실시간 지원 (NibrasShell 서버 활용)

---

**Last Updated:** 2025-11-14
**Version:** 0.1.0-alpha
**Status:** In Development
