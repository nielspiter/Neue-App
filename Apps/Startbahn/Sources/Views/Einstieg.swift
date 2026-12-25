import SwiftUI
import PhotoCore

/// Die eine Seite vor der App: was sie tut, an einem Beispiel, und was sie kostet. Danach geht es im Ablauf des Kerns (`CoreRoot`) weiter.
struct Einstieg: View {
    let onFertig: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: big ? 12 : 8) {
                    PageTitle(text: T("q.welcome.title"))
                    Text(T("q.welcome.b1")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: big ? .infinity : 320, alignment: .leading)
                }
                .padding(.bottom, 24)
                .frame(minHeight: big ? nil : Self.textHeight, alignment: .topLeading)
                WillkommensBild()
            }
            .titlePlace().rand().padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Foot(line: false) {
                Text(preisHinweis).schrift(.t13).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.bottom, 12)
                Button(T("q.finish"), action: onFertig).buttonStyle(BlockButtonStyle()).accessibilityIdentifier("einstiegWeiter")
            }
        }
        .background(Palette.paper.ignoresSafeArea())
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Titel und Satz füllen den Raum bis zum Bild: Es steht mittig im freien Raum, bei 852 pt Höhe ab 292, auf kleinen iPhones ab 190.
    private static var textHeight: CGFloat { Screen.isSmall ? 162 : 226 + (UIScreen.main.bounds.height - 852) / 2 }

    /// Der Preis steht schon hier, nicht erst auf der Bezahlseite.
    private var preisHinweis: String {
        guard let jahr = Tarif.alle(core.purchases).first else { return T("onb.price.none") }
        return jahr.testTage > 0 ? T("onb.price.trial", jahr.testTage, jahr.preis, jahr.zeitraum) : T("onb.price", jahr.preis, jahr.zeitraum)
    }
}

/// Ein Beispielflug kurz vor dem Boarding: große Zeit und Startbahn, wie sie am Reisetag dastehen. Ein Bild, nicht tippbar.
struct WillkommensBild: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Feste Zeiten, keine echten: Los 04:20, Boarding 06:10, Abflug 06:50, gezeigt 45 Minuten vorher.
    static let tag: TravelDay = {
        let ab = Date(timeIntervalSinceReferenceDate: 6 * 3600 + 50 * 60)
        return TravelDay(departure: ab, arrival: ab.addingTimeInterval(85 * 60), leave: ab.addingTimeInterval(-150 * 60),
                         boarding: ab.addingTimeInterval(-40 * 60))
    }()

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            Text(T("sample.tag")).schrift(.t13).foregroundStyle(Palette.muted)
            BigTime(text: "06:10", size: Screen.isSmall ? 84 : 96).padding(.top, Screen.isSmall ? 4 : 8)
            DepartureRunway(day: Self.tag, now: Self.tag.departure.addingTimeInterval(-45 * 60), zone: TimeZone(identifier: "UTC"), showsRows: false)
                .padding(.top, big ? 12 : 16)
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("sample.tag") + ": " + T("runway.boarding") + " 06:10, " + T("detail.departure") + " 06:50")
        .accessibilityAddTraits(.isImage)
    }
}

/// Wurzel der App: eigener Einstieg, dann der Ablauf des Kerns; die eigene Bezahlseite liegt darüber.
struct AppWurzel<Danach: View>: View {
    @ViewBuilder let danach: () -> Danach

    @Environment(CoreServices.self) private var core
    /// Stand des Einstiegs im Kern: 0 = Begrüßung, 1 = Plan, 2 = Hauptbereich.
    @AppStorage("core.stage") private var stufe = 0
    @Bindable private var kasse = Kasse.shared

    init(@ViewBuilder danach: @escaping () -> Danach) { self.danach = danach }

    var body: some View {
        GeometryReader { geo in
            Group {
                if stufe == 0 { Einstieg { withAnimation(.easeInOut) { stufe = 1 } } } else { danach() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .fullScreenCover(isPresented: $kasse.offen) {
                Bezahlseite { kasse.offen = false }
                    .environment(core)
            }
            .environment(\.safeTop, geo.safeAreaInsets.top)
        }
        .mitUhr()
    }
}
