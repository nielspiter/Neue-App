import SwiftUI
import PhotoCore

/// Kurze Seite nach dem Fragebogen: ein Beispielrezept in der Menge für den eigenen Haushalt und der schnellste Weg zum ersten Rezept.
struct ReadyView: View {
    let onContinue: () -> Void
    @State private var tapped = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Weg passend zur Antwort „Woher kommen Ihre Rezepte?“.
    private var fast: String {
        switch Prefs.source {
        case "books": return T("ready.fast.books")
        case "head": return T("ready.fast.head")
        case "social": return T("ready.fast.social")
        default: return T("ready.fast.text")
        }
    }

    /// Das Beispiel Shakshuka ist für zwei Personen geschrieben.
    private static let exampleServings = 2

    var body: some View {
        GeometryReader { proxy in
            page(proxy)
        }
        .screenBg()
    }

    /// Die Antwort „Für wie viele Personen?“ als Bild: Zu viert liegen acht Eier da, allein zwei.
    private func picture(_ proxy: GeometryProxy) -> some View {
        let household = Prefs.household
        return BildKopf(zutaten: Beispiele.zutaten("shakshuka"), factor: Double(household) / Double(Self.exampleServings),
                        top: proxy.safeAreaInsets.top, knoepfe: 52,
                        height: BildKopf.hoehe(proxy, share: typeSize.isAccessibilitySize ? 0.3 : 0.5, knoepfe: 52))
            .overlay(alignment: .topLeading) {
                BildKapsel { Text(T("home.example", T("demo.shakshuka.title")) + " · " + TN("common.servings", household)) }
                    .padding(.horizontal, 20)
            }
    }

    private func page(_ proxy: GeometryProxy) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                picture(proxy)
                texts
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
            }
            .rollEnde()
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .festerFuss { weiter }
        .uhrUeberBild(proxy.safeAreaInsets.top)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            FittedTitle(T("ready.title"))
                .accessibilityAddTraits(.isHeader)
            Text(T("ready.sub"))
                .font(Typo.body())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Hairline(color: Palette.line2)
                .padding(.top, 20)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("ready.fast.title"))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                Text(fast)
                    .font(Typo.body())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
        }
    }

    private var weiter: some View {
        Button {
            guard !tapped else { return }
            tapped = true
            Haptics.tap()
            onContinue()
        } label: {
            Text(T("ready.continue"))
        }
        .buttonStyle(FilledButtonStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
