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
struct Concept: Decodable { let term: String; let aka: [String]; let area: String; let what: String; let say: String }

private func norm(_ s: String) -> String { s.lowercased().filter { $0.isLetter || $0.isNumber || $0 == "+" || $0 == "*" } }
private func names(_ c: Concept) -> [String] { ([c.term] + c.aka).map(norm) }

/// Exact term or alias, with a plural "s" forgiven. Used for the word under the pointer.
func findWord(_ w: String, _ cs: [Concept]) -> Concept? {
    let n = norm(w)
    guard n.count > 1 else { return nil }
    if let c = cs.first(where: { names($0).contains { $0 == n || $0 + "s" == n } }) { return c }
    // Text recognition reads a capital I as a lowercase l ("APl"): retry with the two folded together.
    func fold(_ s: String) -> String { s.replacingOccurrences(of: "l", with: "i") }
    return cs.first { names($0).contains { fold($0) == fold(n) || fold($0) + "s" == fold(n) } }
}

private let stop: Set<String> = ["what", "that", "this", "with", "when", "word", "term", "called", "does", "have", "from", "thing", "make", "like", "your", "about", "which", "where", "there", "their"]

/// Typed lookup: exact name beats prefix beats words inside the definition.
func search(_ q: String, _ cs: [Concept]) -> [Concept] {
    let n = norm(q)
    guard !n.isEmpty else { return [] }
    func score(_ c: Concept) -> Int {
        let ns = names(c)
        if ns.contains(n) { return 4 }
        if ns.contains(where: { $0.hasPrefix(n) }) { return 3 }
        if ns.contains(where: { $0.contains(n) }) { return 2 }
        return norm(c.what).contains(n) || c.area.contains(n) ? 1 : 0
    }
    // A question in your own words: count the meaningful words that also appear in the definition or example.
    let ws = q.lowercased().split { !$0.isLetter }.map(String.init).filter { $0.count > 3 && !stop.contains($0) }
    func overlap(_ c: Concept) -> Int {
        let hay = (c.what + " " + c.say + " " + c.aka.joined(separator: " ")).lowercased()
        return ws.filter { hay.contains($0.dropLast($0.hasSuffix("s") ? 1 : 0)) }.count
    }
    return cs.map { ($0, score($0) * 10 + overlap($0)) }.filter { $0.1 > 0 }.sorted { $0.1 > $1.1 }.map { $0.0 }
}
