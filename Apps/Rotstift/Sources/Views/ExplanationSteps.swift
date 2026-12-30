import SwiftUI
import PhotoCore

/// Die Erklärung in Stufen: zuerst höchstens zwei Sätze, auf Tippen nur das Beispiel oder alles. Nur aus dem, was schon
/// im Ergebnis steht; nichts wird neu gesendet.
enum Explanation {
    enum Level: Equatable {
        case simple, normal, full
    }

    /// Höchstens so viele Sätze stehen ohne Tippen da.
    static let shown = 2

    /// Sätze eines Textes. Abkürzungen wie „z. B.“ beenden keinen Satz.
    static func sentences(_ text: String) -> [String] {
        var pieces: [String] = []
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: [.bySentences]) { piece, _, _, _ in
            let trimmed = piece?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !trimmed.isEmpty { pieces.append(contentsOf: splitBeforeNumbers(trimmed)) }
        }
        var result: [String] = []
        for piece in pieces {
            if let last = result.last, endsWithAbbreviation(last) || endsWithOrdinal(last) {
                result[result.count - 1] = last + " " + piece
            } else {
                result.append(piece)
            }
        }
        return result
    }

    /// Kürzel, nach denen eine Zahl zum selben Satz gehört („Aufg. 4“).
    private static let beforeNumbers: Set<String> = ["aufg", "abb", "bzw", "usw", "evtl", "kap", "art", "fig", "vgl", "max", "min", "zad", "rys"]

    /// Das iPhone trennt nicht, wenn der nächste Satz mit einer Zahl beginnt („… vorwärts. 8 und 5 sind 13.“).
    /// Getrennt wird nur nach einem Wort ab drei Buchstaben; „am 3. Mai“ und „z. B. 8“ bleiben ganz.
    private static func splitBeforeNumbers(_ text: String) -> [String] {
        let words: [String] = text.split(separator: " ").map(String.init)
        var result: [String] = []
        var current: [String] = []
        for (index, word) in words.enumerated() {
            current.append(word)
            guard index + 1 < words.count, let mark = word.last, ".!?".contains(mark),
                  let next = words[index + 1].first, next.isNumber else { continue }
            let plain: String = word.lowercased().filter(\.isLetter)
            guard plain.count >= 3, !word.contains(where: \.isNumber), !beforeNumbers.contains(plain) else { continue }
            result.append(current.joined(separator: " "))
            current = []
        }
        if !current.isEmpty { result.append(current.joined(separator: " ")) }
        return result
    }

    /// Endet auf eine Ordnungszahl („Am 3.“). Nur nach diesen Wörtern, sonst klebte „8 und 5 sind 13.“ am nächsten Satz.
    private static func endsWithOrdinal(_ text: String) -> Bool {
        let words: [String] = text.split(separator: " ").map(String.init)
        guard words.count >= 2, let last = words.last, last.hasSuffix(".") else { return false }
        let digits = last.dropLast()
        guard (1...2).contains(digits.count), digits.allSatisfy(\.isNumber) else { return false }
        return ["am", "der", "den", "dem", "des", "die", "das", "zum", "zur", "im", "vom", "ab", "bis"].contains(words[words.count - 2].lowercased())
    }

    /// Endet auf einen einzelnen Buchstaben mit Punkt („z.“, „B.“, „z.B.“).
    private static func endsWithAbbreviation(_ text: String) -> Bool {
        guard text.hasSuffix("."), let word = text.split(separator: " ").last else { return false }
        let parts = word.split(separator: ".")
        return !parts.isEmpty && parts.allSatisfy { $0.count == 1 && $0.allSatisfy(\.isLetter) }
    }

    /// `extras`: Tipp und Rat, die erst bei „ausführlicher“ dazukommen.
    static func text(_ level: Level, explanation: String, extras: [String] = []) -> String {
        let all = sentences(explanation)
        let short = Array(all.prefix(shown))
        switch level {
        // Der zweite Satz ist das eigene Beispiel des Kindes: das Greifbarste.
        case .simple: return short.last ?? explanation
        case .normal: return short.joined(separator: " ")
        case .full:
            let more = extras.filter { !$0.isEmpty && !explanation.contains($0) }
            return (all + more).joined(separator: " ")
        }
    }

    /// Ein Knopf steht nur da, wenn er wirklich etwas anderes zeigt.
    static func offers(_ level: Level, explanation: String, extras: [String] = []) -> Bool {
        text(level, explanation: explanation, extras: extras) != text(.normal, explanation: explanation, extras: extras)
    }
}

struct ExplanationSteps<Content: View>: View {
    let explanation: String
    var extras: [String] = []
    @ViewBuilder let content: (String) -> Content
    @State private var level = Explanation.Level.normal

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content(Explanation.text(level, explanation: explanation, extras: extras))
                .accessibilityElement(children: .combine)
            let simpler = Explanation.offers(.simple, explanation: explanation, extras: extras)
            let longer = Explanation.offers(.full, explanation: explanation, extras: extras)
            if simpler || longer {
                FlowLayout(spacing: 8) {
                    if simpler { button(.simple, T("explain.simpler")) }
                    if longer { button(.full, T("explain.more")) }
                }
                .buttonStyle(QuietButtonStyle())
            }
        }
    }

    /// Noch einmal getippt: zurück zu den zwei Sätzen.
    private func button(_ target: Explanation.Level, _ title: String) -> some View {
        Button(level == target ? T("explain.normal") : title) {
            Haptics.tick()
            withAnimation(.easeOut(duration: 0.2)) { level = level == target ? .normal : target }
        }
    }
}
