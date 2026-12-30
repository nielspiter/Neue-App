import SwiftUI
import StoreKit

/// Ehrliche Bezahlseite: ein Satz zum Auto-Schutz, die Röhre als gekennzeichnetes Beispiel, dazu die Gegenüberstellung „Plus gibt dazu |
/// Bleibt gratis“. Preis aus StoreKit groß und leicht, „Einmalkauf · kein Abo“, Kaufen-Knopf, „Gratis bleiben“ und „Kauf wiederherstellen“.
/// „Familienfreigabe“ steht nur da, wenn das Produkt sie wirklich hat.
struct BezahlAnsicht: View {
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schriftGroesse
    @State private var beispielAn = false
    private var gross: Bool { schriftGroesse.isAccessibilitySize }

    /// Reihenfolge der Vorteile: der wichtigste zuerst.
    static let gibt = ["pay.list.plus.1", "pay.list.plus.4", "pay.list.plus.2", "pay.list.plus.3"]
    static let bleibt = ["pay.list.free.1", "pay.list.free.2", "pay.list.free.3"]

    var body: some View {
        HTSeite(luft: HTStyle.Mass.abstand) {
            inhalt
        } fuss: {
            fuss
        }
        .task {
            // Eine Antwort von letztem Mal gehört nicht auf die neu geöffnete Seite.
            plus.hinweisKey = nil
            if plus.produkt == nil { await plus.laden() }
        }
    }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("profile.plus"))
                .ht(.plus, HTStyle.Farbe.text)
                .padding(.bottom, platz.schmal ? 4 : 6)
            HTTitel(T("pay.cafe.title"))
            if gross {
                if !plus.hatPlus { preisGross }
                if !platz.klein { beispiel(.klein, namen: false).padding(.top, 14) }
            } else {
                Text(T("pay.auto.lead.short").fest)
                    .ht(platz.schmal ? .kosten : .satz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, platz.schmal ? 4 : 8)
                beispiel(roehre, namen: !platz.schmal)
                    .padding(.top, platz.klein ? 6 : 22)
            }
            leistungen
                .padding(.top, gross ? 14 : (platz.schmal ? 7 : (platz.klein ? 12 : 24)))
            hinweise
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.top, platz.schmal ? 8 : (platz.klein ? 14 : 18))
        .padding(.bottom, HTStyle.Mass.abstand)
    }

    /// Je weniger Platz, desto kleiner das Beispiel; die Vorteile gehen vor.
    private var roehre: RoehrenGroesse {
        if platz.schmal { return .mini }
        if platz.klein { return .winzig }
        // Lange Wörter in einer halben Breite brechen um: Dann braucht die Liste den Platz.
        let spalte: CGFloat = 146
        let bricht = Self.gibt.contains { HTMessung.breite(T($0), punkt: 16, gewicht: .semibold) > spalte }
        return bricht ? .klein : .kompakt
    }

    // MARK: Beispiel

    /// Dieselbe Röhre wie auf „Unterwegs“. Dass sie ein Beispiel ist, steht darunter („Beispiel: Café“).
    private func beispiel(_ groesse: RoehrenGroesse, namen: Bool) -> some View {
        StreckeAnsicht(art: beispielAn ? .steht : .offen, groesse: groesse,
                       befund: WLANBefund(name: T("pay.example.from"), sicherheit: .offen, anmeldeseite: .keine,
                                          zuhause: .nichtGeprueft, vertraut: false),
                       zuhauseName: T("route.home"), mitNamen: namen)
            .onAppear { beispielAn = true }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(T("pay.example.from")))
    }

    // MARK: Gegenüberstellung

    /// Zwei Spalten; bei sehr großer Schrift untereinander.
    @ViewBuilder private var leistungen: some View {
        if gross {
            VStack(alignment: .leading, spacing: 24) {
                spalte(T("pay.col.plus"), Self.gibt, plus: true)
                spalte(T("pay.col.free"), Self.bleibt, plus: false)
            }
        } else {
            HStack(alignment: .top, spacing: platz.schmal ? 8 : 14) {
                spalte(T("pay.col.plus"), Self.gibt, plus: true)
                    // 320 breit: ein Hauch mehr für die halbfetten Wörter, sonst bricht „thuisnetwerken“ im Wort.
                    .frame(width: platz.schmal ? 144 : nil)
                spalte(T("pay.col.free"), Self.bleibt, plus: false)
            }
        }
    }

    private func spalte(_ titel: String, _ keys: [String], plus istPlus: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(titel.fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .padding(.bottom, 6)
            ForEach(keys, id: \.self) { key in
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    if istPlus { Zeichen(art: .haken, groesse: 16, strich: 2.4, farbe: HTStyle.Farbe.gut, zu: .listeStark) }
                    Text(T(key).fest)
                        .ht(istPlus ? .listeStark : .liste, HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, platz.schmal ? 2 : (platz.klein ? 3 : 5))
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    /// Ohne Netz im Café: Der Knopf wartet nicht ewig, sondern fragt noch einmal.
    private var preisFehlt: Bool { plus.preisFehlt && demoPreis == nil }

    @ViewBuilder private var hinweise: some View {
        if preisFehlt, !plus.hatPlus {
            Text(T("pay.price.missing").fest)
                .ht(.zusatz, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, HTStyle.Mass.eng)
        }
        if let key = plus.hinweisKey {
            Text(T(key).fest)
                .ht(.zusatz, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, HTStyle.Mass.eng)
        }
        if familienfreigabe {
            Text(T("pay.apple.family").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, HTStyle.Mass.eng)
        }
        if gross, !plus.hatPlus {
            WortKnopf(text: T("pay.restore"), farbe: HTStyle.Farbe.leise) { Task { await plus.wiederherstellen() } }
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    // MARK: Preis

    private var preisText: String {
        plus.produkt?.displayPrice ?? demoPreis ?? "–"
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): Der Simulator lädt beim Start über `simctl` keine StoreKit-Datei,
    /// deshalb zeigt die Bezahlseite dort den geplanten Preis statt „Preis wird geladen“. Kaufen bleibt gesperrt.
    private var demoPreis: String? {
        guard plus.produkt == nil, UserDefaults.standard.bool(forKey: "seedDemo") else { return nil }
        return Decimal(string: "9.99")!.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale))
    }

    /// „Zahlung über Apple · Familienfreigabe“ nur, wenn das Produkt in App Store Connect dafür freigegeben ist (StoreKit).
    private var familienfreigabe: Bool {
        plus.produkt?.isFamilyShareable ?? false
    }

    private var preisZahl: some View {
        Text(preisText)
            .ht(.preis, HTStyle.Farbe.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityLabel(Text(plus.produkt == nil && demoPreis == nil ? T(preisFehlt ? "pay.price.missing" : "pay.loading") : preisText))
    }

    /// Größte Schrift: Preis und „Einmalkauf · kein Abo“ gleich unter dem Titel.
    private var preisGross: some View {
        VStack(alignment: .leading, spacing: 0) {
            preisZahl
            Text(T("pay.once.kind").fest)
                .ht(.satz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Preis links, rechts zwei kurze Zeilen „Einmalkauf“ und „kein Abo“ (passt so auch in langen Sprachen).
    private var preisZeile: some View {
        HStack(alignment: .bottom, spacing: 12) {
            preisZahl
            Spacer(minLength: HTStyle.Mass.eng)
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(Array(T("pay.once.kind").components(separatedBy: " · ").enumerated()), id: \.offset) { _, teil in
                    Text(teil)
                        .ht(platz.schmal ? .kosten : .zusatz, HTStyle.Farbe.leise)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .accessibilityElement(children: .combine)
        }
        .padding(.bottom, platz.schmal ? 5 : (platz.klein ? 8 : 12))
    }

    // MARK: Fuß

    private var fuss: some View {
        VStack(alignment: .leading, spacing: 0) {
            if plus.hatPlus {
                HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                    Zeichen(art: .haken, groesse: 20, strich: 2.4, zu: .zeileStark)
                    Text(T("profile.plus.active").fest)
                        .ht(.zeileStark, HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
                .padding(.bottom, HTStyle.Mass.eng)
                Button(T("common.close")) { schliessen() }
                    .buttonStyle(HTHauptKnopf())
            } else {
                if !gross { preisZeile }
                kaufKnopf
                if gross {
                    Button(T("pay.free.stay")) { schliessen() }.buttonStyle(HTTextKnopf())
                } else {
                    nebenWege
                }
            }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, platz.klein ? 14 : 8)
    }

    private var kaufKnopf: some View {
        Button {
            Task { if preisFehlt { await plus.laden() } else { await plus.kaufen() } }
        } label: {
            if plus.kaufLaeuft {
                ProgressView().tint(HTStyle.Farbe.aufAkzent)
            } else if let preis = plus.produkt?.displayPrice ?? demoPreis {
                Text(T("pay.buy.plus", preis))
            } else if preisFehlt {
                Text(T("pay.retry"))
            } else {
                Text(T("pay.loading"))
            }
        }
        .buttonStyle(HTHauptKnopf(aktiv: plus.produkt != nil || demoPreis != nil || preisFehlt))
        .disabled((plus.produkt == nil && !preisFehlt) || plus.kaufLaeuft)
    }

    /// „Gratis bleiben“ und „Kauf wiederherstellen“ nebeneinander, immer einzeilig und nie kleiner als 15. Passt es bei größerer Schrift nicht,
    /// stehen beide mittig untereinander.
    private var nebenWege: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                gratisBleiben
                Spacer(minLength: 0)
                wiederherstellen
            }
            VStack(spacing: 0) {
                gratisBleiben
                wiederherstellen
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.top, 3)
        .padding(.bottom, -6)
    }

    private var gratisBleiben: some View {
        Button { schliessen() } label: { nebenWort(T("pay.free.stay"), HTStyle.Farbe.text) }
            .buttonStyle(.plain)
    }

    private var wiederherstellen: some View {
        Button { Task { await plus.wiederherstellen() } } label: { nebenWort(T("pay.restore"), HTStyle.Farbe.leise) }
            .buttonStyle(.plain)
    }

    private func nebenWort(_ text: String, _ farbe: Color) -> some View {
        Text(text)
            .fontWeight(.medium)
            .ht(.zusatz, farbe)
            .lineLimit(1)
            .fixedSize()
            .frame(minHeight: HTStyle.Mass.minZiel)
            .contentShape(Rectangle())
    }
}
