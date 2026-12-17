import AppKit
import Carbon.HIToolbox

let resources = Bundle.main.resourcePath ?? "."
let glossaryPath = CommandLine.arguments.contains("--selftest") ? "glossary/terms.json" : resources + "/terms.json"
func loadGlossary() -> Glossary {
    guard let data = FileManager.default.contents(atPath: glossaryPath),
          let g = try? JSONDecoder().decode(Glossary.self, from: data) else {
        fatalError("cannot read glossary at \(glossaryPath)")
    }
    return g
}
let glossary = loadGlossary()

if CommandLine.arguments.contains("--selftest") {
    precondition(glossary.values.allSatisfy { $0.count == 2 })
    precondition(words("ToastViewport__item-badge") == ["toast", "viewport", "item", "badge"])
    precondition(lookup(Node(role: "AXButton", label: "Save"), glossary).say.contains("“Save” button"))
    precondition(lookup(Node(role: "AXButton"), glossary).say == "Make the button the primary action.")
    precondition(lookup(Node(role: "AXButton", subrole: "AXCloseButton"), glossary).name.hasPrefix("Close"))
    precondition(lookup(Node(role: "AXGroup", classes: ["user-card"]), glossary).name == "Card")
    precondition(lookup(Node(role: "AXGroup", classes: ["card-title"]), glossary).name == "Container")
    precondition(lookup(Node(role: "AXFoo", roleDescription: "color well"), glossary).name == "Color Well")
    precondition(pick([Node(role: "AXStaticText"), Node(role: "AXButton")], glossary) == 1)
    precondition(pick([Node(role: "AXTextField"), Node(role: "AXButton")], glossary) == 0)
    print("selftest ok (\(glossary.count) terms)")
    exit(0)
}

// MARK: Accessibility reading. Never reads AXValue, so typed text and passwords are not touched.
func attr(_ e: AXUIElement, _ name: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(e, name as CFString, &v) == .success ? v : nil
}
func node(_ e: AXUIElement) -> Node {
    func s(_ n: String) -> String { attr(e, n) as? String ?? "" }
    let title = s("AXTitle")
    return Node(role: s("AXRole"), subrole: s("AXSubrole"), roleDescription: s("AXRoleDescription"),
                label: title.isEmpty ? s("AXDescription") : title,
                classes: attr(e, "AXDOMClassList") as? [String] ?? [])
}
func frame(_ e: AXUIElement) -> CGRect? {
    guard let p = attr(e, "AXPosition"), let s = attr(e, "AXSize") else { return nil }
    var origin = CGPoint.zero, size = CGSize.zero
    AXValueGetValue(p as! AXValue, .cgPoint, &origin)
    AXValueGetValue(s as! AXValue, .cgSize, &size)
    return CGRect(origin: origin, size: size)
}

func floating(_ rect: NSRect) -> NSPanel {
    let p = NSPanel(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    p.level = .screenSaver
    p.ignoresMouseEvents = true
    p.hidesOnDeactivate = false
    p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    p.isOpaque = false
    p.backgroundColor = .clear
    return p
}

final class App: NSObject, NSApplicationDelegate {
    let system = AXUIElementCreateSystemWide()
    let card = floating(NSRect(x: 0, y: 0, width: 340, height: 100))
    let text = NSTextField(wrappingLabelWithString: "")
    // Four strips outside the element, so they are never under the pointer and never get hit-tested.
    let edges = (0..<4).map { _ in floating(.zero) }
    var status: NSStatusItem!
    var on = true
    var request = ""
    var enabled = Set<pid_t>()

    func applicationDidFinishLaunching(_: Notification) {
        _ = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
        AXUIElementSetMessagingTimeout(system, 0.25)

        let bg = NSVisualEffectView()
        bg.material = .hudWindow
        bg.state = .active
        bg.wantsLayer = true
        bg.layer?.cornerRadius = 10
        card.contentView = bg
        card.appearance = NSAppearance(named: .darkAqua)
        bg.addSubview(text)
        edges.forEach { $0.backgroundColor = .systemOrange }

        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status.button?.title = "Aa"
        let menu = NSMenu()
        menu.addItem(withTitle: "Pause / resume  ⌃⌥V", action: #selector(toggle), keyEquivalent: "")
        menu.addItem(withTitle: "Copy request  ⌃⌥C", action: #selector(copyRequest), keyEquivalent: "")
        menu.addItem(withTitle: "Quit QuickVocab", action: #selector(NSApplication.terminate), keyEquivalent: "q")
        status.menu = menu

        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            let app = NSApp.delegate as! App
            id.id == 1 ? app.toggle() : app.copyRequest()
            return noErr
        }, 1, &spec, nil, nil)
        for (i, key) in [kVK_ANSI_V, kVK_ANSI_C].enumerated() {
            var ref: EventHotKeyRef?
            let err = RegisterEventHotKey(UInt32(key), UInt32(controlKey | optionKey),
                                          EventHotKeyID(signature: 0x51564F43, id: UInt32(i + 1)),
                                          GetApplicationEventTarget(), 0, &ref)
            if err != noErr { NSLog("QuickVocab: hotkey %d unavailable (%d)", i + 1, err) }
        }
        Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [unowned self] _ in tick() }
    }

    func hide() { card.orderOut(nil); edges.forEach { $0.orderOut(nil) } }

    @objc func toggle() {
        on.toggle()
        status.button?.title = on ? "Aa" : "Aa⏸"
        if !on { hide() }
    }

    @objc func copyRequest() {
        guard on, !request.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(request, forType: .string)
        text.stringValue = "Copied ✓\n" + request
    }

    /// Chrome and Electron build their accessibility tree only when asked.
    func wake(_ pid: pid_t) {
        guard enabled.insert(pid).inserted else { return }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
        let id = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier ?? ""
        if ["com.google.Chrome", "com.brave.Browser", "com.microsoft.edgemac", "company.thebrowser.Browser"].contains(id) {
            AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
        }
    }

    var lastMouse = NSPoint.zero, lastRead = Date.distantPast

    func tick() {
        guard on else { return }
        let mouse = NSEvent.mouseLocation
        // Re-read a still pointer twice a second: content can change under it.
        guard mouse != lastMouse || Date().timeIntervalSince(lastRead) > 0.5 else { return }
        lastMouse = mouse
        lastRead = Date()
        guard AXIsProcessTrusted() else {
            show("Allow QuickVocab in System Settings → Privacy & Security → Accessibility", at: mouse)
            return
        }
        let top = NSScreen.screens[0].frame.maxY // AX counts from the top of the primary screen
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(system, Float(mouse.x), Float(top - mouse.y), &hit) == .success,
              var element = hit else { return hide() }
        var pid: pid_t = 0
        AXUIElementGetPid(element, &pid)
        if pid == getpid() { return }
        wake(pid)

        var elements: [AXUIElement] = [], chain: [Node] = []
        while chain.count < 10 {
            let n = node(element)
            if n.role == "AXApplication" { break }
            elements.append(element)
            chain.append(n)
            guard let parent = attr(element, "AXParent") else { break }
            element = parent as! AXUIElement
        }
        guard !chain.isEmpty else { return hide() }
        let i = pick(chain, glossary)
        let term = lookup(chain[i], glossary)
        request = term.say
        var path: [String] = []
        for n in chain[(i + 1)...].reversed() where n.role != "AXGroup" || !n.classes.isEmpty {
            let name = lookup(n, glossary).name
            if name != "Container" && name != path.last { path.append(name) }
        }
        show("\(term.name)\n“\(term.say)”\n\(path.suffix(4).joined(separator: " › "))", at: mouse)

        guard let f = frame(elements[i]) else { return edges.forEach { $0.orderOut(nil) } }
        let r = NSRect(x: f.minX, y: top - f.maxY, width: f.width, height: f.height)
        let strips = [NSRect(x: r.minX - 2, y: r.maxY, width: r.width + 4, height: 2),
                      NSRect(x: r.minX - 2, y: r.minY - 2, width: r.width + 4, height: 2),
                      NSRect(x: r.minX - 2, y: r.minY, width: 2, height: r.height),
                      NSRect(x: r.maxX, y: r.minY, width: 2, height: r.height)]
        for (edge, rect) in zip(edges, strips) { edge.setFrame(rect, display: true); edge.orderFrontRegardless() }
    }

    func show(_ s: String, at mouse: NSPoint) {
        let lines = s.components(separatedBy: "\n")
        let out = NSMutableAttributedString()
        for (i, line) in lines.enumerated() {
            let font: NSFont = i == 0 ? .boldSystemFont(ofSize: 17) : .systemFont(ofSize: i == 1 ? 13 : 11)
            out.append(NSAttributedString(string: (i == 0 ? "" : "\n") + line, attributes: [
                .font: font, .foregroundColor: i == 2 ? NSColor.secondaryLabelColor : NSColor.labelColor]))
        }
        text.attributedStringValue = out
        let h = text.cell!.cellSize(forBounds: NSRect(x: 0, y: 0, width: 316, height: 600)).height
        text.frame = NSRect(x: 12, y: 10, width: 316, height: h)
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) }?.visibleFrame ?? NSScreen.screens[0].visibleFrame
        var o = NSPoint(x: mouse.x + 18, y: mouse.y - h - 38)
        if o.x + 340 > screen.maxX { o.x = mouse.x - 358 }
        if o.y < screen.minY { o.y = mouse.y + 18 }
        card.setFrame(NSRect(origin: o, size: NSSize(width: 340, height: h + 20)), display: true)
        card.orderFrontRegardless()
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
