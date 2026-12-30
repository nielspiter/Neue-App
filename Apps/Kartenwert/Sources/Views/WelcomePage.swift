import SwiftUI
import PhotoCore

/// Erste Seite der App: ein Foto vom Tisch, eine Karte liegt aufgedeckt zwischen verdeckten, daran als Beispiel ihr Marktpreis.
struct WelcomePage: View {
    /// Gemerkt, sobald jemand weitergeht; „Alle Daten löschen“ vergisst es.
    static let seenKey = "kartenwert.welcomed"

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    let onNext: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if typeSize.isAccessibilitySize {
                    rolling
                } else {
                    ViewThatFits(in: .vertical) {
                        VStack(spacing: 0) {
                            // Das Foto nimmt, was Text und Knopf übrig lassen.
                            photo.frame(minHeight: 160, maxHeight: .infinity)
                            texts.multilineTextAlignment(.center).padding(.top, 30)
                            button.padding(.horizontal, KWStyle.side).padding(.top, 34)
                            price.multilineTextAlignment(.center).padding(.top, 12).padding(.bottom, 12)
                        }
                        rolling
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

    /// Große Schrift, vor allem auf dem kleinsten iPhone: Der Text rollt, der Knopf steht fest. Das Foto lässt der Überschrift genug Platz.
    private var rolling: some View {
        let alignment: TextAlignment = typeSize.isAccessibilitySize ? .leading : .center
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo.containerRelativeFrame(.vertical) { length, _ in min(300, length * 0.42) }
                texts.multilineTextAlignment(alignment).padding(.top, 24)
                price.multilineTextAlignment(alignment).padding(.top, 14).padding(.bottom, 32)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { button.kwBottomBar() }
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
        Button(T("welcome.go"), action: onNext)
            .buttonStyle(.kwFilled)
    }

    /// Was gratis ist und was danach kostet, bevor das erste Foto kommt.
    private var price: some View {
        Text(priceText)
            .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
            .padding(.horizontal, KWStyle.side)
    }

    /// Der Satz des Kerns. Der Preis kommt immer von Apple; ohne Antwort steht keiner da.
    private var priceText: String {
        let free = core.gate.freeScans
        guard let yearly = core.purchases.yearly else { return coreText("onboarding.price.free", free) }
        let days = core.purchases.trialDays(for: yearly)
        if days > 0 { return coreText("onboarding.price.trial", free, yearly.textPrice, coreText("period.year"), days) }
        return coreText("onboarding.price", free, yearly.textPrice, coreText("period.year"))
    }
}
