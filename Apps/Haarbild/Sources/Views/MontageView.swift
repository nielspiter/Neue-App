import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): Fotos aus zwei oder drei Checks, zu einem Bild gelegt.

/// Jedes Stück hat sein Datum darüber und eine klare Linie davor, damit niemand die Montage für ein einziges Foto hält.
/// Ohne Lücke zeigt jedes Stück den Teil des Ausschnitts, der an seiner Stelle liegt: So lässt sich an den Kanten vergleichen.
struct MontageView: View {
    let images: [UIImage?]
    let dates: [String]
    /// Je Übergang, ob dort eine Lücke bleibt.
    let gaps: [Bool]
    let zone: HairZone
    /// Rechts liegt das neueste Foto: Dort beginnt es mit der hellblauen Kante.
    let endsWithNewest: Bool
    let height: CGFloat
    /// Alles in einem Satz, für VoiceOver.
    let label: String
    let onOpen: () -> Void

    @State private var seam: CGFloat?

    private var hasGap: Bool { gaps.contains(true) }
    private var isMovable: Bool { images.count > 1 && !hasGap }
    /// Mit einer Lücke zeigt jeder Streifen dieselbe Stelle für sich, bündig zum Text.
    private var showsSameSpot: Bool { hasGap }
    private var inset: CGFloat { hasGap ? Ink.margin : 0 }

    var body: some View {
        GeometryReader { geo in
            let width: CGFloat = max(geo.size.width - 2 * inset, 0)
            let frames: [Montage.Frame] = Montage.frames(width: width, gaps: gaps, seam: seam)
            ZStack(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    ForEach(images.indices, id: \.self) { index in
                        if index < frames.count { piece(index, frames[index], width: width) }
                    }
                }
                .frame(width: width, height: geo.size.height, alignment: .topLeading)
                .padding(.horizontal, inset)
                .contentShape(Rectangle())
                .onTapGesture(perform: onOpen)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onOpen() }
                .accessibilityIdentifier("today.montage")
                if isMovable, let last = frames.last {
                    handle(at: last.x, width: width)
                }
            }
            .coordinateSpace(name: "montage")
        }
        .frame(height: Montage.dateHeight + height)
        .clipped()
    }

    private func piece(_ index: Int, _ frame: Montage.Frame, width: CGFloat) -> some View {
        let isTouching = index > 0 && index <= gaps.count && !gaps[index - 1]
        let isNewest = endsWithNewest && index == images.count - 1
        return VStack(alignment: .leading, spacing: 0) {
            date(index, isNewest: isNewest, isTouching: isTouching)
                .frame(width: frame.width, height: Montage.dateHeight, alignment: .leading)
                .overlay(alignment: .leading) {
                    if isTouching { Rectangle().fill(isNewest ? Ink.signal : Ink.quiet).frame(width: 3) }
                }
            photo(index, frame, width: width)
                .overlay(alignment: .leading) {
                    if isTouching { Rectangle().fill(isNewest ? Ink.signal : Color.white).frame(width: 3) }
                }
        }
        .offset(x: frame.x)
    }

    private func date(_ index: Int, isNewest: Bool, isTouching: Bool) -> some View {
        Text(index < dates.count ? dates[index] : "")
            .font(.subheadline.weight(isNewest ? .semibold : .medium))
            .foregroundStyle(isNewest ? Ink.text : Ink.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.leading, isTouching ? 10 : hasGap ? 0 : Ink.margin)
            .padding(.trailing, 4)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// Nur ein Ausschnitt des Fotos, unverändert.
    private func photo(_ index: Int, _ frame: Montage.Frame, width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if let image = images[index] {
                if showsSameSpot {
                    CropPhoto(image: image, crop: zone.strip)
                } else {
                    CropPhoto(image: image, crop: zone.wide)
                        .frame(width: width, height: height)
                        .offset(x: -frame.x)
                }
            } else {
                Ink.slot
            }
        }
        .frame(width: frame.width, height: height, alignment: .topLeading)
        .clipped()
    }

    /// Derselbe Griff wie an der Naht.
    private func handle(at x: CGFloat, width: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            Color.clear
            HStack(spacing: 5) {
                Image(systemName: "chevron.left")
                Image(systemName: "chevron.right")
            }
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Ink.onWhite)
            .frame(width: 44, height: 44)
            .background(.white, in: Circle())
            .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
            .padding(.bottom, 14)
        }
        .frame(width: 64, height: height)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 5, coordinateSpace: .named("montage"))
                .onChanged { move(to: $0.location.x / max(width, 1)) }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("seam.a11y", zone.title))
        .accessibilityValue("\(Int((x / max(width, 1) * 100).rounded())) %")
        .accessibilityAdjustableAction { direction in
            let now: CGFloat = x / max(width, 1)
            switch direction {
            case .increment: move(to: now + 0.1)
            case .decrement: move(to: now - 0.1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("montage.handle")
        .offset(x: x - 32, y: Montage.dateHeight)
    }

    private func move(to value: CGFloat) { seam = Montage.clamp(value, count: images.count) }
}

/// Kurz und gut sichtbar, dass ein langsamer Rückgang erst spät zu sehen ist und was in eine Hautarztpraxis gehört. Ein Tipp zeigt den
/// ganzen Satz. Der Pflichthinweis nennt die Praxis dann nicht noch einmal (`StoryNotes.disclaimer`).
struct SlowNoteRow: View {
    /// Steht irgendwo „mittel“, erklärt der aufgeklappte Teil auch dieses Wort.
    let explainsMedium: Bool
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { isOpen.toggle() } label: {
                FoldText(text: isOpen ? T("slow.once") : T("slow.once.short"), isOpen: isOpen)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("today.slow")
            if isOpen, explainsMedium { MediumNote().padding(.top, 6) }
        }
    }
}

/// Text zum Aufklappen: Der Pfeil steht direkt am letzten Wort und bricht nie allein um.
private struct FoldText: View {
    let text: String
    let isOpen: Bool

    var body: some View {
        let arrow = Text(Image(systemName: isOpen ? "chevron.up" : "chevron.down")).font(.footnote.weight(.semibold)).foregroundColor(Ink.muted)
        let words: Text = Text(text) + Text("\u{00A0}") + arrow
        return words
            .font(.body)
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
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
                    .fontWeight(.medium)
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
