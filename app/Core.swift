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
