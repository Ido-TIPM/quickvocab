import Foundation

struct Node { var role = "", subrole = "", roleDescription = "", label = ""; var classes: [String] = [] }
struct Term: Equatable { let name: String; let say: String }
typealias Glossary = [String: [String]]

/// "ToastViewport__item-badge" -> [toast, viewport, item, badge]. Whole words only, so "table" never matches "tab".
func words(_ s: String) -> [String] {
    s.replacingOccurrences(of: "([a-z])([A-Z])", with: "$1 $2", options: .regularExpression)
        .lowercased().split { !$0.isLetter }.map(String.init)
}

/// Most specific first: web class name, then subrole, then role.
func lookup(_ n: Node, _ g: Glossary) -> Term {
    // Last word of a class is what it is: "card-title" is a title, "user-card" is a card.
    let keys = n.classes.compactMap { words($0).last }.map { "class:" + $0 }
        + ["subrole:" + n.subrole, "role:" + n.role]
    let label = n.label.count > 30 ? "" : n.label
    func fill(_ s: String) -> String {
        label.isEmpty ? s.replacingOccurrences(of: "{label} ", with: "")
                      : s.replacingOccurrences(of: "{label}", with: "“\(label)”")
    }
    for k in keys { if let e = g[k], e.count == 2 { return Term(name: e[0], say: fill(e[1])) } }
    let name = n.roleDescription.isEmpty ? n.role : n.roleDescription
    return Term(name: name.capitalized, say: "Change this \(name.lowercased()).")
}

/// chain[0] is the deepest element. Text or an icon inside a control means the control.
func pick(_ chain: [Node], _ g: Glossary) -> Int {
    let filler: Set = ["AXStaticText", "AXImage", "AXGroup", "AXUnknown"]
    let controls: Set = ["AXButton", "AXLink", "AXMenuItem", "AXMenuBarItem", "AXCheckBox",
                         "AXRadioButton", "AXPopUpButton", "AXMenuButton", "AXHeading"]
    guard let first = chain.first, filler.contains(first.role),
          !first.classes.contains(where: { g["class:" + (words($0).last ?? "")] != nil }) else { return 0 }
    return chain.indices.prefix(4).first { controls.contains(chain[$0].role) } ?? 0
}

// MARK: Concepts: words you can look up or hover over that no UI element names (backend, games, ...).
struct Concept: Codable { let term: String; let aka: [String]; let area: String; let what: String; let say: String }

private let stop: Set<String> = [
    "what", "that", "this", "with", "when", "word", "term", "called", "does", "have",
    "from", "thing", "make", "like", "your", "about", "which", "where", "there", "their"
]
private let short: Set<String> = [
    "hit", "lag", "aim", "map", "api", "hud", "fps", "bar", "bot", "mob", "npc", "sql", "url",
    "css", "dom", "ram", "vfx", "sfx", "dpi", "hdr", "rgb", "gpu", "cpu", "art", "ink", "key",
    "tap", "pad", "ui", "hp", "mp", "xp", "aoe", "ttk", "dot", "dps", "run", "rig", "web", "bug", "app"
]

private func norm(_ text: String) -> String {
    text.lowercased().filter { $0.isLetter || $0.isNumber || $0 == "+" || $0 == "*" }
}

private func components(_ text: String) -> [Substring] {
    text.lowercased().split { !$0.isLetter && !$0.isNumber }
}

private func stem(_ word: String) -> String {
    guard word.count >= 4 else { return word }
    if word.count > 4 && word.hasSuffix("ies") { return String(word.dropLast(3)) + "y" }
    if word.hasSuffix("sses") { return String(word.dropLast(2)) }
    if word.hasSuffix("s") && !word.hasSuffix("ss") && !word.hasSuffix("us") && !word.hasSuffix("is") {
        return String(word.dropLast())
    }
    return word
}

private func tokens(_ words: [Substring]) -> Set<String> {
    Set(words.map(String.init)
        .filter { ($0.count >= 4 || short.contains($0)) && !stop.contains($0) }.map(stem))
}

// Vision sometimes reads a capital I as a lowercase l, as in "APl".
private func fold(_ key: String) -> String { key.replacingOccurrences(of: "l", with: "i") }

/// Built once at launch. Keep typed scoring in sync with windows/ConceptSearch.cs.
struct ConceptIndex {
    private struct Entry {
        let concept: Concept
        let names: [String]
        let summary, area: String
        let terms: Set<String>

        init(_ c: Concept) {
            concept = c
            let labels = [c.term] + c.aka
            names = labels.map(norm)
            summary = norm(c.what)
            area = c.area.lowercased()
            terms = tokens(components((labels + [c.what, c.say]).joined(separator: " ")))
        }

        func score(_ query: String, _ words: Set<String>, hasPhrase: Bool) -> Int {
            if names[0] == query { return 5000 }
            var value = 0
            let length = query.utf8.count
            for name in names where name.utf8.count >= length {
                if name == query { return 4000 }
                if name.hasPrefix(query) { value = 3000 }
                else if value == 0 && name.contains(query) { value = 2000 }
            }
            if value == 0 && ((summary.utf8.count >= length && summary.contains(query)) ||
                              (area.utf8.count >= length && area.contains(query))) {
                value = 1000
            }
            for word in words where terms.contains(word) { value += 1 }
            if hasPhrase { value += 4 }
            return value
        }
    }

    private let entries: [Entry]
    private var exact: [String: Int] = [:]
    private var folded: [String: Int] = [:]
    private var phrases: [String: [Int]] = [:]
    private var maxWords = 1

    init(_ concepts: [Concept]) {
        entries = concepts.map(Entry.init)
        // First occurrence wins within each group, with canonical terms indexed before aliases.
        for i in entries.indices { add(entries[i].names[0], at: i) }
        for i in entries.indices {
            for name in entries[i].names.dropFirst() { add(name, at: i) }
            for name in [concepts[i].term] + concepts[i].aka {
                let parts = components(name)
                if parts.count > 1 {
                    phrases[parts.joined(separator: " "), default: []].append(i)
                    maxWords = max(maxWords, parts.count)
                }
            }
        }
    }

    private mutating func add(_ name: String, at index: Int) {
        if exact[name] == nil { exact[name] = index }
        let key = fold(name)
        if folded[key] == nil { folded[key] = index }
    }

    /// Match complete, consecutive words before removing stop words or stemming.
    private func matchingPhrases(_ parts: [Substring]) -> Set<Int> {
        var matches = Set<Int>()
        for start in parts.indices.dropLast() {
            var name = String(parts[start])
            for next in parts[(start + 1)...].prefix(maxWords - 1) {
                name += " " + next
                if let rows = phrases[name] { matches.formUnion(rows) }
            }
        }
        return matches
    }

    func search(_ text: String) -> [Concept] {
        let query = norm(text)
        guard !query.isEmpty else { return [] }
        let parts = components(text)
        let hits = matchingPhrases(parts)
        let words = tokens(parts)
        var matches: [(concept: Concept, score: Int)] = []
        for (i, entry) in entries.enumerated() {
            let value = entry.score(query, words, hasPhrase: hits.contains(i))
            if value > 0 { matches.append((entry.concept, value)) }
        }
        // Swift's stable sort leaves ties in glossary order.
        return matches.sorted { $0.score > $1.score }.map(\.concept)
    }

    /// Prefer literal names (HTTPS) over plurals (HTTP + s) regardless of glossary order.
    func findWord(_ text: String) -> Concept? {
        let key = norm(text)
        guard key.count > 1 else { return nil }
        func lookup(_ name: String, in table: [String: Int]) -> Int? {
            if let i = table[name] { return i }
            guard name.hasSuffix("s") else { return nil }
            return table[String(name.dropLast())] ?? table[stem(name)]
        }
        let i = lookup(key, in: exact) ?? lookup(fold(key), in: folded)
        return i.map { entries[$0].concept }
    }

    /// Try the longest contiguous phrase containing the pointed word, staying on its OCR line.
    func findPhrase(in line: [String], at index: Int) -> Concept? {
        guard line.indices.contains(index) else { return nil }
        for length in stride(from: min(maxWords, line.count), through: 1, by: -1) {
            let first = max(0, index + 1 - length)
            let last = min(index, line.count - length)
            for start in first...last {
                let candidate = line[start..<(start + length)]
                if let match = findWord(candidate.joined(separator: " ")) { return match }
            }
        }
        return nil
    }
}
