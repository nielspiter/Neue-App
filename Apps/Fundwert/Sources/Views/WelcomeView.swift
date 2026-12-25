import StoreKit
import SwiftUI
import PhotoCore

/// Begrüßung: ein Beispielstück auf seinem Brett mit beiden Preisen, danach eine Frage, dann die Kamera.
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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    StueckAufBrett(foto: StueckFoto(beispiel: .vase), hoehe: gross ? 200 : min(330, max(190, geo.size.height - 330)), tiefe: 46, kante: 14)
                        .padding(.top, gross ? 12 : max(12, min(45, geo.size.height - 640)))
                    Brettpreise(wert: Schaustueck.beispiel(.vase).wert) { _ in
                        Text(T("sample.word")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    }
                    .padding(.top, 9)
                    Text(T("welcome.title")).font(InvFont.head(34, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, gross ? 20 : max(20, min(40, geo.size.height - 645)))
                    Text(T("welcome.text")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                    if gross { weiter.padding(.top, 24) }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !gross { KnopfLeiste(linie: false) { weiter } }
        }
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
                if gross { abschluss.padding(.top, 24) }
            }
            .padding(.horizontal, Inv.edge)
            .padding(.top, 3)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !gross { KnopfLeiste(linie: false) { abschluss } }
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
    @ViewBuilder
    private var abschluss: some View {
        VStack(spacing: 12) {
            Text(preissatz).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .multilineTextAlignment(gross ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: gross ? .leading : .center)
            Button(T("q.finish")) {
                OnboardingStore.save(antworten)
                Haptics.tap()
                onFinish()
            }
            .buttonStyle(.haupt)
        }
    }

    private var preissatz: String {
        let gratis = core.gate.freeScans
        if let abo = core.purchases.yearly ?? core.purchases.monthly {
            let zeitraum = CoreText.current(abo.id == core.purchases.yearly?.id ? "period.year" : "period.month")
            return satz(gratis, abo.displayPrice, zeitraum, tage: core.purchases.trialDays(for: abo))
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
