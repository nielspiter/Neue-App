import SwiftUI
import StoreKit
import PhotoCore

/// Eigene Seite vor der Bezahlseite des Kerns (Astra 7-a „Der klare Vertrag“, im Prägeband-Stil gebaut):
/// zuerst der konkrete Nutzen, dann beide Tarife mit klarem Preis, der genaue Abbuchungs-Hinweis und ein freier Ausgang.
/// Gekauft wird auf der Bezahlseite des Kerns (StoreKit, Tarifwahl, Kleingedrucktes); diese Seite erklärt nur und
/// verspricht nichts, was der Kern dort nicht auch zeigt. Der Kern kann diesen Aufbau selbst nicht darstellen.
struct VertragView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Reise.ortKey) private var reiseOrt = ""
    @State private var restoreText: String?
    @State private var restoring = false

    private var config: SubscriptionConfig { core.purchases.config }

    /// Beispielpreise gibt es nur in Entwickler-Fassungen (Bildschirmfotos ohne App Store), nie beim Kunden.
    private var beispielErlaubt: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    private var preiseDa: Bool { core.purchases.yearly != nil || beispielErlaubt }
    private var beispiel: Bool { core.purchases.yearly == nil && beispielErlaubt }

    private var jahresPreis: String {
        if let produkt = core.purchases.yearly { return produkt.displayPrice }
        return config.sampleYearlyPrice.formatted(.currency(code: "EUR"))
    }

    private var monatsPreis: String? {
        if let produkt = core.purchases.monthly { return produkt.displayPrice }
        guard beispiel, config.monthlyID != nil else { return nil }
        return config.sampleMonthlyPrice.formatted(.currency(code: "EUR"))
    }

    /// Jahrespreis geteilt durch zwölf, nur zum Vergleichen.
    private var jahrProMonat: String {
        if let produkt = core.purchases.yearly {
            let geteilt: Decimal = produkt.price / Decimal(12)
            return geteilt.formatted(produkt.priceFormatStyle)
        }
        return (config.sampleYearlyPrice / 12).formatted(.currency(code: "EUR"))
    }

    private var testTage: Int {
        if let produkt = core.purchases.yearly { return core.purchases.trialDays(for: produkt) }
        return max(config.trialDays, 0)
    }

    private var abbuchung: Date {
        Calendar.current.date(byAdding: .day, value: testTage, to: CoreClock.now) ?? CoreClock.now
    }

    /// Reiseziel, solange die Reise noch bevorsteht.
    private var ort: String {
        guard let datum = Reise.datum(), Reise.stehtAn(datum, now: CoreClock.now) else { return "" }
        return reiseOrt.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Etikett(T("contract.label"), farbe: Stil.akzentText)
                Text(T("contract.headline"))
                    .schrift(.kopf)
                    .foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                nutzen(T("contract.b1.lead"), T("contract.b1.text"))
                nutzen(ort.isEmpty ? T("contract.b2.lead") : T("contract.b2.leadTrip", ort), T("contract.b2.text"))
                Rectangle().fill(Stil.linie).frame(height: Stil.strich)
                if core.purchases.hasAccess {
                    Text(T("me.sub.active")).schrift(.titel).foregroundStyle(Stil.akzentText)
                    Text(T("contract.active.note")).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                } else if !preiseDa {
                    ohnePreise
                } else {
                    tarife
                    abbuchungsHinweis
                    Button(testTage > 0 ? T("contract.cta.trial", testTage) : T("contract.cta")) {
                        core.isPaywallPresented = true
                    }
                    .buttonStyle(WortTaste())
                    Text(T("contract.free"))
                        .schrift(.notiz)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { ausgaenge }
                    VStack(alignment: .leading, spacing: 0) { ausgaenge }
                }
                if let restoreText {
                    Text(restoreText).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Stil.rand)
            .padding(.vertical, 12)
        }
        .wortGrund()
        .navigationBarTitleDisplayMode(.inline)
        .task { await core.purchases.loadProducts() }
    }

    /// Preise noch nicht geladen oder kein Netz: nichts behaupten, erneut versuchen lassen.
    @ViewBuilder
    private var ohnePreise: some View {
        if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity).padding(.vertical, 24)
        } else {
            Text(T("contract.noPrices")).schrift(.text).foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("contract.retry")) { Task { await core.purchases.reloadProducts() } }
                .buttonStyle(WortRandTaste())
        }
        Text(T("contract.free")).schrift(.notiz).foregroundStyle(Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „Speisekarten verstehen. Fotografiere Text und lies jede Zeile in deiner Sprache.“
    private func nutzen(_ stichwort: String, _ text: String) -> some View {
        (Text(stichwort + " ").font(SchriftRolle.textStark.font).foregroundColor(Stil.tinte)
            + Text(text).font(SchriftRolle.text.font).foregroundColor(Stil.tinte))
            .fixedSize(horizontal: false, vertical: true)
    }

    private var tarife: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .lastTextBaseline) {
                Text(T("contract.plans")).schrift(.titel).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if testTage > 0 { Etikett(T("contract.trialDays", testTage)) }
            }
            VStack(spacing: 0) {
                tarif(name: T("contract.yearly"), preis: T("contract.perYear", jahresPreis),
                      zusatz: T("contract.approx", jahrProMonat), hervorgehoben: true)
                if let monatsPreis {
                    Rectangle().fill(Stil.regel).frame(height: Stil.haar)
                    tarif(name: T("contract.monthly"), preis: T("contract.perMonth", monatsPreis), zusatz: nil, hervorgehoben: false)
                }
            }
            .wortFlaeche()
            Text(beispiel ? T("contract.choose") + " " + T("contract.sample") : T("contract.choose"))
                .schrift(.notiz)
                .foregroundStyle(Stil.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func tarif(name: String, preis: String, zusatz: String?, hervorgehoben: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(name)
                .schrift(hervorgehoben ? .textStark : .text)
                .foregroundStyle(hervorgehoben ? Stil.akzentText : Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(preis)
                    .schrift(.wort)
                    .foregroundStyle(Stil.tinte)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                if let zusatz {
                    Text(zusatz).schrift(.notiz).foregroundStyle(Stil.leise)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(12)
        .overlay(alignment: .leading) {
            if hervorgehoben { Capsule().fill(Stil.akzent).frame(width: 4).padding(.vertical, 6) }
        }
        .accessibilityElement(children: .combine)
    }

    /// „Heute zahlst du nichts. Erste Abbuchung: 22.12.2026 · 49,99 €“ und wie man vorher kostenlos aussteigt.
    private var abbuchungsHinweis: some View {
        VStack(alignment: .leading, spacing: 4) {
            if testTage > 0 {
                Text(T("contract.today")).schrift(.text).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(abbuchung.local(date: .numeric, time: .omitted) + " · " + jahresPreis)
                    .schrift(.textStark)
                    .foregroundStyle(Stil.tinte)
                Text(T("contract.renew.trial"))
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("contract.now", jahresPreis)).schrift(.text).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("contract.renew"))
                    .schrift(.notiz)
                    .foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.leading, 12)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .leading) { Rectangle().fill(Stil.linie).frame(width: Stil.strich) }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var ausgaenge: some View {
        Button(T("contract.continueFree")) { dismiss() }
            .buttonStyle(WortLinkTaste())
        Button(T("contract.restore")) {
            guard !restoring else { return }
            restoring = true
            Task {
                let ergebnis = await core.purchases.restorePurchases()
                restoring = false
                switch ergebnis {
                case .restored: restoreText = T("me.sub.active")
                case .notFound: restoreText = T("contract.restore.none")
                case .unreachable: restoreText = T("contract.restore.offline")
                case .cancelled: restoreText = nil
                }
            }
        }
        .buttonStyle(WortLinkTaste())
    }
}
