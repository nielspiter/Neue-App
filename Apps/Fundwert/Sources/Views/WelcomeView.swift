import StoreKit
import SwiftUI
import PhotoCore

/// Begrüßung: ein Beispielstück auf dem Brett mit seiner Preisspanne, danach eine Frage, dann die Kamera.
struct WelcomeView: View {
    let onFinish: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    /// `-shotQuestion 1` zeigt für Bildschirmfotos gleich die Frage.
    @State private var zeigtFrage = UserDefaults.standard.integer(forKey: "shotQuestion") > 0
    @State private var antworten = OnboardingStore.load()

    private var gross: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if zeigtFrage { frage } else { anfang }
        }
        .background(Inv.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
    }

    // MARK: Erste Seite

    private var anfang: some View {
        GeometryReader { geo in
            // iPhone SE in größter Schrift (rund 560 Punkte über dem Knopf): Brett und Text kleiner, damit Titel und Text im ersten Bild stehen.
            let knapp = gross && geo.size.height < 620
            ScrollView {
                // Größte Schrift: Der weiche Rand über dem Knopf ist 24 hoch. Was dort hineinliefe, beginnt erst darunter.
                WholeBlocks(viewport: gross ? geo.size.height - 20 : .infinity) {
                    Beispielbrett(stueck: .stuhl, hoehe: bretthoehe(geo.size.height, knapp: knapp), tiefe: knapp ? 30 : 42, kante: knapp ? 11 : 14, knapp: knapp)
                        .padding(.top, gross ? 12 : max(12, min(36, geo.size.height - 660)))
                    Text(T("welcome.title")).font(InvFont.head(34, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, knapp ? 14 : gross ? 20 : max(16, min(28, geo.size.height - 650)))
                    Text(T("welcome.text")).font(knapp ? .system(size: 26) : InvFont.text(17)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        // Der Knopf steht in jeder Schriftgröße fest unten.
        .safeAreaInset(edge: .bottom, spacing: 0) { KnopfLeiste(linie: false) { weiter } }
    }

    private func bretthoehe(_ hoehe: CGFloat, knapp: Bool) -> CGFloat {
        if knapp { return 90 }
        return gross ? min(200, hoehe * 0.3) : min(330, max(180, hoehe - 370))
    }

    private var weiter: some View {
        Button(CoreText.current("common.continue")) { withAnimation(.easeInOut(duration: 0.25)) { zeigtFrage = true } }
            .buttonStyle(.haupt)
    }

    // MARK: Die Frage

    private var frage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { withAnimation(.easeInOut(duration: 0.25)) { zeigtFrage = false } } label: { Kopfkreis(symbol: "chevron.left") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(CoreText.current("common.back"))
                Text(T("q.situation.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 20)
                Text(T("q.situation.sub")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                VStack(spacing: 0) {
                    Rectangle().fill(Inv.line).frame(height: 1)
                    ForEach(Self.lagen, id: \.self) { zeile($0) }
                }
                .padding(.top, 20)
                if gross { preishinweis.padding(.top, 24) }
            }
            .padding(.horizontal, Inv.edge)
            .padding(.top, 3)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            KnopfLeiste(linie: false) {
                if !gross { preishinweis }
                losgehen
            }
        }
    }

    private static let lagen = ["inherited", "flea", "collector", "attic"]

    private func zeile(_ lage: String) -> some View {
        let gewaehlt = antworten["situation"] == lage
        return Button {
            Haptics.tick()
            antworten["situation"] = gewaehlt ? nil : lage
        } label: {
            HStack(spacing: 14) {
                Haken(an: gewaehlt)
                Text(T("q.situation.\(lage)")).font(InvFont.text(17, weight: gewaehlt ? .semibold : .regular)).foregroundStyle(Inv.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(gewaehlt ? [.isButton, .isSelected] : .isButton)
    }

    /// Kosten stehen vor dem ersten Foto da, nicht erst auf der Bezahlseite.
    private var preishinweis: some View {
        Text(preissatz).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
            .multilineTextAlignment(gross ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: gross ? .leading : .center)
    }

    private var losgehen: some View {
        Button(T("q.finish")) {
            OnboardingStore.save(antworten)
            Haptics.tap()
            onFinish()
        }
        .buttonStyle(.haupt)
    }

    private var preissatz: String {
        let gratis = core.gate.freeScans
        if let abo = core.purchases.yearly ?? core.purchases.monthly {
            let zeitraum = CoreText.current(abo.id == core.purchases.yearly?.id ? "period.year" : "period.month")
            return satz(gratis, abo.textPrice, zeitraum, tage: core.purchases.trialDays(for: abo))
        }
        #if DEBUG
        // Bildschirmfotos: Der Simulator bekommt keinen Preis von Apple, dann steht der geplante Beispielpreis da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            return satz(gratis, PlanZeile.beispiel(core.purchases.config.sampleYearlyPrice), CoreText.current("period.year"), tage: core.purchases.config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), gratis)
    }

    private func satz(_ gratis: Int, _ preis: String, _ zeitraum: String, tage: Int) -> String {
        tage > 0 ? String(format: CoreText.current("onboarding.price.trial"), gratis, preis, zeitraum, tage)
            : String(format: CoreText.current("onboarding.price"), gratis, preis, zeitraum)
    }
}

/// Runder Haken für eine Auswahl, 26 pt.
struct Haken: View {
    let an: Bool

    var body: some View {
        ZStack {
            if an {
                Circle().fill(Inv.stamp)
                Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Inv.onStamp)
            } else {
                Circle().strokeBorder(Color(hex: 0xAEB6C1), lineWidth: 1.5)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}
