import AppKit
import ApplicationServices
import Carbon
import Foundation

private enum Modifier: String, Codable, CaseIterable {
    case control
    case option
    case command
    case shift

    var displayName: String {
        switch self {
        case .control: return "Control"
        case .option: return "Option"
        case .command: return "Command"
        case .shift: return "Shift"
        }
    }

    var symbol: String {
        switch self {
        case .control: return "⌃"
        case .option: return "⌥"
        case .command: return "⌘"
        case .shift: return "⇧"
        }
    }

    var carbonFlag: UInt32 {
        switch self {
        case .control: return UInt32(controlKey)
        case .option: return UInt32(optionKey)
        case .command: return UInt32(cmdKey)
        case .shift: return UInt32(shiftKey)
        }
    }

    var cgFlag: CGEventFlags {
        switch self {
        case .control: return .maskControl
        case .option: return .maskAlternate
        case .command: return .maskCommand
        case .shift: return .maskShift
        }
    }

    var keyCode: CGKeyCode {
        switch self {
        case .control: return 0x3b
        case .option: return 0x3a
        case .command: return 0x37
        case .shift: return 0x38
        }
    }
}

private struct Shortcut: Codable, Equatable {
    var modifiers: [Modifier]
    var keyCode: UInt16?

    var displayName: String {
        let orderedModifiers = Modifier.allCases.filter { modifiers.contains($0) }
        let modifierText = orderedModifiers.map(\.symbol).joined()
        let keyText = keyCode.flatMap { KeyCatalog.name(for: $0) } ?? ""

        if modifierText.isEmpty && keyText.isEmpty {
            return "未设置"
        }

        return modifierText + keyText
    }

    var carbonModifiers: UInt32 {
        modifiers.reduce(UInt32(0)) { result, modifier in
            result | modifier.carbonFlag
        }
    }

    var eventFlags: CGEventFlags {
        modifiers.reduce(CGEventFlags()) { result, modifier in
            result.union(modifier.cgFlag)
        }
    }
}

private struct BridgeConfig: Codable, Equatable {
    var trigger: Shortcut
    var output: Shortcut
    var repeatCount: Int
    var holdMilliseconds: Int
    var gapMilliseconds: Int

    static let defaultValue = BridgeConfig(
        trigger: Shortcut(modifiers: [.command], keyCode: UInt16(kVK_ANSI_O)),
        output: Shortcut(modifiers: [.control], keyCode: nil),
        repeatCount: 2,
        holdMilliseconds: 50,
        gapMilliseconds: 10
    )
}

private enum KeyCatalog {
    struct Option {
        let name: String
        let keyCode: UInt16?
    }

    static let options: [Option] = [
        Option(name: "无，仅修饰键", keyCode: nil),
        Option(name: "A", keyCode: UInt16(kVK_ANSI_A)),
        Option(name: "B", keyCode: UInt16(kVK_ANSI_B)),
        Option(name: "C", keyCode: UInt16(kVK_ANSI_C)),
        Option(name: "D", keyCode: UInt16(kVK_ANSI_D)),
        Option(name: "E", keyCode: UInt16(kVK_ANSI_E)),
        Option(name: "F", keyCode: UInt16(kVK_ANSI_F)),
        Option(name: "G", keyCode: UInt16(kVK_ANSI_G)),
        Option(name: "H", keyCode: UInt16(kVK_ANSI_H)),
        Option(name: "I", keyCode: UInt16(kVK_ANSI_I)),
        Option(name: "J", keyCode: UInt16(kVK_ANSI_J)),
        Option(name: "K", keyCode: UInt16(kVK_ANSI_K)),
        Option(name: "L", keyCode: UInt16(kVK_ANSI_L)),
        Option(name: "M", keyCode: UInt16(kVK_ANSI_M)),
        Option(name: "N", keyCode: UInt16(kVK_ANSI_N)),
        Option(name: "O", keyCode: UInt16(kVK_ANSI_O)),
        Option(name: "P", keyCode: UInt16(kVK_ANSI_P)),
        Option(name: "Q", keyCode: UInt16(kVK_ANSI_Q)),
        Option(name: "R", keyCode: UInt16(kVK_ANSI_R)),
        Option(name: "S", keyCode: UInt16(kVK_ANSI_S)),
        Option(name: "T", keyCode: UInt16(kVK_ANSI_T)),
        Option(name: "U", keyCode: UInt16(kVK_ANSI_U)),
        Option(name: "V", keyCode: UInt16(kVK_ANSI_V)),
        Option(name: "W", keyCode: UInt16(kVK_ANSI_W)),
        Option(name: "X", keyCode: UInt16(kVK_ANSI_X)),
        Option(name: "Y", keyCode: UInt16(kVK_ANSI_Y)),
        Option(name: "Z", keyCode: UInt16(kVK_ANSI_Z)),
        Option(name: "0", keyCode: UInt16(kVK_ANSI_0)),
        Option(name: "1", keyCode: UInt16(kVK_ANSI_1)),
        Option(name: "2", keyCode: UInt16(kVK_ANSI_2)),
        Option(name: "3", keyCode: UInt16(kVK_ANSI_3)),
        Option(name: "4", keyCode: UInt16(kVK_ANSI_4)),
        Option(name: "5", keyCode: UInt16(kVK_ANSI_5)),
        Option(name: "6", keyCode: UInt16(kVK_ANSI_6)),
        Option(name: "7", keyCode: UInt16(kVK_ANSI_7)),
        Option(name: "8", keyCode: UInt16(kVK_ANSI_8)),
        Option(name: "9", keyCode: UInt16(kVK_ANSI_9)),
        Option(name: "Space", keyCode: UInt16(kVK_Space)),
        Option(name: "Return", keyCode: UInt16(kVK_Return)),
        Option(name: "Tab", keyCode: UInt16(kVK_Tab)),
        Option(name: "Escape", keyCode: UInt16(kVK_Escape)),
        Option(name: "F1", keyCode: UInt16(kVK_F1)),
        Option(name: "F2", keyCode: UInt16(kVK_F2)),
        Option(name: "F3", keyCode: UInt16(kVK_F3)),
        Option(name: "F4", keyCode: UInt16(kVK_F4)),
        Option(name: "F5", keyCode: UInt16(kVK_F5)),
        Option(name: "F6", keyCode: UInt16(kVK_F6)),
        Option(name: "F7", keyCode: UInt16(kVK_F7)),
        Option(name: "F8", keyCode: UInt16(kVK_F8)),
        Option(name: "F9", keyCode: UInt16(kVK_F9)),
        Option(name: "F10", keyCode: UInt16(kVK_F10)),
        Option(name: "F11", keyCode: UInt16(kVK_F11)),
        Option(name: "F12", keyCode: UInt16(kVK_F12)),
        Option(name: "F13", keyCode: UInt16(kVK_F13)),
        Option(name: "F14", keyCode: UInt16(kVK_F14)),
        Option(name: "F15", keyCode: UInt16(kVK_F15)),
        Option(name: "F16", keyCode: UInt16(kVK_F16)),
        Option(name: "F17", keyCode: UInt16(kVK_F17)),
        Option(name: "F18", keyCode: UInt16(kVK_F18)),
        Option(name: "F19", keyCode: UInt16(kVK_F19)),
        Option(name: "F20", keyCode: UInt16(kVK_F20))
    ]

    static func name(for keyCode: UInt16) -> String? {
        options.first { $0.keyCode == keyCode }?.name
    }

    static func index(for keyCode: UInt16?) -> Int {
        options.firstIndex { $0.keyCode == keyCode } ?? 0
    }
}

private final class ConfigStore: @unchecked Sendable {
    static let shared = ConfigStore()

    private let key = "bridgeConfig"

    func load() -> BridgeConfig {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let config = try? JSONDecoder().decode(BridgeConfig.self, from: data)
        else {
            return .defaultValue
        }

        return config
    }

    func save(_ config: BridgeConfig) {
        if let data = try? JSONEncoder().encode(config) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

private final class Logger: @unchecked Sendable {
    static let shared = Logger()

    private let logURL: URL

    private init() {
        logURL = FileManager.default
            .homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Logs/DoubaoHotkeyBridge/bridge.log")
    }

    func write(_ message: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let line = "[\(timestamp)] \(message)\n"

        fputs(line, stderr)

        do {
            try FileManager.default.createDirectory(
                at: logURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )

            if FileManager.default.fileExists(atPath: logURL.path) {
                let handle = try FileHandle(forWritingTo: logURL)
                try handle.seekToEnd()
                if let data = line.data(using: .utf8) {
                    try handle.write(contentsOf: data)
                }
                try handle.close()
            } else {
                try line.write(to: logURL, atomically: true, encoding: .utf8)
            }
        } catch {
            fputs("Failed to write log: \(error)\n", stderr)
        }
    }
}

private final class ShortcutPoster {
    func post(_ shortcut: Shortcut, repeatCount: Int, holdMilliseconds: Int, gapMilliseconds: Int) {
        let repeats = max(1, min(repeatCount, 10))
        let hold = useconds_t(max(10, holdMilliseconds) * 1_000)
        let gap = useconds_t(max(10, gapMilliseconds) * 1_000)

        for index in 0..<repeats {
            tap(shortcut, hold: hold)

            if index < repeats - 1 {
                usleep(gap)
            }
        }
    }

    private func tap(_ shortcut: Shortcut, hold: useconds_t) {
        let orderedModifiers = Modifier.allCases.filter { shortcut.modifiers.contains($0) }
        var activeFlags = CGEventFlags()

        for modifier in orderedModifiers {
            activeFlags.insert(modifier.cgFlag)
            postModifier(modifier, keyDown: true, flags: activeFlags)
        }

        if let keyCode = shortcut.keyCode {
            postKey(CGKeyCode(keyCode), keyDown: true, flags: activeFlags)
            usleep(hold)
            postKey(CGKeyCode(keyCode), keyDown: false, flags: activeFlags)
        } else {
            usleep(hold)
        }

        for modifier in orderedModifiers.reversed() {
            activeFlags.remove(modifier.cgFlag)
            postModifier(modifier, keyDown: false, flags: activeFlags)
        }
    }

    private func postModifier(_ modifier: Modifier, keyDown: Bool, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        let event = CGEvent(keyboardEventSource: source, virtualKey: modifier.keyCode, keyDown: keyDown)
        event?.type = .flagsChanged
        event?.flags = flags
        event?.post(tap: .cghidEventTap)
    }

    private func postKey(_ keyCode: CGKeyCode, keyDown: Bool, flags: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)
        let event = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: keyDown)
        event?.flags = flags
        event?.post(tap: .cghidEventTap)
    }
}

private final class HotkeyController {
    private var eventHandler: EventHandlerRef?
    private var hotkeyRef: EventHotKeyRef?
    private var config = BridgeConfig.defaultValue
    private var lastFireAt: TimeInterval = 0
    private var pendingOutput: DispatchWorkItem?
    private let poster = ShortcutPoster()

    init() {
        installEventHandler()
    }

    deinit {
        stop()
    }

    func apply(_ config: BridgeConfig) {
        self.config = config
        stop()
        registerHotkey()
    }

    func testOutput() {
        Logger.shared.write("Manual test output: \(config.output.displayName), repeat \(config.repeatCount)")
        poster.post(
            config.output,
            repeatCount: config.repeatCount,
            holdMilliseconds: config.holdMilliseconds,
            gapMilliseconds: config.gapMilliseconds
        )
    }

    func stop() {
        if let hotkeyRef {
            UnregisterEventHotKey(hotkeyRef)
        }

        hotkeyRef = nil
    }

    private func installEventHandler() {
        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let callback: EventHandlerUPP = { _, _, userData in
            guard let userData else { return noErr }

            let controller = Unmanaged<HotkeyController>
                .fromOpaque(userData)
                .takeUnretainedValue()

            controller.handleHotkey()
            return noErr
        }

        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            &eventSpec,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )

        if status != noErr {
            Logger.shared.write("Failed to install hotkey handler. OSStatus: \(status)")
        }
    }

    private func registerHotkey() {
        guard let keyCode = config.trigger.keyCode else {
            Logger.shared.write("Trigger shortcut needs a normal key, not modifiers only.")
            return
        }

        let hotkeyID = EventHotKeyID(signature: fourCharCode("DBHK"), id: 1)
        let status = RegisterEventHotKey(
            UInt32(keyCode),
            config.trigger.carbonModifiers,
            hotkeyID,
            GetApplicationEventTarget(),
            0,
            &hotkeyRef
        )

        if status == noErr {
            Logger.shared.write("Registered trigger: \(config.trigger.displayName)")
        } else {
            Logger.shared.write("Failed to register trigger \(config.trigger.displayName). OSStatus: \(status)")
        }
    }

    private func handleHotkey() {
        let now = Date().timeIntervalSince1970
        guard now - lastFireAt >= 0.25 else { return }
        lastFireAt = now

        Logger.shared.write("Trigger fired: \(config.trigger.displayName). Output: \(config.output.displayName) x\(config.repeatCount)")
        scheduleOutputAfterTriggerRelease(config)
    }

    private func scheduleOutputAfterTriggerRelease(_ snapshot: BridgeConfig) {
        pendingOutput?.cancel()
        waitForTriggerRelease(snapshot, attempt: 0)
    }

    private func waitForTriggerRelease(_ snapshot: BridgeConfig, attempt: Int) {
        let shouldWait = isShortcutStillPressed(snapshot.trigger) && attempt < 100

        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }

            if shouldWait {
                self.waitForTriggerRelease(snapshot, attempt: attempt + 1)
                return
            }

            self.poster.post(
                snapshot.output,
                repeatCount: snapshot.repeatCount,
                holdMilliseconds: snapshot.holdMilliseconds,
                gapMilliseconds: snapshot.gapMilliseconds
            )
        }

        pendingOutput = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + (shouldWait ? 0.03 : 0.08), execute: workItem)
    }

    private func isShortcutStillPressed(_ shortcut: Shortcut) -> Bool {
        if let keyCode = shortcut.keyCode,
           CGEventSource.keyState(.hidSystemState, key: CGKeyCode(keyCode)) {
            return true
        }

        return shortcut.modifiers.contains { modifier in
            CGEventSource.keyState(.hidSystemState, key: modifier.keyCode)
        }
    }

    private func postCurrentOutput() {
        poster.post(
            config.output,
            repeatCount: config.repeatCount,
            holdMilliseconds: config.holdMilliseconds,
            gapMilliseconds: config.gapMilliseconds
        )
    }
}

private final class ShortcutEditorView: NSView {
    var shortcut: Shortcut {
        get {
            let modifiers = zip(modifierButtons, Modifier.allCases)
                .filter { button, _ in button.state == .on }
                .map { _, modifier in modifier }

            let selectedIndex = keyPopup.indexOfSelectedItem
            let keyCode = KeyCatalog.options.indices.contains(selectedIndex)
                ? KeyCatalog.options[selectedIndex].keyCode
                : nil

            return Shortcut(modifiers: modifiers, keyCode: keyCode)
        }
        set {
            for (button, modifier) in zip(modifierButtons, Modifier.allCases) {
                button.state = newValue.modifiers.contains(modifier) ? .on : .off
            }

            keyPopup.selectItem(at: KeyCatalog.index(for: newValue.keyCode))
        }
    }

    private let modifierButtons: [NSButton]
    private let keyPopup = NSPopUpButton()

    override init(frame frameRect: NSRect) {
        modifierButtons = Modifier.allCases.map { modifier in
            let button = NSButton(checkboxWithTitle: "\(modifier.symbol) \(modifier.displayName)", target: nil, action: nil)
            button.translatesAutoresizingMaskIntoConstraints = false
            return button
        }

        super.init(frame: frameRect)
        build()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func build() {
        keyPopup.translatesAutoresizingMaskIntoConstraints = false
        keyPopup.addItems(withTitles: KeyCatalog.options.map(\.name))

        let stack = NSStackView(views: modifierButtons + [keyPopup])
        stack.orientation = .horizontal
        stack.spacing = 10
        stack.alignment = .centerY
        stack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            keyPopup.widthAnchor.constraint(equalToConstant: 150)
        ])
    }
}

private final class SettingsWindowController: NSWindowController {
    var onSave: ((BridgeConfig) -> Void)?
    var onTest: (() -> Void)?

    private let triggerEditor = ShortcutEditorView()
    private let outputEditor = ShortcutEditorView()
    private let repeatStepper = NSStepper()
    private let repeatField = NSTextField()
    private let holdField = NSTextField()
    private let gapField = NSTextField()
    private let permissionLabel = NSTextField(labelWithString: "")

    convenience init(config: BridgeConfig) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 840, height: 560),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Doubao Hotkey Bridge 设置"
        window.minSize = NSSize(width: 760, height: 520)
        window.center()

        self.init(window: window)
        build(config: config)
    }

    override init(window: NSWindow?) {
        super.init(window: window)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(config: BridgeConfig) {
        triggerEditor.shortcut = config.trigger
        outputEditor.shortcut = config.output
        repeatField.integerValue = config.repeatCount
        repeatStepper.integerValue = config.repeatCount
        holdField.integerValue = config.holdMilliseconds
        gapField.integerValue = config.gapMilliseconds
        refreshPermissionStatus()
    }

    private func build(config: BridgeConfig) {
        guard let contentView = window?.contentView else { return }

        let title = NSTextField(labelWithString: "快捷键桥接设置")
        title.font = .systemFont(ofSize: 28, weight: .semibold)
        title.alignment = .center

        let subtitle = NSTextField(labelWithString: "Logi Options+ 发送触发快捷键，本应用收到后输出目标快捷键。")
        subtitle.textColor = .secondaryLabelColor
        subtitle.alignment = .center

        repeatField.isEditable = false
        repeatField.alignment = .center
        repeatField.integerValue = config.repeatCount

        repeatStepper.minValue = 1
        repeatStepper.maxValue = 10
        repeatStepper.integerValue = config.repeatCount
        repeatStepper.target = self
        repeatStepper.action = #selector(repeatStepperChanged)

        holdField.integerValue = config.holdMilliseconds
        gapField.integerValue = config.gapMilliseconds

        let saveButton = NSButton(title: "保存并重启监听", target: self, action: #selector(saveClicked))
        saveButton.bezelStyle = .rounded
        saveButton.keyEquivalent = "\r"

        let testButton = NSButton(title: "测试输出", target: self, action: #selector(testClicked))
        testButton.bezelStyle = .rounded

        let permissionButton = NSButton(title: "打开辅助功能权限", target: self, action: #selector(openAccessibilitySettings))
        permissionButton.bezelStyle = .rounded

        let timingRow = horizontal([
            labeledInline("输出次数", horizontal([repeatField, repeatStepper])),
            labeledInline("按下时长 ms", holdField),
            labeledInline("间隔 ms", gapField)
        ])
        timingRow.spacing = 24

        let form = NSStackView(views: [
            formRow(
                "触发快捷键",
                triggerEditor,
                help: "在 Logi Options+ 里设置同一个组合键。默认使用 ⌘O。"
            ),
            formRow(
                "输出快捷键",
                outputEditor,
                help: "豆包设置为左 Ctrl 时，这里选择 Control，并把按键设为“无，仅修饰键”。"
            ),
            formRow("输出参数", timingRow, help: "免按模式通常使用输出次数 2；默认按下时长 50ms、间隔 10ms。"),
            formRow("权限状态", permissionLabel, help: "需要辅助功能权限才能发送键盘事件。")
        ])
        form.orientation = .vertical
        form.spacing = 18
        form.translatesAutoresizingMaskIntoConstraints = false

        let buttons = horizontal([permissionButton, testButton, saveButton])
        buttons.alignment = .trailing

        let root = NSStackView(views: [title, subtitle, form, buttons])
        root.orientation = .vertical
        root.spacing = 18
        root.edgeInsets = NSEdgeInsets(top: 24, left: 26, bottom: 24, right: 26)
        root.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(root)

        NSLayoutConstraint.activate([
            root.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            root.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            root.topAnchor.constraint(equalTo: contentView.topAnchor),
            root.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            form.widthAnchor.constraint(equalToConstant: 760),
            triggerEditor.widthAnchor.constraint(equalToConstant: 600),
            outputEditor.widthAnchor.constraint(equalToConstant: 600),
            repeatField.widthAnchor.constraint(equalToConstant: 48),
            holdField.widthAnchor.constraint(equalToConstant: 90),
            gapField.widthAnchor.constraint(equalToConstant: 90)
        ])

        update(config: config)
    }

    private func label(_ text: String) -> NSTextField {
        let field = NSTextField(labelWithString: text)
        field.font = .systemFont(ofSize: 13, weight: .medium)
        return field
    }

    private func hint(_ text: String) -> NSTextField {
        let field = NSTextField(labelWithString: text)
        field.textColor = .secondaryLabelColor
        field.font = .systemFont(ofSize: 12)
        return field
    }

    private func formRow(_ title: String, _ control: NSView, help: String) -> NSStackView {
        let titleLabel = label(title)
        titleLabel.alignment = .right
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let helpLabel = hint(help)
        helpLabel.lineBreakMode = .byWordWrapping
        helpLabel.maximumNumberOfLines = 2
        helpLabel.translatesAutoresizingMaskIntoConstraints = false

        let content = NSStackView(views: [control, helpLabel])
        content.orientation = .vertical
        content.spacing = 6
        content.alignment = .leading
        content.translatesAutoresizingMaskIntoConstraints = false

        let row = NSStackView(views: [titleLabel, content])
        row.orientation = .horizontal
        row.spacing = 18
        row.alignment = .top
        row.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            titleLabel.widthAnchor.constraint(equalToConstant: 120),
            helpLabel.widthAnchor.constraint(equalToConstant: 600)
        ])

        return row
    }

    private func labeledInline(_ title: String, _ control: NSView) -> NSStackView {
        let titleLabel = hint(title)
        let stack = NSStackView(views: [titleLabel, control])
        stack.orientation = .horizontal
        stack.spacing = 8
        stack.alignment = .centerY
        return stack
    }

    private func horizontal(_ views: [NSView]) -> NSStackView {
        let stack = NSStackView(views: views)
        stack.orientation = .horizontal
        stack.spacing = 10
        stack.alignment = .centerY
        return stack
    }

    private func currentConfig() -> BridgeConfig {
        BridgeConfig(
            trigger: triggerEditor.shortcut,
            output: outputEditor.shortcut,
            repeatCount: max(1, repeatField.integerValue),
            holdMilliseconds: max(10, holdField.integerValue),
            gapMilliseconds: max(10, gapField.integerValue)
        )
    }

    private func refreshPermissionStatus() {
        let trusted = AXIsProcessTrusted()
        let postAccess = CGPreflightPostEventAccess()
        permissionLabel.stringValue = trusted && postAccess ? "已授权" : "需要授权"
        permissionLabel.textColor = trusted && postAccess ? .systemGreen : .systemOrange
    }

    @objc private func repeatStepperChanged() {
        repeatField.integerValue = repeatStepper.integerValue
    }

    @objc private func saveClicked() {
        let config = currentConfig()

        if config.trigger.keyCode == nil {
            showAlert("触发快捷键需要选择一个普通按键", detail: "全局监听不能只用 Control / Option / Command 这类纯修饰键。默认组合为 ⌘O。")
            return
        }

        ConfigStore.shared.save(config)
        onSave?(config)
        update(config: config)
    }

    @objc private func testClicked() {
        onTest?()
    }

    @objc private func openAccessibilitySettings() {
        let promptKey = "AXTrustedCheckOptionPrompt"
        _ = AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)

        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func showAlert(_ message: String, detail: String) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = detail
        alert.alertStyle = .warning
        alert.addButton(withTitle: "好")
        alert.beginSheetModal(for: window!)
    }
}

@MainActor
private final class AppDelegate: NSObject, NSApplicationDelegate {
    private let hotkeyController = HotkeyController()
    private var config = ConfigStore.shared.load()
    private var statusItem: NSStatusItem?
    private var settingsWindowController: SettingsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        requestPermissionsIfNeeded()
        setupStatusItem()
        hotkeyController.apply(config)
        Logger.shared.write("Status bar app started.")
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettings()
        return true
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem?.button?.title = "⌃⌃"
        statusItem?.button?.toolTip = "Doubao Hotkey Bridge"

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "打开设置", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "测试输出", action: #selector(testOutput), keyEquivalent: "t"))
        menu.addItem(NSMenuItem(title: "重启监听", action: #selector(restartListener), keyEquivalent: "r"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))

        for item in menu.items {
            item.target = self
        }

        statusItem?.menu = menu
    }

    private func requestPermissionsIfNeeded() {
        let promptKey = "AXTrustedCheckOptionPrompt"

        if !AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary) {
            Logger.shared.write("Accessibility permission is required.")
        }

        if !CGPreflightPostEventAccess() {
            Logger.shared.write("Post Event permission is required.")
        }
    }

    @objc private func openSettings() {
        if settingsWindowController == nil {
            let controller = SettingsWindowController(config: config)
            controller.onSave = { [weak self] newConfig in
                self?.config = newConfig
                self?.hotkeyController.apply(newConfig)
                Logger.shared.write("Saved config. Trigger \(newConfig.trigger.displayName), output \(newConfig.output.displayName).")
            }
            controller.onTest = { [weak self] in
                self?.hotkeyController.testOutput()
            }
            settingsWindowController = controller
        }

        settingsWindowController?.update(config: config)
        settingsWindowController?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func testOutput() {
        hotkeyController.testOutput()
    }

    @objc private func restartListener() {
        config = ConfigStore.shared.load()
        hotkeyController.apply(config)
        Logger.shared.write("Listener restarted.")
    }

    @objc private func quit() {
        hotkeyController.stop()
        NSApp.terminate(nil)
    }
}

private func fourCharCode(_ string: String) -> FourCharCode {
    var result: FourCharCode = 0

    for scalar in string.unicodeScalars.prefix(4) {
        result = (result << 8) + FourCharCode(scalar.value)
    }

    return result
}

let app = NSApplication.shared
private let delegate = AppDelegate()
app.delegate = delegate
app.run()
