import Foundation
#if os(macOS)
import AppKit
import Carbon.HIToolbox
import ScreenCaptureKit
import Vision
#else
guard CommandLine.arguments.contains("--selftest") || CommandLine.arguments.contains("--lookup") else {
    print("Use --selftest or --lookup \"words\" from the repository root.")
    exit(2)
}
#endif

#if os(macOS)
let sourceTree = CommandLine.arguments.contains("--selftest") || CommandLine.arguments.contains("--ocr-test")
let resources = sourceTree ? "glossary" : (Bundle.main.resourcePath ?? ".")
#else
let resources = "glossary"
#endif
let glossaryPath = resources + "/terms.json"
func loadGlossary() -> Glossary {
    guard let data = FileManager.default.contents(atPath: glossaryPath),
          let g = try? JSONDecoder().decode(Glossary.self, from: data) else {
        fatalError("cannot read glossary at \(glossaryPath)")
    }
    return g
}
let glossary = loadGlossary()
let concepts: [Concept] = {
    let path = resources + "/concepts.json"
    guard let d = FileManager.default.contents(atPath: path), let c = try? JSONDecoder().decode([Concept].self, from: d)
    else { fatalError("cannot read \(path)") }
    return c
}()
let conceptIndex = ConceptIndex(concepts)

// Match a phrase offline before creating the application or asking for permissions.
if CommandLine.arguments.dropFirst().first == "--lookup" {
    guard CommandLine.arguments.count == 3 else {
        FileHandle.standardError.write(Data("Usage: --lookup \"words\"\n".utf8))
        exit(2)
    }
    let results = Array(conceptIndex.search(CommandLine.arguments[2]).prefix(3))
    FileHandle.standardOutput.write(try JSONEncoder().encode(results))
    print()
    exit(0)
}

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
    precondition(conceptIndex.findWord("Middleware,")?.term == "Middleware")
    precondition(conceptIndex.findWord("caches")?.term == "Cache")
    precondition(conceptIndex.findWord("zzz") == nil)
    precondition(conceptIndex.findWord("APl endpoint")?.term == "API endpoint")
    precondition(conceptIndex.findWord("client-side prediction")?.term == "Client-side prediction")
    precondition(conceptIndex.findWord("N+1")?.term == "N+1 query")
    precondition(conceptIndex.search("agg").first?.term == "Aggro")
    precondition(conceptIndex.search("keeping a copy").first?.term == "Cache")
    precondition(Set(concepts.map(\.term)).count == concepts.count)
    precondition(conceptIndex.search("latency").first?.term == "Latency")
    precondition(conceptIndex.search("  ?!  ").isEmpty)
    precondition(conceptIndex.findWord("latency")?.term == "Latency")
    let protocols = ConceptIndex(["HTTP", "HTTPS"].map { Concept(term: $0, aka: [], area: "network", what: "", say: "") })
    precondition(protocols.findWord("HTTPS")?.term == "HTTPS")
    precondition(conceptIndex.findPhrase(in: ["APl", "endpoint"], at: 0)?.term == "API endpoint")
    precondition(conceptIndex.findPhrase(in: ["cache", "invalidation"], at: 0)?.term == "Cache invalidation")
    // Exercise every word position without screen capture or a dependency on Vision.
    for c in concepts {
        let line = c.term.split(whereSeparator: \.isWhitespace).map(String.init)
        for i in line.indices {
            precondition(conceptIndex.findPhrase(in: line, at: i)?.term == c.term, "phrase: \(c.term) at \(i)")
        }
    }
    // Questions in plain words must surface the right concept in the top 3.
    let asks: [(String, String)] = [
        ("limit how many requests one user can make", "Rate limiting"), ("keeping a copy of slow results", "Cache"),
        ("two things waiting on each other", "Deadlock"), ("jobs that run later in the background", "Worker"),
        ("proving who you are", "Authentication"), ("what do you call the invisible box that decides a hit", "Hitbox"),
        ("enemy wants to attack me", "Aggro"), ("wait before I can use the ability again", "Cooldown"),
        ("making a weapon weaker", "Nerf"), ("level generated randomly by rules", "Procedural generation"),
        ("on screen health and ammo", "HUD"), ("snapping back because of lag", "Rubber banding"),
        ("how far a hit pushes me", "Knockback"), ("time to pick up drops", "Loot window"),
        ("delay before the attack hits", "Startup"), ("what it sells for", "Resale value"),
        ("when can I roll out of an attack", "Cancel window"), ("one organ each from a boss", "Loot draft"),
        ("run on a schedule", "Cron job"), ("rows that stay but marked deleted", "Soft delete")]
    for (q, want) in asks { precondition(conceptIndex.search(q).prefix(3).contains { $0.term == want }, "ask failed: \(q)") }
    struct Query: Decodable { let query: String; let term: String }
    let files = FileManager.default
    if files.fileExists(atPath: "tests") {
        let names = try files.contentsOfDirectory(atPath: "tests").sorted()
        for name in names where name.hasSuffix("-queries.json") {
            let data = try Data(contentsOf: URL(fileURLWithPath: "tests/" + name))
            let checks = try JSONDecoder().decode([Query].self, from: data)
            precondition(!checks.isEmpty, "No queries in \(name)")
            var misses = 0
            for test in checks {
                let top = conceptIndex.search(test.query).prefix(3).map(\.term)
                if !top.contains(test.term) {
                    print("Miss in \(name): \(test.query) expected \(test.term), got \(top)")
                    misses += 1
                }
            }
            print("\(name): \(checks.count - misses)/\(checks.count) in the first three results")
            if misses > 0 { exit(1) }
        }
    }
    print("selftest ok (\(glossary.count) UI terms, \(concepts.count) concepts)")
    exit(0)
}

#if os(macOS)
// `open QuickVocab.app --args --check out.txt` reports what the installed app itself can read.
func check(to path: String) {
    var lines = ["trusted: \(AXIsProcessTrusted())"]
    if AXIsProcessTrusted() {
        let screen = NSScreen.screens[0].frame
        for (fx, fy) in [(0.02, 0.01), (0.5, 0.5), (0.25, 0.3), (0.75, 0.7), (0.5, 0.97)] {
            var hit: AXUIElement?
            let err = AXUIElementCopyElementAtPosition(AXUIElementCreateSystemWide(),
                                                       Float(screen.width * fx), Float(screen.height * fy), &hit)
            let found = hit.map { e -> String in let n = node(e); return "\(n.role) -> \(lookup(n, glossary).name)" }
            lines.append("\(fx),\(fy): \(found ?? "error \(err.rawValue)")")
        }
    }
    try? lines.joined(separator: "\n").write(toFile: path, atomically: true, encoding: .utf8)
}

// `--ocr-test`: draw every concept as on-screen text (small HUD size and large), read it back with Vision, look it up.
// The only thing this does not cover is capturing the real screen, which needs the Screen Recording permission.
func ocrTest() {
    var failures: [String] = [], total = 0
    for size: CGFloat in [13.0, 26.0] {
        let font = NSFont.systemFont(ofSize: size)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
        let lead = "now    "
        let leadWidth = (lead as NSString).size(withAttributes: attrs).width
        for c in concepts {
            total += 1
            autoreleasepool {
                let word = c.term
                let first = String(word.split(separator: " ")[0])
                let line = lead + word + "     here"
                // Fit the entire test phrase even at 26pt. The live capture region stays unchanged.
                let width = max(400, ceil((line as NSString).size(withAttributes: attrs).width) + 80)
                let img = NSImage(size: NSSize(width: width, height: 80), flipped: false) { rect in
                    NSColor(white: 0.1, alpha: 1).setFill()
                    rect.fill()
                    (line as NSString).draw(at: NSPoint(x: 40, y: 28), withAttributes: attrs)
                    return true
                }
                guard let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                    failures.append("\(Int(size))pt \(word) -> could not render test image")
                    return
                }
                let w = (first as NSString).size(withAttributes: attrs).width
                let center = CGPoint(x: (40 + leadWidth + w / 2) / width, y: (28 + size * 0.6) / 80)
                let got = pickWord(in: cg, near: center, conceptIndex)
                if got?.concept == nil || (got?.concept?.term != word && got?.concept?.term != conceptIndex.findWord(first)?.term) {
                    failures.append("\(Int(size))pt \(word) -> read \(got?.word ?? "nothing") / \(got?.concept?.term ?? "no entry")")
                }
            }
        }
    }
    print("ocr-test: \(total - failures.count)/\(total) found their concept")
    failures.forEach { print("  miss: \($0)") }
    exit(failures.count * 100 > total * 3 ? 1 : 0) // more than 3% missed is a regression
}
if CommandLine.arguments.contains("--ocr-test") { ocrTest() }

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

final class App: NSObject, NSApplicationDelegate, NSSearchFieldDelegate {
    let results = NSTextField(wrappingLabelWithString: "")
    var lookupField: NSSearchField!
    let system = AXUIElementCreateSystemWide()
    let card = floating(NSRect(x: 0, y: 0, width: 340, height: 100))
    let text = NSTextField(wrappingLabelWithString: "")
    // Four strips outside the element, so they are never under the pointer and never get hit-tested.
    let edges = (0..<4).map { _ in floating(.zero) }
    var status: NSStatusItem!
    var on = true
    var request = ""
    var enabled = Set<pid_t>()
    var onItem: NSMenuItem!
    var inspecting = false, pinned = false
    var tap: CFMachPort?
    var frames: [NSPanel] = []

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
        onItem = menu.addItem(withTitle: "Turn off  ⌃⌥V", action: #selector(toggle), keyEquivalent: "")
        menu.addItem(withTitle: "Pin on click  ⌃⌥I", action: #selector(toggleInspect), keyEquivalent: "")
        menu.addItem(withTitle: "Look up a term…  ⌃⌥L", action: #selector(openLookup), keyEquivalent: "")
        menu.addItem(withTitle: "Read words in games and terminals…", action: #selector(readWordMenu), keyEquivalent: "")
        menu.addItem(.separator())
        let quit = menu.addItem(withTitle: "Quit QuickVocab  ⌃⌥Q", action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        status.menu = menu

        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            let app = NSApp.delegate as! App
            switch id.id {
            case 1: app.toggle()
            case 2: app.toggleInspect()
            case 3: app.openLookup()
            default: app.quitApp()
            }
            return noErr
        }, 1, &spec, nil, nil)
        for (i, key) in [kVK_ANSI_V, kVK_ANSI_I, kVK_ANSI_L, kVK_ANSI_Q].enumerated() {
            var ref: EventHotKeyRef?
            let err = RegisterEventHotKey(UInt32(key), UInt32(controlKey | optionKey),
                                          EventHotKeyID(signature: 0x51564F43, id: UInt32(i + 1)),
                                          GetApplicationEventTarget(), 0, &ref)
            if err != noErr { NSLog("QuickVocab: hotkey %d unavailable (%d)", i + 1, err) }
        }
        Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [unowned self] _ in tick() }
        openLookup()
    }

    func hide() { card.orderOut(nil); edges.forEach { $0.orderOut(nil) } }

    @objc func quitApp() { NSApp.terminate(nil) }

    @objc func toggle() {
        if inspecting { toggleInspect() }
        on.toggle()
        status.button?.title = on ? "Aa" : "Aa off"
        onItem.title = on ? "Turn off  ⌃⌥V" : "Turn on  ⌃⌥V"
        if !on { hide() }
        syncUI()
    }

    /// Clicking in pin-on-click mode copies the example request, ready to paste to an agent.
    func copyRequest() {
        guard !request.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(request, forType: .string)
    }

    // MARK: Typed lookup: "what is the word for ...", any area.
    var liveSwitch: NSSwitch!, clickSwitch: NSSwitch!
    let hint = "Point at anything on screen: its name appears in a card by your pointer.\n\nOr type above. A word (hitbox, middleware) or a question (enemy wants to attack me, keeping a copy of slow results).\n\nPin on click: your click pins the name and copies the request instead of pressing the button. Esc turns it off."

    lazy var lookupWindow: NSWindow = {
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 500, height: 480),
                         styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        w.title = "QuickVocab"
        w.isReleasedWhenClosed = false // closing hides it; the Dock icon brings it back
        let v = w.contentView!
        func label(_ s: String, _ x: CGFloat) -> NSTextField {
            let l = NSTextField(labelWithString: s)
            l.frame = NSRect(x: x, y: 440, width: 110, height: 20)
            v.addSubview(l)
            return l
        }
        _ = label("Live view", 56)
        liveSwitch = NSSwitch(frame: NSRect(x: 12, y: 438, width: 38, height: 22))
        liveSwitch.target = self; liveSwitch.action = #selector(liveChanged)
        _ = label("Pin on click", 226)
        clickSwitch = NSSwitch(frame: NSRect(x: 182, y: 438, width: 38, height: 22))
        clickSwitch.target = self; clickSwitch.action = #selector(clickChanged)
        let field = NSSearchField(frame: NSRect(x: 12, y: 396, width: 476, height: 28))
        field.placeholderString = "Ask: a word or a question (hitbox, rate limit…)"
        field.delegate = self
        results.frame = NSRect(x: 12, y: 12, width: 476, height: 370)
        results.stringValue = hint
        [liveSwitch, clickSwitch, field, results].forEach { v.addSubview($0) }
        lookupField = field
        liveSwitch.state = on ? .on : .off // initial state; syncUI keeps it current afterwards
        return w
    }()

    @objc func liveChanged() { if (liveSwitch.state == .on) != on { toggle() } }
    @objc func clickChanged() { if (clickSwitch.state == .on) != inspecting { toggleInspect() } }
    func syncUI() { liveSwitch.state = on ? .on : .off; clickSwitch.state = inspecting ? .on : .off }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool { openLookup(); return true }

    @objc func openLookup() {
        NSApp.activate(ignoringOtherApps: true)
        if !lookupWindow.isVisible { lookupWindow.center() }
        lookupWindow.makeKeyAndOrderFront(nil)
        lookupWindow.makeFirstResponder(lookupField)
    }

    func controlTextDidChange(_ n: Notification) {
        let q = lookupField.stringValue
        let hits = Array(conceptIndex.search(q).prefix(4))
        let ui = glossary.filter { $0.value[0].lowercased().contains(q.lowercased()) && q.count > 1 }.prefix(2).map { $0.value }
        var out = hits.map { "\($0.term)  (\($0.area))\n\($0.what)\n“\($0.say)”" }
        out += ui.map { "\($0[0])  (ui)\n“\($0[1])”" }
        results.stringValue = q.isEmpty ? hint : out.isEmpty ? "Nothing yet for “\(q)”. Add it to glossary/concepts.json." : out.joined(separator: "\n\n")
        request = hits.first?.say ?? request
    }

    // MARK: The word under the pointer, read on this Mac by Vision. For what the accessibility tree cannot see:
    // games, terminals, canvas, images. Needs Screen Recording; nothing is saved or sent.
    /// Asks for Screen Recording the first time; after that words are read automatically wherever the accessibility tree is blank.
    @objc func readWordMenu() { readWord(at: NSEvent.mouseLocation, force: true) }

    func readWord(at mouse: NSPoint, force: Bool) {
        guard CGPreflightScreenCaptureAccess() else {
            if force { CGRequestScreenCaptureAccess() }
            if force { show("Word lookup needs Screen Recording.\nAllow QuickVocab in System Settings → Privacy & Security → Screen Recording, then reopen it.", at: mouse) }
            return
        }
        let top = NSScreen.screens[0].frame.maxY
        let point = CGPoint(x: mouse.x, y: top - mouse.y)
        Task {
            guard let content = try? await SCShareableContent.current,
                  let display = content.displays.first(where: { $0.frame.contains(point) }) else { return }
            let box = CGRect(x: point.x - display.frame.minX - 200, y: point.y - display.frame.minY - 40, width: 400, height: 80)
                .intersection(CGRect(origin: .zero, size: display.frame.size))
            let cfg = SCStreamConfiguration()
            cfg.sourceRect = box
            cfg.width = Int(box.width * 2)
            cfg.height = Int(box.height * 2)
            cfg.showsCursor = false
            let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
            guard let image = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg) else { return }
            let center = CGPoint(x: (point.x - display.frame.minX - box.minX) / box.width,
                                 y: 1 - (point.y - display.frame.minY - box.minY) / box.height)
            let found = pickWord(in: image, near: center, conceptIndex)
            await MainActor.run {
                guard let best = found else { return self.show("No text under the pointer", at: mouse) }
                guard let c = best.concept else { return self.show("“\(best.word)”\nNo entry yet.  ⌃⌥L to search, or add it to glossary/concepts.json", at: mouse) }
                self.request = c.say
                self.show("\(c.term)\n\(c.what)\n“\(c.say)”", at: mouse)
            }
        }
    }

    // MARK: Pin on click. The screen stays visible and live; a click pins the name of the thing instead of activating it.
    @objc func toggleInspect() {
        if inspecting { return stopInspecting() }
        let types: [CGEventType] = [.leftMouseDown, .leftMouseUp, .keyDown]
        let mask = types.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                                eventsOfInterest: mask, callback: { _, type, event, _ in
            (NSApp.delegate as! App).handle(type, event) ? nil : Unmanaged.passUnretained(event)
        }, userInfo: nil)
        guard let tap else {
            show("Pin on click needs the Accessibility permission", at: NSEvent.mouseLocation)
            syncUI()
            return
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        if !on { toggle() }
        inspecting = true
        syncUI()
        status.button?.title = "Aa🔍"
        frames = NSScreen.screens.flatMap { screen -> [NSPanel] in
            let f = screen.visibleFrame
            return [NSRect(x: f.minX, y: f.maxY - 3, width: f.width, height: 3),
                    NSRect(x: f.minX, y: f.minY, width: f.width, height: 3),
                    NSRect(x: f.minX, y: f.minY, width: 3, height: f.height),
                    NSRect(x: f.maxX - 3, y: f.minY, width: 3, height: f.height)].map {
                let p = floating($0)
                p.backgroundColor = .systemOrange
                p.orderFrontRegardless()
                return p
            }
        }
    }

    func stopInspecting() {
        if let tap { CFMachPortInvalidate(tap) }
        tap = nil
        inspecting = false
        pinned = false
        frames.forEach { $0.orderOut(nil) }
        status.button?.title = "Aa"
        lastRead = .distantPast
        syncUI()
    }

    var swallowedDown = false

    /// True means the event is ours and the app underneath never sees it.
    func handle(_ type: CGEventType, _ event: CGEvent) -> Bool {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
        case .keyDown where event.getIntegerValueField(.keyboardEventKeycode) == Int64(kVK_Escape):
            stopInspecting()
            return true
        case .leftMouseDown:
            // Modified clicks and the menu bar pass through, so you can always get out or operate the app.
            let mouse = NSEvent.mouseLocation
            let inMenuBar = NSScreen.screens.contains { $0.frame.contains(mouse) && mouse.y >= $0.visibleFrame.maxY }
            let inOurWindow = lookupWindow.isVisible && lookupWindow.frame.contains(mouse)
            swallowedDown = !inMenuBar && !inOurWindow && event.flags.intersection([.maskCommand, .maskAlternate]).isEmpty
            if swallowedDown {
                // Read outside the tap callback: a slow app must not stall the system's clicks.
                DispatchQueue.main.async { self.pinned = false; self.read(at: mouse); self.pinned = true; self.copyRequest() }
            }
            return swallowedDown
        case .leftMouseUp:
            defer { swallowedDown = false }
            return swallowedDown
        default: break
        }
        return false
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
        guard on, !pinned else { return }
        let mouse = NSEvent.mouseLocation
        // Re-read a still pointer twice a second: content can change under it.
        guard mouse != lastMouse || Date().timeIntervalSince(lastRead) > 0.5 else { return }
        lastMouse = mouse
        lastRead = Date()
        read(at: mouse)
    }

    func read(at mouse: NSPoint) {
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
        if pid == getpid() { return hide() }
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
        if ["Container", "Window", "Page", "Image / icon"].contains(term.name) { readWord(at: mouse, force: false) }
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

if let i = CommandLine.arguments.firstIndex(of: "--check"), i + 1 < CommandLine.arguments.count {
    check(to: CommandLine.arguments[i + 1])
    exit(0)
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.regular) // a Dock icon and a window, so there is always something to click
let mainMenu = NSMenu()
for (title, items) in [("QuickVocab", [("Quit QuickVocab", #selector(App.quitApp), "q")]),
                       ("Edit", [("Cut", #selector(NSText.cut(_:)), "x"), ("Copy", #selector(NSText.copy(_:)), "c"),
                                 ("Paste", #selector(NSText.paste(_:)), "v"), ("Select All", #selector(NSText.selectAll(_:)), "a")])] {
    let top = NSMenuItem(title: title, action: nil, keyEquivalent: "")
    let sub = NSMenu(title: title)
    for (t, sel, key) in items { sub.addItem(withTitle: t, action: sel, keyEquivalent: key).target = sel == #selector(App.quitApp) ? delegate : nil }
    top.submenu = sub
    mainMenu.addItem(top)
}
app.mainMenu = mainMenu
app.run()
#endif
