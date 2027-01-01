import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): zwei Fotos derselben Stelle nebeneinander, links alt, rechts neu.

/// Ein Foto im Ausschnitt des Paars. Liegen die Fotos bei sehr großer Schrift übereinander, steht unten links sein Tag.
struct DatedPhoto: View {
    let image: UIImage?
    let zone: HairZone
    var day: String?

    var body: some View {
        Color.clear
            .overlay {
                if let image { CropPhoto(image: image, crop: zone.pair) } else { Ink.slot }
            }
            .overlay(alignment: .bottom) {
                if let day { label(day) }
            }
            .clipped()
    }

    private func label(_ day: String) -> some View {
        Text(day).font(.headline).lineLimit(1).minimumScaleFactor(0.6)
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.5), radius: 4)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 26)
            .padding(.bottom, 7)
            .background {
                LinearGradient(stops: [.init(color: .black.opacity(0), location: 0),
                                       .init(color: .black.opacity(0.5), location: 0.5),
                                       .init(color: .black.opacity(0.74), location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
    }
}

/// Die Tage über den zwei Fotos, immer beide gleich groß. Passt der längere nicht in eine Zeile, stehen beide erst kleiner, dann in zwei Zeilen.
struct PairDays: View {
    let first: String
    let second: String
    /// Rechts steht erst der nächste Termin, noch kein Foto.
    var isOpen = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            day(first, other: second, color: Ink.text)
                .padding(.leading, Ink.margin)
                .padding(.trailing, 4)
            day(second, other: first, color: isOpen ? Ink.muted : Ink.text)
                .padding(.horizontal, 12)
        }
        .accessibilityHidden(true)
    }

    private func day(_ text: String, other: String, color: Color) -> some View {
        ViewThatFits(in: .horizontal) {
            both(text, other, font: .body, lines: 1)
            both(text, other, font: .subheadline, lines: 1)
            both(text, other, font: .subheadline, lines: nil)
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Der andere Tag liegt unsichtbar darunter, damit beide Seiten dieselbe Größe wählen.
    private func both(_ text: String, _ other: String, font: Font, lines: Int?) -> some View {
        ZStack(alignment: .bottomLeading) {
            Text(other).hidden()
            Text(text)
        }
        .font(font.weight(.semibold))
        .lineLimit(lines)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein weiterer Bereich als kleines Bild mit Wort. Antippen öffnet die Einzelansicht, dort steht auch die Dichte.
struct ZoneWord: View {
    let zone: HairZone
    let image: UIImage?
    let word: String
    /// Hat sich hier etwas verändert, steht das Wort fett da.
    let isMove: Bool
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 10) {
                Group {
                    if let image { CropPhoto(image: image, crop: zone.thumb) } else { Ink.slot }
                }
                .frame(width: 52, height: 52)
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

/// Ärztlicher Rat in zwei Rängen: fett, was zu tun ist, darunter wann oder wie.
struct AdviceRow: View {
    let title: String
    let detail: String
    /// Größe des Hauptrats; `nil` = ein zweiter Rat in Lesegröße.
    var lead: Font?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if let lead {
                Text(whole(title)).font(lead.weight(.semibold))
                Text(whole(detail)).font(.body)
            } else {
                // In eine Zeile, wenn das mit etwas kleinerer Schrift geht; sonst in Lesegröße über mehrere.
                ViewThatFits(in: .horizontal) {
                    Text(title).font(.body.weight(.semibold)).lineLimit(1)
                    Text(title).font(.callout.weight(.semibold)).lineLimit(1)
                    Text(title).font(.subheadline.weight(.semibold)).lineLimit(1)
                    Text(whole(title)).font(.body.weight(.semibold))
                }
                Text(whole(detail)).font(.callout)
            }
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...Montage.adviceLimit)
        .accessibilityElement(children: .combine)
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

/// Wann in eine Hautarztpraxis, als Hauptsatz des Blocks. Darunter folgt klein, dass es keine ärztliche Beratung ist.
struct PracticeNote: View {
    let text: String

    var body: some View {
        Text(text).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dynamicTypeSize(...Montage.adviceLimit)
    }
}

/// Kurz und gut sichtbar, dass ein langsamer Rückgang erst spät zu sehen ist (fett) und was in eine Hautarztpraxis gehört. Ein Tipp zeigt
/// den ganzen Satz. Der Pflichthinweis nennt die Praxis dann nicht noch einmal (`StoryNotes.disclaimer`).
struct SlowNoteRow: View {
    /// Größe des fetten ersten Satzes.
    var lead: Font = .title2
    @State private var isOpen = false

    var body: some View {
        Button { isOpen.toggle() } label: {
            FoldText(text: isOpen ? T("slow.once") : T("slow.once.short"), isOpen: isOpen, lead: lead)
                .frame(maxWidth: .infinity, alignment: .leading)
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

    var body: some View {
        let arrow = Text(Image(systemName: isOpen ? "chevron.up" : "chevron.down")).font(.footnote.weight(.semibold)).foregroundColor(Ink.muted)
        let parts: (lead: String, rest: String) = lead != nil ? HairWords.split(text) : (lead: text, rest: "")
        let hasLead: Bool = !parts.rest.isEmpty
        let last: Text = Text(hasLead ? parts.rest : parts.lead) + Text("\u{00A0}") + arrow
        return VStack(alignment: .leading, spacing: 2) {
            if hasLead, let lead {
                Text(parts.lead).font(lead.weight(.semibold))
                last.font(.body)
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
