// engine/TemplateEngine.qml
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "root:/hute/templates/TemplateDefinition.js" as Templates

/**
 * @brief 템플릿 렌더링 및 적용 엔진
 *
 * 의미론적 색상 토큰을 다양한 설정 파일 형식으로 변환
 */
Singleton {
    id: root

    // ==========================================================
    // Properties
    // ==========================================================

    /// 템플릿 레지스트리
    property var templates: Templates.templateRegistry

    /// 커스텀 템플릿 경로
    readonly property string customTemplatesPath:
        StandardPaths.writableLocation(StandardPaths.ConfigLocation) +
        "/hute/templates/custom/"

    /// 스크립트 경로
    readonly property string scriptsPath:
        StandardPaths.writableLocation(StandardPaths.ConfigLocation) +
        "/quickshell/hute/scripts/"

    property bool isApplying: false

    signal templateApplied(string templateId, string targetPath)
    signal allTemplatesApplied()
    signal error(string message)

    // ==========================================================
    // Public API
    // ==========================================================

    /**
     * @brief 템플릿 렌더링
     * @param templateId 템플릿 ID
     * @param colorTokens 색상 토큰 객체
     * @param profileName 프로필 이름
     * @returns 렌더링된 문자열
     */
    function renderTemplate(templateId, colorTokens, profileName) {
        const template = templates[templateId]
        if (!template) {
            console.error(`Template not found: ${templateId}`)
            return null
        }

        if (!template.template) {
            console.warn(`Template '${templateId}' uses generator, skipping direct render`)
            return null
        }

        let output = template.template

        // 메타데이터 치환
        output = output.replace(/\{\{profileName\}\}/g, profileName)
        output = output.replace(/\{\{timestamp\}\}/g, new Date().toISOString())

        // 색상 토큰 치환
        for (const [placeholder, tokenName] of Object.entries(template.colorMappings)) {
            const colorValue = colorTokens[tokenName]

            // 특별 처리: _rgb 접미사 (R,G,B 형식 변환)
            if (placeholder.endsWith('_rgb')) {
                const rgbValue = hexToRgb(colorValue)
                const regex = new RegExp(`\\{\\{${placeholder}\\}\\}`, 'g')
                output = output.replace(regex, rgbValue)
            }
            // 특별 처리: _hex 접미사 (그대로 유지)
            else if (placeholder.endsWith('_hex')) {
                const regex = new RegExp(`\\{\\{${placeholder}\\}\\}`, 'g')
                output = output.replace(regex, colorValue || "#000000")
            }
            // 일반 색상
            else {
                const regex = new RegExp(`\\{\\{${placeholder}\\}\\}`, 'g')
                output = output.replace(regex, colorValue || "#000000")
            }
        }

        return output
    }

    /**
     * @brief 템플릿 적용 (파일 쓰기 또는 생성기 실행)
     * @param templateId 템플릿 ID
     * @param colorTokens 색상 토큰
     * @param profileName 프로필 이름
     */
    function applyTemplate(templateId, colorTokens, profileName) {
        const template = templates[templateId]
        if (!template) {
            console.error(`Template not found: ${templateId}`)
            error(`Template not found: ${templateId}`)
            return
        }

        console.log(`Applying template: ${template.name}`)

        let targetPath = template.targetPath

        // 경로 변수 치환
        targetPath = targetPath.replace(/\{\{profileName\}\}/g, profileName)
        targetPath = expandPath(targetPath)

        // Generator 또는 직접 렌더링
        if (template.generator) {
            const [type, scriptName] = template.generator.split(':')
            if (type === 'shell') {
                executeGenerator(scriptName, colorTokens, targetPath, profileName)
            }
        } else {
            const content = renderTemplate(templateId, colorTokens, profileName)
            if (content) {
                writeFile(targetPath, content)
                templateApplied(templateId, targetPath)
                console.log(`  Applied: ${targetPath}`)
            }
        }
    }

    /**
     * @brief 모든 활성화된 템플릿 일괄 적용
     * @param colorTokens 색상 토큰
     * @param profileName 프로필 이름
     * @param enabledTemplates 활성화된 템플릿 ID 배열 (선택)
     */
    function applyAllTemplates(colorTokens, profileName, enabledTemplates = null) {
        if (isApplying) {
            console.warn("Templates are already being applied...")
            return
        }

        isApplying = true
        console.log(`Applying all templates for profile: ${profileName}`)

        // 활성화된 템플릿 결정
        const templatesToApply = enabledTemplates || Templates.getEnabledTemplates()

        for (const templateId of templatesToApply) {
            applyTemplate(templateId, colorTokens, profileName)
        }

        isApplying = false
        allTemplatesApplied()
        console.log(`  All templates applied (${templatesToApply.length} total)`)
    }

    /**
     * @brief 커스텀 템플릿 추가
     * @param definition 템플릿 정의 객체
     * @returns 템플릿 ID
     */
    function addCustomTemplate(definition) {
        const templateId = `custom_${Date.now()}`
        templates[templateId] = definition
        saveCustomTemplate(templateId, definition)

        console.log(`Custom template added: ${templateId}`)
        return templateId
    }

    /**
     * @brief 커스텀 템플릿 저장
     */
    function saveCustomTemplate(templateId, definition) {
        const filePath = `${customTemplatesPath}${templateId}.json`
        const content = JSON.stringify(definition, null, 2)

        customTemplateWriter.path = filePath
        customTemplateWriter.setText(content)
    }

    /**
     * @brief 커스텀 템플릿 로드
     */
    function loadCustomTemplates() {
        // 커스텀 템플릿 디렉토리 스캔
        scanCustomTemplates.command = `find "${customTemplatesPath}" -name "*.json" -type f`
        scanCustomTemplates.running = true
    }

    // ==========================================================
    // Internal Functions
    // ==========================================================

    /**
     * @brief 경로 변수 확장 (~/ → 홈 디렉토리)
     */
    function expandPath(path) {
        return path.replace(/^~/, StandardPaths.writableLocation(StandardPaths.HomeLocation))
    }

    /**
     * @brief 파일 쓰기
     */
    function writeFile(path, content) {
        // 디렉토리 생성 확인
        const dirPath = path.substring(0, path.lastIndexOf('/'))
        ensureDirectory(dirPath)

        fileWriter.path = path
        fileWriter.setText(content)
    }

    /**
     * @brief 디렉토리 생성
     */
    function ensureDirectory(path) {
        mkdirProcess.command = `mkdir -p "${path}"`
        mkdirProcess.running = true
    }

    /**
     * @brief 쉘 스크립트 생성기 실행
     */
    function executeGenerator(scriptName, colorTokens, targetPath, profileName) {
        const scriptPath = `${scriptsPath}${scriptName}.sh`
        const tokensJson = JSON.stringify(colorTokens)

        // 토큰을 임시 파일로 저장
        const tempTokensPath = `/tmp/hute_tokens_${Date.now()}.json`
        tempTokensWriter.path = tempTokensPath
        tempTokensWriter.setText(tokensJson)

        // 스크립트 실행
        generatorProcess.scriptName = scriptName
        generatorProcess.outputPath = targetPath
        generatorProcess.command = [
            '/bin/bash',
            scriptPath,
            '--tokens-file', tempTokensPath,
            '--output', targetPath,
            '--profile', profileName
        ]
        generatorProcess.running = true
    }

    /**
     * @brief Hex 색상을 "R,G,B" 형식으로 변환
     */
    function hexToRgb(hexColor) {
        if (!hexColor || !hexColor.startsWith('#')) {
            return "0,0,0"
        }

        const r = parseInt(hexColor.slice(1, 3), 16)
        const g = parseInt(hexColor.slice(3, 5), 16)
        const b = parseInt(hexColor.slice(5, 7), 16)

        return `${r},${g},${b}`
    }

    // ==========================================================
    // File I/O Components
    // ==========================================================

    FileView {
        id: fileWriter
        watchChanges: false
    }

    FileView {
        id: customTemplateWriter
        watchChanges: false
    }

    FileView {
        id: tempTokensWriter
        watchChanges: false
    }

    // ==========================================================
    // Process Executors
    // ==========================================================

    Process {
        id: generatorProcess
        property string scriptName
        property string outputPath

        stdout: SplitParser {
            onRead: data => {
                if (data.trim()) {
                    console.log(`  [${generatorProcess.scriptName}]:`, data)
                }
            }
        }

        stderr: SplitParser {
            onRead: data => {
                if (data.trim()) {
                    console.error(`  [${generatorProcess.scriptName}] Error:`, data)
                    root.error(data)
                }
            }
        }

        onExited: {
            console.log(`  Generator finished: ${scriptName}`)
            root.templateApplied(scriptName, outputPath)
        }
    }

    Process {
        id: mkdirProcess
        stdout: SplitParser { onRead: data => {} }
        stderr: SplitParser { onRead: data => console.error("mkdir error:", data) }
    }

    Process {
        id: scanCustomTemplates

        stdout: StdioCollector {
            onStreamFinished: {
                const files = this.text.trim().split('\n').filter(f => f)
                console.log(`Found ${files.length} custom templates`)

                // 각 파일 로드
                for (const filePath of files) {
                    loadCustomTemplateFile(filePath)
                }
            }
        }
    }

    /**
     * @brief 커스텀 템플릿 파일 로드
     */
    function loadCustomTemplateFile(filePath) {
        customTemplateLoader.targetPath = filePath
        customTemplateLoader.path = filePath
    }

    FileView {
        id: customTemplateLoader
        property string targetPath
        watchChanges: false

        onLoaded: {
            try {
                const definition = JSON.parse(this.text())
                const templateId = targetPath.substring(targetPath.lastIndexOf('/') + 1).replace('.json', '')

                templates[templateId] = definition
                console.log(`  Loaded custom template: ${templateId}`)
            } catch (e) {
                console.error(`Failed to parse custom template: ${targetPath}`, e)
            }
        }
    }

    // ==========================================================
    // Initialization
    // ==========================================================

    Component.onCompleted: {
        console.log("TemplateEngine initialized")
        console.log(`  Built-in templates: ${Object.keys(templates).length}`)
        console.log(`  Scripts path: ${scriptsPath}`)
        console.log(`  Custom templates path: ${customTemplatesPath}`)

        // 커스텀 템플릿 로드
        loadCustomTemplates()
    }
}
