import SwiftUI
import StoreKit

/// Ehrliche Bezahlseite nach Abstimmung Runde 2: Astra 7-b. Kopf „Im nächsten Café geht es von selbst.“ mit einem Satz zum
/// Auto-Schutz, die Röhre als gekennzeichnetes Beispiel, dazu einmal die Gegenüberstellung
/// „Bleibt gratis | Plus gibt dazu“ aus 7-a. Preis aus StoreKit groß und leicht, „Einmalkauf · kein Abo“, Kaufen-Knopf,
/// „Gratis bleiben“ und „Kauf wiederherstellen“. „Familienfreigabe“ steht nur da, wenn das Produkt sie wirklich hat.
struct BezahlAnsicht: View {
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    @State private var beispielAn = false
    @Environment(\.dynamicTypeSize) private var schriftGroesse
    private var grosseSchrift: Bool { schriftGroesse.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand + 8)
                // Sehr große Schrift: Preis und Umfang vor dem Bild, deshalb ohne Röhre.
                if !grosseSchrift { beispielStrecke }
                // Bei sehr großer Schrift untereinander statt in zwei schmalen Spalten.
                let spalten = grosseSchrift ? AnyLayout(VStackLayout(alignment: .leading, spacing: 24)) : AnyLayout(HStackLayout(alignment: .top, spacing: 18))
                spalten {
                    spalte(T("pay.col.plus"), ["pay.list.plus.1", "pay.list.plus.2", "pay.list.plus.3", "pay.list.plus.4"], plus: true)
                    spalte(T("pay.col.free"), ["pay.list.free.1", "pay.list.free.2", "pay.list.free.3"], plus: false)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, 16)
                // Die Leistungen stehen bei sehr großer Schrift gleich unter dem Preis; die Erklärung folgt.
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                if grosseSchrift {
                    erklaerung
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 24)
                }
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
                // Bei sehr großer Schrift steht der Preis oben unter dem Titel; fest bleibt nur der Knopf mit dem Preis darauf.
                if grosseSchrift {
                    nebenKnoepfe
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                }
            }
            .padding(.bottom, HTStyle.Mass.abstand)
        }
        .background(HTStyle.Farbe.grund)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                if !grosseSchrift && !plus.hatPlus { preisZeile }
                knoepfe
            }
                .padding(.horizontal, HTStyle.Mass.randFeld)
                .padding(.top, HTStyle.Mass.eng)
                .padding(.bottom, HTStyle.Mass.eng)
                .htKnopfBereich()
        }
        .task { if plus.produkt == nil { await plus.laden() } }
    }

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("profile.plus"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(T("pay.cafe.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if grosseSchrift && !plus.hatPlus { preisZeile }
            if !grosseSchrift { erklaerung }
        }
    }

    private var erklaerung: some View {
        Text(T("pay.auto.lead"))
            .font(HTStyle.Schrift.zeile)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Beispiel-Strecke

    /// Kleine Strecke fremdes WLAN → Zuhause, deutlich als Beispiel gekennzeichnet.
    private var beispielStrecke: some View {
        // Dieselbe Röhre wie auf „Unterwegs“, kleiner. Dass sie ein Beispiel ist, steht an der Röhre selbst („Beispiel: Café-WLAN“).
        StreckeAnsicht(zustand: beispielAn ? .verbunden : .aus,
                       befund: WLANBefund(name: T("pay.example.from"), sicherheit: .offen, anmeldeseite: .keine,
                                          zuhause: .nichtGeprueft, vertraut: false),
                       zuhauseName: T("route.home"), hoehe: 112)
            .onAppear { beispielAn = true }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(T("pay.example.from")))
    }

    // MARK: Gegenüberstellung (aus 7-a)

    private func spalte(_ titel: String, _ keys: [String], plus istPlus: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Bei sehr großer Schrift beginnen die Leistungen ohne Überschrift direkt unter „Einmalkauf · kein Abo“.
            if !(grosseSchrift && istPlus) {
                Text(titel)
                    .font(HTStyle.Schrift.abschnitt)
                    .foregroundStyle(istPlus ? HTStyle.Farbe.akzent : HTStyle.Farbe.leise)
                Haarlinie()
            }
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

    /// Preis und „Einmalkauf · kein Abo“ nebeneinander; bei großer Schrift steht der Zusatz darunter.
    /// Kein `ViewThatFits`: Mit schrumpfendem Text darin kann die Anordnung endlos rechnen; bei der größten Schrift blieb
    /// der Bildschirm leer (Bild 10c, Lauf 51086966141).
    @ViewBuilder private var preisZeile: some View {
        if grosseSchrift {
            VStack(alignment: .leading, spacing: 4) {
                preisZahl
                einmalkaufText
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                preisZahl
                Spacer(minLength: HTStyle.Mass.eng)
                einmalkaufZweizeilig
            }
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
                    Image(systemName: "checkmark").font(HTStyle.Schrift.zeileStark).foregroundStyle(HTStyle.Farbe.text).accessibilityHidden(true)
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
                if !grosseSchrift { nebenKnoepfe }
            }
        }
    }

    /// „Gratis bleiben“ und „Kauf wiederherstellen“.
    @ViewBuilder private var nebenKnoepfe: some View {
        if !plus.hatPlus {
            let reihe = grosseSchrift ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: HTStyle.Mass.eng))
            reihe {
                Button(T("pay.free.stay")) { schliessen() }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                if !grosseSchrift { Spacer(minLength: HTStyle.Mass.eng) }
                Button(T("pay.restore")) { Task { await plus.wiederherstellen() } }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .frame(minHeight: HTStyle.Mass.minZiel)
            }
        }
    }
}
