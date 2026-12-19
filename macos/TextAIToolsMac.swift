import Cocoa
import Carbon
import ApplicationServices

let TAIT_MAGIC_USERDATA: Int64 = 0x54414954 // "TAIT"
let NX_DEVICERCMDKEYMASK: UInt64 = 0x00000010 // Right Command key mask

final class InlineActionPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func cancelOperation(_ sender: Any?) {
        close()
    }
}

/// Small floating ✦ badge shown next to a text selection. Never becomes key/main, so the app the
/// user is typing in keeps focus (its popovers stay open).
final class SelectionIconPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class SelectionIconView: NSView {
    var onClick: (() -> Void)?
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { onClick?() }
    override func draw(_ dirtyRect: NSRect) {
        // Mirrors the browser extension's .trigger-btn: round, cyan-to-navy gradient, cyan border, white ✦.
        let inset = bounds.insetBy(dx: 0.5, dy: 0.5)
        let circle = NSBezierPath(ovalIn: inset)
        let gradient = NSGradient(
            starting: NSColor(calibratedRed: 10 / 255, green: 166 / 255, blue: 199 / 255, alpha: 0.78),
            ending: NSColor(calibratedRed: 10 / 255, green: 41 / 255, blue: 107 / 255, alpha: 0.88)
        )
        gradient?.draw(in: circle, angle: -45)
        NSColor(calibratedRed: 89 / 255, green: 230 / 255, blue: 245 / 255, alpha: 0.45).setStroke()
        circle.lineWidth = 1
        circle.stroke()

        // Smooth concave 4-point sparkle matching the browser extension's ✦ shape and ~80% tip-to-tip ratio.
        let c = NSPoint(x: bounds.midX, y: bounds.midY)
        let r = min(bounds.width, bounds.height) * 0.40
        let k = r * 0.15
        let path = NSBezierPath()
        path.move(to: NSPoint(x: c.x, y: c.y + r))
        path.curve(to: NSPoint(x: c.x + r, y: c.y),
                   controlPoint1: NSPoint(x: c.x, y: c.y + k),
                   controlPoint2: NSPoint(x: c.x + k, y: c.y))
        path.curve(to: NSPoint(x: c.x, y: c.y - r),
                   controlPoint1: NSPoint(x: c.x + k, y: c.y),
                   controlPoint2: NSPoint(x: c.x, y: c.y - k))
        path.curve(to: NSPoint(x: c.x - r, y: c.y),
                   controlPoint1: NSPoint(x: c.x, y: c.y - k),
                   controlPoint2: NSPoint(x: c.x - k, y: c.y))
        path.curve(to: NSPoint(x: c.x, y: c.y + r),
                   controlPoint1: NSPoint(x: c.x - k, y: c.y),
                   controlPoint2: NSPoint(x: c.x, y: c.y + k))
        path.close()
        NSColor.white.setFill()
        path.fill()
    }
}

struct GlassThemePreset {
    let id: String
    let name: String
    let topRGB: (CGFloat, CGFloat, CGFloat)
    let bottomRGB: (CGFloat, CGFloat, CGFloat)
    let borderRGB: (CGFloat, CGFloat, CGFloat)
    let primaryRGB: (CGFloat, CGFloat, CGFloat)
    let hoverRGB: (CGFloat, CGFloat, CGFloat)

    var localizedName: String {
        switch id {
        case "default": return AppL10n.s("Ocean Turquoise (Default)", "Okyanus Turkuazı (Varsayılan)")
        case "emerald": return AppL10n.s("Neon Emerald", "Neon Zümrüt")
        case "violet": return AppL10n.s("Electric Violet", "Elektrik Moru")
        case "amber": return AppL10n.s("Solar Amber", "Güneş Kehribarı")
        case "rose": return AppL10n.s("Neon Rose", "Neon Gül")
        case "graphite": return AppL10n.s("Smoked Graphite", "Dumanlı Grafit")
        default: return name
        }
    }
}

enum GlassTheme {
    static let presets: [GlassThemePreset] = [
        GlassThemePreset(
            id: "default",
            name: "Ocean Turquoise (Default)",
            topRGB: (0.04, 0.65, 0.78),
            bottomRGB: (0.04, 0.16, 0.42),
            borderRGB: (0.35, 0.90, 0.96),
            primaryRGB: (0.10, 0.72, 0.84),
            hoverRGB: (0.18, 0.82, 0.90)
        ),
        GlassThemePreset(
            id: "emerald",
            name: "Neon Emerald",
            topRGB: (0.10, 0.82, 0.48),
            bottomRGB: (0.03, 0.24, 0.16),
            borderRGB: (0.42, 0.98, 0.68),
            primaryRGB: (0.12, 0.76, 0.45),
            hoverRGB: (0.22, 0.88, 0.56)
        ),
        GlassThemePreset(
            id: "violet",
            name: "Electric Violet",
            topRGB: (0.58, 0.28, 0.92),
            bottomRGB: (0.14, 0.06, 0.34),
            borderRGB: (0.76, 0.56, 1.00),
            primaryRGB: (0.56, 0.30, 0.88),
            hoverRGB: (0.68, 0.42, 0.96)
        ),
        GlassThemePreset(
            id: "amber",
            name: "Solar Amber",
            topRGB: (0.92, 0.62, 0.12),
            bottomRGB: (0.30, 0.14, 0.04),
            borderRGB: (1.00, 0.80, 0.38),
            primaryRGB: (0.88, 0.58, 0.14),
            hoverRGB: (0.96, 0.70, 0.24)
        ),
        GlassThemePreset(
            id: "rose",
            name: "Neon Rose",
            topRGB: (0.90, 0.24, 0.54),
            bottomRGB: (0.32, 0.05, 0.18),
            borderRGB: (1.00, 0.52, 0.74),
            primaryRGB: (0.86, 0.26, 0.54),
            hoverRGB: (0.95, 0.38, 0.64)
        ),
        GlassThemePreset(
            id: "graphite",
            name: "Smoked Graphite",
            topRGB: (0.42, 0.48, 0.56),
            bottomRGB: (0.10, 0.12, 0.16),
            borderRGB: (0.72, 0.78, 0.86),
            primaryRGB: (0.44, 0.50, 0.58),
            hoverRGB: (0.56, 0.62, 0.70)
        )
    ]

    static var themeId: String {
        get { UserDefaults.standard.string(forKey: "glassThemeId") ?? "default" }
        set { UserDefaults.standard.set(newValue, forKey: "glassThemeId") }
    }

    static var opacityScale: CGFloat {
        get {
            if UserDefaults.standard.object(forKey: "glassOpacityScale") == nil { return 1.0 }
            let v = CGFloat(UserDefaults.standard.double(forKey: "glassOpacityScale"))
            return max(0.30, min(1.0, v))
        }
        set {
            UserDefaults.standard.set(Double(max(0.30, min(1.0, newValue))), forKey: "glassOpacityScale")
        }
    }

    static var current: GlassThemePreset {
        presets.first(where: { $0.id == themeId }) ?? presets[0]
    }

    static func resetToDefault() {
        themeId = "default"
        opacityScale = 1.0
    }
}

enum AppL10n {
    static var lang: String {
        get { UserDefaults.standard.string(forKey: "uiLanguage") == "tr" ? "tr" : "en" }
        set { UserDefaults.standard.set(newValue == "tr" ? "tr" : "en", forKey: "uiLanguage") }
    }
    static func s(_ en: String, _ tr: String) -> String {
        lang == "tr" ? tr : en
    }
}

final class GlassGradientBackdropView: NSView {
    let gradientLayer = CAGradientLayer()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 1.0)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.0)
        layer?.addSublayer(gradientLayer)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layout() {
        super.layout()
        gradientLayer.frame = bounds
    }
}

/// Liquid-glass window background. The blur (gray frosted material) and the color gradient live in
/// separate layers: the opacity setting only fades the blur/glass body, while the gradient keeps
/// its color density so lowering opacity never washes the theme out to gray.
final class LiquidGlassContainer: NSView {
    private let blurView = NSVisualEffectView()
    private let backdrop = GlassGradientBackdropView()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 16
        layer?.masksToBounds = true
        layer?.borderWidth = 1.0

        blurView.material = .hudWindow
        blurView.blendingMode = .behindWindow
        blurView.state = .active
        blurView.maskImage = Self.makeRoundedMaskImage(radius: 16)
        blurView.frame = bounds
        blurView.autoresizingMask = [.width, .height]
        addSubview(blurView)

        backdrop.frame = bounds
        backdrop.autoresizingMask = [.width, .height]
        addSubview(backdrop)

        applyTheme()
    }

    /// Removes content views but keeps the blur and gradient background layers.
    func clearContent() {
        subviews.filter { $0 !== blurView && $0 !== backdrop }.forEach { $0.removeFromSuperview() }
    }

    func applyTheme() {
        let p = GlassTheme.current
        let s = GlassTheme.opacityScale
        // Blur/glass body follows the slider fully; color gradient only eases slightly so it stays vivid.
        blurView.alphaValue = s
        let colorStrength = 0.82 + 0.18 * s
        layer?.borderColor = NSColor(calibratedRed: p.borderRGB.0, green: p.borderRGB.1, blue: p.borderRGB.2, alpha: 0.38).cgColor
        backdrop.gradientLayer.colors = [
            NSColor(calibratedRed: p.topRGB.0, green: p.topRGB.1, blue: p.topRGB.2, alpha: min(1.0, 0.56 * colorStrength + (1.0 - s) * 0.20)).cgColor,
            NSColor(calibratedRed: p.bottomRGB.0, green: p.bottomRGB.1, blue: p.bottomRGB.2, alpha: min(1.0, 0.68 * colorStrength + (1.0 - s) * 0.16)).cgColor
        ]
    }

    private static func makeRoundedMaskImage(radius: CGFloat) -> NSImage {
        let edge = radius * 2 + 2
        let img = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        img.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        img.resizingMode = .stretch
        return img
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class GlassActionButton: NSButton {
    private var tracking: NSTrackingArea?
    private var isHovered = false {
        didSet { updateAppearance() }
    }
    var isPrimaryGlass = false {
        didSet { updateAppearance() }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        isBordered = false
        wantsLayer = true
        alignment = .left
        font = NSFont.systemFont(ofSize: 12, weight: .semibold)
        contentTintColor = .white
        layer?.cornerRadius = 9
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func updateAppearance() {
        let p = GlassTheme.current
        if isHovered {
            layer?.backgroundColor = NSColor(calibratedRed: p.hoverRGB.0, green: p.hoverRGB.1, blue: p.hoverRGB.2, alpha: 0.42).cgColor
            layer?.borderWidth = 0.8
            layer?.borderColor = NSColor.white.withAlphaComponent(0.45).cgColor
        } else if isPrimaryGlass {
            layer?.backgroundColor = NSColor(calibratedRed: p.primaryRGB.0, green: p.primaryRGB.1, blue: p.primaryRGB.2, alpha: 0.34).cgColor
            layer?.borderWidth = 0.8
            layer?.borderColor = NSColor(calibratedRed: p.borderRGB.0, green: p.borderRGB.1, blue: p.borderRGB.2, alpha: 0.42).cgColor
        } else {
            layer?.backgroundColor = NSColor.white.withAlphaComponent(0.11).cgColor
            layer?.borderWidth = 0.8
            layer?.borderColor = NSColor.white.withAlphaComponent(0.18).cgColor
        }
    }

    override var title: String {
        didSet { updateAppearance() }
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = tracking { removeTrackingArea(t) }
        tracking = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        if let t = tracking { addTrackingArea(t) }
    }

    override func mouseEntered(with event: NSEvent) { isHovered = true }
    override func mouseExited(with event: NSEvent) { isHovered = false }
}

final class WorkerBridge {
    private var process: Process?
    private var stdinHandle: FileHandle?
    private let lock = NSLock()
    private var pendingCallbacks: [Int: ([String: Any]) -> Void] = [:]
    private var nextId: Int = 1
    private var stdoutBuffer = Data()
    private let rootDir: String
    private(set) var startedAt = Date()

    init(rootDir: String) {
        self.rootDir = rootDir
        start()
    }

    private func findNodePath() -> String {
        let candidates = ["/opt/homebrew/bin/node", "/usr/local/bin/node", "/usr/bin/node"]
        for path in candidates {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }
        return "/opt/homebrew/bin/node"
    }

    func start() {
        let nodePath = findNodePath()
        let workerScript = (rootDir as NSString).appendingPathComponent("macos/engine-worker.mjs")
        guard FileManager.default.fileExists(atPath: workerScript) else {
            NSLog("TextAIToolsMac: worker script not found at %@", workerScript)
            return
        }

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: nodePath)
        proc.arguments = [workerScript]
        proc.currentDirectoryURL = URL(fileURLWithPath: rootDir)

        let inPipe = Pipe()
        let outPipe = Pipe()
        proc.standardInput = inPipe
        proc.standardOutput = outPipe
        proc.standardError = FileHandle.standardError

        outPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if data.isEmpty { return }
            self?.handleStdoutData(data)
        }

        proc.terminationHandler = { [weak self] _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self?.start()
            }
        }

        do {
            try proc.run()
            self.process = proc
            self.stdinHandle = inPipe.fileHandleForWriting
            self.startedAt = Date()
        } catch {
            NSLog("TextAIToolsMac: failed to launch node worker: %@", error.localizedDescription)
        }
    }

    private func handleStdoutData(_ data: Data) {
        lock.lock()
        stdoutBuffer.append(data)
        while let newlineRange = stdoutBuffer.range(of: Data([0x0A])) {
            let lineData = stdoutBuffer.subdata(in: 0..<newlineRange.lowerBound)
            stdoutBuffer.removeSubrange(0...newlineRange.lowerBound)
            if lineData.isEmpty { continue }
            if let obj = try? JSONSerialization.jsonObject(with: lineData) as? [String: Any],
               let id = obj["id"] as? Int,
               let cb = pendingCallbacks.removeValue(forKey: id) {
                lock.unlock()
                cb(obj)
                lock.lock()
            }
        }
        lock.unlock()
    }

    func sendSync(_ payload: [String: Any], timeoutMs: Int = 25) -> [String: Any]? {
        let sem = DispatchSemaphore(value: 0)
        var result: [String: Any]?
        sendAsync(payload) { res in
            result = res
            sem.signal()
        }
        let waitRes = sem.wait(timeout: .now() + .milliseconds(timeoutMs))
        if waitRes == .timedOut {
            return nil
        }
        return result
    }

    func sendAsync(_ payload: [String: Any], completion: @escaping ([String: Any]) -> Void) {
        lock.lock()
        guard let stdin = stdinHandle else {
            lock.unlock()
            return
        }
        let id = nextId
        nextId += 1
        var body = payload
        body["id"] = id
        pendingCallbacks[id] = completion
        lock.unlock()

        guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else { return }
        var line = jsonData
        line.append(0x0A)
        stdin.write(line)
    }

    func stop() {
        process?.terminationHandler = nil
        process?.terminate()
        process = nil
        stdinHandle = nil
    }

    func restart() {
        stop()
        lock.lock()
        stdoutBuffer.removeAll()
        pendingCallbacks.removeAll()
        lock.unlock()
        start()
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var worker: WorkerBridge!
    private var eventTap: CFMachPort?

    private enum LanguageLockMode: String {
        case auto = "auto"
        case primary = "primary"
        case secondary = "secondary"

        static func fromStored(_ raw: String?) -> LanguageLockMode {
            switch raw {
            case "tr", "primary": return .primary
            case "en", "secondary": return .secondary
            default: return .auto
            }
        }
    }

    private var autoCorrectEnabled = true
    private var skipBrowsers = true
    private var wordBuffer = ""
    private var contextTokens: [String] = []
    private var recentDetectedLangs: [String] = []
    private var lastAppBundleId = ""
    private var configuredPrimaryLang = "Turkish"
    private var configuredSecondaryLang = "English"
    private var languageLockMode: LanguageLockMode = {
        LanguageLockMode.fromStored(UserDefaults.standard.string(forKey: "languageLockMode"))
    }()
    private var languageLockMenuItem: NSMenuItem?
    private var langModeItems: [LanguageLockMode: NSMenuItem] = [:]
    private var fnControlLatch = false

    private struct UndoRecord {
        let originalWord: String
        let correctedWord: String
        let boundaryChar: String
        let timestamp: Date
    }
    private var lastUndo: UndoRecord?

    private let ignoredTerminals: Set<String> = [
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "dev.warp.Warp-Stable",
        "io.alacritty",
        "com.mitchellh.ghostty"
    ]
    private let browserBundleIds: Set<String> = [
        "com.google.Chrome",
        "com.operasoftware.Opera",
        "com.operasoftware.OperaGX",
        "com.brave.Browser",
        "com.microsoft.edgemac",
        "com.kagi.kagimacOS",
        "com.kagi.kagimacOS.RC"
    ]
    private let boundaryChars: Set<Character> = [" ", "\n", "\r", ".", ",", "!", "?", ";", ":"]

    private var toggleItem: NSMenuItem!
    private var skipBrowsersItem: NSMenuItem?
    private var statusMenuItem: NSMenuItem!
    private var permissionMenuItem: NSMenuItem?
    private var hotkeyMenuItem: NSMenuItem?
    private var autoUpdateItem: NSMenuItem?
    private var settingsWindow: NSWindow?
    private var settingsShortcutLabel: NSTextField?
    private var retryTimer: Timer?
    private var updateTimer: Timer?
    private var lastRemoteFetchAt: Date = .distantPast
    private var rootDir = ""
    private var isUpdating = false
    private var autoUpdateEnabled: Bool = {
        if UserDefaults.standard.object(forKey: "autoUpdateEnabled") == nil { return true }
        return UserDefaults.standard.bool(forKey: "autoUpdateEnabled")
    }()
    private var actionPanel: InlineActionPanel?
    private var savedFrontApp: NSRunningApplication?
    private var mouseMonitor: Any?
    private var selectionIconMonitor: Any?
    private var selectionIconPanel: NSPanel?
    private var selectionIconHideWork: DispatchWorkItem?
    private struct UncertainState {
        let originalWord: String
        let boundaryChar: String
        let candidates: [String]
        let targetApp: NSRunningApplication?
        let appName: String
        let isSelectionMode: Bool
        var selectedIndex: Int = 0
    }
    private var uncertainPanel: NSPanel?
    private var uncertainHideWork: DispatchWorkItem?
    private var uncertainState: UncertainState?
    private var uncertainButtons: [GlassActionButton] = []
    private var uncertainTabBadge: NSTextField?
    private var manualAXEnabledPids = Set<pid_t>()
    private var mouseDownPoint: NSPoint = .zero
    private var selectionIconEnabled: Bool = {
        if UserDefaults.standard.object(forKey: "selectionIconEnabled") == nil { return true }
        return UserDefaults.standard.bool(forKey: "selectionIconEnabled")
    }()
    private var uncertainSuggestionsEnabled: Bool = {
        if UserDefaults.standard.object(forKey: "uncertainSuggestionsEnabled") == nil { return true }
        return UserDefaults.standard.bool(forKey: "uncertainSuggestionsEnabled")
    }()

    private struct HotkeyConfig {
        var keyCode: Int64 = 47
        var cmd: Bool = true
        var requireRightCmd: Bool = true
        var opt: Bool = false
        var ctrl: Bool = false
        var shift: Bool = false
        var label: String = "Right ⌘ + ."
    }
    private var hotkey = HotkeyConfig()
    private var isRecordingHotkey = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        let rootDir = (Bundle.main.object(forInfoDictionaryKey: "TextAIToolsRootDir") as? String)
            ?? FileManager.default.currentDirectoryPath
        self.rootDir = rootDir
        worker = WorkerBridge(rootDir: rootDir)
        syncConfiguredLanguagesFromWorker()

        setupMenuBar()
        loadSavedHotkey()
        requestAccessibilityIfNeeded()
        startMouseMonitor()
        startSelectionIconMonitor()
        startEventTap()
        startAutoUpdateLoop()
        updatePermissionUI()
        if !AXIsProcessTrusted() || eventTap == nil {
            startPermissionPollingTimer()
        }
    }

    private func startPermissionPollingTimer() {
        retryTimer?.invalidate()
        retryTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let trusted = AXIsProcessTrusted()
            if trusted && self.eventTap == nil {
                self.startEventTap()
            }
            self.updatePermissionUI()
            if AXIsProcessTrusted() && self.eventTap != nil {
                self.retryTimer?.invalidate()
                self.retryTimer = nil
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            eventTap = nil
        }
        if let m = mouseMonitor {
            NSEvent.removeMonitor(m)
            mouseMonitor = nil
        }
        if let m = selectionIconMonitor {
            NSEvent.removeMonitor(m)
            selectionIconMonitor = nil
        }
        worker?.stop()
    }

    private func startMouseMonitor() {
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self = self else { return }
            self.wordBuffer = ""
            self.contextTokens = []
            self.recentDetectedLangs = []
            self.lastUndo = nil
            if event.type == .leftMouseDown { self.mouseDownPoint = NSEvent.mouseLocation }
            DispatchQueue.main.async {
                self.hideSelectionIcon()
                self.hideUncertainPanel()
                if let panel = self.actionPanel, panel.isVisible {
                    panel.close()
                    self.actionPanel = nil
                }
            }
        }
    }

    // MARK: - Selection ✦ Icon

    private func startSelectionIconMonitor() {
        selectionIconMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseUp, .keyDown]) { [weak self] event in
            guard let self = self else { return }
            if event.type == .keyDown {
                // Select-all (⌘A / Ctrl+A) creates a selection without the mouse: show the icon for it too.
                let isSelectAll = event.keyCode == 0 && !event.modifierFlags.intersection([.command, .control]).isEmpty
                DispatchQueue.main.async { self.hideSelectionIcon() }
                if isSelectAll {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                        self?.evaluateSelectionIcon(clickCount: 0, upPoint: NSEvent.mouseLocation, viaSelectAll: true)
                    }
                }
                return
            }
            let clickCount = event.clickCount
            let upPoint = NSEvent.mouseLocation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                guard let self = self else { return }
                if clickCount >= 2, self.evaluateDoubleClickUncertain(upPoint: upPoint) {
                    return
                }
                self.evaluateSelectionIcon(clickCount: clickCount, upPoint: upPoint)
            }
        }
    }

    /// Returns selected text via AX, or nil if unavailable.
    private func focusedSelectedText() -> String? {
        enableManualAXIfNeeded(for: NSWorkspace.shared.frontmostApplication)
        let sys = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(sys, 0.05)
        var focusedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(sys, kAXFocusedUIElementAttribute as CFString, &focusedRef) == .success,
              let focused = focusedRef else { return nil }
        let axEl = focused as! AXUIElement
        AXUIElementSetMessagingTimeout(axEl, 0.05)
        var textRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(axEl, kAXSelectedTextAttribute as CFString, &textRef) == .success,
           let direct = textRef as? String, !direct.isEmpty {
            return direct
        }
        // Fallback: some apps expose selected range + stringForRange instead of kAXSelectedTextAttribute.
        var rangeRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(axEl, kAXSelectedTextRangeAttribute as CFString, &rangeRef) == .success,
           let rangeVal = rangeRef {
            var cfRange = CFRange(location: 0, length: 0)
            if AXValueGetValue(rangeVal as! AXValue, .cfRange, &cfRange),
               cfRange.length > 0, cfRange.length <= 64 {
                var strRef: CFTypeRef?
                if AXUIElementCopyParameterizedAttributeValue(
                    axEl,
                    kAXStringForRangeParameterizedAttribute as CFString,
                    rangeVal,
                    &strRef
                ) == .success, let s = strRef as? String, !s.isEmpty {
                    return s
                }
            }
        }
        return textRef as? String
    }

    /// true = text selected, false = nothing selected, nil = app does not expose selection via AX.
    private func focusedSelectedTextState() -> Bool? {
        guard let text = focusedSelectedText() else { return nil }
        return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    @discardableResult
    private func evaluateDoubleClickUncertain(upPoint: NSPoint) -> Bool {
        guard uncertainSuggestionsEnabled, !isRecordingHotkey else { return false }
        let frontApp = NSWorkspace.shared.frontmostApplication
        let bundle = frontApp?.bundleIdentifier ?? ""
        if bundle == Bundle.main.bundleIdentifier
            || ignoredTerminals.contains(bundle)
            || (skipBrowsers && browserBundleIds.contains(bundle)) {
            return false
        }
        guard let rawSel = focusedSelectedText() else { return false }
        let word = rawSel.trimmingCharacters(in: .whitespacesAndNewlines)
        guard word.count >= 2,
              word.count <= 48,
              word.range(of: "^[\\p{L}\\p{N}'\\u2019-]+$", options: .regularExpression) != nil else {
            return false
        }
        let appName = bundle.isEmpty ? "macos" : bundle
        guard let resp = worker.sendSync(checkWordPayload(word: word, appName: appName), timeoutMs: 80),
              let decision = resp["decision"] as? String,
              decision == "uncertain" || decision == "auto_correct" else {
            return false
        }
        let cands = extractCandidateWords(from: resp, excluding: word)
        guard !cands.isEmpty else { return false }
        hideSelectionIcon()
        let anchor = getFocusedSelectionScreenRect() ?? NSRect(x: upPoint.x, y: upPoint.y, width: 1, height: 18)
        showUncertainPanel(
            originalWord: word,
            boundaryChar: "",
            candidates: cands,
            isSelectionMode: true,
            targetApp: frontApp,
            appName: appName,
            anchorRect: anchor
        )
        return true
    }

    private func extractCandidateWords(from resp: [String: Any], excluding originalWord: String) -> [String] {
        var seen = Set<String>([originalWord])
        var result: [String] = []
        if let rep = resp["replacement"] as? String, !rep.isEmpty, seen.insert(rep).inserted {
            result.append(rep)
        }
        if let rawCands = resp["candidates"] as? [[String: Any]] {
            for item in rawCands {
                guard let w = item["word"] as? String, !w.isEmpty, seen.insert(w).inserted else { continue }
                result.append(w)
                if result.count >= 3 { break }
            }
        }
        return Array(result.prefix(3))
    }

    private func evaluateSelectionIcon(clickCount: Int, upPoint: NSPoint, viaSelectAll: Bool = false) {
        guard selectionIconEnabled, !isRecordingHotkey else { hideSelectionIcon(); return }
        let bundle = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        if bundle == Bundle.main.bundleIdentifier
            || ignoredTerminals.contains(bundle)
            || (skipBrowsers && browserBundleIds.contains(bundle)) {
            hideSelectionIcon()
            return
        }
        let dragged = hypot(upPoint.x - mouseDownPoint.x, upPoint.y - mouseDownPoint.y) > 6
        // Apps without AX selection support: fall back to drag / double-click gestures.
        let hasSelection = focusedSelectedTextState() ?? (viaSelectAll || dragged || clickCount >= 2)
        guard hasSelection else { hideSelectionIcon(); return }
        showSelectionIcon(near: getFocusedSelectionScreenRect(), fallback: upPoint)
    }

    private func showSelectionIcon(near rect: NSRect?, fallback point: NSPoint) {
        hideSelectionIcon()
        let size: CGFloat = 22
        var origin: NSPoint
        if let r = rect {
            origin = NSPoint(x: r.maxX + 6, y: r.minY - size - 4)
        } else {
            origin = NSPoint(x: point.x + 10, y: point.y - size - 10)
        }
        let screen = NSScreen.screens.first(where: { $0.frame.contains(point) }) ?? NSScreen.main
        if let vf = screen?.visibleFrame {
            origin.x = max(vf.minX + 4, min(vf.maxX - size - 4, origin.x))
            origin.y = max(vf.minY + 4, min(vf.maxY - size - 4, origin.y))
        }

        let panel = SelectionIconPanel(
            contentRect: NSRect(x: origin.x, y: origin.y, width: size, height: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false

        let iconView = SelectionIconView(frame: NSRect(x: 0, y: 0, width: size, height: size))
        iconView.onClick = { [weak self] in
            guard let self = self else { return }
            self.hideSelectionIcon()
            self.triggerGlobalSelectionMenu()
        }
        panel.contentView = iconView
        panel.orderFrontRegardless()
        selectionIconPanel = panel

        let work = DispatchWorkItem { [weak self] in self?.hideSelectionIcon() }
        selectionIconHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0, execute: work)
    }

    private func hideSelectionIcon() {
        selectionIconHideWork?.cancel()
        selectionIconHideWork = nil
        selectionIconPanel?.close()
        selectionIconPanel = nil
    }

    // MARK: - Uncertain Word Suggestions Horizontal Bar

    private func showUncertainPanel(
        originalWord: String,
        boundaryChar: String,
        candidates: [String],
        isSelectionMode: Bool,
        targetApp: NSRunningApplication?,
        appName: String,
        anchorRect: NSRect?
    ) {
        hideUncertainPanel()
        let items = Array(candidates.prefix(3))
        guard !items.isEmpty else { return }

        let state = UncertainState(
            originalWord: originalWord,
            boundaryChar: boundaryChar,
            candidates: items,
            targetApp: targetApp,
            appName: appName,
            isSelectionMode: isSelectionMode
        )
        uncertainState = state

        let barH: CGFloat = 30
        let btnH: CGFloat = 22
        let padX: CGFloat = 5
        let gap: CGFloat = 4
        let primaryFont = NSFont.systemFont(ofSize: 11.5, weight: .semibold)
        let secondaryFont = NSFont.systemFont(ofSize: 11.5, weight: .regular)
        let tabBadgeW: CGFloat = 24
        let tabGap: CGFloat = 6

        var itemWidths: [CGFloat] = []
        for (idx, cand) in items.enumerated() {
            let f = (idx == 0) ? primaryFont : secondaryFont
            let tw = ceil((cand as NSString).size(withAttributes: [.font: f]).width)
            if idx == 0 {
                itemWidths.append(max(52, tw + 12 + tabGap + tabBadgeW + 6))
            } else {
                itemWidths.append(max(36, tw + 14))
            }
        }
        let width = padX * 2 + itemWidths.reduce(0, +) + CGFloat(max(0, items.count - 1)) * gap

        var origin: NSPoint
        if let r = anchorRect {
            // Default directly below the word/caret; auto-flip above if bottom space is insufficient.
            origin = NSPoint(x: r.minX, y: r.minY - barH - 5)
        } else {
            let mouse = NSEvent.mouseLocation
            origin = NSPoint(x: mouse.x, y: mouse.y - barH - 8)
        }
        let refPoint = anchorRect?.origin ?? NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { $0.frame.contains(refPoint) }) ?? NSScreen.main
        if let vf = screen?.visibleFrame {
            origin.x = max(vf.minX + 6, min(vf.maxX - width - 6, origin.x))
            if origin.y < vf.minY + 6, let r = anchorRect {
                origin.y = r.maxY + 5
            }
            origin.y = max(vf.minY + 6, min(vf.maxY - barH - 6, origin.y))
        }

        // Non-activating panel so typing/popovers in the frontmost app are never disturbed.
        let panel = SelectionIconPanel(
            contentRect: NSRect(x: origin.x, y: origin.y, width: width, height: barH),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false

        let glass = LiquidGlassContainer(frame: NSRect(x: 0, y: 0, width: width, height: barH))
        glass.autoresizingMask = [.width, .height]
        glass.layer?.cornerRadius = 10

        var buttons: [GlassActionButton] = []
        var curX = padX
        for (idx, cand) in items.enumerated() {
            let w = itemWidths[idx]
            let btn = GlassActionButton(frame: NSRect(x: curX, y: (barH - btnH) / 2, width: w, height: btnH))
            btn.layer?.cornerRadius = 7
            btn.isPrimaryGlass = (idx == 0)
            btn.font = (idx == 0) ? primaryFont : secondaryFont
            btn.alignment = (idx == 0) ? .left : .center
            btn.title = (idx == 0) ? "  \(cand)" : cand
            btn.target = ActionTarget.shared
            btn.action = #selector(ActionTarget.handleClick(_:))
            ActionTarget.shared.register(button: btn) { [weak self] in
                self?.applyUncertainCandidate(cand, state: state)
            }
            glass.addSubview(btn)
            buttons.append(btn)
            curX += w + gap
        }

        let badge = NSTextField(labelWithString: "Tab")
        badge.font = NSFont.systemFont(ofSize: 9, weight: .semibold)
        badge.textColor = NSColor.white.withAlphaComponent(0.78)
        badge.alignment = .center
        badge.wantsLayer = true
        badge.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.16).cgColor
        badge.layer?.cornerRadius = 4
        if let firstBtn = buttons.first {
            badge.frame = NSRect(x: firstBtn.frame.width - tabBadgeW - 4, y: (btnH - 14) / 2, width: tabBadgeW, height: 14)
            firstBtn.addSubview(badge)
        }
        uncertainButtons = buttons
        uncertainTabBadge = badge

        panel.contentView = glass
        panel.orderFrontRegardless()
        uncertainPanel = panel

        let work = DispatchWorkItem { [weak self] in self?.hideUncertainPanel() }
        uncertainHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0, execute: work)
    }

    private func moveUncertainSelection(delta: Int) {
        guard var state = uncertainState, !state.candidates.isEmpty, let panel = uncertainPanel else { return }
        let count = state.candidates.count
        let nextIdx = ((state.selectedIndex + delta) % count + count) % count
        state.selectedIndex = nextIdx
        uncertainState = state

        let barH: CGFloat = 30
        let btnH: CGFloat = 22
        let padX: CGFloat = 5
        let gap: CGFloat = 4
        let tabBadgeW: CGFloat = 24
        let tabGap: CGFloat = 6
        let primaryFont = NSFont.systemFont(ofSize: 11.5, weight: .semibold)
        let secondaryFont = NSFont.systemFont(ofSize: 11.5, weight: .regular)

        var curX = padX
        for (idx, btn) in uncertainButtons.enumerated() where idx < count {
            let cand = state.candidates[idx]
            let isSel = (idx == nextIdx)
            let f = isSel ? primaryFont : secondaryFont
            let tw = ceil((cand as NSString).size(withAttributes: [.font: f]).width)
            let w = isSel ? max(52, tw + 12 + tabGap + tabBadgeW + 6) : max(36, tw + 14)
            btn.isPrimaryGlass = isSel
            btn.font = f
            btn.alignment = isSel ? .left : .center
            btn.title = isSel ? "  \(cand)" : cand
            btn.frame = NSRect(x: curX, y: (barH - btnH) / 2, width: w, height: btnH)
            if isSel, let badge = uncertainTabBadge {
                badge.removeFromSuperview()
                badge.frame = NSRect(x: w - tabBadgeW - 4, y: (btnH - 14) / 2, width: tabBadgeW, height: 14)
                btn.addSubview(badge)
            }
            curX += w + gap
        }
        let totalW = curX - gap + padX
        var frame = panel.frame
        frame.size.width = totalW
        panel.setFrame(frame, display: true)

        // Reset auto-hide timer on navigation
        uncertainHideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.hideUncertainPanel() }
        uncertainHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0, execute: work)
    }

    private func applyUncertainCandidate(_ chosen: String, state: UncertainState) {
        hideUncertainPanel()
        if let app = state.targetApp, NSWorkspace.shared.frontmostApplication?.bundleIdentifier != app.bundleIdentifier {
            app.activate(options: [.activateIgnoringOtherApps])
        }
        if state.isSelectionMode {
            postUnicodeString(chosen)
        } else {
            replaceWordSmart(
                original: state.originalWord + state.boundaryChar,
                with: chosen + state.boundaryChar,
                allowOptionWordDelete: false
            )
        }
        wordBuffer = ""
        lastUndo = nil
        pushContextToken(chosen)
        worker.sendAsync([
            "type": "recordAccept",
            "originalWord": state.originalWord,
            "chosenWord": chosen,
            "appName": state.appName
        ]) { _ in }
    }

    private func refreshUncertainFromCaret(appName: String) {
        guard let state = uncertainState, !state.isSelectionMode else {
            hideUncertainPanel()
            return
        }
        guard let word = focusedWordBeforeCaret(), word.count >= 2 else {
            hideUncertainPanel()
            return
        }
        wordBuffer = word
        guard let resp = worker.sendSync(checkWordPayload(word: word, appName: appName), timeoutMs: 80),
              let decision = resp["decision"] as? String else {
            hideUncertainPanel()
            return
        }
        if decision == "valid" {
            hideUncertainPanel()
            return
        }
        if decision == "uncertain" || decision == "auto_correct" {
            let cands = extractCandidateWords(from: resp, excluding: word)
            if cands.isEmpty {
                hideUncertainPanel()
            } else {
                showUncertainPanel(
                    originalWord: word,
                    boundaryChar: "",
                    candidates: cands,
                    isSelectionMode: false,
                    targetApp: state.targetApp ?? NSWorkspace.shared.frontmostApplication,
                    appName: appName,
                    anchorRect: getFocusedSelectionScreenRect() ?? getFocusedElementFrameRect()
                )
            }
        } else {
            hideUncertainPanel()
        }
    }

    private func hideUncertainPanel() {
        uncertainHideWork?.cancel()
        uncertainHideWork = nil
        uncertainState = nil
        uncertainButtons = []
        uncertainTabBadge = nil
        uncertainPanel?.close()
        uncertainPanel = nil
    }

    private func makeHandPenMenuBarImage() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let img = NSImage(size: size, flipped: false) { _ in
            NSColor.labelColor.setStroke()
            NSColor.labelColor.setFill()

            // Top paper sheet
            let paper = NSBezierPath(roundedRect: NSRect(x: 4.5, y: 11.2, width: 9.0, height: 4.8), xRadius: 0.8, yRadius: 0.8)
            paper.lineWidth = 1.3
            paper.stroke()

            // Typewriter carriage bar
            let carriage = NSBezierPath()
            carriage.lineWidth = 1.4
            carriage.lineCapStyle = .round
            carriage.move(to: NSPoint(x: 2.0, y: 11.2))
            carriage.line(to: NSPoint(x: 16.0, y: 11.2))
            carriage.stroke()

            // Typewriter body
            let body = NSBezierPath(roundedRect: NSRect(x: 2.6, y: 2.4, width: 12.8, height: 7.4), xRadius: 2.0, yRadius: 2.0)
            body.lineWidth = 1.4
            body.stroke()

            // Minimalist key dots + spacebar
            for kx in stride(from: 4.8, through: 13.2, by: 2.8) {
                NSBezierPath(ovalIn: NSRect(x: kx - 0.65, y: 6.4, width: 1.3, height: 1.3)).fill()
            }
            let spacebar = NSBezierPath(roundedRect: NSRect(x: 5.5, y: 3.8, width: 7.0, height: 1.2), xRadius: 0.6, yRadius: 0.6)
            spacebar.fill()
            return true
        }
        img.isTemplate = true
        return img
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.image = makeHandPenMenuBarImage()
        statusItem.button?.imagePosition = .imageLeading

        let menu = NSMenu()
        statusMenuItem = NSMenuItem(title: "Text AI Tools — Initializing…", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)

        let permItem = NSMenuItem(
            title: AppL10n.s("Accessibility Permission Required — Open Settings", "Erişilebilirlik İzni Gerekli — Ayarları Aç"),
            action: #selector(openPermissionSettings),
            keyEquivalent: ""
        )
        permItem.target = self
        permItem.isHidden = true
        menu.addItem(permItem)
        permissionMenuItem = permItem

        menu.addItem(NSMenuItem.separator())

        toggleItem = NSMenuItem(title: AppL10n.s("Auto-Correct Enabled", "Otomatik Düzeltme Aktif"), action: #selector(toggleAutoCorrect), keyEquivalent: "")
        toggleItem.state = .on
        menu.addItem(toggleItem)

        let lockParent = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        let lockSub = NSMenu()
        let autoItem = NSMenuItem(title: "Auto", action: #selector(selectLanguageLock(_:)), keyEquivalent: "")
        autoItem.representedObject = LanguageLockMode.auto.rawValue
        let primaryItem = NSMenuItem(title: configuredPrimaryLang, action: #selector(selectLanguageLock(_:)), keyEquivalent: "")
        primaryItem.representedObject = LanguageLockMode.primary.rawValue
        let secondaryItem = NSMenuItem(title: configuredSecondaryLang, action: #selector(selectLanguageLock(_:)), keyEquivalent: "")
        secondaryItem.representedObject = LanguageLockMode.secondary.rawValue
        for item in [autoItem, primaryItem, secondaryItem] {
            item.target = self
            lockSub.addItem(item)
        }
        lockSub.addItem(NSMenuItem.separator())
        let cycleItem = NSMenuItem(title: AppL10n.s("Cycle Mode (Fn + Control)", "Mod Değiştir (Fn + Control)"), action: #selector(cycleLanguageLockAction), keyEquivalent: "")
        cycleItem.target = self
        lockSub.addItem(cycleItem)
        lockParent.submenu = lockSub
        menu.addItem(lockParent)
        languageLockMenuItem = lockParent
        langModeItems = [.auto: autoItem, .primary: primaryItem, .secondary: secondaryItem]
        updateLanguageLockUI()

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: AppL10n.s("Settings…", "Ayarlar…"), action: #selector(openSettingsWindow), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: AppL10n.s("Quit", "Çıkış"), action: #selector(quitApp), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc private func openSettingsWindow() {
        if let existing = settingsWindow {
            existing.close()
            settingsWindow = nil
        }

        let cfgResp = worker.sendSync(["type": "getConfig"], timeoutMs: 800)
        let cfg = (cfgResp?["config"] as? [String: Any]) ?? [:]
        let curProvider = (cfg["provider"] as? String) ?? "gemini"
        let curModel = (cfg["model"] as? String) ?? "gemini-3.5-flash-lite"
        let curAskModel = (cfg["askModel"] as? String) ?? ""
        let curBaseUrl = (cfg["customBaseUrl"] as? String) ?? ""
        let curPrimary = (cfg["primaryLanguage"] as? String) ?? "Turkish"
        let curSecondary = (cfg["secondaryLanguage"] as? String) ?? "English"
        let hasKey = (cfg["hasApiKey"] as? Bool) ?? false

        let providers: [(id: String, label: String, models: [String])] = [
            ("gemini", "Google Gemini", [
                "gemini-4-hydrogen",
                "gemini-3.8-flash",
                "gemini-3.6-flash",
                "gemini-3-flash",
                "gemini-3.5-flash-lite",
                "gemini-3.1-flash-lite",
                "gemini-flash-lite-latest"
            ]),
            ("openai", "OpenAI", ["gpt-4.1-mini", "gpt-4.1-nano", "gpt-4.1", "gpt-4o-mini", "o4-mini"]),
            ("anthropic", "Anthropic (Claude)", ["claude-3-5-haiku-latest", "claude-sonnet-4-0", "claude-3-7-sonnet-latest"]),
            ("openrouter", "OpenRouter", ["openrouter/free", "meta-llama/llama-3.3-70b-instruct:free", "google/gemma-3-27b-it:free", "qwen/qwen3-32b:free"]),
            ("groq", "Groq", ["llama-3.1-8b-instant", "llama-3.3-70b-versatile"]),
            ("custom", "Custom / Local (OpenAI-Compatible)", ["llama3.2", "qwen2.5:7b", "gemma3"])
        ]

        let width: CGFloat = 410
        let height: CGFloat = 636
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: width, height: height),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = AppL10n.s("Text AI Tools — Settings", "Text AI Tools — Ayarlar")
        win.appearance = NSAppearance(named: .darkAqua)
        win.titlebarAppearsTransparent = true
        win.isOpaque = false
        win.backgroundColor = .clear
        win.isReleasedWhenClosed = false
        win.center()

        let glass = LiquidGlassContainer(frame: NSRect(x: 0, y: 0, width: width, height: height))
        glass.autoresizingMask = [.width, .height]
        win.contentView = glass

        let tabSeg = NSSegmentedControl(labels: [AppL10n.s("General", "Genel"), AppL10n.s("Appearance", "Görünüm")], trackingMode: .selectOne, target: ActionTarget.shared, action: #selector(ActionTarget.handleClick(_:)))
        tabSeg.selectedSegment = 0
        tabSeg.frame = NSRect(x: (width - 210) / 2, y: height - 58, width: 210, height: 26)
        glass.addSubview(tabSeg)

        let bodyFrame = NSRect(x: 0, y: 0, width: width, height: height - 66)
        let generalView = NSView(frame: bodyFrame)
        let appearanceView = NSView(frame: bodyFrame)
        appearanceView.isHidden = true
        glass.addSubview(generalView)
        glass.addSubview(appearanceView)

        ActionTarget.shared.register(button: tabSeg) {
            let showAppearance = (tabSeg.selectedSegment == 1)
            generalView.isHidden = showAppearance
            appearanceView.isHidden = !showAppearance
        }

        func makeLabel(_ text: String, x: CGFloat, y: CGFloat, w: CGFloat, bold: Bool = true, size: CGFloat = 12, parent: NSView = generalView) -> NSTextField {
            let l = NSTextField(labelWithString: text)
            l.font = NSFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular)
            l.textColor = bold ? .white : NSColor.white.withAlphaComponent(0.75)
            l.frame = NSRect(x: x, y: y, width: w, height: 18)
            parent.addSubview(l)
            return l
        }

        var y = bodyFrame.height - 22
        _ = makeLabel(AppL10n.s("Interface Language", "Arayüz Dili"), x: 20, y: y, w: 170)
        let uiLangPopup = NSPopUpButton(frame: NSRect(x: 200, y: y - 4, width: 190, height: 24), pullsDown: false)
        uiLangPopup.addItems(withTitles: ["English", "Türkçe"])
        uiLangPopup.selectItem(at: AppL10n.lang == "tr" ? 1 : 0)
        uiLangPopup.target = ActionTarget.shared
        uiLangPopup.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: uiLangPopup) { [weak self] in
            AppL10n.lang = (uiLangPopup.indexOfSelectedItem == 1) ? "tr" : "en"
            self?.setupMenuBar()
            self?.openSettingsWindow()
        }
        generalView.addSubview(uiLangPopup)

        y -= 32
        _ = makeLabel(AppL10n.s("AI Provider", "Yapay Zeka Sağlayıcısı"), x: 20, y: y, w: 370)
        y -= 28
        let providerPopup = NSPopUpButton(frame: NSRect(x: 20, y: y, width: 370, height: 26), pullsDown: false)
        for p in providers { providerPopup.addItem(withTitle: p.label) }
        let selectedIdx = providers.firstIndex(where: { $0.id == curProvider }) ?? 0
        providerPopup.selectItem(at: selectedIdx)
        generalView.addSubview(providerPopup)

        func setReadablePlaceholder(_ field: NSTextField, _ text: String) {
            field.placeholderAttributedString = NSAttributedString(
                string: text,
                attributes: [.foregroundColor: NSColor.white.withAlphaComponent(0.70)]
            )
        }

        y -= 26
        let baseUrlLabel = makeLabel(AppL10n.s("Custom Base URL (OpenAI-Compatible)", "Özel Base URL (OpenAI Uyumlu)"), x: 20, y: y, w: 370, bold: false, size: 11)
        y -= 24
        let baseUrlField = NSTextField(frame: NSRect(x: 20, y: y, width: 370, height: 22))
        setReadablePlaceholder(baseUrlField, "http://localhost:11434/v1")
        baseUrlField.stringValue = curBaseUrl
        generalView.addSubview(baseUrlField)

        y -= 28
        _ = makeLabel(AppL10n.s("API Key (stored in macOS Keychain)", "API Anahtarı (macOS Keychain'de saklanır)"), x: 20, y: y, w: 370)
        y -= 26
        let apiKeyField = NSSecureTextField(frame: NSRect(x: 20, y: y, width: 370, height: 24))
        setReadablePlaceholder(apiKeyField, hasKey
            ? AppL10n.s("Saved in Keychain — enter new key to replace", "Keychain'de kayıtlı — değiştirmek için yeni anahtar girin")
            : "AIza... / sk-... / sk-or-... / sk-ant-...")
        generalView.addSubview(apiKeyField)

        y -= 28
        _ = makeLabel(AppL10n.s("AI Model (Proofread, Translate, Summarize…)", "AI Modeli (Düzelt, Çevir, Özetle…)"), x: 20, y: y, w: 370)
        y -= 26
        let modelBox = NSComboBox(frame: NSRect(x: 20, y: y, width: 370, height: 24))
        modelBox.isEditable = true
        modelBox.completes = true
        generalView.addSubview(modelBox)

        y -= 28
        _ = makeLabel(AppL10n.s("Ask AI Model (Q&A / Follow-up — optional)", "Soru-Cevap Modeli (Ask AI / Devam — isteğe bağlı)"), x: 20, y: y, w: 370)
        y -= 26
        let askModelBox = NSComboBox(frame: NSRect(x: 20, y: y, width: 370, height: 24))
        askModelBox.isEditable = true
        askModelBox.completes = true
        setReadablePlaceholder(askModelBox, AppL10n.s("Default: gemini-4-hydrogen", "Varsayılan: gemini-4-hydrogen"))
        generalView.addSubview(askModelBox)

        func syncProviderModels(resetModel: Bool) {
            let idx = max(0, min(providers.count - 1, providerPopup.indexOfSelectedItem))
            let p = providers[idx]
            modelBox.removeAllItems()
            modelBox.addItems(withObjectValues: p.models)
            askModelBox.removeAllItems()
            askModelBox.addItems(withObjectValues: p.models)
            if resetModel || modelBox.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                modelBox.stringValue = p.models.first ?? ""
            }
            if resetModel {
                askModelBox.stringValue = ""
            }
            let isCustom = (p.id == "custom")
            baseUrlLabel.alphaValue = isCustom ? 1.0 : 0.72
            baseUrlField.isEnabled = isCustom
        }
        modelBox.stringValue = curModel
        askModelBox.stringValue = curAskModel
        syncProviderModels(resetModel: false)

        providerPopup.target = ActionTarget.shared
        providerPopup.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: providerPopup) {
            syncProviderModels(resetModel: true)
        }

        y -= 30
        _ = makeLabel(AppL10n.s("Primary Language", "Birincil Dil"), x: 20, y: y, w: 175)
        _ = makeLabel(AppL10n.s("Secondary Language", "İkincil Dil (isteğe bağlı)"), x: 215, y: y, w: 175)
        y -= 26
        let commonLanguages = ["Turkish", "English", "German", "French", "Spanish", "Italian", "Portuguese", "Dutch", "Russian", "Arabic", "Japanese", "Korean", "Chinese"]
        let disabledLangLabel = AppL10n.s("None (Disabled)", "Yok (Devre Dışı)")
        let primaryField = NSComboBox(frame: NSRect(x: 20, y: y, width: 175, height: 24))
        primaryField.isEditable = true
        primaryField.completes = true
        primaryField.addItems(withObjectValues: commonLanguages)
        primaryField.stringValue = curPrimary
        generalView.addSubview(primaryField)
        let secondaryField = NSComboBox(frame: NSRect(x: 215, y: y, width: 175, height: 24))
        secondaryField.isEditable = true
        secondaryField.completes = true
        secondaryField.addItems(withObjectValues: [disabledLangLabel] + commonLanguages)
        setReadablePlaceholder(secondaryField, disabledLangLabel)
        secondaryField.stringValue = curSecondary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? disabledLangLabel : curSecondary
        generalView.addSubview(secondaryField)

        y -= 32
        _ = makeLabel(AppL10n.s("Global Shortcut", "Genel Kısayol"), x: 20, y: y, w: 120)
        let shortcutVal = makeLabel(hotkey.label, x: 145, y: y, w: 145, bold: false, size: 12)
        settingsShortcutLabel = shortcutVal
        shortcutVal.textColor = .white
        let changeHkBtn = GlassActionButton(frame: NSRect(x: 298, y: y - 4, width: 92, height: 24))
        changeHkBtn.title = "  " + AppL10n.s("Change…", "Değiştir…")
        changeHkBtn.target = ActionTarget.shared
        changeHkBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: changeHkBtn) { [weak self] in
            self?.openShortcutRecorder()
        }
        generalView.addSubview(changeHkBtn)

        func makeWhiteCheckbox(title: String, checked: Bool, y: CGFloat) -> NSButton {
            let cb = NSButton(checkboxWithTitle: "", target: nil, action: nil)
            cb.frame = NSRect(x: 20, y: y, width: 20, height: 20)
            cb.state = checked ? .on : .off
            generalView.addSubview(cb)

            let lbl = NSButton(frame: NSRect(x: 42, y: y, width: 350, height: 20))
            lbl.isBordered = false
            lbl.setButtonType(.momentaryChange)
            let para = NSMutableParagraphStyle()
            para.alignment = .left
            lbl.attributedTitle = NSAttributedString(
                string: title,
                attributes: [
                    .foregroundColor: NSColor.white,
                    .font: NSFont.systemFont(ofSize: 12),
                    .paragraphStyle: para
                ]
            )
            lbl.target = ActionTarget.shared
            lbl.action = #selector(ActionTarget.handleClick(_:))
            ActionTarget.shared.register(button: lbl) {
                cb.state = (cb.state == .on) ? .off : .on
            }
            generalView.addSubview(lbl)
            return cb
        }

        y -= 32
        let skipCb = makeWhiteCheckbox(
            title: AppL10n.s("Skip Chromium/Orion Browsers (Use Browser Extension)", "Tarayıcıları Atla (Tarayıcı Eklentisini Kullan)"),
            checked: skipBrowsers,
            y: y
        )

        y -= 24
        let autoUpdCb = makeWhiteCheckbox(
            title: AppL10n.s("Auto-Update in Background (5m local / 1h GitHub)", "Arka Planda Otomatik Güncelle (5dk yerel / 1sa GitHub)"),
            checked: autoUpdateEnabled,
            y: y
        )

        y -= 24
        let iconCb = makeWhiteCheckbox(
            title: AppL10n.s("Show ✦ Icon Next to Selected Text", "Seçili Metnin Yanında ✦ Simgesi Göster"),
            checked: selectionIconEnabled,
            y: y
        )

        y -= 24
        let uncertainCb = makeWhiteCheckbox(
            title: AppL10n.s("Show Suggestions for Uncertain Words", "Emin Olunmayan Kelimeler İçin Öneri Göster"),
            checked: uncertainSuggestionsEnabled,
            y: y
        )

        y -= 30
        let statusLbl = makeLabel("", x: 20, y: y, w: 370, bold: false, size: 11.5)

        let permBtn = GlassActionButton(frame: NSRect(x: 20, y: 18, width: 110, height: 28))
        permBtn.title = "  " + AppL10n.s("Permissions", "İzinler")
        permBtn.target = ActionTarget.shared
        permBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: permBtn) { [weak self] in
            self?.checkAccessibility()
        }
        generalView.addSubview(permBtn)

        let updBtn = GlassActionButton(frame: NSRect(x: 138, y: 18, width: 124, height: 28))
        updBtn.title = "  " + AppL10n.s("Check Updates", "Güncelleme Denetle")
        updBtn.target = ActionTarget.shared
        updBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: updBtn) { [weak self] in
            self?.manualCheckForUpdates()
        }
        generalView.addSubview(updBtn)

        let saveBtn = GlassActionButton(frame: NSRect(x: 270, y: 18, width: 120, height: 28))
        saveBtn.title = "  " + AppL10n.s("Save Settings", "Ayarları Kaydet")
        saveBtn.isPrimaryGlass = true
        saveBtn.target = ActionTarget.shared
        saveBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: saveBtn) { [weak self] in
            guard let self = self else { return }
            let idx = max(0, min(providers.count - 1, providerPopup.indexOfSelectedItem))
            let chosenProvider = providers[idx].id
            let chosenModel = modelBox.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let chosenAskModel = askModelBox.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let chosenBase = baseUrlField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let newKey = apiKeyField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let pLang = primaryField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let sLangRaw = secondaryField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            let sLang = (sLangRaw == disabledLangLabel || sLangRaw == "None (Disabled)" || sLangRaw == "Yok (Devre Dışı)") ? "" : sLangRaw

            self.skipBrowsers = (skipCb.state == .on)
            self.autoUpdateEnabled = (autoUpdCb.state == .on)
            UserDefaults.standard.set(self.autoUpdateEnabled, forKey: "autoUpdateEnabled")
            if self.autoUpdateEnabled { self.startAutoUpdateLoop() } else { self.updateTimer?.invalidate(); self.updateTimer = nil }
            self.selectionIconEnabled = (iconCb.state == .on)
            UserDefaults.standard.set(self.selectionIconEnabled, forKey: "selectionIconEnabled")
            if !self.selectionIconEnabled { self.hideSelectionIcon() }
            self.uncertainSuggestionsEnabled = (uncertainCb.state == .on)
            UserDefaults.standard.set(self.uncertainSuggestionsEnabled, forKey: "uncertainSuggestionsEnabled")
            if !self.uncertainSuggestionsEnabled { self.hideUncertainPanel() }

            var payload: [String: Any] = [
                "type": "setConfig",
                "provider": chosenProvider,
                "customBaseUrl": chosenBase,
                "model": chosenModel.isEmpty ? (providers[idx].models.first ?? "gemini-3.5-flash-lite") : chosenModel,
                "askModel": chosenAskModel,
                "primaryLanguage": pLang.isEmpty ? "Turkish" : pLang,
                "secondaryLanguage": sLang
            ]
            if !newKey.isEmpty {
                payload["apiKey"] = newKey
                apiKeyField.stringValue = ""
                setReadablePlaceholder(apiKeyField, AppL10n.s("Saved in Keychain ✓", "Keychain'de kayıtlı ✓"))
            }
            _ = self.worker.sendSync(payload, timeoutMs: 1200)
            self.configuredPrimaryLang = pLang.isEmpty ? "Turkish" : pLang
            self.configuredSecondaryLang = sLang
            if self.configuredSecondaryLang.isEmpty && self.languageLockMode == .secondary {
                self.languageLockMode = .auto
                UserDefaults.standard.set(LanguageLockMode.auto.rawValue, forKey: "languageLockMode")
            }
            self.updateLanguageLockUI()
            statusLbl.stringValue = AppL10n.s("Settings saved ✓", "Ayarlar kaydedildi ✓")
        }
        generalView.addSubview(saveBtn)

        // --- Appearance Tab ---
        var ay = bodyFrame.height - 28
        _ = makeLabel(AppL10n.s("Color Theme (Fixed Liquid-Glass Gradient)", "Renk Teması (Sabit Liquid-Glass Geçişi)"), x: 20, y: ay, w: 370, parent: appearanceView)
        ay -= 22
        _ = makeLabel(AppL10n.s("All themes preserve the same bright-to-deep liquid glass gradient.", "Tüm temalar aynı açık-koyu liquid glass geçiş yapısını korur."), x: 20, y: ay, w: 370, bold: false, size: 11, parent: appearanceView)

        var themeButtons: [(id: String, btn: NSButton)] = []
        let opacityValueLbl = makeLabel("\(Int(round(GlassTheme.opacityScale * 100)))%", x: 330, y: bodyFrame.height - 266, w: 60, bold: true, size: 12, parent: appearanceView)
        opacityValueLbl.alignment = .right

        let opacitySlider = NSSlider(value: Double(GlassTheme.opacityScale), minValue: 0.30, maxValue: 1.00, target: ActionTarget.shared, action: #selector(ActionTarget.handleClick(_:)))
        opacitySlider.isContinuous = true
        opacitySlider.frame = NSRect(x: 20, y: bodyFrame.height - 294, width: 370, height: 22)
        appearanceView.addSubview(opacitySlider)

        func refreshLiveGlass() {
            glass.applyTheme()
            for v in [generalView, appearanceView] {
                for sub in v.subviews {
                    if let gb = sub as? GlassActionButton {
                        gb.updateAppearance()
                    }
                }
            }
            for item in themeButtons {
                let selected = (item.id == GlassTheme.themeId)
                item.btn.layer?.borderWidth = selected ? 2.0 : 0.8
                item.btn.layer?.borderColor = selected
                    ? NSColor.white.cgColor
                    : NSColor.white.withAlphaComponent(0.28).cgColor
            }
            opacitySlider.doubleValue = Double(GlassTheme.opacityScale)
            opacityValueLbl.stringValue = "\(Int(round(GlassTheme.opacityScale * 100)))%"
        }

        ay -= 42
        let colW: CGFloat = 179
        let rowH: CGFloat = 46
        for (idx, preset) in GlassTheme.presets.enumerated() {
            let col = idx % 2
            let row = idx / 2
            let bx = 20 + CGFloat(col) * (colW + 12)
            let by = ay - CGFloat(row) * (rowH + 10)
            let swatch = NSButton(frame: NSRect(x: bx, y: by, width: colW, height: rowH))
            swatch.isBordered = false
            swatch.wantsLayer = true
            swatch.layer?.cornerRadius = 10
            swatch.layer?.masksToBounds = true
            let grad = CAGradientLayer()
            grad.frame = swatch.bounds
            grad.colors = [
                NSColor(calibratedRed: preset.topRGB.0, green: preset.topRGB.1, blue: preset.topRGB.2, alpha: 0.85).cgColor,
                NSColor(calibratedRed: preset.bottomRGB.0, green: preset.bottomRGB.1, blue: preset.bottomRGB.2, alpha: 0.92).cgColor
            ]
            grad.startPoint = CGPoint(x: 0.0, y: 1.0)
            grad.endPoint = CGPoint(x: 1.0, y: 0.0)
            swatch.layer?.insertSublayer(grad, at: 0)
            let para = NSMutableParagraphStyle()
            para.alignment = .center
            swatch.attributedTitle = NSAttributedString(
                string: preset.localizedName,
                attributes: [
                    .foregroundColor: NSColor.white,
                    .font: NSFont.systemFont(ofSize: 11.5, weight: .semibold),
                    .paragraphStyle: para
                ]
            )
            swatch.target = ActionTarget.shared
            swatch.action = #selector(ActionTarget.handleClick(_:))
            ActionTarget.shared.register(button: swatch) {
                GlassTheme.themeId = preset.id
                refreshLiveGlass()
            }
            appearanceView.addSubview(swatch)
            themeButtons.append((preset.id, swatch))
        }

        _ = makeLabel(AppL10n.s("Liquid Glass Strength (Opacity)", "Liquid Glass Gücü (Opaklık)"), x: 20, y: bodyFrame.height - 266, w: 300, parent: appearanceView)
        _ = makeLabel(AppL10n.s("Lower = more transparent glass, higher = deeper color tint.", "Düşük = daha şeffaf cam, yüksek = daha yoğun renk."), x: 20, y: bodyFrame.height - 318, w: 370, bold: false, size: 11, parent: appearanceView)

        ActionTarget.shared.register(button: opacitySlider) {
            GlassTheme.opacityScale = CGFloat(opacitySlider.doubleValue)
            refreshLiveGlass()
        }

        let resetBtn = GlassActionButton(frame: NSRect(x: 20, y: 18, width: 170, height: 28))
        resetBtn.title = "  " + AppL10n.s("Reset to Default", "Varsayılana Sıfırla")
        resetBtn.target = ActionTarget.shared
        resetBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: resetBtn) {
            GlassTheme.resetToDefault()
            refreshLiveGlass()
        }
        appearanceView.addSubview(resetBtn)

        refreshLiveGlass()

        settingsWindow = win
        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
    }

    @objc private func toggleAutoCorrect() {
        autoCorrectEnabled.toggle()
        toggleItem.state = autoCorrectEnabled ? .on : .off
        statusItem.button?.appearsDisabled = !autoCorrectEnabled
        wordBuffer = ""
        lastUndo = nil
    }

    @objc private func toggleSkipBrowsers() {
        skipBrowsers.toggle()
        skipBrowsersItem?.state = skipBrowsers ? .on : .off
        wordBuffer = ""
    }

    @objc private func promptApiKey() {
        _ = promptAndSaveApiKeyToKeychain()
    }

    @discardableResult
    private func promptAndSaveApiKeyToKeychain() -> Bool {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Gemini API Key"
        alert.informativeText = "Saved securely in your macOS Keychain (TextAITools-Gemini-API-Key). Never stored in plaintext."
        alert.addButton(withTitle: "Save to Keychain")
        alert.addButton(withTitle: "Cancel")

        let input = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        input.placeholderString = "AIza..."
        alert.accessoryView = input

        if alert.runModal() == .alertFirstButtonReturn {
            let key = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !key.isEmpty {
                _ = worker.sendSync(["type": "setConfig", "apiKey": key], timeoutMs: 1000)
                return true
            }
        }
        return false
    }

    @objc private func checkAccessibility() {
        let trusted = AXIsProcessTrusted()
        if !trusted {
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(opts)
        }
        if #available(macOS 10.15, *) {
            if !CGPreflightListenEventAccess() {
                CGRequestListenEventAccess()
            }
        }
        if eventTap == nil {
            startEventTap()
        }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        if eventTap != nil && AXIsProcessTrusted() {
            alert.messageText = "System-Wide Auto-Correct Active ✓"
            alert.informativeText = "Accessibility & Keyboard Tap are active. Note: Chrome/Opera are skipped by default so the browser extension handles them."
        } else {
            alert.messageText = "Permission Required"
            alert.informativeText = "In System Settings → Privacy & Security, turn ON 'Text AI Tools' under BOTH Accessibility AND Input Monitoring (Giriş İzleme). If it's already ON, remove it with '-' and re-add ~/Applications/TextAIToolsMac.app."
        }
        alert.runModal()
    }

    @objc private func quitApp() {
        updateTimer?.invalidate()
        updateTimer = nil
        NSApp.terminate(nil)
    }

    @objc private func toggleAutoUpdate() {
        autoUpdateEnabled.toggle()
        UserDefaults.standard.set(autoUpdateEnabled, forKey: "autoUpdateEnabled")
        autoUpdateItem?.state = autoUpdateEnabled ? .on : .off
        if autoUpdateEnabled {
            startAutoUpdateLoop()
        } else {
            updateTimer?.invalidate()
            updateTimer = nil
        }
    }

    @objc private func manualCheckForUpdates() {
        checkForUpdates(manual: true)
    }

    private func startAutoUpdateLoop() {
        updateTimer?.invalidate()
        updateTimer = nil
        guard autoUpdateEnabled else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) { [weak self] in
            guard let self = self, self.autoUpdateEnabled else { return }
            self.checkForUpdates(manual: false)
        }
        updateTimer = Timer.scheduledTimer(withTimeInterval: 300.0, repeats: true) { [weak self] _ in
            self?.checkForUpdates(manual: false)
        }
    }

    private func fileModDate(_ relativePath: String) -> Date? {
        let full = (rootDir as NSString).appendingPathComponent(relativePath)
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: full) else { return nil }
        return attrs[.modificationDate] as? Date
    }

    private func runSyncCommand(_ launchPath: String, _ args: [String], cwd: String) -> (Int32, String) {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: launchPath)
        proc.arguments = args
        proc.currentDirectoryURL = URL(fileURLWithPath: cwd)
        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = pipe
        do {
            try proc.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            proc.waitUntilExit()
            let out = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return (proc.terminationStatus, out)
        } catch {
            return (-1, error.localizedDescription)
        }
    }

    private func checkForUpdates(manual: Bool) {
        guard !rootDir.isEmpty else { return }
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            if self.isUpdating { return }
            self.isUpdating = true
            defer { self.isUpdating = false }

            // 1. Pull origin/main cleanly if working tree has no local edits (at most once per hour unless manual)
            let gitDir = (self.rootDir as NSString).appendingPathComponent(".git")
            let shouldFetchRemote = manual || Date().timeIntervalSince(self.lastRemoteFetchAt) >= 3600.0
            if shouldFetchRemote && FileManager.default.fileExists(atPath: gitDir) {
                self.lastRemoteFetchAt = Date()
                let (stCode, stOut) = self.runSyncCommand("/usr/bin/git", ["status", "--porcelain"], cwd: self.rootDir)
                if stCode == 0 && stOut.isEmpty {
                    let (fetchCode, _) = self.runSyncCommand("/usr/bin/git", ["fetch", "origin", "main", "--quiet"], cwd: self.rootDir)
                    if fetchCode == 0 {
                        let (cntCode, cntOut) = self.runSyncCommand("/usr/bin/git", ["rev-list", "HEAD..origin/main", "--count"], cwd: self.rootDir)
                        if cntCode == 0, let ahead = Int(cntOut), ahead > 0 {
                            _ = self.runSyncCommand("/usr/bin/git", ["pull", "--ff-only", "origin", "main"], cwd: self.rootDir)
                        }
                    }
                }
            }

            // 2. Check if native Swift / icon / build script changed vs running binary
            let exeDate: Date = {
                if let exeURL = Bundle.main.executableURL,
                   let attrs = try? FileManager.default.attributesOfItem(atPath: exeURL.path),
                   let d = attrs[.modificationDate] as? Date {
                    return d
                }
                return Date.distantFuture
            }()

            let nativeFiles = ["macos/TextAIToolsMac.swift", "macos/build.sh", "icons/icon1024.png"]
            let needsRebuild = nativeFiles.contains { rel in
                if let m = self.fileModDate(rel) { return m > exeDate }
                return false
            }

            if needsRebuild {
                self.triggerBackgroundRebuildAndRelaunch()
                return
            }

            // 3. Check if JS worker / engine files changed vs worker start time
            let jsFiles = [
                "macos/engine-worker.mjs",
                "shared/actions.js",
                "content/spellcheck-engine.js",
                "content/turkish-morphology.js",
                "content/turkish-deasciifier.js",
                "content/language-registry.js",
                "content/personal-model.js"
            ]
            let workerDate = self.worker.startedAt
            let needsWorkerRestart = jsFiles.contains { rel in
                if let m = self.fileModDate(rel) { return m > workerDate }
                return false
            }

            if needsWorkerRestart {
                DispatchQueue.main.async {
                    self.worker.restart()
                    if manual {
                        self.showUpdateAlert(title: "Engine Reloaded ✓", message: "Updated JavaScript engine files were reloaded in the background without restarting the app.")
                    }
                }
                return
            }

            if manual {
                DispatchQueue.main.async {
                    self.showUpdateAlert(title: "You're Up to Date ✓", message: "No new updates found in GitHub (origin/main) or local source files.")
                }
            }
        }
    }

    private func showUpdateAlert(title: String, message: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.runModal()
    }

    private func triggerBackgroundRebuildAndRelaunch() {
        let appBundle = Bundle.main.bundleURL.path
        let outDir = (appBundle as NSString).deletingLastPathComponent
        let pid = ProcessInfo.processInfo.processIdentifier

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/bin/bash")
        proc.arguments = [
            "-c",
            "nohup /bin/bash -c 'sleep 0.2; if bash \"$TAIT_ROOT/macos/build.sh\" \"$TAIT_OUT\" >/tmp/text-ai-tools-update.log 2>&1; then kill \"$TAIT_PID\" 2>/dev/null || true; sleep 0.4; open \"$TAIT_BUNDLE\"; fi' >/dev/null 2>&1 &"
        ]
        var env = ProcessInfo.processInfo.environment
        env["TAIT_ROOT"] = rootDir
        env["TAIT_OUT"] = outDir
        env["TAIT_BUNDLE"] = appBundle
        env["TAIT_PID"] = "\(pid)"
        proc.environment = env
        try? proc.run()
        proc.waitUntilExit()
    }

    private func updatePermissionUI() {
        let missing = !AXIsProcessTrusted() || eventTap == nil
        if let permItem = permissionMenuItem {
            permItem.isHidden = !missing
            permItem.title = !AXIsProcessTrusted()
                ? AppL10n.s("Accessibility Permission Required — Open Settings", "Erişilebilirlik İzni Gerekli — Ayarları Aç")
                : AppL10n.s("Input Monitoring Permission Required — Open Settings", "Giriş İzleme İzni Gerekli — Ayarları Aç")
        }
    }

    @objc private func openPermissionSettings() {
        let urlString: String
        if !AXIsProcessTrusted() {
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(opts)
            urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        } else {
            if #available(macOS 10.15, *) {
                CGRequestListenEventAccess()
            }
            urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
        }
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
        startPermissionPollingTimer()
    }

    private func requestAccessibilityIfNeeded() {
        if !AXIsProcessTrusted() {
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(opts)
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        } else if #available(macOS 10.15, *), !CGPreflightListenEventAccess() {
            CGRequestListenEventAccess()
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    private func isFocusedFieldSecure() -> Bool {
        let sys = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(sys, 0.05)
        var focusedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(sys, kAXFocusedUIElementAttribute as CFString, &focusedRef) == .success,
              let focused = focusedRef else {
            return false
        }
        let axEl = focused as! AXUIElement
        AXUIElementSetMessagingTimeout(axEl, 0.05)
        var roleRef: CFTypeRef?
        if AXUIElementCopyAttributeValue(axEl, kAXRoleAttribute as CFString, &roleRef) == .success,
           let role = roleRef as? String {
            return role == "AXSecureTextField"
        }
        return false
    }

    private func startEventTap() {
        let mask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.flagsChanged.rawValue)

        let refcon = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: { (_, type, event, refcon) -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let delegate = Unmanaged<AppDelegate>.fromOpaque(refcon).takeUnretainedValue()
                return delegate.handleCGEvent(type: type, event: event)
            },
            userInfo: refcon
        ) else {
            statusItem.button?.title = "⚠"
            statusMenuItem?.title = "Status: Needs Accessibility / Input Monitoring"
            NSLog("TextAIToolsMac: CGEvent.tapCreate failed — grant Accessibility/Input Monitoring permission and relaunch.")
            return
        }

        self.eventTap = tap
        updateLanguageLockUI()
        statusItem.button?.appearsDisabled = !autoCorrectEnabled
        statusMenuItem?.title = "Status: Active (System-Wide)"
        updatePermissionUI()
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    private func handleCGEvent(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }

        if event.getIntegerValueField(.eventSourceUserData) == TAIT_MAGIC_USERDATA {
            return Unmanaged.passUnretained(event)
        }

        if type == .flagsChanged {
            let flags = event.flags
            let fnAndCtrl = flags.contains(.maskSecondaryFn)
                && flags.contains(.maskControl)
                && !flags.contains(.maskCommand)
                && !flags.contains(.maskAlternate)
                && !flags.contains(.maskShift)
            if fnAndCtrl {
                if !fnControlLatch && !isRecordingHotkey {
                    fnControlLatch = true
                    DispatchQueue.main.async { [weak self] in
                        self?.cycleLanguageLock(showToast: true)
                    }
                }
            } else {
                fnControlLatch = false
            }
            return Unmanaged.passUnretained(event)
        }

        if type == .leftMouseDown || type == .rightMouseDown {
            wordBuffer = ""
            lastUndo = nil
            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown, autoCorrectEnabled else {
            return Unmanaged.passUnretained(event)
        }

        let frontBundle = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        if frontBundle != lastAppBundleId {
            lastAppBundleId = frontBundle
            wordBuffer = ""
            contextTokens = []
            lastUndo = nil
            if uncertainState != nil {
                DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
            }
        }

        if ignoredTerminals.contains(frontBundle) || (skipBrowsers && browserBundleIds.contains(frontBundle)) {
            return Unmanaged.passUnretained(event)
        }

        let flags = event.flags
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)

        // Global Hotkey check (customizable, defaults to Right Cmd + .)
        if !isRecordingHotkey && matchesHotkey(keyCode: keyCode, flags: flags, event: event) {
            wordBuffer = ""
            lastUndo = nil
            DispatchQueue.main.async { [weak self] in
                self?.triggerGlobalSelectionMenu()
            }
            return nil
        }

        // Cmd+Z immediate undo after auto-correct
        if flags.contains(.maskCommand) && !flags.contains(.maskShift) && keyCode == 6 /* Z */ {
            if let undo = lastUndo, Date().timeIntervalSince(undo.timestamp) < 12.0 {
                lastUndo = nil
                replaceWordSmart(
                    original: undo.correctedWord + undo.boundaryChar,
                    with: undo.originalWord + undo.boundaryChar,
                    allowOptionWordDelete: false
                )
                worker.sendAsync(["type": "recordUndo", "originalWord": undo.originalWord, "correctedWord": undo.correctedWord]) { _ in }
                return nil
            }
            wordBuffer = ""
            return Unmanaged.passUnretained(event)
        }

        if flags.contains(.maskCommand) || flags.contains(.maskControl) || flags.contains(.maskAlternate) {
            wordBuffer = ""
            lastUndo = nil
            if uncertainState != nil {
                DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
            }
            return Unmanaged.passUnretained(event)
        }

        // Left / Right Arrow keys cycle between suggestions when the horizontal bar is visible.
        if (keyCode == 123 || keyCode == 124), uncertainState != nil {
            let delta = (keyCode == 124) ? 1 : -1
            DispatchQueue.main.async { [weak self] in
                self?.moveUncertainSelection(delta: delta)
            }
            return nil
        }

        // Tab accepts the currently selected suggestion when the horizontal bar is visible (and passes through normally otherwise).
        if keyCode == 48, let state = uncertainState, !state.candidates.isEmpty {
            let idx = max(0, min(state.candidates.count - 1, state.selectedIndex))
            let chosen = state.candidates[idx]
            wordBuffer = ""
            lastUndo = nil
            uncertainState = nil
            DispatchQueue.main.async { [weak self] in
                self?.applyUncertainCandidate(chosen, state: state)
            }
            return nil
        }

        // Esc closes the horizontal bar without modifying text (and passes through normally otherwise).
        if keyCode == 53, uncertainState != nil {
            wordBuffer = ""
            lastUndo = nil
            uncertainState = nil
            DispatchQueue.main.async { [weak self] in
                self?.hideUncertainPanel()
            }
            return nil
        }

        // Navigation / escape keys reset buffer
        let navKeyCodes: Set<Int64> = [48 /* Tab */, 53 /* Esc */, 123, 124, 125, 126 /* Arrows */, 115, 119, 116, 121]
        if navKeyCodes.contains(keyCode) {
            wordBuffer = ""
            lastUndo = nil
            if uncertainState != nil {
                DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
            }
            return Unmanaged.passUnretained(event)
        }

        // Backspace
        if keyCode == 51 {
            if let undo = lastUndo, Date().timeIntervalSince(undo.timestamp) < 12.0, wordBuffer.isEmpty {
                lastUndo = nil
                replaceWordSmart(
                    original: undo.correctedWord + undo.boundaryChar,
                    with: undo.originalWord + undo.boundaryChar,
                    allowOptionWordDelete: false
                )
                worker.sendAsync(["type": "recordUndo", "originalWord": undo.originalWord, "correctedWord": undo.correctedWord]) { _ in }
                return nil
            }
            if !wordBuffer.isEmpty {
                wordBuffer.removeLast()
            }
            if let state = uncertainState {
                if state.isSelectionMode {
                    DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
                } else {
                    let appName = frontBundle.isEmpty ? "macos" : frontBundle
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.025) { [weak self] in
                        self?.refreshUncertainFromCaret(appName: appName)
                    }
                }
            }
            return Unmanaged.passUnretained(event)
        }

        // Extract typed Unicode character(s)
        var actualLen = 0
        var chars = [UniChar](repeating: 0, count: 8)
        event.keyboardGetUnicodeString(maxStringLength: 8, actualStringLength: &actualLen, unicodeString: &chars)
        guard actualLen > 0 else {
            return Unmanaged.passUnretained(event)
        }
        let typed = String(utf16CodeUnits: chars, count: actualLen)

        if typed.count == 1, let ch = typed.first, boundaryChars.contains(ch) {
            if uncertainState != nil {
                // Continuing past the word with Space/Enter/punctuation silently dismisses the bar without touching the word.
                wordBuffer = ""
                lastUndo = nil
                uncertainState = nil
                DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
                return Unmanaged.passUnretained(event)
            }
            let isReturnKey = (ch == "\r" || ch == "\n" || keyCode == 36 || keyCode == 76)
            let isSecure = isFocusedFieldSecure()
            // Sync partial wordBuffer (e.g. after Backspace/arrow/click editing mid-word) from AX if available.
            var resolvedWord = wordBuffer
            if !isSecure, let axWord = focusedWordBeforeCaret(), !axWord.isEmpty {
                if resolvedWord.isEmpty || (axWord.count > resolvedWord.count && axWord.hasSuffix(resolvedWord)) {
                    resolvedWord = axWord
                }
            }
            if resolvedWord.count >= 2 && !isSecure {
                let currentWord = resolvedWord
                let appName = frontBundle.isEmpty ? "macos" : frontBundle
                let resp = worker.sendSync(checkWordPayload(word: currentWord, appName: appName), timeoutMs: 80)

                wordBuffer = ""
                let detectedLang = (resp?["detectedLang"] as? String) ?? ""
                if let resp = resp,
                   let decision = resp["decision"] as? String,
                   decision == "auto_correct",
                   let replacement = resp["replacement"] as? String,
                   replacement != currentWord {
                    if isReturnKey {
                        contextTokens = []
                        recentDetectedLangs = []
                        lastUndo = nil
                        replaceWordSmart(original: currentWord, with: replacement, allowOptionWordDelete: true)
                        let returnKeyCode: CGKeyCode = (keyCode == 76) ? 76 : 36
                        let returnFlags = flags
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.015) { [weak self] in
                            self?.postKey(virtualKey: returnKeyCode, flags: returnFlags)
                        }
                        return nil
                    }
                    pushContextToken(replacement, detectedLang: detectedLang)
                    lastUndo = UndoRecord(
                        originalWord: currentWord,
                        correctedWord: replacement,
                        boundaryChar: typed,
                        timestamp: Date()
                    )
                    replaceWordSmart(original: currentWord, with: replacement + typed, allowOptionWordDelete: true)
                    return nil
                } else if !isReturnKey,
                          uncertainSuggestionsEnabled,
                          let resp = resp,
                          let decision = resp["decision"] as? String,
                          decision == "uncertain",
                          let rawCands = resp["candidates"] as? [[String: Any]] {
                    var seen = Set<String>()
                    let candWords: [String] = rawCands.compactMap { item in
                        guard let w = item["word"] as? String, !w.isEmpty, w != currentWord, seen.insert(w).inserted else { return nil }
                        return w
                    }
                    pushContextToken(currentWord, detectedLang: detectedLang)
                    lastUndo = nil
                    if !candWords.isEmpty {
                        let frontApp = NSWorkspace.shared.frontmostApplication
                        DispatchQueue.main.async { [weak self] in
                            guard let self = self else { return }
                            self.showUncertainPanel(
                                originalWord: currentWord,
                                boundaryChar: typed,
                                candidates: Array(candWords.prefix(3)),
                                isSelectionMode: false,
                                targetApp: frontApp,
                                appName: appName,
                                anchorRect: self.getFocusedSelectionScreenRect() ?? self.getFocusedElementFrameRect()
                            )
                        }
                    }
                } else {
                    if isReturnKey {
                        contextTokens = []
                        recentDetectedLangs = []
                    } else {
                        pushContextToken(currentWord, detectedLang: detectedLang)
                    }
                    lastUndo = nil
                }
            } else {
                wordBuffer = ""
                if isReturnKey {
                    contextTokens = []
                    recentDetectedLangs = []
                }
                lastUndo = nil
            }
            return Unmanaged.passUnretained(event)
        }

        // Accumulate word characters (letters, digits, apostrophe, hyphen)
        if typed.range(of: "^[\\p{L}\\p{N}'\\u2019-]+$", options: .regularExpression) != nil {
            lastUndo = nil
            if wordBuffer.count < 48 {
                wordBuffer += typed
            }
            if let state = uncertainState {
                if state.isSelectionMode {
                    DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
                } else {
                    let appName = frontBundle.isEmpty ? "macos" : frontBundle
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.025) { [weak self] in
                        self?.refreshUncertainFromCaret(appName: appName)
                    }
                }
            }
        } else {
            wordBuffer = ""
            lastUndo = nil
            if uncertainState != nil {
                DispatchQueue.main.async { [weak self] in self?.hideUncertainPanel() }
            }
        }

        return Unmanaged.passUnretained(event)
    }

    private func syncConfiguredLanguagesFromWorker() {
        let cfgResp = worker.sendSync(["type": "getConfig"], timeoutMs: 800)
        let cfg = (cfgResp?["config"] as? [String: Any]) ?? [:]
        let p = ((cfg["primaryLanguage"] as? String) ?? "Turkish").trimmingCharacters(in: .whitespacesAndNewlines)
        let s = ((cfg["secondaryLanguage"] as? String) ?? "English").trimmingCharacters(in: .whitespacesAndNewlines)
        configuredPrimaryLang = p.isEmpty ? "Turkish" : p
        configuredSecondaryLang = s
        if configuredSecondaryLang.isEmpty && languageLockMode == .secondary {
            languageLockMode = .auto
        }
    }

    private func shortLangCode(_ name: String) -> String {
        let lower = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let map: [String: String] = [
            "turkish": "TR", "türkçe": "TR", "tr": "TR",
            "english": "EN", "ingilizce": "EN", "en": "EN",
            "german": "DE", "deutsch": "DE", "almanca": "DE", "de": "DE",
            "french": "FR", "français": "FR", "fransızca": "FR", "fr": "FR",
            "spanish": "ES", "español": "ES", "ispanyolca": "ES", "es": "ES",
            "italian": "IT", "italiano": "IT", "italyanca": "IT", "it": "IT",
            "portuguese": "PT", "português": "PT", "portekizce": "PT", "pt": "PT",
            "russian": "RU", "русский": "RU", "rusça": "RU", "ru": "RU",
            "arabic": "AR", "arapça": "AR", "ar": "AR",
            "japanese": "JA", "japonca": "JA", "ja": "JA",
            "korean": "KO", "korece": "KO", "ko": "KO",
            "chinese": "ZH", "çince": "ZH", "zh": "ZH"
        ]
        if let code = map[lower] { return code }
        let prefix = String(lower.prefix(2)).uppercased()
        return prefix.isEmpty ? "??" : prefix
    }

    private func labelForLockMode(_ mode: LanguageLockMode) -> String {
        switch mode {
        case .auto: return "Auto"
        case .primary: return shortLangCode(configuredPrimaryLang)
        case .secondary: return shortLangCode(configuredSecondaryLang)
        }
    }

    private func checkWordPayload(word: String, appName: String) -> [String: Any] {
        var payload: [String: Any] = [
            "type": "checkWord",
            "word": word,
            "appName": appName
        ]
        switch languageLockMode {
        case .auto:
            payload["contextTokens"] = contextTokens
        case .primary:
            payload["primaryLang"] = configuredPrimaryLang
            payload["secondaryLang"] = ""
            payload["contextTokens"] = []
        case .secondary:
            payload["primaryLang"] = configuredSecondaryLang.isEmpty ? configuredPrimaryLang : configuredSecondaryLang
            payload["secondaryLang"] = ""
            payload["contextTokens"] = []
        }
        return payload
    }

    @objc private func selectLanguageLock(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let mode = LanguageLockMode(rawValue: raw) else { return }
        if mode == .secondary && configuredSecondaryLang.isEmpty { return }
        setLanguageLockMode(mode, showToast: false)
    }

    @objc private func cycleLanguageLockAction() {
        cycleLanguageLock(showToast: true)
    }

    private func cycleLanguageLock(showToast: Bool) {
        let hasSecondary = !configuredSecondaryLang.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let nextMode: LanguageLockMode
        switch languageLockMode {
        case .auto:
            nextMode = .primary
        case .primary:
            nextMode = hasSecondary ? .secondary : .auto
        case .secondary:
            nextMode = .auto
        }
        setLanguageLockMode(nextMode, showToast: showToast)
    }

    private var languageLockToastWork: DispatchWorkItem?
    private var languageLockToastPanel: NSPanel?

    private func setLanguageLockMode(_ mode: LanguageLockMode, showToast: Bool) {
        languageLockMode = mode
        UserDefaults.standard.set(mode.rawValue, forKey: "languageLockMode")
        contextTokens = []
        recentDetectedLangs = []
        hideUncertainPanel()
        updateLanguageLockUI()
        if showToast {
            let anchor = getFocusedSelectionScreenRect() ?? getFocusedElementFrameRect()
            showLanguageLockPill(labelForLockMode(mode), anchorRect: anchor)
        }
    }

    private func showLanguageLockPill(_ label: String, anchorRect: NSRect?) {
        languageLockToastWork?.cancel()
        languageLockToastPanel?.close()
        languageLockToastPanel = nil

        let font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        let tw = ceil((label as NSString).size(withAttributes: [.font: font]).width)
        let width = max(36, tw + 16)
        let height: CGFloat = 22

        var origin: NSPoint
        if let r = anchorRect {
            origin = NSPoint(x: r.minX, y: r.minY - height - 4)
        } else {
            let mouse = NSEvent.mouseLocation
            origin = NSPoint(x: mouse.x + 8, y: mouse.y - height - 8)
        }
        let refPoint = anchorRect?.origin ?? NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { $0.frame.contains(refPoint) }) ?? NSScreen.main
        if let vf = screen?.visibleFrame {
            origin.x = max(vf.minX + 6, min(vf.maxX - width - 6, origin.x))
            if origin.y < vf.minY + 6, let r = anchorRect {
                origin.y = r.maxY + 4
            }
            origin.y = max(vf.minY + 6, min(vf.maxY - height - 6, origin.y))
        }

        let panel = SelectionIconPanel(
            contentRect: NSRect(x: origin.x, y: origin.y, width: width, height: height),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false

        let glass = LiquidGlassContainer(frame: NSRect(x: 0, y: 0, width: width, height: height))
        glass.autoresizingMask = [.width, .height]
        glass.layer?.cornerRadius = height / 2

        let lbl = NSTextField(labelWithString: label)
        lbl.font = font
        lbl.textColor = .white
        lbl.alignment = .center
        lbl.frame = NSRect(x: 0, y: (height - 15) / 2, width: width, height: 15)
        glass.addSubview(lbl)

        panel.contentView = glass
        panel.orderFrontRegardless()
        languageLockToastPanel = panel

        let work = DispatchWorkItem { [weak self, weak panel] in
            panel?.close()
            if self?.languageLockToastPanel === panel {
                self?.languageLockToastPanel = nil
            }
        }
        languageLockToastWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9, execute: work)
    }

    private func updateLanguageLockUI() {
        let activeLabel = labelForLockMode(languageLockMode)
        let pCode = shortLangCode(configuredPrimaryLang)
        let hasSecondary = !configuredSecondaryLang.isEmpty
        let sCode = hasSecondary ? shortLangCode(configuredSecondaryLang) : ""

        languageLockMenuItem?.title = AppL10n.s("Language Lock: \(activeLabel)", "Dil Kilidi: \(activeLabel)")
        langModeItems[.auto]?.title = hasSecondary
            ? "Auto (\(pCode) / \(sCode))"
            : "Auto (\(pCode))"
        langModeItems[.primary]?.title = AppL10n.s("\(pCode) (\(configuredPrimaryLang) Only)", "\(pCode) (Yalnızca \(configuredPrimaryLang))")
        if let secItem = langModeItems[.secondary] {
            secItem.isHidden = !hasSecondary
            secItem.isEnabled = hasSecondary
            if hasSecondary {
                secItem.title = AppL10n.s("\(sCode) (\(configuredSecondaryLang) Only)", "\(sCode) (Yalnızca \(configuredSecondaryLang))")
            }
        }
        for (mode, item) in langModeItems {
            item.state = (mode == languageLockMode) ? .on : .off
        }
        if let btn = statusItem?.button {
            btn.title = (languageLockMode == .auto) ? "" : " \(activeLabel)"
        }
    }

    private func pushContextToken(_ tok: String, detectedLang: String = "") {
        contextTokens.append(tok)
        if contextTokens.count > 3 {
            contextTokens.removeFirst(contextTokens.count - 3)
        }
        if !detectedLang.isEmpty {
            recentDetectedLangs.append(detectedLang)
            if recentDetectedLangs.count > 3 {
                recentDetectedLangs.removeFirst(recentDetectedLangs.count - 3)
            }
            let pCodeLower = shortLangCode(configuredPrimaryLang).lowercased()
            // Shift context immediately when user writes 2 consecutive non-primary (e.g. secondary) words.
            if recentDetectedLangs.count >= 2 && recentDetectedLangs.suffix(2).allSatisfy({ $0 != pCodeLower }) {
                if contextTokens.count > 2 {
                    contextTokens = Array(contextTokens.suffix(2))
                }
            }
        }
    }

    private func replaceWordSmart(original: String, with replacement: String, allowOptionWordDelete: Bool) {
        // Compute common character prefix so unchanged leading letters are never deleted
        let origChars = Array(original)
        let repChars = Array(replacement)
        var common = 0
        while common < origChars.count && common < repChars.count && origChars[common] == repChars[common] {
            common += 1
        }
        let diffDeleteCount = origChars.count - common
        let repSuffix = String(repChars[common...])

        if diffDeleteCount <= 3 {
            replacePreviousChars(deleteCount: diffDeleteCount, with: repSuffix)
            return
        }

        // For 4+ char deletions of a pure letter word, use single Option+Backspace instead of N Backspaces
        let isPureLetters = original.range(of: "^\\p{L}+$", options: .regularExpression) != nil
        if allowOptionWordDelete && isPureLetters {
            postKey(virtualKey: 51, flags: .maskAlternate)
            postUnicodeString(replacement)
            return
        }

        replacePreviousChars(deleteCount: diffDeleteCount, with: repSuffix)
    }

    private func postUnicodeString(_ text: String) {
        let src = CGEventSource(stateID: .privateState)
        let utf16 = Array(text.utf16)
        let chunkSize = 16
        var idx = 0
        while idx < utf16.count {
            let end = min(utf16.count, idx + chunkSize)
            var slice = Array(utf16[idx..<end])
            if let down = CGEvent(keyboardEventSource: src, virtualKey: 0, keyDown: true),
               let up = CGEvent(keyboardEventSource: src, virtualKey: 0, keyDown: false) {
                down.flags = []
                up.flags = []
                down.keyboardSetUnicodeString(stringLength: slice.count, unicodeString: &slice)
                up.keyboardSetUnicodeString(stringLength: slice.count, unicodeString: &slice)
                down.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
                up.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
                down.post(tap: .cghidEventTap)
                up.post(tap: .cghidEventTap)
            }
            idx = end
        }
    }

    private func replacePreviousChars(deleteCount: Int, with replacement: String) {
        let src = CGEventSource(stateID: .privateState)
        for _ in 0..<deleteCount {
            if let down = CGEvent(keyboardEventSource: src, virtualKey: 51, keyDown: true),
               let up = CGEvent(keyboardEventSource: src, virtualKey: 51, keyDown: false) {
                down.flags = []
                up.flags = []
                down.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
                up.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
                down.post(tap: .cghidEventTap)
                up.post(tap: .cghidEventTap)
            }
        }
        postUnicodeString(replacement)
    }

    // MARK: - Global Hotkey (Right Cmd + .) Selection Menu

    private func postKey(virtualKey: CGKeyCode, flags: CGEventFlags) {
        let src = CGEventSource(stateID: .privateState)
        if let down = CGEvent(keyboardEventSource: src, virtualKey: virtualKey, keyDown: true),
           let up = CGEvent(keyboardEventSource: src, virtualKey: virtualKey, keyDown: false) {
            down.flags = flags
            up.flags = flags
            down.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
            up.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
            down.post(tap: .cghidEventTap)
            up.post(tap: .cghidEventTap)
        }
    }

    private func postCommandKey(virtualKey: CGKeyCode) {
        let src = CGEventSource(stateID: .privateState)
        if let down = CGEvent(keyboardEventSource: src, virtualKey: virtualKey, keyDown: true),
           let up = CGEvent(keyboardEventSource: src, virtualKey: virtualKey, keyDown: false) {
            down.flags = .maskCommand
            up.flags = .maskCommand
            down.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
            up.setIntegerValueField(.eventSourceUserData, value: TAIT_MAGIC_USERDATA)
            down.post(tap: .cghidEventTap)
            up.post(tap: .cghidEventTap)
        }
    }

    private func enableManualAXIfNeeded(for app: NSRunningApplication?) {
        guard let pid = app?.processIdentifier, !manualAXEnabledPids.contains(pid) else { return }
        manualAXEnabledPids.insert(pid)
        let appEl = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(appEl, 0.03)
        _ = AXUIElementSetAttributeValue(appEl, "AXManualAccessibility" as CFString, kCFBooleanTrue)
        _ = AXUIElementSetAttributeValue(appEl, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
    }

    private func getFocusedElementFrameRect() -> NSRect? {
        let sys = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(sys, 0.04)
        var focusedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(sys, kAXFocusedUIElementAttribute as CFString, &focusedRef) == .success,
              let focused = focusedRef else { return nil }
        let axEl = focused as! AXUIElement
        AXUIElementSetMessagingTimeout(axEl, 0.04)
        var posRef: CFTypeRef?
        var sizeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axEl, kAXPositionAttribute as CFString, &posRef) == .success,
              AXUIElementCopyAttributeValue(axEl, kAXSizeAttribute as CFString, &sizeRef) == .success,
              let pVal = posRef, let sVal = sizeRef else { return nil }
        var pt = CGPoint.zero
        var sz = CGSize.zero
        guard AXValueGetValue(pVal as! AXValue, .cgPoint, &pt),
              AXValueGetValue(sVal as! AXValue, .cgSize, &sz),
              sz.width > 0 || sz.height > 0 else { return nil }
        let primaryHeight = NSScreen.screens.first?.frame.height ?? CGDisplayBounds(CGMainDisplayID()).height
        let cocoaY = primaryHeight - pt.y - sz.height
        return NSRect(x: pt.x, y: cocoaY, width: min(sz.width, 160), height: sz.height)
    }

    private func getFocusedSelectionScreenRect() -> NSRect? {
        enableManualAXIfNeeded(for: NSWorkspace.shared.frontmostApplication)
        let sys = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(sys, 0.05)
        var focusedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(sys, kAXFocusedUIElementAttribute as CFString, &focusedRef) == .success,
              let focused = focusedRef else {
            return nil
        }
        let axEl = focused as! AXUIElement
        AXUIElementSetMessagingTimeout(axEl, 0.05)
        var rangeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axEl, kAXSelectedTextRangeAttribute as CFString, &rangeRef) == .success,
              let rangeVal = rangeRef else {
            return nil
        }
        var rangeValToMeasure = rangeVal
        var cfRange = CFRange(location: 0, length: 0)
        let hasCFRange = AXValueGetValue(rangeVal as! AXValue, .cfRange, &cfRange)
        if hasCFRange, cfRange.length > 1 {
            var endRange = CFRange(location: cfRange.location + cfRange.length - 1, length: 1)
            if let endVal = AXValueCreate(.cfRange, &endRange) {
                rangeValToMeasure = endVal
            }
        }
        var boundsRef: CFTypeRef?
        var ok = AXUIElementCopyParameterizedAttributeValue(
            axEl,
            kAXBoundsForRangeParameterizedAttribute as CFString,
            rangeValToMeasure,
            &boundsRef
        ) == .success
        var axRect = CGRect.zero
        if ok, let bv = boundsRef {
            _ = AXValueGetValue(bv as! AXValue, .cgRect, &axRect)
        }
        // For a 0-length caret, some apps return an empty or whole-field rect; try the char right before the caret.
        let bogusCaretRect = hasCFRange && cfRange.length == 0 && (axRect.width > 40 || axRect.height > 36 || (axRect.width == 0 && axRect.height == 0))
        if (!ok || bogusCaretRect), hasCFRange, cfRange.length == 0, cfRange.location > 0 {
            var prevCharRange = CFRange(location: cfRange.location - 1, length: 1)
            if let prevVal = AXValueCreate(.cfRange, &prevCharRange) {
                var prevBounds: CFTypeRef?
                if AXUIElementCopyParameterizedAttributeValue(
                    axEl,
                    kAXBoundsForRangeParameterizedAttribute as CFString,
                    prevVal,
                    &prevBounds
                ) == .success, let pbv = prevBounds {
                    var prevRect = CGRect.zero
                    if AXValueGetValue(pbv as! AXValue, .cgRect, &prevRect),
                       prevRect.width > 0 || prevRect.height > 0,
                       prevRect.width <= 40 && prevRect.height <= 36 {
                        axRect = prevRect
                        ok = true
                    }
                }
            }
        }
        guard ok,
              axRect.width > 0 || axRect.height > 0,
              !(hasCFRange && cfRange.length <= 1 && (axRect.width > 50 || axRect.height > 36)) else {
            return nil
        }
        // Convert top-left AX global coordinates to Cocoa bottom-left screen coordinates
        let primaryHeight = NSScreen.screens.first?.frame.height ?? CGDisplayBounds(CGMainDisplayID()).height
        let cocoaY = primaryHeight - axRect.origin.y - axRect.size.height
        return NSRect(x: axRect.origin.x, y: cocoaY, width: axRect.size.width, height: axRect.size.height)
    }

    /// Reads the trailing word immediately before the caret via Accessibility (used when editing mid-word).
    private func focusedWordBeforeCaret() -> String? {
        enableManualAXIfNeeded(for: NSWorkspace.shared.frontmostApplication)
        let sys = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(sys, 0.03)
        var focusedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(sys, kAXFocusedUIElementAttribute as CFString, &focusedRef) == .success,
              let focused = focusedRef else { return nil }
        let axEl = focused as! AXUIElement
        AXUIElementSetMessagingTimeout(axEl, 0.03)
        var rangeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axEl, kAXSelectedTextRangeAttribute as CFString, &rangeRef) == .success,
              let rangeVal = rangeRef else { return nil }
        var cfRange = CFRange(location: 0, length: 0)
        guard AXValueGetValue(rangeVal as! AXValue, .cfRange, &cfRange),
              cfRange.length == 0,
              cfRange.location > 0 else { return nil }

        let sliceLen = min(48, cfRange.location)
        var sliceRange = CFRange(location: cfRange.location - sliceLen, length: sliceLen)
        var snippet: String?
        if let sliceVal = AXValueCreate(.cfRange, &sliceRange) {
            var strRef: CFTypeRef?
            if AXUIElementCopyParameterizedAttributeValue(
                axEl,
                kAXStringForRangeParameterizedAttribute as CFString,
                sliceVal,
                &strRef
            ) == .success, let s = strRef as? String {
                snippet = s
            }
        }
        if snippet == nil {
            var countRef: CFTypeRef?
            let smallDoc = AXUIElementCopyAttributeValue(axEl, kAXNumberOfCharactersAttribute as CFString, &countRef) != .success
                || ((countRef as? Int) ?? 0) <= 4096
            if smallDoc {
                var valRef: CFTypeRef?
                if AXUIElementCopyAttributeValue(axEl, kAXValueAttribute as CFString, &valRef) == .success,
                   let full = valRef as? String {
                    let utf16 = full.utf16
                    if cfRange.location <= utf16.count {
                        let endIdx = utf16.index(utf16.startIndex, offsetBy: cfRange.location)
                        let startIdx = utf16.index(endIdx, offsetBy: -sliceLen)
                        snippet = String(utf16[startIdx..<endIdx])
                    }
                }
            }
        }
        guard let text = snippet,
              let match = text.range(of: "[\\p{L}\\p{N}'\\u2019-]+$", options: .regularExpression) else {
            return nil
        }
        return String(text[match])
    }

    private func triggerGlobalSelectionMenu() {
        hideSelectionIcon()
        savedFrontApp = NSWorkspace.shared.frontmostApplication
        let selectionRect = getFocusedSelectionScreenRect()
        let pb = NSPasteboard.general
        let prevString = pb.string(forType: .string)
        let prevChangeCount = pb.changeCount

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) { [weak self] in
            guard let self = self else { return }
            // Send Cmd+C to copy current selection
            self.postCommandKey(virtualKey: 8) // 'c'

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.11) { [weak self] in
                guard let self = self else { return }
                let changed = pb.changeCount != prevChangeCount
                let selectedText = (changed ? pb.string(forType: .string) : nil) ?? ""

                // Restore previous clipboard immediately
                if let prev = prevString {
                    pb.clearContents()
                    pb.setString(prev, forType: .string)
                }

                let trimmed = selectedText.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    self.showQuickStatusPanel(message: "Select text first, then press \(self.hotkey.label)", anchorRect: selectionRect)
                    return
                }

                self.showActionMenuPanel(selectedText: selectedText, previousClipboard: prevString, anchorRect: selectionRect)
            }
        }
    }

    private func showQuickStatusPanel(message: String, anchorRect: NSRect?) {
        actionPanel?.close()
        let width: CGFloat = 270
        let height: CGFloat = 46
        let panel = createPanel(width: width, height: height, anchorRect: anchorRect)
        let label = NSTextField(labelWithString: message)
        label.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        label.textColor = .white
        label.alignment = .center
        label.frame = NSRect(x: 10, y: 12, width: width - 20, height: 20)
        panel.contentView?.addSubview(label)
        panel.makeKeyAndOrderFront(nil)
        actionPanel = panel
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak panel] in
            panel?.close()
        }
    }

    private func createPanel(width: CGFloat, height: CGFloat, anchorRect: NSRect? = nil) -> InlineActionPanel {
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        var x: CGFloat
        var y: CGFloat
        if let anchor = anchorRect {
            // Align neatly under the bottom-right of the selected text (or left edge for short single-word selections)
            x = max(anchor.minX, anchor.maxX - width)
            y = anchor.minY - height - 14
            if y < screenFrame.minY + 12 {
                // If not enough room below, place neatly above the selected text
                y = anchor.maxY + 14
            }
        } else {
            // Offset away from mouse cursor so it never covers what you're clicking/reading
            let mouse = NSEvent.mouseLocation
            x = mouse.x + 22
            y = mouse.y - height - 24
            if y < screenFrame.minY + 12 {
                y = mouse.y + 20
            }
        }
        x = max(screenFrame.minX + 12, min(screenFrame.maxX - width - 12, x))
        y = max(screenFrame.minY + 12, min(screenFrame.maxY - height - 12, y))

        let panel = InlineActionPanel(
            contentRect: NSRect(x: x, y: y, width: width, height: height),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false

        let glass = LiquidGlassContainer(frame: NSRect(x: 0, y: 0, width: width, height: height))
        glass.autoresizingMask = [.width, .height]
        panel.contentView = glass
        return panel
    }

    private func addGlassHeader(to container: NSView, width: CGFloat, height: CGFloat, panel: InlineActionPanel) {
        let titleLbl = NSTextField(labelWithString: "✦ Text AI")
        titleLbl.font = NSFont.systemFont(ofSize: 11, weight: .bold)
        titleLbl.textColor = NSColor.white.withAlphaComponent(0.90)
        titleLbl.frame = NSRect(x: 12, y: height - 26, width: width - 44, height: 16)
        container.addSubview(titleLbl)

        let closeBtn = NSButton(title: "×", target: nil, action: nil)
        closeBtn.isBordered = false
        closeBtn.font = NSFont.systemFont(ofSize: 14, weight: .medium)
        closeBtn.contentTintColor = NSColor.white.withAlphaComponent(0.75)
        closeBtn.frame = NSRect(x: width - 28, y: height - 28, width: 20, height: 20)
        closeBtn.target = ActionTarget.shared
        closeBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: closeBtn) { [weak panel] in
            panel?.close()
        }
        container.addSubview(closeBtn)
    }

    private func showActionMenuPanel(selectedText: String, previousClipboard: String?, anchorRect: NSRect?) {
        actionPanel?.close()
        let width: CGFloat = 228
        let height: CGFloat = 260
        let panel = createPanel(width: width, height: height, anchorRect: anchorRect)
        guard let contentView = panel.contentView else { return }
        addGlassHeader(to: contentView, width: width, height: height, panel: panel)

        let actions: [(id: String, title: String, key: String, primary: Bool)] = [
            ("fix", AppL10n.s("1. Proofread", "1. Düzelt"), "1", true),
            ("concise", AppL10n.s("2. Shorten", "2. Kısalt"), "2", false),
            ("professional", AppL10n.s("3. Professional", "3. Profesyonel"), "3", false),
            ("translate", AppL10n.s("4. Translate (TR↔EN)", "4. Çevir (TR↔EN)"), "4", false),
            ("summarize", AppL10n.s("5. Summarize", "5. Özetle"), "5", false),
            ("keypoints", AppL10n.s("6. Key Points", "6. Ana Noktalar"), "6", false)
        ]

        var curY = height - 60
        for act in actions {
            let btn = GlassActionButton(frame: NSRect(x: 10, y: curY, width: width - 20, height: 27))
            btn.title = "  " + act.title
            btn.isPrimaryGlass = act.primary
            btn.keyEquivalent = act.key
            btn.target = ActionTarget.shared
            btn.action = #selector(ActionTarget.handleClick(_:))
            ActionTarget.shared.register(button: btn) { [weak self, weak panel] in
                guard let self = self, let panel = panel else { return }
                self.executePanelAction(
                    actionId: act.id,
                    label: act.title,
                    selectedText: selectedText,
                    previousClipboard: previousClipboard,
                    panel: panel
                )
            }
            contentView.addSubview(btn)
            curY -= 31
        }

        let askField = NSTextField(frame: NSRect(x: 10, y: 10, width: width - 20, height: 24))
        askField.placeholderString = AppL10n.s("Ask AI about this… (↵)", "Metin hakkında sor… (↵)")
        askField.font = NSFont.systemFont(ofSize: 11.5)
        askField.textColor = .white
        askField.drawsBackground = true
        askField.backgroundColor = NSColor(calibratedRed: 0.02, green: 0.07, blue: 0.16, alpha: 0.55)
        askField.isBezeled = true
        askField.bezelStyle = .roundedBezel
        askField.focusRingType = .none
        askField.target = ActionTarget.shared
        askField.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: askField) { [weak self, weak panel, weak askField] in
            guard let self = self, let panel = panel, let askField = askField else { return }
            let q = askField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !q.isEmpty else { return }
            self.executePanelQuestion(
                question: q,
                selectedText: selectedText,
                panel: panel
            )
        }
        contentView.addSubview(askField)

        // Do not activate this app: the panel is non-activating, and activating would make the
        // frontmost app resign focus (closing its popovers and losing in-progress typing).
        panel.makeKeyAndOrderFront(nil)
        actionPanel = panel
    }

    private func executePanelQuestion(
        question: String,
        selectedText: String,
        history: [[String: String]] = [],
        panel: InlineActionPanel
    ) {
        (panel.contentView as? LiquidGlassContainer)?.clearContent()
        if let cv = panel.contentView {
            addGlassHeader(to: cv, width: panel.frame.width, height: panel.frame.height, panel: panel)
            let statusLbl = NSTextField(labelWithString: "Thinking…")
            statusLbl.font = NSFont.systemFont(ofSize: 12, weight: .medium)
            statusLbl.textColor = .white
            statusLbl.alignment = .center
            statusLbl.frame = NSRect(x: 12, y: (panel.frame.height - 28) / 2, width: panel.frame.width - 24, height: 20)
            cv.addSubview(statusLbl)
        }

        worker.sendAsync([
            "type": "askAIQuestion",
            "question": question,
            "text": selectedText,
            "history": history
        ]) { [weak self] resp in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let ok = (resp["ok"] as? Bool) ?? false
                if !ok {
                    let err = (resp["error"] as? String) ?? "Request failed."
                    self.showPanelQAResult(history: history, errorText: err, selectedText: selectedText, panel: panel)
                    return
                }
                let resultText = ((resp["result"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                var nextHistory = history
                nextHistory.append(["role": "user", "text": question])
                nextHistory.append(["role": "assistant", "text": resultText])
                self.showPanelQAResult(history: nextHistory, errorText: nil, selectedText: selectedText, panel: panel)
            }
        }
    }

    private func showPanelQAResult(
        history: [[String: String]],
        errorText: String?,
        selectedText: String,
        panel: InlineActionPanel
    ) {
        let w = panel.frame.width
        let h = panel.frame.height
        guard let contentView = panel.contentView else { return }
        (contentView as? LiquidGlassContainer)?.clearContent()
        addGlassHeader(to: contentView, width: w, height: h, panel: panel)

        let scroll = NSScrollView(frame: NSRect(x: 10, y: 42, width: w - 20, height: h - 76))
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        let tv = NSTextView(frame: scroll.bounds)
        tv.isEditable = false
        tv.drawsBackground = false
        tv.font = NSFont.systemFont(ofSize: 11.5)
        if let err = errorText {
            tv.textColor = NSColor(calibratedRed: 1.0, green: 0.65, blue: 0.65, alpha: 1.0)
            tv.string = err
        } else {
            tv.textColor = .white
            tv.string = history.map { item in
                let txt = item["text"] ?? ""
                return (item["role"] == "user") ? "› \(txt)" : txt
            }.joined(separator: "\n\n")
        }
        scroll.documentView = tv
        contentView.addSubview(scroll)
        tv.scrollToEndOfDocument(nil)

        let followField = NSTextField(frame: NSRect(x: 10, y: 10, width: w - 20, height: 24))
        followField.placeholderString = AppL10n.s("Ask follow-up… (↵)", "Devam sorusu sor… (↵)")
        followField.font = NSFont.systemFont(ofSize: 11.5)
        followField.textColor = .white
        followField.drawsBackground = true
        followField.backgroundColor = NSColor(calibratedRed: 0.02, green: 0.07, blue: 0.16, alpha: 0.55)
        followField.isBezeled = true
        followField.bezelStyle = .roundedBezel
        followField.focusRingType = .none
        followField.target = ActionTarget.shared
        followField.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: followField) { [weak self, weak panel, weak followField] in
            guard let self = self, let panel = panel, let followField = followField else { return }
            let q = followField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !q.isEmpty else { return }
            self.executePanelQuestion(question: q, selectedText: selectedText, history: history, panel: panel)
        }
        contentView.addSubview(followField)
        panel.makeFirstResponder(followField)
    }

    private func executePanelAction(
        actionId: String,
        label: String,
        selectedText: String,
        previousClipboard: String?,
        panel: InlineActionPanel
    ) {
        (panel.contentView as? LiquidGlassContainer)?.clearContent()
        if let cv = panel.contentView {
            addGlassHeader(to: cv, width: panel.frame.width, height: panel.frame.height, panel: panel)
            let statusLbl = NSTextField(labelWithString: "Running \(label)…")
            statusLbl.font = NSFont.systemFont(ofSize: 12, weight: .medium)
            statusLbl.textColor = .white
            statusLbl.alignment = .center
            statusLbl.frame = NSRect(x: 12, y: (panel.frame.height - 28) / 2, width: panel.frame.width - 24, height: 20)
            cv.addSubview(statusLbl)
        }

        worker.sendAsync(["type": "inlineAction", "actionId": actionId, "text": selectedText]) { [weak self] resp in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let ok = (resp["ok"] as? Bool) ?? false
                if !ok {
                    let code = (resp["code"] as? String) ?? ""
                    if code == "MISSING_API_KEY" {
                        panel.close()
                        if self.promptAndSaveApiKeyToKeychain() {
                            let retryPanel = self.createPanel(width: 320, height: 176)
                            retryPanel.makeKeyAndOrderFront(nil)
                            self.actionPanel = retryPanel
                            self.executePanelAction(
                                actionId: actionId,
                                label: label,
                                selectedText: selectedText,
                                previousClipboard: previousClipboard,
                                panel: retryPanel
                            )
                        }
                        return
                    }
                    let err = (resp["error"] as? String) ?? "Gemini request failed."
                    self.showPanelResult(text: err, isError: true, previousClipboard: previousClipboard, panel: panel)
                    return
                }
                let resultText = ((resp["result"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let mode = (resp["mode"] as? String) ?? "modal"
                if mode == "replace" {
                    panel.close()
                    self.pasteReplacement(resultText)
                } else {
                    self.showPanelResult(text: resultText, isError: false, previousClipboard: previousClipboard, panel: panel)
                }
            }
        }
    }

    /// The result stays on the clipboard afterwards so it is never lost if the paste fails.
    private func pasteReplacement(_ text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)

        if let app = savedFrontApp {
            if #available(macOS 14.0, *) {
                NSApp.yieldActivation(to: app)
            }
            app.activate(options: [.activateIgnoringOtherApps])
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { [weak self] in
            self?.postCommandKey(virtualKey: 9) // 'v'
        }
    }

    private func showPanelResult(text: String, isError: Bool, previousClipboard: String?, panel: InlineActionPanel, keepSize: Bool = false) {
        let newWidth: CGFloat = keepSize ? panel.frame.width : 330
        let newHeight: CGFloat = keepSize ? panel.frame.height : 200
        if !keepSize {
            var frame = panel.frame
            frame.size = NSSize(width: newWidth, height: newHeight)
            panel.setFrame(frame, display: true)
        }
        guard let contentView = panel.contentView else { return }
        (contentView as? LiquidGlassContainer)?.clearContent()
        addGlassHeader(to: contentView, width: newWidth, height: newHeight, panel: panel)

        if !isError && !text.isEmpty {
            let pb = NSPasteboard.general
            pb.clearContents()
            pb.setString(text, forType: .string)
        }

        let scroll = NSScrollView(frame: NSRect(x: 12, y: 44, width: newWidth - 24, height: newHeight - 78))
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        let tv = NSTextView(frame: scroll.bounds)
        tv.isEditable = false
        tv.drawsBackground = false
        tv.font = NSFont.systemFont(ofSize: 12)
        tv.textColor = isError ? NSColor(calibratedRed: 1.0, green: 0.65, blue: 0.65, alpha: 1.0) : .white
        tv.string = text
        scroll.documentView = tv
        contentView.addSubview(scroll)

        let btnW = floor((newWidth - 32) / 2)
        let copyBtn = GlassActionButton(frame: NSRect(x: newWidth - 12 - btnW, y: 10, width: btnW, height: 26))
        copyBtn.title = "  " + AppL10n.s("Copy", "Kopyala")
        copyBtn.isPrimaryGlass = true
        copyBtn.keyEquivalent = "\r"
        copyBtn.target = ActionTarget.shared
        copyBtn.action = #selector(ActionTarget.handleClick(_:))
        ActionTarget.shared.register(button: copyBtn) { [weak panel] in
            let pb = NSPasteboard.general
            pb.clearContents()
            pb.setString(text, forType: .string)
            panel?.close()
        }
        contentView.addSubview(copyBtn)

        if !isError {
            let replaceBtn = GlassActionButton(frame: NSRect(x: 12, y: 10, width: btnW, height: 26))
            replaceBtn.title = "  " + AppL10n.s("Replace", "Değiştir")
            replaceBtn.target = ActionTarget.shared
            replaceBtn.action = #selector(ActionTarget.handleClick(_:))
            ActionTarget.shared.register(button: replaceBtn) { [weak self, weak panel] in
                panel?.close()
                self?.pasteReplacement(text)
            }
            contentView.addSubview(replaceBtn)
        }
    }

    // MARK: - Customizable Shortcut Recorder

    private func matchesHotkey(keyCode: Int64, flags: CGEventFlags, event: CGEvent) -> Bool {
        var keyMatches = (keyCode == hotkey.keyCode)
        if !keyMatches && hotkey.keyCode == 47 {
            if let ch = NSEvent(cgEvent: event)?.charactersIgnoringModifiers, ch == "." {
                keyMatches = true
            }
        }
        guard keyMatches else { return false }
        if flags.contains(.maskCommand) != hotkey.cmd { return false }
        if flags.contains(.maskAlternate) != hotkey.opt { return false }
        if flags.contains(.maskControl) != hotkey.ctrl { return false }
        if flags.contains(.maskShift) != hotkey.shift { return false }
        if hotkey.cmd && hotkey.requireRightCmd {
            if (flags.rawValue & NX_DEVICERCMDKEYMASK) == 0 { return false }
        }
        return true
    }

    private func loadSavedHotkey() {
        worker.sendAsync(["type": "getConfig"]) { [weak self] resp in
            guard let self = self,
                  let cfg = resp["config"] as? [String: Any],
                  let hk = cfg["hotkey"] as? [String: Any],
                  let kc = hk["keyCode"] as? Int else { return }
            DispatchQueue.main.async {
                self.hotkey = HotkeyConfig(
                    keyCode: Int64(kc),
                    cmd: (hk["cmd"] as? Bool) ?? false,
                    requireRightCmd: (hk["requireRightCmd"] as? Bool) ?? false,
                    opt: (hk["opt"] as? Bool) ?? false,
                    ctrl: (hk["ctrl"] as? Bool) ?? false,
                    shift: (hk["shift"] as? Bool) ?? false,
                    label: (hk["label"] as? String) ?? "Custom"
                )
                self.hotkeyMenuItem?.title = "Shortcut: \(self.hotkey.label) (Change…)"
            }
        }
    }

    private func saveHotkey(_ next: HotkeyConfig) {
        self.hotkey = next
        self.hotkeyMenuItem?.title = "Shortcut: \(next.label) (Change…)"
        self.settingsShortcutLabel?.stringValue = next.label
        let dict: [String: Any] = [
            "keyCode": Int(next.keyCode),
            "cmd": next.cmd,
            "requireRightCmd": next.requireRightCmd,
            "opt": next.opt,
            "ctrl": next.ctrl,
            "shift": next.shift,
            "label": next.label
        ]
        worker.sendAsync(["type": "setConfig", "hotkey": dict]) { _ in }
    }

    private func formatKeyName(keyCode: UInt16, chars: String?) -> String {
        switch keyCode {
        case 47: return "."
        case 49: return "Space"
        case 36: return "Return"
        case 48: return "Tab"
        case 44: return "/"
        case 43: return ","
        default:
            let s = (chars ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            return s.isEmpty ? "Key(\(keyCode))" : s
        }
    }

    @objc private func openShortcutRecorder() {
        isRecordingHotkey = true
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Change Global Shortcut"
        alert.informativeText = "Current: \(hotkey.label)\nPress your new key combination (with ⌘, ⌥, ⌃, or ⇧) now…"
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Reset (Right ⌘ + .)")
        alert.addButton(withTitle: "Cancel")

        let preview = NSTextField(labelWithString: "Waiting for key press…")
        preview.alignment = .center
        preview.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        preview.frame = NSRect(x: 0, y: 0, width: 280, height: 24)
        alert.accessoryView = preview

        var captured: HotkeyConfig?
        let monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { ev in
            let mod = ev.modifierFlags
            let cmd = mod.contains(.command)
            let opt = mod.contains(.option)
            let ctrl = mod.contains(.control)
            let shift = mod.contains(.shift)
            if !cmd && !opt && !ctrl {
                preview.stringValue = "Include ⌘, ⌥, or ⌃!"
                return nil
            }
            let rightCmd = cmd && ((UInt64(mod.rawValue) & NX_DEVICERCMDKEYMASK) != 0)
            var parts: [String] = []
            if ctrl { parts.append("⌃") }
            if opt { parts.append("⌥") }
            if shift { parts.append("⇧") }
            if cmd { parts.append(rightCmd ? "Right ⌘" : "⌘") }
            parts.append(self.formatKeyName(keyCode: ev.keyCode, chars: ev.charactersIgnoringModifiers))
            let lbl = parts.joined(separator: " + ")
            captured = HotkeyConfig(
                keyCode: Int64(ev.keyCode),
                cmd: cmd,
                requireRightCmd: rightCmd,
                opt: opt,
                ctrl: ctrl,
                shift: shift,
                label: lbl
            )
            preview.stringValue = lbl
            return nil
        }

        let response = alert.runModal()
        if let m = monitor { NSEvent.removeMonitor(m) }
        isRecordingHotkey = false

        if response == .alertFirstButtonReturn, let next = captured {
            saveHotkey(next)
        } else if response == .alertSecondButtonReturn {
            saveHotkey(HotkeyConfig())
        }
    }
}

final class ActionTarget: NSObject {
    static let shared = ActionTarget()
    private var handlers: [ObjectIdentifier: () -> Void] = [:]

    func register(button: NSControl, handler: @escaping () -> Void) {
        handlers[ObjectIdentifier(button)] = handler
    }

    @objc func handleClick(_ sender: NSControl) {
        handlers[ObjectIdentifier(sender)]?()
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
