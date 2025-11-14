// engine/ProfileManager.qml
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "root:/hute/kde" as KDE
import "root:/hute/engine" as Engine

/**
 * @brief 테마 프로필 관리자
 *
 * 프로필 생성, 저장, 로드, 적용 기능
 */
Singleton {
    id: root

    // ==========================================================
    // Properties
    // ==========================================================

    readonly property string profilesPath:
        StandardPaths.writableLocation(StandardPaths.ConfigLocation) +
        "/hute/profiles/"

    property var currentProfile: null
    property var profileList: []

    signal profileSaved(string profileName)
    signal profileLoaded(string profileName)
    signal profileApplied(string profileName)
    signal profileDeleted(string profileName)
    signal profileListUpdated(var profiles)

    // ==========================================================
    // Public API
    // ==========================================================

    /**
     * @brief 새 프로필 생성
     * @param name 프로필 이름
     * @param colorTokens 색상 토큰 객체
     * @param enabledTemplates 활성화된 템플릿 ID 배열
     * @returns 프로필 객체
     */
    function createProfile(name, colorTokens, enabledTemplates) {
        const profile = {
            name: name,
            version: "1.0",
            timestamp: new Date().toISOString(),
            colorTokens: colorTokens,
            enabledTemplates: enabledTemplates || Engine.TemplateEngine.Templates.getEnabledTemplates(),
            metadata: {
                author: "HUTE",
                description: `Custom theme profile: ${name}`
            }
        }

        console.log(`Profile created: ${name}`)
        return profile
    }

    /**
     * @brief 프로필 저장
     * @param profile 프로필 객체
     */
    function saveProfile(profile) {
        console.log(`Saving profile: ${profile.name}`)

        // 타임스탬프 업데이트
        profile.timestamp = new Date().toISOString()

        // JSON 파일로 저장
        const filePath = `${profilesPath}${profile.name}.json`
        const content = JSON.stringify(profile, null, 2)

        profileWriter.path = filePath
        profileWriter.setText(content)

        // KDE Color Scheme 생성
        KDE.KColorSchemeManager.createColorScheme(profile)

        profileSaved(profile.name)
        loadProfileList()

        console.log(`  Profile saved: ${filePath}`)
    }

    /**
     * @brief 프로필 로드
     * @param profileName 프로필 이름
     */
    function loadProfile(profileName) {
        console.log(`Loading profile: ${profileName}`)

        const filePath = `${profilesPath}${profileName}.json`
        profileReader.targetName = profileName
        profileReader.path = filePath
        // onLoaded 트리거됨
    }

    /**
     * @brief 프로필 적용
     * @param profile 프로필 객체 (null이면 currentProfile 사용)
     */
    function applyProfile(profile = null) {
        const targetProfile = profile || currentProfile

        if (!targetProfile) {
            console.error("No profile to apply")
            return
        }

        console.log(`Applying profile: ${targetProfile.name}`)

        // 1. KDE 색상 스킴 적용
        KDE.KColorSchemeManager.applyColorScheme(targetProfile)

        // 2. 모든 템플릿 적용
        Engine.TemplateEngine.applyAllTemplates(
            targetProfile.colorTokens,
            targetProfile.name,
            targetProfile.enabledTemplates
        )

        currentProfile = targetProfile
        profileApplied(targetProfile.name)

        console.log(`  Profile applied successfully`)
    }

    /**
     * @brief 프로필 삭제
     * @param profileName 프로필 이름
     */
    function deleteProfile(profileName) {
        console.log(`Deleting profile: ${profileName}`)

        const filePath = `${profilesPath}${profileName}.json`
        deleteProcess.targetName = profileName
        deleteProcess.command = `rm -f "${filePath}"`
        deleteProcess.running = true
    }

    /**
     * @brief 프로필 목록 새로고침
     */
    function loadProfileList() {
        scanProcess.command = `find "${profilesPath}" -name "*.json" -type f`
        scanProcess.running = true
    }

    /**
     * @brief 프로필 내보내기 (파일 복사)
     * @param profileName 프로필 이름
     * @param destinationPath 대상 경로
     */
    function exportProfile(profileName, destinationPath) {
        const sourcePath = `${profilesPath}${profileName}.json`
        exportProcess.command = `cp "${sourcePath}" "${destinationPath}"`
        exportProcess.running = true

        console.log(`Exporting profile '${profileName}' to ${destinationPath}`)
    }

    /**
     * @brief 프로필 가져오기 (파일 복사)
     * @param sourcePath 소스 파일 경로
     */
    function importProfile(sourcePath) {
        // 파일명 추출
        const fileName = sourcePath.substring(sourcePath.lastIndexOf('/') + 1)
        const destinationPath = `${profilesPath}${fileName}`

        importProcess.command = `cp "${sourcePath}" "${destinationPath}"`
        importProcess.running = true

        console.log(`Importing profile from ${sourcePath}`)
    }

    // ==========================================================
    // File I/O Components
    // ==========================================================

    FileView {
        id: profileWriter
        watchChanges: false
    }

    FileView {
        id: profileReader
        property string targetName
        watchChanges: false

        onLoaded: {
            try {
                const profile = JSON.parse(this.text())
                root.currentProfile = profile
                profileLoaded(targetName)

                console.log(`  Profile loaded: ${targetName}`)
                console.log(`    Version: ${profile.version}`)
                console.log(`    Timestamp: ${profile.timestamp}`)
                console.log(`    Enabled templates: ${profile.enabledTemplates.length}`)
            } catch (e) {
                console.error(`Failed to parse profile: ${targetName}`, e)
            }
        }

        onLoadFailed: {
            console.error(`Failed to load profile: ${targetName}`)
        }
    }

    // ==========================================================
    // Process Executors
    // ==========================================================

    Process {
        id: scanProcess

        stdout: StdioCollector {
            onStreamFinished: {
                const files = this.text.trim().split('\n').filter(f => f)
                const profiles = files.map(f => {
                    const name = f.substring(f.lastIndexOf('/') + 1).replace('.json', '')
                    return name
                })

                root.profileList = profiles
                profileListUpdated(profiles)

                console.log(`  Found ${profiles.length} profiles`)
            }
        }

        stderr: SplitParser {
            onRead: data => console.error("Profile scan error:", data)
        }
    }

    Process {
        id: deleteProcess
        property string targetName

        onExited: {
            console.log(`  Profile deleted: ${targetName}`)
            profileDeleted(targetName)
            loadProfileList()
        }

        stderr: SplitParser {
            onRead: data => console.error("Delete error:", data)
        }
    }

    Process {
        id: exportProcess

        onExited: {
            console.log("  Profile exported successfully")
        }

        stderr: SplitParser {
            onRead: data => console.error("Export error:", data)
        }
    }

    Process {
        id: importProcess

        onExited: {
            console.log("  Profile imported successfully")
            loadProfileList()
        }

        stderr: SplitParser {
            onRead: data => console.error("Import error:", data)
        }
    }

    // ==========================================================
    // Initialization
    // ==========================================================

    Component.onCompleted: {
        console.log("ProfileManager initialized")
        console.log(`  Profiles path: ${profilesPath}`)

        // 디렉토리 생성
        mkdirProcess.command = `mkdir -p "${profilesPath}"`
        mkdirProcess.running = true

        // 프로필 목록 로드
        loadProfileList()
    }

    Process {
        id: mkdirProcess
        stdout: SplitParser { onRead: data => {} }
    }
}
