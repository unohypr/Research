// examples/QuickStart.qml
/**
 * @brief HUTE 빠른 시작 예제
 * @description 5분만에 테마 엔진 시작하기
 */

import QtQuick
import Quickshell

import "root:/hute/engine" as HuteEngine
import "root:/hute/kde" as HuteKDE

ShellRoot {
    id: root

    Component.onCompleted: {
        console.log("======================================")
        console.log("  HUTE Quick Start Example")
        console.log("======================================")

        // 예제 1: 간단한 프로필 생성 및 적용
        example1_CreateAndApply()

        // 예제 2: KDE 스킴에서 가져오기 (3초 후)
        Timer {
            interval: 3000
            running: true
            onTriggered: example2_ImportFromKDE()
        }
    }

    //================================================================
    // 예제 1: 커스텀 색상으로 프로필 생성
    //================================================================
    function example1_CreateAndApply() {
        console.log("\n[Example 1] Creating custom profile...")

        // Material You Purple 색상 정의
        const materialPurple = {
            // M3 Core
            primary: "#6750A4",
            onPrimary: "#FFFFFF",
            primaryContainer: "#EADDFF",
            onPrimaryContainer: "#21005D",

            secondary: "#625B71",
            onSecondary: "#FFFFFF",
            secondaryContainer: "#E8DEF8",
            onSecondaryContainer: "#1D192B",

            tertiary: "#7D5260",
            onTertiary: "#FFFFFF",
            tertiaryContainer: "#FFD8E4",
            onTertiaryContainer: "#31111D",

            error: "#B3261E",
            onError: "#FFFFFF",
            errorContainer: "#F9DEDC",
            onErrorContainer: "#410E0B",

            background: "#FFFBFE",
            onBackground: "#1C1B1F",

            surface: "#FFFBFE",
            onSurface: "#1C1B1F",
            surfaceVariant: "#E7E0EC",
            onSurfaceVariant: "#49454F",

            outline: "#79747E",
            outlineVariant: "#CAC4D0",

            shadow: "#000000",
            scrim: "#000000",

            inverseSurface: "#313033",
            onInverseSurface: "#F4EFF4",
            inversePrimary: "#D0BCFF",

            // Desktop Extended
            window: "#FFFBFE",
            windowText: "#1C1B1F",
            base: "#FFFBFE",
            baseText: "#1C1B1F",
            alternateBase: "#F5F5F5",
            tooltipBase: "#313033",
            tooltipText: "#F4EFF4",
            link: "#6750A4",
            linkVisited: "#7D5260",
            disabled: "#99000000",

            // Hyprland
            activeBorder: "rgba(103,80,164,1.0)",
            inactiveBorder: "rgba(121,116,126,0.5)",
            windowShadow: "rgba(0,0,0,0.6)",

            // State
            hoverOverlay: "#14000000",
            pressedOverlay: "#1F000000",
            focusOverlay: "#1F6750A4",
            primaryHover: "#7B5FB8",
            primaryPressed: "#5A4790"
        }

        // 활성화할 템플릿 선택
        const enabledTemplates = [
            "hyprland-colors",
            "kvantum",
            "qt6ct",
            "qt5ct",
            "gtk-colors"
        ]

        // 프로필 생성
        const profile = HuteEngine.ProfileManager.createProfile(
            "MaterialPurple",
            materialPurple,
            enabledTemplates
        )

        console.log("  Profile created:", profile.name)
        console.log("  Enabled templates:", profile.enabledTemplates.length)

        // 저장
        HuteEngine.ProfileManager.saveProfile(profile)

        // 적용
        HuteEngine.ProfileManager.applyProfile(profile)

        console.log("  ✓ Profile applied successfully!")
    }

    //================================================================
    // 예제 2: KDE 색상 스킴 가져오기
    //================================================================
    function example2_ImportFromKDE() {
        console.log("\n[Example 2] Importing from KDE color scheme...")

        // BreezeDark 파싱 (시스템에 있는 경우)
        const kdeSchemeFile = "/usr/share/color-schemes/BreezeDark.colors"

        HuteKDE.KColorSchemeManager.parseColorScheme(kdeSchemeFile)

        // 파싱 완료 후 (비동기이므로 시그널 대기)
        // 실제 사용 시에는 Connections 사용
    }

    //================================================================
    // KDE 스킴 파싱 완료 시그널 처리
    //================================================================
    Connections {
        target: HuteKDE.KColorSchemeManager

        function onSchemeCreated(schemeName) {
            console.log("  KDE scheme imported:", schemeName)

            // 현재 스킴을 프로필로 변환
            if (HuteKDE.KColorSchemeManager.currentScheme) {
                const profile = HuteEngine.ProfileManager.createProfile(
                    "FromBreezeDark",
                    HuteKDE.KColorSchemeManager.currentScheme.colorTokens,
                    ["hyprland-colors", "gtk-colors"]
                )

                HuteEngine.ProfileManager.saveProfile(profile)
                console.log("  ✓ Profile created from KDE scheme!")
            }
        }
    }

    //================================================================
    // 프로필 적용 완료 시그널 처리
    //================================================================
    Connections {
        target: HuteEngine.ProfileManager

        function onProfileApplied(profileName) {
            console.log(`\n✓ Theme applied: ${profileName}`)
            console.log("  Check your applications!")
            console.log("  - Hyprland borders should now match")
            console.log("  - Qt apps will use the new colors")
            console.log("  - GTK apps will update on restart")
        }
    }

    //================================================================
    // 템플릿 적용 진행상황 모니터링
    //================================================================
    Connections {
        target: HuteEngine.TemplateEngine

        function onTemplateApplied(templateId, targetPath) {
            console.log(`  → Applied: ${templateId} → ${targetPath}`)
        }

        function onAllTemplatesApplied() {
            console.log("  ✓ All templates applied!")
        }
    }

    //================================================================
    // 예제 3: 프로필 목록 확인 및 로드
    //================================================================
    Timer {
        interval: 6000
        running: true
        onTriggered: example3_ListProfiles()
    }

    function example3_ListProfiles() {
        console.log("\n[Example 3] Listing saved profiles...")

        const profiles = HuteEngine.ProfileManager.profileList
        console.log(`  Found ${profiles.length} profile(s):`)

        for (const profileName of profiles) {
            console.log(`    - ${profileName}`)
        }

        // 첫 번째 프로필 로드 (있는 경우)
        if (profiles.length > 0) {
            const targetProfile = profiles[0]
            console.log(`\n  Loading profile: ${targetProfile}`)
            HuteEngine.ProfileManager.loadProfile(targetProfile)
        }
    }

    Connections {
        target: HuteEngine.ProfileManager

        function onProfileLoaded(profileName) {
            console.log(`  ✓ Profile loaded: ${profileName}`)

            const profile = HuteEngine.ProfileManager.currentProfile
            console.log("    Metadata:")
            console.log(`      Version: ${profile.version}`)
            console.log(`      Created: ${profile.timestamp}`)
            console.log(`      Templates: ${profile.enabledTemplates.join(", ")}`)
        }
    }

    //================================================================
    // 팁 출력
    //================================================================
    Timer {
        interval: 9000
        running: true
        onTriggered: {
            console.log("\n======================================")
            console.log("  💡 Next Steps:")
            console.log("======================================")
            console.log("1. Check generated files:")
            console.log("   - ~/.config/hypr/colors.conf")
            console.log("   - ~/.config/gtk-3.0/colors.css")
            console.log("   - ~/.config/Kvantum/*/")
            console.log("")
            console.log("2. Customize templates:")
            console.log("   - Edit hute/templates/TemplateDefinition.js")
            console.log("   - Add custom templates to ~/.config/hute/templates/custom/")
            console.log("")
            console.log("3. Integrate with your dashboard:")
            console.log("   - See hute/README.md for widget examples")
            console.log("======================================")
        }
    }
}
