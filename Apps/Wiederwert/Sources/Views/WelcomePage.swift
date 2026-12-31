import SwiftUI
import UIKit
import PhotoCore

/// Begrüßung auf dem kleinen iPhone und in sehr großer Schrift, mit denselben Texten wie die des Kerns. „Weiter“ steht immer fest unten,
/// und der Satz, was mit dem Foto geschieht, ist ohne Rollen zu lesen.
struct WelcomePage: View {
    let title: String
    let subtitle: String?
    let lines: [ShowcaseLine]
    let note: String?
    let onNext: () -> Void

    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let margin: CGFloat = 24
    /// Ab hier passt nicht mehr alles auf eine Seite: Der Satz zum Foto steht dann gleich unter dem Titel, der Rest rollt in ganzen Blöcken.
    private var scrolls: Bool { typeSize >= .xLarge || PhoneSize.isNarrow }

    var body: some View {
        VStack(spacing: 0) {
            if scrolls { blocks } else { onePage }
            VStack(spacing: 10) {
                if !scrolls { noteText(.center) }
                Button(CoreText.current("common.continue"), action: onNext)
                    .buttonStyle(.primary)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Self.margin)
            .padding(.top, 10)
            .padding(.bottom, PhoneSize.hasHomeBar ? 0 : 12)
        }
        .screenBackground()
    }

    /// Kleines iPhone, normale Schrift: Das Foto bekommt die Höhe, die Titel, Beispiel und Hinweis übrig lassen.
    private var onePage: some View {
        FoldPage(range: 64...170, top: 8) {
            photo.padding(.horizontal, Self.margin)
        } fold: {
            VStack(spacing: 0) {
                titleText
                subtitleText(.center).padding(.top, 6)
                example.padding(.top, 6)
            }
            .padding(.top, 14)
            .padding(.horizontal, Self.margin)
        } rest: {
            EmptyView()
        }
    }

    private var blocks: some View {
        WholeBlocksScroll {
            Group {
                titleText.frame(maxWidth: .infinity).padding(.top, 12)
                noteText(.leading).padding(.top, 12)
                photo.frame(height: 130).padding(.top, 16)
                subtitleText(.leading).padding(.top, 16)
                ForEach(lines) { line in row(line).padding(.top, 6) }
                Color.clear.frame(height: 12)
            }
            .padding(.horizontal, Self.margin)
        }
        // Beim Rollen läuft kein Text unter die Statuszeile.
        .clipped()
    }

    /// Höchstens 34 pt: Größer bräche iOS lange Wörter mitten im Wort um.
    private var titleText: some View {
        Text(title)
            .font(theme.heading(.title2))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private func subtitleText(_ side: TextAlignment) -> some View {
        if let subtitle {
            Text(subtitle)
                .font(theme.font(.body))
                .foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(side)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: side == .center ? .center : .leading)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    /// Der ganze Hinweis passt neben Titel und Knopf nur bis 23 pt auf das erste Bild.
    @ViewBuilder
    private func noteText(_ side: TextAlignment) -> some View {
        if let note {
            Text(note)
                .font(theme.font(.footnote))
                .foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(side)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: side == .center ? .center : .leading)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    @ViewBuilder
    private var photo: some View {
        if let data = SamplePhoto.data("demo-photo"), let image = UIImage(data: data) {
            // Als Auflage auf einer festen Fläche, sonst setzt ein breites Bild seine eigene Breite durch.
            Color.clear
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityHidden(true)
        }
    }

    private var example: some View {
        VStack(spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                if index > 0 { Divider() }
                row(line)
            }
        }
    }

    private func row(_ line: ShowcaseLine) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: line.systemImage ?? "checkmark.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.accent)
                .frame(width: typeSize.isAccessibilitySize ? 40 : 22)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(line.title).font(theme.font(.headline, weight: .semibold))
                if let detail = line.detail {
                    Text(detail).font(theme.font(.subheadline)).foregroundStyle(Color.readableSecondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }
}
