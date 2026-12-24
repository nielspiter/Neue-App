import SwiftUI
import PhotoCore

/// Die eine Seite vor dem Hauptbereich: was die App tut, wann sie prüft und was sie kostet.
struct Einstieg: View {
    let onFertig: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.rand) private var rand

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Titel(T("q.welcome.title"))
                    Text(T("q.welcome.line")).schrift(.text).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                    bild.padding(.top, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.top, rand.titel).padding(.bottom, 14)
                .frame(minHeight: geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss }
        .background(Palette.paper.ignoresSafeArea())
    }

    /// Genau das Bild des Treffers, so hoch wie der Platz: Die Treppe zeichnet sich einmal, der Punkt fällt, die Linie gibt nach.
    private var bild: some View {
        RingingStairs(steps: Beispieltreppe.stufen(Date(timeIntervalSinceReferenceDate: 0), bisZiel: true), target: Beispieltreppe.ziel,
                      key: PlayedHits.welcome, start: 0, hoch: 93.9.money("EUR"), ziel: T("empty.yours") + " " + Beispieltreppe.ziel.money("EUR"))
            .frame(minHeight: 200, maxHeight: .infinity).padding(.horizontal, -20)
    }

    private var fuss: some View {
        VStack(spacing: 12) {
            Text(preisHinweis).schrift(.klein).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            BlockButton(title: T("q.finish"), action: onFertig).accessibilityIdentifier("einstiegWeiter")
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, rand.unten(34, klein: 12))
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
    }

    /// Der Preis steht schon hier, nicht erst auf der Bezahlseite.
    private var preisHinweis: String {
        guard let jahr = Tarif.alle(core.purchases).first else { return T("onb.price.none") }
        return jahr.testTage > 0 ? T("onb.price.trial", jahr.testTage, jahr.preis, jahr.zeitraum) : T("onb.price", jahr.preis, jahr.zeitraum)
    }
}

/// Wurzel der App: eigener Einstieg, dann der Hauptbereich; die eigene Bezahlseite liegt darüber.
struct AppWurzel<Danach: View>: View {
    @ViewBuilder let danach: () -> Danach

    @Environment(CoreServices.self) private var core
    /// Stand des Einstiegs im Kern: 0 = Begrüßung, 2 = Hauptbereich. Dazwischen läge eine leere Seite, die hier niemand braucht.
    @AppStorage("core.stage") private var stufe = 0
    @Bindable private var kasse = Kasse.shared

    init(@ViewBuilder danach: @escaping () -> Danach) { self.danach = danach }

    var body: some View {
        Group {
            if stufe == 0 {
                Einstieg { withAnimation(.easeInOut) { stufe = 2 } }
            } else {
                danach()
            }
        }
        .fullScreenCover(isPresented: $kasse.offen) {
            Bezahlseite { kasse.offen = false }
                .environment(core)
        }
        .mitRand()
        .mitUhr()
    }
}
