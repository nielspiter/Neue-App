import SwiftUI
import PhotoCore

/// Begrüßung: aus der Karte wird dein Satz.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    let onNext: () -> Void

    var body: some View {
        GeometryReader { geo in
            let ganz = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            let hoehe = schriftgrad.isAccessibilitySize ? 250 : min(520, ganz * 0.6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Farbe.flaeche
                        .overlay(alignment: .top) {
                            Beispieltisch(seite: .einstieg)
                                .scaleEffect(hoehe / 520, anchor: .top)
                                .frame(height: hoehe, alignment: .top)
                        }
                        .frame(height: hoehe)
                        .clipped()
                    texte
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("common.next"), action: onNext)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(Farbe.grund.ignoresSafeArea(edges: .bottom))
                .accessibilityIdentifier("welcome.next")
        }
        .seitengrund()
    }

    private var texte: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("q.welcome.title"))
                .schrift(34, .semibold, .largeTitle)
                .foregroundStyle(Farbe.tinte)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub")).font(.body).foregroundStyle(Farbe.tinte)
            Text(T("q.welcome.free")).font(.subheadline).foregroundStyle(Farbe.neben)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
