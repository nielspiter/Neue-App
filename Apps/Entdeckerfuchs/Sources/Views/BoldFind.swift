import SwiftUI
import UIKit
import PhotoCore

/// Maße der neuen Ergebnis-Seite: von reichlich Platz bis iPhone SE. Zuerst wird die Bühne niedriger, dann die Schrift kleiner.
struct FindSize: Hashable {
    let title: CGFloat
    /// Höhe der Wiese mit Fuchs und Fund.
    let stage: CGFloat
    let gap: CGFloat
    /// Erklärung, 1 = wie auf der bisherigen Seite.
    let words: CGFloat

    /// Das eigene Foto bekommt mehr Höhe: Dort steht kein Name darüber.
    var photo: CGFloat { stage + 70 }

    static let all: [FindSize] = [
        FindSize(title: 48, stage: 330, gap: 16, words: 1.05),
        FindSize(title: 48, stage: 290, gap: 16, words: 1.05),
        FindSize(title: 46, stage: 255, gap: 14, words: 1),
        FindSize(title: 44, stage: 225, gap: 14, words: 1),
        FindSize(title: 40, stage: 200, gap: 12, words: 0.95),
        FindSize(title: 34, stage: 185, gap: 11, words: 0.9),
        FindSize(title: 34, stage: 160, gap: 10, words: 0.9),
        FindSize(title: 34, stage: 138, gap: 10, words: 0.9),
        FindSize(title: 34, stage: 116, gap: 9, words: 0.9),
        smallest
    ]
    /// Reicht auch das nicht, rollt die Seite; „Vorlesen“ und „Das stimmt nicht“ bleiben dann fest unter dem Rollbereich stehen.
    static let smallest = FindSize(title: 34, stage: 96, gap: 8, words: 0.9)
}

/// Die Überschrift der neuen Ergebnis-Seite.
enum FindTitle {
    /// „Ein Marienkäfer“. Ohne passenden Artikel steht nur der Name da, und nur Geratenes bekommt keinen Namen.
    static func text(for analysis: FindAnalysis, confirmed: Bool) -> String {
        if analysis.hidesName(confirmed: confirmed) { return T("result.unsure.title") }
        let article = Certainty.article(name: analysis.name, displayName: analysis.displayName)
        // „Einen Marienkäfer“ wäre als Überschrift falsch.
        guard let article, article != "einen" else { return analysis.name }
        let full = analysis.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return full.prefix(1).uppercased() + String(full.dropFirst())
    }

    static func font(_ size: CGFloat) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: .heavy)
        guard let round = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: round, size: size)
    }

    static func width(of text: String, size: CGFloat) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: font(size)]).width
    }

    /// Größte Schrift, bei der jedes Wort mit 6 % Luft in eine Zeile passt und der ganze Name in zwei: Kein Wort bricht in der Mitte.
    static func size(for text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        guard width > 0 else { return wanted }
        let words = text.split(whereSeparator: \.isWhitespace).map(String.init)
        var size = wanted
        while size > 14 {
            let longest: CGFloat = words.map { Self.width(of: $0, size: size) }.max() ?? 0
            let whole: CGFloat = Self.width(of: text, size: size)
            if longest * 1.06 <= width, whole <= width * 1.7 { break }
            size -= 1
        }
        return size
    }
}

/// Jeder Satz auf einer eigenen Zeile, im vollen Wortlaut: So hört ein Gedanke auf, bevor der nächste beginnt.
struct SentenceLines: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(Self.split(text).enumerated()), id: \.offset) { _, line in
                Text(line).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }

    /// Trennt nach „.“ oder „!“ vor einem Leerzeichen. Mit Leerzeichen verbunden ergibt sich wieder genau der ganze Text.
    static func split(_ text: String) -> [String] {
        var lines: [String] = []
        var line = ""
        var ended = false
        for sign in text {
            if ended, sign == " " {
                lines.append(line)
                line = ""
            } else {
                line.append(sign)
            }
            ended = sign == "." || sign == "!"
        }
        if !line.isEmpty { lines.append(line) }
        return lines
    }
}

/// Der Schutzsatz der neuen Seite im vollen Wortlaut, mit großem Zeichen. Steht er vor dem Bild, liegt er auf einem eigenen Feld.
struct FindNote: View {
    let level: SafetyLevel
    let text: String
    /// Wichtiger als der Fund: größer und auf eigenem Feld.
    var isFirst = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: level.symbol)
                .font(.system(size: isFirst ? 38 : 34, weight: .semibold))
                .foregroundStyle(Color.foxAccentText)
                .frame(width: isFirst ? 40 : 36)
            SentenceLines(text: text)
                .font(.fox(isFirst ? .title3 : .headline, .heavy))
                .foregroundStyle(Color.foxInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Der Fund steht riesig auf der Wiese, der Fuchs staunt klein daneben. Solange noch ausgeschnitten wird, wartet der Fuchs allein.
struct FindMeadow: View {
    let find: UIImage?
    let name: String
    let mood: FoxView.Mood?
    let width: CGFloat
    let height: CGFloat

    private static let depth: CGFloat = 40
    private var ground: CGFloat { height - Self.depth }

    var body: some View {
        let hill = Hill(left: ground + 24, top: ground, right: ground + 24)
        let fox: CGFloat = min(width * 0.31, ground * 1.3)
        let wide: CGFloat = min(width * 0.64, width - fox - 18)
        let foxFeet: CGFloat = hill.height(at: 4 + fox * 0.55, width: width)
        let findFeet: CGFloat = hill.height(at: width - 8 - wide / 2, width: width)
        ZStack(alignment: .topLeading) {
            Meadow(hill: hill, tufts: [0.02, 0.07, 0.9, 0.97])
            place(feet: foxFeet + 3 + fox * 8 / 330, left: 4, wide: fox) {
                FoxView(pose: .sniff, width: fox, look: CGPoint(x: 1, y: -0.4), mood: mood)
            }
            if let find {
                place(feet: findFeet + 4, left: width - 8 - wide, wide: wide) {
                    StickerImage(image: find, size: wide, alignment: .bottom, grounded: true, tall: max(40, findFeet - 4))
                        .accessibilityElement()
                        .accessibilityLabel(name)
                        .accessibilityAddTraits(.isImage)
                }
                .transition(.opacity)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .animation(.easeInOut(duration: 0.25), value: find != nil)
    }

    /// Stellt etwas mit den Füßen auf die Höhe `feet`.
    private func place<Content: View>(feet: CGFloat, left: CGFloat, wide: CGFloat, @ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(width: wide, height: max(0, feet), alignment: .bottom)
            .offset(x: left)
    }
}

/// Kein sauberer Ausschnitt: Das eigene Foto bleibt groß stehen, bis hinter die Uhr, und der Fuchs sitzt davor.
struct FindPhoto: View {
    let photo: UIImage
    let name: String
    let width: CGFloat
    let height: CGFloat
    /// Höhe der Uhrzeile darüber.
    let inset: CGFloat

    private static let strip: CGFloat = 46

    var body: some View {
        let hill = Hill(left: 32, top: 8, right: 32)
        let fox: CGFloat = min(width * 0.3, height * 0.55)
        let feet: CGFloat = hill.height(at: 6 + fox / 2, width: width)
        ZStack(alignment: .bottomLeading) {
            Meadow(hill: hill, tufts: [0.02, 0.07, 0.9, 0.97]).frame(height: Self.strip)
            FoxView(pose: .back, width: fox)
                .offset(x: 6, y: -(Self.strip - feet) + 3 + fox * 6 / 250)
        }
        .frame(width: width, height: height, alignment: .bottomLeading)
        .background(alignment: .bottom) { picture }
    }

    private var picture: some View {
        // Größe fest: Ein Querformat darf die Seite nicht auseinanderziehen.
        Color.earth
            .frame(width: width, height: max(0, height + inset - 10))
            .overlay { Image(uiImage: photo).resizable().scaledToFill() }
            .overlay(alignment: .top) {
                // Die Uhr bleibt auf jedem Foto lesbar, hell wie dunkel.
                LinearGradient(colors: [Color.burrowSky.opacity(0.85), Color.burrowSky.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: inset + 36)
            }
            .clipped()
            .padding(.bottom, 10)
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isImage)
    }
}
