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

/// Ein weiterer Bereich als kleines Bild mit Wort. Antippen öffnet die Einzelansicht, dort steht auch die Dichte.
struct ZoneWord: View {
    let zone: HairZone
    let image: UIImage?
    let word: String
    /// Hat sich hier etwas verändert, steht das Wort fett da.
    let isMove: Bool
    /// Kleines iPhone: Bild so breit wie die Spalte, das Ergebnis darunter.
    var isTile = false
    let onOpen: () -> Void

    var body: some View {
        let layout = isTile ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 10))
        Button(action: onOpen) {
            layout {
                Color.clear
                    .overlay {
                        if let image { CropPhoto(image: image, crop: zone.thumb) } else { Ink.slot }
                    }
                    .frame(minWidth: 52, maxWidth: isTile ? .infinity : 52)
                    .frame(height: isTile ? 88 : 52)
                    .clipped()
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 5) {
                        Text(zone.title).font(.callout.weight(.medium)).foregroundStyle(Ink.text)
                        if image != nil {
                            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(Ink.muted)
                        }
                    }
                    // Passt das Wort nicht, steht es erst etwas kleiner in einer Zeile, sonst in zweien, nie abgeschnitten.
                    ViewThatFits(in: .horizontal) {
                        Text(word).font(.subheadline).lineLimit(1)
                        Text(word).font(.footnote).lineLimit(1)
                        Text(word).font(.footnote).fixedSize(horizontal: false, vertical: true)
                    }
                    .fontWeight(isMove ? .semibold : .regular)
                    .foregroundStyle(isMove ? Ink.text : Ink.muted)
                }
                .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(image == nil)
        .accessibilityLabel("\(zone.title): \(word)")
        .accessibilityHint(image == nil ? "" : T("timeline.open.hint"))
        .accessibilityIdentifier("zone.\(zone.rawValue)")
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

/// Ärztlicher Rat in zwei Rängen: fett, was zu tun ist, darunter wann oder wie.
struct AdviceRow: View {
    let title: String
    let detail: String
    /// Größe des Hauptrats (Praxis); `nil` = der Rat zur Behandlung, kleiner.
    var lead: Font?
    /// Kleines iPhone: der Satz unter dem Hauptrat etwas kleiner.
    var isSmall = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if let lead {
                SignedAdvice(sign: .practice, font: lead) {
                    words(title: lead, detail: isSmall ? .callout : .body, spacing: 2)
                }
            } else {
                SignedAdvice(sign: .treatment, font: .title3) {
                    words(title: .callout, detail: .subheadline, spacing: 1)
                }
            }
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...Montage.adviceLimit)
        .accessibilityElement(children: .combine)
    }

    private func words(title titleFont: Font, detail detailFont: Font, spacing: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            Text(whole(title)).font(titleFont.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
            Text(whole(detail)).font(detailFont).fixedSize(horizontal: false, vertical: true)
        }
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

/// Wann in eine Hautarztpraxis, als Hauptsatz. Dass es keine ärztliche Beratung ist, steht klein unter den Fotos.
struct PracticeNote: View {
    let text: String

    var body: some View {
        Text(text).font(.body.weight(.semibold)).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dynamicTypeSize(...Montage.adviceLimit)
    }
}

/// Kurz und gut sichtbar, dass ein langsamer Rückgang erst spät zu sehen ist (fett) und was in eine Hautarztpraxis gehört. Ein Tipp zeigt
/// den ganzen Satz. Der Pflichthinweis nennt die Praxis dann nicht noch einmal (`StoryNotes.disclaimer`).
struct SlowNoteRow: View {
    /// Größe des fetten ersten Satzes.
    var lead: Font = .title3
    /// Kleines iPhone: der Satz darunter etwas kleiner, wie bei `AdviceRow`.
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
