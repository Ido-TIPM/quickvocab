import CoreGraphics
import Vision

/// The word nearest `center` (normalized, origin bottom-left) in the image, and its concept if there is one.
/// Also tries the word joined to its neighbours, so "load balancer" matches from either word.
func pickWord(in image: CGImage, near center: CGPoint, _ concepts: [Concept]) -> (word: String, concept: Concept?)? {
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.usesLanguageCorrection = false // code and game words are not dictionary words
    try? VNImageRequestHandler(cgImage: image).perform([req])
    var best: (word: String, concept: Concept?, dist: CGFloat)?
    for obs in req.results ?? [] {
        guard let cand = obs.topCandidates(1).first else { continue }
        var ws: [(String, CGRect)] = []
        // Whitespace tokens, not linguistic words, so "client-side" and "N+1" stay whole.
        var start: String.Index?
        let s = cand.string
        for i in s.indices + [s.endIndex] {
            let space = i == s.endIndex || s[i].isWhitespace
            if !space, start == nil { start = i }
            if space, let st = start {
                let r = st..<i
                if let b = try? cand.boundingBox(for: r)?.boundingBox { ws.append((String(s[r]), b)) }
                start = nil
            }
        }
        for (i, (w, b)) in ws.enumerated() {
            let d = b.contains(center) ? 0 : hypot(b.midX - center.x, b.midY - center.y)
            guard d < 0.15, best == nil || d < best!.dist else { continue }
            let joined = [i > 0 ? ws[i - 1].0 + " " + w : nil, i + 1 < ws.count ? w + " " + ws[i + 1].0 : nil].compactMap { $0 }
            best = (w, ([w] + joined).lazy.compactMap { findWord($0, concepts) }.first, d)
        }
    }
    return best.map { ($0.word, $0.concept) }
}
