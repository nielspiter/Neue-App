import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): zwei Fotos derselben Stelle übereinander, alt über neu.

/// Ein flaches Foto über die ganze Breite, unten links sein Tag.
struct DatedPhoto: View {
    let image: UIImage?
    let zone: HairZone
    let day: String
    /// Vier weiße Ecken um die Stelle, an der sich etwas verändert hat.
    var marks = false
    /// Welcher Bereich das ist oder „dieselbe Stelle“, unten rechts. Bei großer Schrift steht es unter den Fotos (`Montage.showsWordsBelow`).
    var note: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Color.clear
            .overlay {
                if let image { CropPhoto(image: image, crop: zone.flat) } else { Ink.slot }
            }
            .overlay(alignment: .bottom) { label }
            .overlay {
                if marks, let image {
                    SpotMark(image: image.size, zone: zone, top: 8, bottom: Montage.dateSpace(typeSize), crop: zone.flat)
                }
            }
            .clipped()
    }

    private var label: some View {
        // Immer eine Zeile: Eine zweite läge auf den weißen Ecken.
        ViewThatFits(in: .horizontal) {
            line(date: .title3, word: .subheadline)
            line(date: .headline, word: .footnote)
            line(date: .headline, word: .footnote).minimumScaleFactor(0.6)
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.5), radius: 4)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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

    private func line(date: Font, word: Font) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(day).font(date.weight(.semibold)).lineLimit(1)
            Spacer(minLength: 0)
            if let note, !Montage.showsWordsBelow(typeSize) { Text(note).font(word.weight(.medium)).lineLimit(1) }
        }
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

/// Ärztlicher Rat als Zeile mit Zeichen: fett, was zu tun ist, darunter wann oder wie.
struct AdviceRow: View {
    let symbol: String
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol).font(.system(size: 21, weight: .regular)).foregroundStyle(Ink.text)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.body.weight(.semibold))
                    Text(detail).font(.callout)
                }
                .foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 11)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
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

/// Ruhige Linie über dem ärztlichen Rat: trennt ihn von Fotos und Bereichen.
private struct CareBlock<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Hairline()
            content.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Wann in eine Hautarztpraxis, als Hauptsatz des Blocks. Darunter folgt klein, dass es keine ärztliche Beratung ist.
struct PracticeNote: View {
    let text: String

    var body: some View {
        CareBlock {
            Text(text).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Kurz und gut sichtbar, dass ein langsamer Rückgang erst spät zu sehen ist (fett) und was in eine Hautarztpraxis gehört. Ein Tipp zeigt
/// den ganzen Satz. Der Pflichthinweis nennt die Praxis dann nicht noch einmal (`StoryNotes.disclaimer`).
struct SlowNoteRow: View {
    @State private var isOpen = false

    var body: some View {
        Button { isOpen.toggle() } label: {
            CareBlock { FoldText(text: isOpen ? T("slow.once") : T("slow.once.short"), isOpen: isOpen, boldLead: true) }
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
    /// Der erste Satz steht als eigene Zeile fett und größer da.
    var boldLead = false

    var body: some View {
        let arrow = Text(Image(systemName: isOpen ? "chevron.up" : "chevron.down")).font(.footnote.weight(.semibold)).foregroundColor(Ink.muted)
        let parts: (lead: String, rest: String) = boldLead ? HairWords.split(text) : (lead: text, rest: "")
        let hasLead: Bool = !parts.rest.isEmpty
        let last: Text = Text(hasLead ? parts.rest : parts.lead) + Text("\u{00A0}") + arrow
        return VStack(alignment: .leading, spacing: 2) {
            if hasLead {
                Text(parts.lead).font(.body.weight(.semibold))
                last.font(.callout)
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
