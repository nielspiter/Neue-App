import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): zwei Fotos derselben Stelle randbreit übereinander, oben alt, unten neu.

/// Ein Foto im Ausschnitt des Paars. Sein Tag steht auf einem dunklen Schild unten links, wo beim Ansatz nur Stirn ist.
struct DatedPhoto: View {
    let image: UIImage?
    let day: String
    let crop: PhotoCrop
    /// Streifen hinter der Uhr (`Montage.lead`), für beide Fotos gleich gerechnet, damit sie denselben Ausschnitt zeigen.
    var lead: CGFloat = 0
    /// Das obere Foto zeigt diesen Streifen, mit dunklem Verlauf für die Uhr; `nil` = das untere.
    var clock: CGFloat?
    /// Niedrige Fotos: kleineres Schild.
    var isCompact = false
    /// Steht klein unten rechts: dass es Beispiele sind, mit KI erzeugt.
    var note: String?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                photo(geo.size)
                if image != nil, let clock, clock > 0 { ClockShade(clock: clock) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .overlay(alignment: .bottom) {
            HStack(alignment: .bottom, spacing: 12) {
                label.layoutPriority(1)
                Spacer(minLength: 0)
                if let note { sampleNote(note) }
            }
        }
        .clipped()
    }

    @ViewBuilder private func photo(_ size: CGSize) -> some View {
        if let image {
            let above: CGFloat = clock == nil ? 0 : lead
            let part = CGSize(width: size.width, height: max(size.height - above, 0))
            let rect: CGRect = Montage.pairRect(image: image.size, crop: crop, in: part, lead: lead)
            Image(uiImage: image)
                .resizable()
                .frame(width: rect.width, height: rect.height)
                .offset(x: rect.minX, y: rect.minY + above)
                .frame(width: size.width, height: size.height, alignment: .topLeading)
                .clipped()
                // Der abgeschnittene Teil des Fotos darf keine Tipps abfangen.
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        } else {
            Ink.slot
        }
    }

    /// Weiß auf einem dunklen Schild wie der Tag, damit es auf Haut und Haar zu lesen ist. Lange Sprachen brechen um.
    private func sampleNote(_ note: String) -> some View {
        Text(note).font(.footnote)
            .foregroundStyle(.white)
            .multilineTextAlignment(.trailing)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.leading, 10)
            .padding(.trailing, 12)
            .padding(.vertical, isCompact ? 3 : 5)
            .background(Color.black.opacity(0.62), in: UnevenRoundedRectangle(topLeadingRadius: 10, style: .continuous))
    }

    private var label: some View {
        Text(day).font((isCompact ? Font.subheadline : Font.callout).weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(.white)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.leading, Ink.margin)
            .padding(.trailing, 14)
            .padding(.vertical, isCompact ? 3 : 7)
            .background(Color.black.opacity(0.78), in: UnevenRoundedRectangle(topTrailingRadius: 10, style: .continuous))
    }
}

/// Sanfter dunkler Verlauf hinter der Uhr: hell genug, dass die Haare darunter vergleichbar bleiben, dunkel genug für weiße Ziffern auf heller Haut.
private struct ClockShade: View {
    let clock: CGFloat

    var body: some View {
        LinearGradient(stops: [.init(color: .black.opacity(0.5), location: 0),
                               .init(color: .black.opacity(0.45), location: 0.6),
                               .init(color: .black.opacity(0), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(height: clock + 14)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Der Platz unter dem einzigen Foto, so hoch wie dieses und klar leer: ein gestrichelter Rahmen mit der Kopfform, daneben, was hier
/// hinkommt. Antippen öffnet die Kamera.
struct EmptyPhotoPlace: View {
    let zone: HairZone
    let title: String
    /// Tag des nächsten Checks; `nil` = heute oder noch kein Termin.
    let day: String?
    /// Kleines iPhone: weniger Luft.
    var isCompact = false

    var body: some View {
        HStack(spacing: isCompact ? 14 : 20) {
            ZoneOutline(zone: zone, isDashed: true).frame(maxWidth: 112, maxHeight: .infinity)
            // Ist der Rahmen niedrig oder die Schrift groß, weicht die Kamera dem Text.
            ViewThatFits(in: .vertical) {
                words(hasSign: true)
                words(hasSign: false)
            }
        }
        .padding(.horizontal, isCompact ? 12 : 18)
        .padding(.vertical, isCompact ? 4 : 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            Rectangle().strokeBorder(Ink.quiet, style: StrokeStyle(lineWidth: 1.2, dash: [6, 5]))
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, isCompact ? 6 : 12)
        .padding(.bottom, 2)
        .background(Ink.page)
        .contentShape(Rectangle())
    }

    private func words(hasSign: Bool) -> some View {
        VStack(alignment: .leading, spacing: isCompact ? 2 : 6) {
            if hasSign {
                Image(systemName: "camera").font(.system(size: isCompact ? 17 : 20, weight: .medium)).foregroundStyle(Ink.text)
            }
            Text(title).font((isCompact ? Font.subheadline : Font.body).weight(.semibold)).foregroundStyle(Ink.text)
            if let day { Text(day).font(.subheadline).foregroundStyle(Ink.muted) }
        }
        .multilineTextAlignment(.leading)
        .minimumScaleFactor(0.7)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Ein Bereich in der Reihe unter den Fotos, als ruhige Kapsel zum Antippen. Der gezeigte ist gefüllt. Sein Ergebnis steht darunter, sobald die
/// Überschrift es nicht schon für alle sagt (`Montage.shownWords`).
struct ZoneStatus: View {
    let zone: HairZone
    /// Das ganze Ergebnis, für VoiceOver.
    let result: String
    /// `nil` = steht schon in der Überschrift.
    let word: String?
    /// Dieser Bereich liegt gerade in den großen Fotos.
    let isShown: Bool
    let onShow: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        Button(action: onShow) {
            VStack(spacing: 0) {
                Text(zone.title).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                if let word { wordText(word) }
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(isShown ? Ink.onButton : Ink.text)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, minHeight: 40, maxHeight: .infinity)
            .background(isShown ? Ink.button : Ink.soft, in: shape)
            // Tippfläche mindestens 44 Punkte hoch.
            .contentShape(Rectangle().inset(by: -2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(zone.title): \(result)")
        .accessibilityAddTraits(isShown ? .isSelected : [])
        .accessibilityIdentifier("zone.\(zone.rawValue)")
    }

    /// Erst etwas kleiner in einer Zeile, sonst in zweien, nie abgeschnitten.
    private func wordText(_ word: String) -> some View {
        ViewThatFits(in: .horizontal) {
            Text(word).font(.footnote).lineLimit(1)
            Text(word).font(.caption).lineLimit(1)
            Text(word).font(.footnote).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Ein Rat mit seinem Zeichen davor. Alle Texte beginnen an derselben Kante; bei sehr großer Schrift steht das Zeichen darüber, damit lange
/// Wörter wie „Hautarztpraxis“ die ganze Breite haben.
private struct SignedAdvice<Content: View>: View {
    let sign: Montage.Sign
    let font: Font
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
        layout {
            Image(systemName: sign.rawValue).font(font).foregroundStyle(Ink.text)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(minWidth: 28)
                .accessibilityHidden(true)
            content().frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Alles, was auf die Praxis oder die Behandlung verweist, in einem Block auf einem grauen, randbreiten Streifen: oben groß,
/// was zuerst zu tun ist, darunter nach einer feinen Linie das Übrige, kleiner und auch mit fettem Anfang. Immer ganz zu lesen.
struct AdviceBlock: View {
    let points: [AdvicePoint]
    /// Größe des ersten Rats.
    let lead: Font
    /// Kleines iPhone: etwas kleinere Sätze und weniger Luft.
    var isSmall = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let first = points.first {
            SignedAdvice(sign: first.sign, font: lead) {
                VStack(alignment: .leading, spacing: isSmall ? 6 : 8) {
                    words(first, title: lead, detail: isSmall ? .callout : .body)
                    ForEach(Array(points.dropFirst())) { point in
                        Hairline()
                        words(point, title: .subheadline, detail: .subheadline)
                    }
                }
            }
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.leading)
            .dynamicTypeSize(...Montage.adviceLimit)
            .padding(.horizontal, Ink.margin)
            .padding(.vertical, isSmall ? 8 : 10)
            .background(Ink.soft)
        }
    }

    private func words(_ point: AdvicePoint, title titleFont: Font, detail detailFont: Font) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(whole(point.title)).font(titleFont.weight(.semibold))
            Text(whole(point.detail)).font(detailFont)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(point.sentence)
    }

    private func whole(_ text: String) -> String { typeSize.isAccessibilitySize ? text : Montage.keepingLastWords(text) }
}

/// „Neuer Check in 26 Tagen“, mit Kamera davor.
struct NextCheckRow: View {
    let title: String

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 12) {
                Image(systemName: "camera").font(.system(size: 19, weight: .regular)).foregroundStyle(Ink.text)
                    .frame(width: 28)
                Text(title).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Ink.muted)
            }
            .padding(.vertical, 12)
            .frame(minHeight: 51)
            .contentShape(Rectangle())
        }
    }
}

/// Dasselbe als ruhige Zeile direkt über dem festen Knopf.
struct NextCheckLine: View {
    let title: String

    var body: some View {
        HStack(spacing: 5) {
            Text(title).font(.subheadline)
            Image(systemName: "chevron.right").font(.caption2.weight(.semibold)).accessibilityHidden(true)
        }
        .foregroundStyle(Ink.muted)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, minHeight: Montage.nextLine)
        // Tippfläche 44 Punkte hoch.
        .contentShape(Rectangle().inset(by: -8))
    }
}

/// Wann in eine Hautarztpraxis, in voller Schriftfarbe, darunter leise, was die App nicht ist. Jeder Satz hat seine eigene Zeile.
struct CareNote: View {
    /// `nil` = ein Rat darüber nennt die Praxis schon.
    let practice: String?
    let note: String
    var isSmall = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 3) {
            if let practice {
                Text(practice).font(isSmall ? .footnote : .subheadline).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(note).font(isLarge ? .subheadline : .footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Wenn nichts Dringendes ansteht, drei kurze Sätze in Rängen: wie spät ein langsamer Rückgang zu sehen ist; darunter klein, wann in eine
/// Hautarztpraxis, und der Pflichthinweis. Immer ganz zu lesen, ohne Pfeil; den langen Wortlaut zeigt „Mehr“ weiter unten.
struct CalmAdvice: View {
    /// Kleines iPhone: weniger Luft.
    var isSmall = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let words: Montage.CalmWords = Montage.calmWords()
        VStack(alignment: .leading, spacing: isSmall ? 6 : 10) {
            Text(words.lead).font(isLarge ? .body : .subheadline).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
            CareNote(practice: words.practice, note: words.note, isSmall: !isLarge)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...Montage.adviceLimit)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("today.slow")
    }
}

/// Text zum Aufklappen: Der Pfeil steht direkt am letzten Wort und bricht nie allein um.
private struct FoldText: View {
    let text: String
    let isOpen: Bool

    var body: some View {
        let arrow: Text = Text(Image(systemName: isOpen ? "chevron.up" : "chevron.down")).font(.footnote.weight(.semibold)).foregroundColor(Ink.muted)
        let whole: Text = Text(text) + Text("\u{00A0}") + arrow
        return whole
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Nach mehreren unsicheren Fotos: fett der Rat zum nächsten Foto, darunter mit Zeichen der Schutz, der immer ganz dasteht. Die Erklärung
/// liegt weiter unten hinter „Mehr“.
struct UnsureAdvice: View {
    let words: UnsureWords
    /// Kleines iPhone: weniger Luft.
    var isSmall = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: isSmall ? 5 : 6) {
            Text(words.tip).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("today.unsure")
            sentences(words.protection)
        }
        .dynamicTypeSize(...Montage.adviceLimit)
    }

    /// Das Zeichen der Praxis steht im Text vor dem ersten Satz: So behalten alle Zeilen die ganze Breite und die Fotos ihre Höhe.
    private func signed(_ line: String) -> Text {
        guard line == words.protection.first else { return Text(line) }
        return Text(Image(systemName: Montage.Sign.practice.rawValue)) + Text("\u{00A0}" + line)
    }

    private func sentences(_ lines: [String]) -> some View {
        ForEach(lines, id: \.self) { line in
            signed(line).font(typeSize.isAccessibilitySize ? .body : .callout).foregroundStyle(Ink.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// „Mehr“: was zum Foto noch zu sagen ist. Der Schutzhinweis steht nie nur hier.
struct MoreRow: View {
    let lines: [String]
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { isOpen.toggle() } label: {
                FoldText(text: isOpen ? T("today.less") : T("today.more"), isOpen: isOpen)
                    .font(.body.weight(.medium))
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("today.more")
            if isOpen {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(lines, id: \.self) { line in
                        Text(line).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 4)
            }
        }
    }
}

/// Eine Regel für das nächste Foto, groß genug zum Lesen im Vorbeigehen.
struct PhotoRuleRow: View {
    let rule: PhotoRule
    let line: Bool

    var body: some View {
        VStack(spacing: 0) {
            if line { Hairline() }
            HStack(spacing: 14) {
                Image(systemName: rule.symbol).font(.system(size: 24, weight: .regular)).foregroundStyle(Ink.text)
                    .frame(width: 32)
                    .accessibilityHidden(true)
                Text(rule.title).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 44)
        }
    }
}
