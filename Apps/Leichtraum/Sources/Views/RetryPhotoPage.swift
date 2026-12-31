import SwiftUI
import PhotoCore

/// Was am Foto nicht ging und wie das nächste klappt. Nur Worte, ohne Oberfläche (getestet).
struct PhotoAdvice: Equatable {
    var title: String
    /// Höchstens drei Schritte, der wichtigste zuerst.
    var steps: [String]

    /// `summary`: der Satz der KI, wie das Foto besser wird. Er gilt nur, wenn der Grund nicht schon feststeht.
    static func make(problem: String, summary: String, isSpace: Bool, isAfter: Bool) -> PhotoAdvice {
        let title: String
        let fix: String
        switch problem {
        case "too_dark":
            title = T("retry.dark.title")
            fix = T("retry.dark.fix")
        case "too_close":
            title = T("retry.close.title")
            fix = T("retry.close.fix")
        case "blurry":
            title = T("retry.blurry.title")
            fix = T("retry.blurry.fix")
        case "no_room":
            title = T("retry.noRoom.title")
            fix = summary.isEmpty ? T("retry.noRoom.fix") : summary
        default:
            // Raum erkannt, aber ohne Aufgaben: Dann beschreibt der Satz der KI den Raum und hilft hier nicht.
            title = isSpace ? T("retry.noPlan.title") : T("result.none.title")
            fix = isSpace || summary.isEmpty ? T("result.none.body") : summary
        }
        if isAfter { return PhotoAdvice(title: title, steps: [fix, T("scan.after.tip.1")]) }
        // „Geh zurück“ steht dann schon im ersten Schritt.
        if problem == "too_close" { return PhotoAdvice(title: title, steps: [fix, T("scan.tip.2")]) }
        return PhotoAdvice(title: title, steps: [fix, T("scan.tip.1"), T("scan.tip.2")])
    }
}

/// Neue Gestaltung (`LookVariant.bold`) für ein unbrauchbares Foto: der Grund als Überschrift, das eigene Foto neben einem, das
/// klappt, und höchstens drei Schritte.
struct RetryPhotoPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    let advice: PhotoAdvice
    let image: UIImage
    /// Beim Nachher-Foto das Vorher-Foto desselben Raums, sonst nil: Dann steht rechts das Beispiel.
    let before: UIImage?
    let onRetake: () -> Void
    let onClose: () -> Void

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: advice.title) { RoundButton(symbol: "xmark", label: T("common.close"), action: onClose) }
                // In größter Schrift kommen die Schritte vor den Bildern.
                if !isLarge { pictures.padding(.top, 14) }
                steps
                if isLarge { pictures.padding(.top, 20) }
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("result.none.retake"), action: onRetake).buttonStyle(.yellow) }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("retry.how")).padding(.bottom, 4)
            ForEach(Array(advice.steps.enumerated()), id: \.offset) { index, step in
                if index > 0 { Hairline() }
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(verbatim: "\(index + 1)")
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Style.ink)
                    Text(step).font(.body).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 11)
                .accessibilityElement(children: .combine)
            }
            Text(T("result.none.free")).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 18)
    }

    @ViewBuilder private var pictures: some View {
        let good: UIImage? = before ?? Demo.image(.cornerBefore)
        HStack(spacing: 2) {
            tile(image, T("retry.yours"))
            if let good { tile(good, before == nil ? T("example") : T("compare.before")) }
        }
    }

    private func tile(_ photo: UIImage, _ label: String) -> some View {
        PhotoTile(share: 0.31) { size in
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .photoTone(scheme)
        }
        .overlay(alignment: .bottomLeading) { PhotoTag(text: label).padding(12) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

/// Bildfläche, deren Höhe ein Anteil der sichtbaren Seite ist: Auf dem kleinen iPhone bleibt der Text darunter zu sehen.
struct PhotoTile<Content: View>: View {
    let share: CGFloat
    @ViewBuilder let content: (CGSize) -> Content

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical) { height, _ in max(1, height * share) }
            .overlay {
                GeometryReader { geo in content(geo.size) }
            }
            .clipped()
            .allowsHitTesting(false)
    }
}
