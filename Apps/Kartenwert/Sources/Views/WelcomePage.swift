import SwiftUI
import PhotoCore

/// Erste Seite der App: ein Foto vom Tisch, eine Karte liegt aufgedeckt zwischen verdeckten, daran als Beispiel ihr Marktpreis.
struct WelcomePage: View {
    /// Gemerkt, sobald jemand weitergeht; „Alle Daten löschen“ vergisst es.
    static let seenKey = "kartenwert.welcomed"

    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if typeSize.isAccessibilitySize {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            photo.frame(height: 300)
                            texts.multilineTextAlignment(.leading).padding(.top, 24)
                            button.padding(.top, 24).padding(.bottom, 32)
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        // Das Foto nimmt, was Text und Knopf übrig lassen.
                        photo.frame(minHeight: 160, maxHeight: .infinity)
                        texts.multilineTextAlignment(.center).padding(.top, 30)
                        button.padding(.top, 34).padding(.bottom, 12)
                    }
                }
            }
            .foregroundStyle(KWStyle.fg)
            .ignoresSafeArea(edges: .top)
            .background(KWStyle.bg.ignoresSafeArea())
            // Helle Uhr auf dem dunklen Foto.
            .toolbarBackground(Color.black.opacity(0.01), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var photo: some View {
        Color(uiColor: KWStyle.uiColor(0x3A3B40))
            .frame(maxWidth: .infinity)
            .overlay {
                if let image = ScreenshotSupport.photo("welcome").flatMap({ UIImage(data: $0) }) {
                    Image(uiImage: image).resizable().interpolation(.high).scaledToFill()
                }
            }
            .overlay(alignment: .bottomLeading) { priceTag.padding(.leading, KWStyle.side).padding(.bottom, 18) }
            // Erst danach zuschneiden: Der Schatten des Schilds gehört aufs Foto, nicht in die weiße Fläche darunter.
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("example.tag") + ", " + T("price.market", valueText(58)))
            .accessibilityAddTraits(.isImage)
    }

    /// Liegt auf dem Foto und bleibt darum auch im dunklen Modus weiß.
    private var priceTag: some View {
        HStack(spacing: 8) {
            (Text(valueText(58)).fontWeight(.semibold) + Text(verbatim: "  ") + Text(T("price.market.word")))
                .foregroundStyle(Color(uiColor: KWStyle.uiColor(0x111317)))
            Text(T("welcome.example")).font(.system(size: 13)).foregroundStyle(Color(uiColor: KWStyle.uiColor(0x5F6673)))
        }
        .font(.system(size: 15))
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(.white, in: Capsule())
        .shadow(color: .black.opacity(0.3), radius: 9, y: 6)
    }

    private var texts: some View {
        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .center, spacing: 12) {
            Text(T("start.empty.title"))
                .font(KWStyle.head(32)).tracking(-0.9)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, typeSize.isAccessibilitySize ? 0 : 36)
            Text(typeSize.isAccessibilitySize ? T("welcome.sub") : keepTogether(T("welcome.sub")))
                .font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
        .padding(.horizontal, KWStyle.side)
    }

    private var button: some View {
        Button(T("welcome.go")) {
            Haptics.tap()
            onNext()
        }
        .buttonStyle(.kwFilled)
        .padding(.horizontal, KWStyle.side)
    }
}
