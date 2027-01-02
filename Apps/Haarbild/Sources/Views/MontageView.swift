import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): zwei Fotos derselben Stelle randbreit übereinander, oben alt, unten neu.

/// Ein Foto im Ausschnitt des Paars. Sein Tag steht auf einem kleinen dunklen Feld unten links, wo beim Ansatz nur Stirn ist.
struct DatedPhoto: View {
    let image: UIImage?
    let zone: HairZone
    let day: String

    var body: some View {
        Color.clear
            .overlay {
                if let image { CropPhoto(image: image, crop: zone.pair) } else { Ink.slot }
            }
            .overlay(alignment: .bottomLeading) { label }
            .clipped()
    }

    private var label: some View {
        Text(day).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(.white)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.leading, Ink.margin)
            .padding(.trailing, 10)
            .padding(.vertical, 2)
            .background(Color.black.opacity(0.66))
    }
}

/// Der Platz unter dem einzigen Foto: wann der nächste Check dran ist, mit Kamera davor.
struct NextPhotoPlace: View {
    let title: String
    /// Tag des nächsten Checks; `nil` = heute.
    let day: String?

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "camera")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Ink.text)
                .frame(width: 44, height: 44)
                .background(Ink.page, in: Circle())
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                if let day { Text(day).font(.subheadline).foregroundStyle(Ink.muted) }
            }
            .multilineTextAlignment(.leading)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Ink.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Ink.slot)
        .contentShape(Rectangle())
    }
}

/// Ein Bereich in der Reihe unter den Fotos, als Feld zum Antippen: Name und kurzes Ergebnis. Der gezeigte ist gefüllt, die übrigen
/// haben nur einen feinen Rand.
struct ZoneStatus: View {
    let zone: HairZone
    let word: String
    /// Dieser Bereich liegt gerade in den großen Fotos.
    let isShown: Bool
    /// Alle Bereiche haben dasselbe Ergebnis: Es steht klein und leise da.
    var isQuiet = false
    let onShow: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        Button(action: onShow) {
            VStack(spacing: 1) {
                Text(zone.title).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                // Erst etwas kleiner in einer Zeile, sonst in zweien, nie abgeschnitten.
                ViewThatFits(in: .horizontal) {
                    if !isQuiet { Text(word).font(.footnote).lineLimit(1) }
                    Text(word).font(.caption).lineLimit(1)
                    Text(word).font(isQuiet ? .caption : .footnote).fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(wordColor)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(isShown ? Ink.onButton : Ink.text)
            .padding(.horizontal, 6)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, minHeight: 48, maxHeight: .infinity)
            .background(isShown ? Ink.button : Color.clear, in: shape)
            .overlay { if !isShown { shape.strokeBorder(Ink.line, lineWidth: 1) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(zone.title): \(word)")
        .accessibilityAddTraits(isShown ? .isSelected : [])
        .accessibilityIdentifier("zone.\(zone.rawValue)")
    }

    private var wordColor: Color {
        if isShown { return isQuiet ? Ink.onButton.opacity(0.8) : Ink.onButton }
        return isQuiet ? Ink.muted : Ink.text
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
                VStack(alignment: .leading, spacing: isSmall ? 8 : 10) {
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
            .padding(.vertical, isSmall ? 10 : 14)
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

/// Kurz und gut sichtbar, dass ein langsamer Rückgang erst spät zu sehen ist (fett) und was in eine Hautarztpraxis gehört. Ein Tipp zeigt
/// den ganzen Satz. Der Pflichthinweis nennt die Praxis dann nicht noch einmal (`StoryNotes.disclaimer`).
struct SlowNoteRow: View {
    /// Größe des fetten ersten Satzes.
    var lead: Font = .title3
    /// Kleines iPhone: der Satz darunter etwas kleiner, wie bei `AdviceBlock`.
    var isSmall = false
    @State private var isOpen = false

    var body: some View {
        Button { isOpen.toggle() } label: {
            SignedAdvice(sign: .slow, font: lead) {
                FoldText(text: isOpen ? T("slow.once") : T("slow.once.short"), isOpen: isOpen, lead: lead, detail: isSmall ? .callout : .body)
            }
                .dynamicTypeSize(...Montage.adviceLimit)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("today.slow")
    }
}

/// Text zum Aufklappen: Der Pfeil steht direkt am letzten Wort und bricht nie allein um.
private struct FoldText: View {
    let text: String
    let isOpen: Bool
    /// Der erste Satz steht in dieser Größe als eigener Absatz fett da.
    var lead: Font?
    var detail: Font = .body

    var body: some View {
        let arrow = Text(Image(systemName: isOpen ? "chevron.up" : "chevron.down")).font(.footnote.weight(.semibold)).foregroundColor(Ink.muted)
        let parts: (lead: String, rest: String) = lead != nil ? HairWords.split(text) : (lead: text, rest: "")
        let hasLead: Bool = !parts.rest.isEmpty
        let last: Text = Text(hasLead ? parts.rest : parts.lead) + Text("\u{00A0}") + arrow
        return VStack(alignment: .leading, spacing: 2) {
            if hasLead, let lead {
                Balanced { Text(parts.lead).font(lead.weight(.semibold)) }
                last.font(detail)
            } else {
                last
            }
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Nach mehreren unsicheren Fotos: fett der Rat zum nächsten Foto, der Pfeil daran zeigt die Erklärung. Der Schutz darunter steht immer da.
struct UnsureAdvice: View {
    let words: UnsureWords
    /// Kleines iPhone: weniger Luft.
    var isSmall = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: isSmall ? 5 : 6) {
            Button { isOpen.toggle() } label: {
                FoldText(text: words.tip, isOpen: isOpen)
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T(isOpen ? "today.less" : "today.more"))
            .accessibilityIdentifier("today.unsure")
            if isOpen { sentences(words.more).padding(.bottom, 4) }
            sentences(words.protection)
        }
        .dynamicTypeSize(...Montage.adviceLimit)
    }

    private func sentences(_ lines: [String]) -> some View {
        ForEach(lines, id: \.self) { line in
            Text(line).font(typeSize.isAccessibilitySize ? .body : .callout).foregroundStyle(Ink.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// „Mehr“: was zum nicht gezählten Foto noch zu sagen ist. Der Schutzhinweis steht nie nur hier.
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
