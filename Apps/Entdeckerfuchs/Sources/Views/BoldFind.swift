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
    /// Ohne Wiese: Feld des Funds neben der Frage.
    var beside: CGFloat = 96

    /// Das eigene Foto bekommt mehr Höhe: Dort steht kein Name darüber.
    var photo: CGFloat { stage + 70 }

    static let all: [FindSize] = [
        FindSize(title: 48, stage: 330, gap: 16, words: 1.25),
        FindSize(title: 48, stage: 290, gap: 16, words: 1.25),
        FindSize(title: 48, stage: 272, gap: 14, words: 1.2),
        FindSize(title: 46, stage: 255, gap: 14, words: 1.2),
        FindSize(title: 44, stage: 225, gap: 14, words: 1.2),
        FindSize(title: 40, stage: 200, gap: 12, words: 1.15),
        // Ab hier iPhone SE: enge Stufen, damit jeder freie Punkt dem Fund gehört.
        FindSize(title: 34, stage: 190, gap: 10, words: 1.05),
        FindSize(title: 34, stage: 180, gap: 10, words: 1.05),
        FindSize(title: 34, stage: 172, gap: 9, words: 1.05),
        FindSize(title: 34, stage: 164, gap: 9, words: 1.05),
        FindSize(title: 34, stage: 156, gap: 9, words: 1.05),
        FindSize(title: 34, stage: 148, gap: 9, words: 1.05),
        FindSize(title: 34, stage: 138, gap: 9, words: 1.05),
        FindSize(title: 34, stage: 116, gap: 9, words: 1.05),
        smallest
    ]
    /// Reicht auch das nicht, rollt die Seite; die Knöpfe bleiben dann fest unter dem Rollbereich stehen.
    static let smallest = FindSize(title: 34, stage: 96, gap: 8, words: 1.05)
    /// Der Fuchs fragt, und der Platz ist knapp: keine Wiese, der Fund steht in der Kammer neben der Frage.
    static let tiny = FindSize(title: 34, stage: 0, gap: 8, words: 1)
    /// Dasselbe mit größerem Fund, wo der Platz reicht.
    static let tinyWide = FindSize(title: 34, stage: 0, gap: 8, words: 1, beside: 124)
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

    /// Größte Schrift, bei der jedes Wort mit 6 % Luft in die Breite passt. Der Text selbst darf umbrechen.
    static func wordSize(for text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        guard width > 0 else { return wanted }
        let words = text.split(whereSeparator: \.isWhitespace).map(String.init)
        var size = wanted
        while size > 12 {
            let longest: CGFloat = words.map { Self.width(of: $0, size: size) }.max() ?? 0
            if longest * 1.06 <= width { break }
            size -= 1
        }
        return size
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

/// Der Schutzsatz der neuen Seite im vollen Wortlaut. Das Zeichen steht am Satzanfang: Alle Zeilen beginnen an derselben linken Kante
/// wie der Satz darunter und nutzen die ganze Breite. Steht er vor dem Bild, liegt er auf einem eigenen Feld.
struct FindNote: View {
    let level: SafetyLevel
    let text: String
    /// Wichtiger als der Fund: größer und auf eigenem Feld.
    var isFirst = false

    private var sign: Text {
        Text(Image(systemName: level.symbol))
            .font(.system(size: isFirst ? 32 : 30, weight: .semibold))
            .foregroundStyle(Color.foxAccentText)
            .baselineOffset(-3)
    }

    private var words: Text {
        // Das Zeichen bleibt beim ersten Wort, ein französisches „ !“ beim letzten.
        let whole: String = text.replacingOccurrences(of: " !", with: "\u{00A0}!").replacingOccurrences(of: " :", with: "\u{00A0}:")
        return Text(verbatim: "\u{00A0}" + whole)
            .font(.fox(.title3, .heavy))
            .foregroundStyle(Color.foxInk)
    }

    var body: some View {
        (sign + words)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Der Fund steht riesig auf der Kuppe der Wiese, der Fuchs klein daneben. Solange noch ausgeschnitten wird, wartet der Fuchs allein.
struct FindMeadow: View {
    let find: UIImage?
    let name: String
    let mood: FoxView.Mood?
    let width: CGFloat
    let height: CGFloat
    var pose: FoxView.Pose = .sniff
    /// Kein sauberer Ausschnitt: runde Öffnung mit Ring.
    var isRound = false
    /// Gefahr: Neben dem Fund steht ein Warndreieck, mit Abstand zu ihm und zum Fuchs.
    var warns = false

    private static let mark: CGFloat = 40
    /// Erde unter der Kuppe. Ist die Bühne niedrig oder der Fund eine Gefahr, geht die Höhe an das Bild.
    private var depth: CGFloat { warns || height < 200 ? 28 : 40 }
    private var ground: CGFloat { height - depth }

    var body: some View {
        let box: CGSize = pose.box
        let fox: CGFloat = min(width * (warns ? 0.26 : 0.31), ground * 0.89 * box.width / box.height)
        let wide: CGFloat = min(width * (warns ? 0.52 : 0.64), width - fox - 18)
        let left: CGFloat = width - 8 - wide
        // Die Kuppe liegt unter dem Fund: Er steht waagerecht auf, und sein Schatten passt zum Boden.
        let hill = Hill(left: ground + 24, top: ground, right: ground + 12, peak: (left + wide / 2) / max(width, 1))
        let foxFeet: CGFloat = hill.height(at: 4 + fox * 0.55, width: width)
        ZStack(alignment: .topLeading) {
            Meadow(hill: hill, tufts: [0.02, 0.07, 0.9, 0.97])
            place(feet: foxFeet + 3 + fox * pose.foot / box.width, left: 4, wide: fox) {
                FoxView(pose: pose, width: fox, look: CGPoint(x: 1, y: -0.4), mood: mood)
            }
            if let find {
                place(feet: ground + 4, left: left, wide: wide) {
                    FindPicture(image: find, isRound: isRound, name: name, wide: wide, tall: max(40, ground - 4), warns: warns)
                }
                .transition(.opacity)
                if warns { warning(beside: find, left: left, wide: wide) }
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .animation(.easeInOut(duration: 0.25), value: find != nil)
    }

    /// Das Warndreieck auf Höhe der Oberkante des Funds, links davon frei am Himmel.
    private func warning(beside find: UIImage, left: CGFloat, wide: CGFloat) -> some View {
        let shown: CGSize = FindPicture.shownSize(find, isRound: isRound, wide: wide, tall: max(40, ground - 4))
        let x: CGFloat = left + (wide - shown.width) / 2 - 12 - Self.mark
        let y: CGFloat = ground + 4 - max(shown.height, Self.mark + 10)
        return WarningMark(size: Self.mark).offset(x: x, y: max(0, y))
    }

    /// Stellt etwas mit den Füßen auf die Höhe `feet`.
    private func place<Content: View>(feet: CGFloat, left: CGFloat, wide: CGFloat, @ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(width: wide, height: max(0, feet), alignment: .bottom)
            .offset(x: left)
    }
}

/// Warndreieck neben einem gefährlichen Fund. VoiceOver liest die Warnung in der Überschrift.
struct WarningMark: View {
    let size: CGFloat

    var body: some View {
        Image(systemName: "exclamationmark.triangle.fill")
            .resizable()
            .scaledToFit()
            .symbolRenderingMode(.palette)
            .foregroundStyle(Color.white, Color.foxDeep)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Der Fund so groß, wie er in das Feld passt: sauber ausgeschnitten mit weichem Bodenschatten, sonst als runde Öffnung mit Ring.
struct FindPicture: View {
    let image: UIImage
    let isRound: Bool
    let name: String
    let wide: CGFloat
    let tall: CGFloat
    /// Gefahr: kräftiger Ring um die runde Öffnung.
    var warns = false

    /// Größe des Motivs im Feld, ohne leeren Rand.
    static func fit(_ size: CGSize, wide: CGFloat, tall: CGFloat) -> CGSize {
        guard size.width > 0, size.height > 0 else { return CGSize(width: wide, height: tall) }
        let scale: CGFloat = min(wide / size.width, tall / size.height)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    static func shownSize(_ image: UIImage, isRound: Bool, wide: CGFloat, tall: CGFloat) -> CGSize {
        let side: CGFloat = min(wide, tall)
        return isRound ? CGSize(width: side, height: side) : fit(image.size, wide: wide, tall: tall)
    }

    var body: some View {
        let fit: CGSize = Self.shownSize(image, isRound: isRound, wide: wide, tall: tall)
        picture(fit)
            .frame(width: fit.width, height: fit.height, alignment: .bottom)
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isImage)
    }

    @ViewBuilder private func picture(_ fit: CGSize) -> some View {
        if isRound {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: fit.width, height: fit.height)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(warns ? Color.foxDeep : Color.foxLine, lineWidth: warns ? 5 : 2) }
        } else {
            StickerImage(image: image, size: fit.width, alignment: .bottom, grounded: true, tall: fit.height, softShadow: true)
        }
    }
}

/// „Mehr vom Fuchs“ als Kapsel, 44 Punkt hoch.
struct MoreButton: View {
    var onEarth = false
    var inset: CGFloat = 16
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(T("result.more"))
                .font(.fox(.headline, .heavy))
                .foregroundStyle(Color.foxInk)
                .padding(.horizontal, inset)
                .padding(.vertical, 6)
                .frame(minHeight: 44)
                .background(onEarth ? Color.room : Color.foxSky, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Eine Ebene tiefer: alle Sätze zum Fund, groß und einzeln, mit Schutzsatz und KI-Hinweis.
struct FoxMoreSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let analysis: FindAnalysis
    let reader: ReadAloud

    private var parts: [ReadAloud.Part] {
        let note: [ReadAloud.Part] = analysis.safetyText.map { [ReadAloud.Part($0)] } ?? []
        return note + analysis.explanation.map { ReadAloud.Part($0, language: analysis.textLanguage) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .top) {
                    Text(title)
                        .font(.fox(.title, .heavy))
                        .foregroundStyle(Color.foxInk)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 12)
                    CloseButton { dismiss() }
                }
                if let note = analysis.safetyText { SafetyLine(level: analysis.effectiveSafety, text: note) }
                ForEach(analysis.explanation, id: \.self) { sentence in
                    Text(sentence)
                        .font(.fox(.title2, .bold))
                        .foregroundStyle(Color.foxInk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ReadCapsule(reader: reader, parts: parts)
                Text(T("result.ai"))
                    .font(.fox(.footnote, .semibold))
                    .foregroundStyle(Color.foxQuiet)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .foxBackground()
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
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
