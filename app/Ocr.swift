import CoreGraphics
import Vision

/// The word nearest `center` (normalized, origin bottom-left) in the image, and its concept if there is one.
/// Look at the entire recognized line for the longest concept that covers the pointer.
func pickWord(in image: CGImage, near center: CGPoint, _ index: ConceptIndex) -> (word: String, concept: Concept?)? {
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.usesLanguageCorrection = false // code and game words are not dictionary words
    try? VNImageRequestHandler(cgImage: image).perform([req])
    var best: (line: [String], position: Int, dist: CGFloat)?
    for obs in req.results ?? [] {
        guard let cand = obs.topCandidates(1).first else { continue }
        // Keep "client-side" and "N+1" intact and use the original line for neighboring words.
        let parts = cand.string.split(whereSeparator: \.isWhitespace)
        let line = parts.map(String.init)
        for (i, word) in parts.enumerated() {
            guard let b = try? cand.boundingBox(for: word.startIndex..<word.endIndex)?.boundingBox else { continue }
            let d = b.contains(center) ? 0 : hypot(b.midX - center.x, b.midY - center.y)
            guard d < 0.15, best == nil || d < best!.dist else { continue }
            best = (line, i, d)
        }
    }
    guard let hit = best else { return nil }
    return (hit.line[hit.position], index.findPhrase(in: hit.line, at: hit.position))
}
