# HUTE - Hyprland Universal Theme Engine

**슬로건:** NibrasShell을 가볍게 압도하는 AUR-free 통합 테마 엔진

## 🎯 개요

HUTE는 Hyprland + QuickShell 환경을 위한 차세대 테마 엔진입니다. KDE KColorScheme을 "진실의 원천"으로 삼아 의미론적 색상 토큰을 **무한히 확장 가능한** 설정 파일로 전파합니다.

### 핵심 특징

- ✅ **Zero AUR Dependency** - Extra 저장소 패키지만 사용
- ✅ **Daemon-Free** - plasma-workspace, kwin, plasmashell 불필요
- ✅ **무한 확장 템플릿** - Hyprland, Qt, GTK, VSCode, Obsidian, 터미널 등
- ✅ **의미론적 색상** - Material Design 3 + KDE 호환
- ✅ **QuickShell 위젯** - 기존 대시보드에 간편 통합

---

## 📦 설치

### 의존성 (Extra 저장소)

```bash
# 핵심 도구 (필수)
sudo pacman -S kconfig qt6-declarative quickshell jq bc

# 색상 선택기 (선택)
sudo pacman -S kcolorchooser kdialog

# Qt/GTK 테마 백엔드 (선택)
sudo pacman -S kvantum qt5ct qt6ct gtk-engine-murrine
```

### 설치

```bash
# QuickShell 설정에 HUTE 복사
cp -r ./hute ~/.config/quickshell/

# 사용자 디렉토리 생성
mkdir -p ~/.config/hute/{profiles,templates/custom}

# 스크립트 실행 권한
chmod +x ~/.config/quickshell/hute/scripts/*.sh
```

---

## 🚀 빠른 시작

### 1. 프로필 생성 (QML)

```qml
import "root:/hute/engine" as HuteEngine

Item {
    Component.onCompleted: {
        // 색상 토큰 정의
        const myColors = {
            primary: "#6750A4",
            onPrimary: "#FFFFFF",
            secondary: "#625B71",
            background: "#FFFBFE",
            onBackground: "#1C1B1F",
            surface: "#FFFBFE",
            onSurface: "#1C1B1F",
            // ... 나머지 토큰
        }

        // 템플릿 선택
        const templates = [
            "hyprland-colors",
            "kvantum",
            "qt6ct",
            "gtk-colors"
        ]

        // 프로필 생성 및 저장
        const profile = HuteEngine.ProfileManager.createProfile(
            "MyAwesomeTheme",
            myColors,
            templates
        )

        HuteEngine.ProfileManager.saveProfile(profile)

        // 즉시 적용
        HuteEngine.ProfileManager.applyProfile(profile)
    }
}
```

### 2. KDE 색상 스킴에서 가져오기

```qml
import "root:/hute/kde" as HuteKDE

Item {
    Component.onCompleted: {
        // 기존 KDE .colors 파일 파싱
        HuteKDE.KColorSchemeManager.parseColorScheme(
            "/usr/share/color-schemes/BreezeDark.colors"
        )

        // 파싱된 토큰은 currentScheme에 저장됨
        const profile = HuteEngine.ProfileManager.createProfile(
            "FromKDE",
            HuteKDE.KColorSchemeManager.currentScheme.colorTokens,
            ["hyprland-colors", "gtk-colors"]
        )

        HuteEngine.ProfileManager.applyProfile(profile)
    }
}
```

### 3. 프로필 로드 및 적용

```qml
Item {
    Component.onCompleted: {
        // 프로필 목록 확인
        console.log(HuteEngine.ProfileManager.profileList)

        // 프로필 로드
        HuteEngine.ProfileManager.loadProfile("MyAwesomeTheme")
    }

    Connections {
        target: HuteEngine.ProfileManager

        function onProfileLoaded(name) {
            console.log("Profile loaded:", name)

            // 자동 적용
            HuteEngine.ProfileManager.applyProfile()
        }
    }
}
```

---

## 🎨 색상 토큰 시스템

HUTE는 Material Design 3와 KDE KColorScheme 호환 토큰을 제공합니다.

### 필수 토큰

```javascript
{
  // M3 Core
  primary: "#6750A4",           // 주요 브랜드 색상
  onPrimary: "#FFFFFF",         // primary 위 텍스트
  secondary: "#625B71",         // 보조 색상
  background: "#FFFBFE",        // 메인 배경
  onBackground: "#1C1B1F",      // background 위 텍스트
  surface: "#FFFBFE",           // 카드/시트 배경
  onSurface: "#1C1B1F",         // surface 위 텍스트

  // Desktop Extended
  surfaceVariant: "#E7E0EC",    // 버튼 등
  outline: "#79747E",           // 테두리
  error: "#B3261E",             // 오류 상태

  // Hyprland Specific
  activeBorder: "rgba(103,80,164,1.0)",
  inactiveBorder: "rgba(121,116,126,0.5)"
}
```

전체 토큰 목록은 `engine/SemanticColorTokens.qml` 참조.

---

## 📄 템플릿 시스템

### 내장 템플릿

| 템플릿 ID | 대상 | 설명 |
|-----------|------|------|
| `hyprland-colors` | `~/.config/hypr/colors.conf` | Hyprland 색상 변수 |
| `kvantum` | `~/.config/Kvantum/*/` | Qt SVG 테마 |
| `qt6ct` | `~/.config/qt6ct/colors/` | Qt6 색상 스킴 |
| `qt5ct` | `~/.config/qt5ct/colors/` | Qt5 색상 스킴 |
| `gtk-colors` | `~/.config/gtk-3.0/colors.css` | GTK 3/4 색상 |
| `vscode-colors` | `~/.config/Code/User/settings.json` | VSCode 테마 |
| `obsidian-snippet` | `~/.config/obsidian/snippets/` | Obsidian CSS |
| `kitty-colors` | `~/.config/kitty/theme.conf` | Kitty 터미널 |
| `alacritty-colors` | `~/.config/alacritty/colors.yml` | Alacritty 터미널 |
| `waybar-colors` | `~/.config/waybar/colors.css` | Waybar 상태바 |

### 커스텀 템플릿 추가

```javascript
// ~/.config/hute/templates/custom/my-app.json
{
  "name": "My Custom App",
  "description": "Custom color template",
  "targetPath": "~/.config/myapp/colors.conf",
  "enabled": true,
  "template": "foreground={{onBackground}}\nbackground={{background}}",
  "colorMappings": {
    "onBackground": "onBackground",
    "background": "background"
  }
}
```

템플릿 추가 후 QuickShell 재시작하면 자동 로드됩니다.

---

## 🔧 아키텍처

```
SemanticColorTokens (진실의 원천)
        ↓
KColorSchemeManager (KDE 통합)
        ↓
TemplateEngine (템플릿 렌더링)
        ↓
ProfileManager (프로필 관리)
        ↓
다양한 설정 파일들
```

### 핵심 컴포넌트

- **SemanticColorTokens.qml**: 의미론적 색상 토큰 레지스트리
- **KColorSchemeManager.qml**: KDE .colors 파일 읽기/쓰기 (kwriteconfig6 사용)
- **TemplateEngine.qml**: 템플릿 렌더링 및 파일 생성
- **ProfileManager.qml**: 프로필 CRUD 및 적용
- **INIParser.js**: INI 파일 파싱/생성 유틸리티

---

## 📚 사용 예제

### 예제 1: Catppuccin 스타일 프로필

```qml
const catppuccinMocha = {
    primary: "#cba6f7",       // Mauve
    onPrimary: "#1e1e2e",     // Base
    secondary: "#f38ba8",     // Red
    background: "#1e1e2e",    // Base
    onBackground: "#cdd6f4",  // Text
    surface: "#181825",       // Mantle
    onSurface: "#cdd6f4",
    surfaceVariant: "#313244", // Surface0
    outline: "#6c7086",       // Overlay0
    error: "#f38ba8",         // Red
    tertiary: "#94e2d5"       // Teal
}

const profile = HuteEngine.ProfileManager.createProfile(
    "CatppuccinMocha",
    catppuccinMocha,
    HuteEngine.TemplateEngine.Templates.getEnabledTemplates()
)

HuteEngine.ProfileManager.saveProfile(profile)
HuteEngine.ProfileManager.applyProfile(profile)
```

### 예제 2: 기존 NibrasShell 테마 마이그레이션

```qml
// NibrasShell 테마에서 색상 추출
const nibrasColors = {
    primary: ThemeManager.selectedTheme.colors.primary,
    onPrimary: ThemeManager.selectedTheme.colors.onPrimary,
    secondary: ThemeManager.selectedTheme.colors.secondary,
    background: ThemeManager.selectedTheme.colors.topbarColor,
    onBackground: ThemeManager.selectedTheme.colors.topbarFgColor,
    // ... 매핑 계속
}

// HUTE 프로필로 변환
const huteProfile = HuteEngine.ProfileManager.createProfile(
    "MigratedTheme",
    nibrasColors,
    ["hyprland-colors", "kvantum", "gtk-colors"]
)

HuteEngine.ProfileManager.applyProfile(huteProfile)
```

---

## 🛠️ QuickShell 위젯 통합

간단한 색상 선택 위젯 예제:

```qml
import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami

import "root:/hute/engine" as HuteEngine

Column {
    spacing: 8

    // 프로필 선택
    ComboBox {
        id: profileSelector
        model: HuteEngine.ProfileManager.profileList
        onCurrentTextChanged: {
            HuteEngine.ProfileManager.loadProfile(currentText)
        }
    }

    // 적용 버튼
    Button {
        text: "Apply Theme"
        onClicked: {
            HuteEngine.ProfileManager.applyProfile()
        }
    }

    // 색상 미리보기
    Rectangle {
        width: 200
        height: 100
        color: HuteEngine.ProfileManager.currentProfile?.colorTokens.background || "#FFF"

        Text {
            anchors.centerIn: parent
            text: "Preview"
            color: HuteEngine.ProfileManager.currentProfile?.colorTokens.onBackground || "#000"
        }
    }
}
```

---

## 📖 고급 사용법

### 쉘 스크립트 생성기 커스터마이징

`scripts/` 디렉토리의 스크립트를 수정하여 더 복잡한 설정 파일을 생성할 수 있습니다.

```bash
#!/bin/bash
# scripts/generateMyAppConfig.sh

TOKENS_FILE=$1
OUTPUT_FILE=$2

# jq로 색상 추출
PRIMARY=$(jq -r '.primary' "$TOKENS_FILE")
BACKGROUND=$(jq -r '.background' "$TOKENS_FILE")

# 복잡한 로직...

cat > "$OUTPUT_FILE" << EOF
[MyApp]
theme_primary=$PRIMARY
theme_bg=$BACKGROUND
EOF
```

템플릿 정의:
```javascript
{
  "my-app": {
    "name": "My App",
    "targetPath": "~/.config/myapp/config.conf",
    "generator": "shell:generateMyAppConfig"
  }
}
```

---

## 🐛 트러블슈팅

### 색상이 즉시 반영되지 않음

일부 애플리케이션은 재시작이 필요합니다:

```bash
# Qt 앱 재시작
killall -HUP <qt-app>

# Hyprland 설정 리로드
hyprctl reload
```

### kdeglobals 수정이 작동하지 않음

kwriteconfig6가 설치되어 있는지 확인:

```bash
which kwriteconfig6
# /usr/bin/kwriteconfig6
```

### 템플릿이 적용되지 않음

스크립트 실행 권한 확인:

```bash
chmod +x ~/.config/quickshell/hute/scripts/*.sh
```

---

## 🤝 기여

HUTE는 확장 가능한 아키텍처로 설계되었습니다. 새로운 템플릿을 추가하려면:

1. `templates/TemplateDefinition.js`에 템플릿 정의 추가
2. 필요시 `scripts/` 디렉토리에 생성기 스크립트 작성
3. Pull Request 제출

---

## 📜 라이선스

MIT License

---

## 🙏 크레딧

- **NibrasShell**: 인스피레이션 및 참고 구현
- **kde-material-you-colors**: Material You 색상 추출 아이디어
- **QuickShell**: 강력한 QML 쉘 프레임워크

---

**Made with ❤️ for Hyprland users who demand perfection**
