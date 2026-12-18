import SwiftUI
import StoreKit

/// Ehrliche Bezahlseite nach Abstimmung Runde 2: Astra 7-b. Kopf „Im nächsten Café geht es von selbst.“ mit einem Satz zum
/// Auto-Schutz, eine kleine Strecke als gekennzeichnetes Beispiel, „Außerdem in Plus“, dazu die kompakte Gegenüberstellung
/// „Bleibt gratis | Plus gibt dazu“ aus 7-a. Preis aus StoreKit groß und leicht, „Einmalkauf · kein Abo“, Kaufen-Knopf,
/// „Gratis bleiben“ und „Kauf wiederherstellen“. „Familienfreigabe“ steht nur da, wenn das Produkt sie wirklich hat.
struct BezahlAnsicht: View {
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand + 8)
                beispielStrecke
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 22)
                ausserdem
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 24)
                HStack(alignment: .top, spacing: 18) {
                    spalte(T("pay.col.free"), ["pay.list.free.1", "pay.list.free.2", "pay.list.free.3"], plus: false)
                    spalte(T("pay.col.plus"), ["pay.list.plus.1", "pay.list.plus.2", "pay.list.plus.3"], plus: true)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, 24)
                preisZeile
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 28)
                if let key = plus.hinweisKey {
                    Text(T(key))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                }
                if familienfreigabe {
                    Text(T("pay.apple.family"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                }
                Text(T("pay.once"))
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 4)
            }
            .padding(.bottom, HTStyle.Mass.abstand)
        }
        .background(HTStyle.Farbe.grund)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            knoepfe
                .padding(.horizontal, HTStyle.Mass.randFeld)
                .padding(.top, HTStyle.Mass.eng)
                .padding(.bottom, HTStyle.Mass.eng)
                .background(HTStyle.Farbe.grund)
        }
        .task { if plus.produkt == nil { await plus.laden() } }
    }

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("profile.plus"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            Text(T("pay.cafe.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("pay.auto.lead"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Beispiel-Strecke

    /// Kleine Strecke fremdes WLAN → Zuhause, deutlich als Beispiel gekennzeichnet.
    private var beispielStrecke: some View {
        VStack(alignment: .leading, spacing: 6) {
            Haarlinie()
                .padding(.bottom, 10)
            HStack(alignment: .firstTextBaseline) {
                Text(T("pay.example.from"))
                Spacer(minLength: HTStyle.Mass.eng)
                Text(T("route.home"))
            }
            .font(HTStyle.Schrift.zeile)
            .foregroundStyle(HTStyle.Farbe.text)
            HStack(spacing: 0) {
                beispielHalt
                GestrichelteLinie()
                    .stroke(HTStyle.Farbe.akzent, style: StrokeStyle(lineWidth: HTStyle.Mass.linie, lineCap: .round))
                    .frame(maxWidth: .infinity)
                    .frame(height: 10)
                beispielHalt
                GestrichelteLinie()
                    .stroke(HTStyle.Farbe.akzent, style: StrokeStyle(lineWidth: HTStyle.Mass.linie, lineCap: .round))
                    .frame(maxWidth: .infinity)
                    .frame(height: 10)
                Circle()
                    .fill(HTStyle.Farbe.akzent)
                    .frame(width: 10, height: 10)
            }
            .frame(height: 10)
            .accessibilityHidden(true)
            Text(T("pay.example.caption"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var beispielHalt: some View {
        Circle()
            .fill(HTStyle.Farbe.grund)
            .overlay(Circle().stroke(HTStyle.Farbe.akzent, lineWidth: HTStyle.Mass.linie))
            .frame(width: 8, height: 8)
    }

    // MARK: Außerdem in Plus

    private var ausserdem: some View {
        VStack(alignment: .leading, spacing: 10) {
            Haarlinie()
                .padding(.bottom, 4)
            Text(T("pay.also.title"))
                .font(HTStyle.Schrift.zeilenTitel)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            ForEach(["pay.also.1", "pay.also.2", "pay.also.3"], id: \.self) { key in
                Text(T(key))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Gegenüberstellung (aus 7-a)

    private func spalte(_ titel: String, _ keys: [String], plus istPlus: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titel)
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(istPlus ? HTStyle.Farbe.akzent : HTStyle.Farbe.leise)
            Haarlinie()
            ForEach(keys, id: \.self) { key in
                Text(T(key))
                    .font(istPlus ? HTStyle.Schrift.zeileMittel : HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Preis

    private var preisText: String {
        plus.produkt?.displayPrice ?? demoPreis ?? "–"
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): Der Simulator lädt beim Start über `simctl` keine StoreKit-Datei,
    /// deshalb zeigt die Bezahlseite dort den geplanten Preis statt „Preis wird geladen“. Kaufen bleibt gesperrt.
    private var demoPreis: String? {
        guard plus.produkt == nil, UserDefaults.standard.bool(forKey: "seedDemo") else { return nil }
        return Decimal(string: "9.99")!.formatted(.currency(code: "EUR"))
    }

    /// „Zahlung über Apple · Familienfreigabe“ nur, wenn das Produkt in App Store Connect dafür freigegeben ist (StoreKit).
    private var familienfreigabe: Bool {
        plus.produkt?.isFamilyShareable ?? false
    }

    /// Preis und „Einmalkauf · kein Abo“ nebeneinander; reicht der Platz nicht (z. B. Englisch, große Schrift), steht der Zusatz darunter.
    private var preisZeile: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                preisZahl
                Spacer(minLength: HTStyle.Mass.eng)
                einmalkaufZweizeilig
            }
            VStack(alignment: .leading, spacing: 4) {
                preisZahl
                einmalkaufText
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var preisZahl: some View {
        Text(preisText)
            .font(HTStyle.Schrift.preis)
            .foregroundStyle(HTStyle.Farbe.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityLabel(Text(plus.produkt == nil && demoPreis == nil ? T("pay.loading") : preisText))
    }

    /// „Einmalkauf · kein Abo“ als zwei kurze Zeilen rechts neben dem Preis (passt so auch in langen Sprachen).
    private var einmalkaufZweizeilig: some View {
        let teile = T("pay.once.kind").components(separatedBy: " · ")
        return VStack(alignment: .trailing, spacing: 2) {
            ForEach(Array(teile.enumerated()), id: \.offset) { _, teil in
                Text(teil)
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var einmalkaufText: some View {
        Text(T("pay.once.kind"))
            .font(HTStyle.Schrift.zeile)
            .foregroundStyle(HTStyle.Farbe.leise)
    }

    // MARK: Knöpfe

    private var knoepfe: some View {
        VStack(spacing: 10) {
            if plus.hatPlus {
                HStack(spacing: HTStyle.Mass.eng) {
                    Leuchte(farbe: .gruen)
                    Text(T("profile.plus.active"))
                        .font(HTStyle.Schrift.zeileStark)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
                Button(T("common.close")) { schliessen() }
                    .buttonStyle(HTNebenKnopf())
            } else {
                Button {
                    Task { await plus.kaufen() }
                } label: {
                    if plus.kaufLaeuft {
                        ProgressView().tint(HTStyle.Farbe.aufAkzent)
                    } else if let p = plus.produkt {
                        Text(T("pay.buy.plus", p.displayPrice))
                    } else if let d = demoPreis {
                        Text(T("pay.buy.plus", d))
                    } else {
                        Text(T("pay.loading"))
                    }
                }
                .buttonStyle(HTHauptKnopf(aktiv: plus.produkt != nil || demoPreis != nil))
                .disabled(plus.produkt == nil || plus.kaufLaeuft)
                HStack(spacing: HTStyle.Mass.eng) {
                    Button(T("pay.free.stay")) { schliessen() }
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                    Spacer(minLength: HTStyle.Mass.eng)
                    Button(T("pay.restore")) { Task { await plus.wiederherstellen() } }
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                }
            }
        }
    }
}
