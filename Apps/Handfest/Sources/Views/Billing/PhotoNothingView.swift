import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`): Auf dem Foto war keine Arbeit zu erkennen. Was das für den Nutzer heißt und wie das nächste Foto
/// gelingt, mit zwei freien Beispielfotos (`Resources/Samples/LIZENZEN.md`).
struct PhotoNothingView<Notice: View>: View {
    /// Der Versuch hat keine Gratis-Auswertung verbraucht, und es gibt eine Grenze, bei der das zählt.
    let saysFree: Bool
    let isCompact: Bool
    /// Beispiel-Zeile und Sicherheitshinweis der Seite, wenn es sie gibt.
    @ViewBuilder let notice: () -> Notice
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var badge: CGFloat = 24

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("photo.nothing.title"))
                .font(.appSize(isCompact ? 27 : 32, .semibold, relativeTo: .title))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if saysFree {
                Text(T("photo.nothing.free"))
                    .font(.app(.body))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            notice()
            Text(T("photo.nothing.next"))
                .font(.app(.body, .semibold))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
                .padding(.bottom, 10)
                .accessibilityAddTraits(.isHeader)
            tiles
            write.padding(.top, 16)
        }
    }

    private var tiles: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return layout {
            tile(1, SamplePhoto.wide, T("photo.nothing.wide"))
            tile(2, SamplePhoto.close, T("photo.nothing.close"))
        }
    }

    private func tile(_ number: Int, _ photo: UIImage?, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Palette.soft
                .frame(height: isCompact ? 88 : 112)
                .overlay { if let photo { Image(uiImage: photo).resizable().scaledToFill() } }
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topLeading) { mark(number).padding(8) }
            Text(text)
                .font(.app(.subheadline))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). " + text)
    }

    private var write: some View {
        HStack(alignment: .top, spacing: 12) {
            mark(3)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("photo.nothing.write")).font(.app(.body)).foregroundStyle(Palette.ink)
                if !isCompact { Text(T("photo.nothing.example")).font(.app(.subheadline)).foregroundStyle(Palette.muted) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("3. " + T("photo.nothing.write") + ", " + T("photo.nothing.example"))
    }

    /// Farben des Hauptknopfs: hell schwarz mit weißer Zahl, dunkel umgekehrt.
    private func mark(_ number: Int) -> some View {
        Text(verbatim: "\(number)")
            .font(.app(.subheadline, .semibold))
            .foregroundStyle(Palette.onButton)
            .frame(width: badge, height: badge)
            .background(Palette.button, in: Circle())
    }
}

/// Die zwei Beispielfotos: einmal die ganze Stelle, einmal nah.
private enum SamplePhoto {
    static let wide = load("demo-bad")
    static let close = load("demo-fliesen")

    private static func load(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }
}
