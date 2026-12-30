import SwiftUI
import PhotoCore

/// Begrüßung: ein Beispiel, wie ein Abholcode in der App aussieht, und der Preis. Danach geht es direkt zum Hinzufügen.
struct Einstieg: View {
    let onFertig: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Mass.luecke) {
                Getrennt(T("q.welcome.title")).foregroundStyle(Palette.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                beispiel.accessibilityHidden(true)
                Text(T(gross ? "q.welcome.short" : "q.welcome.line")).schrift(.unterzeile).foregroundStyle(Palette.neben)
                    .fixedSize(horizontal: false, vertical: true)
                // Sehr große Schrift: Der Preis rollt mit, statt unten den halben Bildschirm zu belegen.
                if gross { preis }
            }
            .padding(.horizontal, Mass.rand)
            .padding(.top, Mass.titelOben)
            .padding(.bottom, 24)
            .frame(maxWidth: Mass.breiteste, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Button(action: onFertig) { Text(T("q.finish")).lineLimit(2).minimumScaleFactor(0.5) }
                    .buttonStyle(KnopfStil()).accessibilityIdentifier("einstiegWeiter")
                if !gross { preis.multilineTextAlignment(.center) }
            }
            .padding(.horizontal, Mass.rand)
            .padding(.top, 12)
            .padding(.bottom, 6)
            .frame(maxWidth: Mass.breiteste)
            .frame(maxWidth: .infinity)
            .background(Palette.grund.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { if gross { Linie() } }
        }
        .background(Palette.grund.ignoresSafeArea())
    }

    /// Beispiel, nicht antippbar: eine Abholung mit sieben Tagen Frist.
    private var beispiel: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !stufe.isAccessibilitySize {
                if !Mass.niedrig {
                    PaketBild(form: PaketForm(.hoch), etikett: true, breite: 88, hoehe: 88)
                        .frame(height: 88, alignment: .bottomLeading)
                        .padding(.bottom, Mass.luecke)
                }
                Text(T("demo.jacket")).schrift(.text).foregroundStyle(Palette.text)
                Text(verbatim: "Packstation 127").schrift(.unterzeile).foregroundStyle(Palette.neben)
            }
            GrosserCode(code: "482 913").padding(.top, stufe.isAccessibilitySize ? 0 : Mass.luecke)
            if !stufe.isAccessibilitySize, let band = FristBand.make(bis: TextLanguage.calendar.date(byAdding: .day, value: 6, to: .now)) {
                FristBandAnsicht(band: band).padding(.top, Mass.luecke)
            }
        }
    }

    private var gross: Bool { stufe.isAccessibilitySize }

    private var preis: some View {
        Text(preisHinweis).schrift(.klein).foregroundStyle(Palette.neben)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Der Preis steht schon hier, nicht erst auf der Bezahlseite.
    private var preisHinweis: String {
        guard let jahr = Tarif.alle(core.purchases).first else { return T("onb.price.none") }
        return jahr.testTage > 0 ? T("onb.price.trial", jahr.testTage, jahr.preis, jahr.zeitraum) : T("onb.price", jahr.preis, jahr.zeitraum)
    }
}

/// Wurzel der App: eigene Begrüßung, dann der Ablauf des Kerns; die eigene Bezahlseite liegt darüber.
struct AppWurzel<Danach: View>: View {
    @ViewBuilder let danach: () -> Danach

    @Environment(CoreServices.self) private var core
    /// Stand des Einstiegs im Kern: 0 = Begrüßung, 1 = Plan (hier leer), 2 = Hauptbereich.
    @AppStorage("core.stage") private var stufe = 0
    @Bindable private var kasse = Kasse.shared

    init(@ViewBuilder danach: @escaping () -> Danach) { self.danach = danach }

    var body: some View {
        Group {
            if stufe == 0 {
                Einstieg {
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stufe = 1 }
                }
            } else {
                danach()
            }
        }
        .fullScreenCover(isPresented: $kasse.offen) {
            Bezahlseite { kasse.offen = false }
                .environment(core)
        }
    }
}
