import SwiftUI
import PhotoCore

/// Die eine Seite vor dem Hauptbereich: was die App tut, wann sie prüft und was sie kostet.
struct Einstieg: View {
    let onFertig: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.rand) private var rand
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var textHoch: CGFloat = 120
    /// Sehr große Schrift: Höhe von Titel und Satz, daraus folgt die des Bilds.
    @State private var titelHoch: CGFloat = 88
    @State private var satzHoch: CGFloat = 190

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            if gross {
                // Das Bild gleich nach dem Titel und ganz im ersten Ausschnitt: Treppe, gelbe Linie und Wunschpreis gehören zusammen.
                // Passt der Satz nicht mehr ganz darunter, beginnt er erst beim Rollen.
                WholeBlocksScroll {
                    Titel(T("q.welcome.title")).hoehe($titelHoch).padding(.horizontal, 20).padding(.top, rand.titel)
                    bild.frame(height: Self.bildHoehe(sichtbar: geo.size.height, titel: rand.titel + titelHoch, satz: satzHoch)).padding(.top, 16)
                    satz.hoehe($satzHoch).padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 14)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 0) {
                            Titel(T("q.welcome.title"))
                            satz.padding(.top, 12)
                        }
                        .hoehe($textHoch)
                        // Was Titel und Satz übrig lassen, mindestens 200; darunter rollt die Seite.
                        bild.frame(height: max(200, geo.size.height - rand.titel - textHoch - 24 - 14)).padding(.horizontal, -20).padding(.top, 24)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20).padding(.top, rand.titel).padding(.bottom, 14)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss }
        .background(Palette.paper.ignoresSafeArea())
    }

    private var satz: some View {
        Text(T("q.welcome.line")).schrift(.text).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Höhe des Bilds bei sehr großer Schrift: Bleiben neben dem Satz mindestens 200, passt alles ins erste Bild. Sonst bekommt das Bild
    /// den ganzen Rest unter dem Titel und nie mehr, damit die gelbe Linie nicht hinter dem Fuß verschwindet.
    static func bildHoehe(sichtbar: CGFloat, titel: CGFloat, satz: CGFloat) -> CGFloat {
        let rest: CGFloat = sichtbar - titel - 16
        let neben: CGFloat = rest - satz - 26
        return neben >= 200 ? neben : max(140, rest)
    }

    /// Genau das Bild des Treffers, so hoch wie der Platz: Die Treppe zeichnet sich einmal, der Punkt fällt, die Linie gibt nach.
    private var bild: some View {
        RingingStairs(steps: Beispieltreppe.stufen(Date(timeIntervalSinceReferenceDate: 0), bisZiel: true), target: Beispieltreppe.ziel,
                      key: PlayedHits.welcome, start: 0, hoch: 93.9.money("EUR"), ziel: T("empty.yours") + " " + Beispieltreppe.ziel.money("EUR"))
    }

    private var fuss: some View {
        VStack(spacing: 12) {
            Text(preisHinweis).schrift(.klein).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            BlockButton(title: T("q.finish"), action: onFertig).accessibilityIdentifier("einstiegWeiter")
        }
        // Größer nähmen Preis und Knopf auf dem kleinen iPhone dem Bild den Platz.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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
