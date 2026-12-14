import SwiftUI

/// Ehrliche Bezahlseite als Fahrkarte: Preis aus StoreKit, „einmal – keine Verlängerung, keine Probezeit“,
/// Spalten „Bleibt gratis“ | „Plus gibt dazu“, Zeilen Server-Abo 0 € / Konto / Wer sieht den Verkehr.
/// Knöpfe: Kaufen (volle Breite), darunter gleich groß „Gratis weiter“ und „Kauf wiederherstellen“.
struct BezahlAnsicht: View {
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    /// Höhe des Kopfteils der Fahrkarte bis zur Abrisslinie (für die Kerben).
    @State private var kopfHoehe: CGFloat = 90

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("pay.headline"))
                    .font(HTStyle.Schrift.titel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand + 8)
                fahrkarte
                    .padding(.horizontal, HTStyle.Mass.randFeld)
                    .padding(.top, 18)
                fakten
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 14)
                if let key = plus.hinweisKey {
                    Text(T(key))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                }
                Text(T("pay.once"))
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand)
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

    // MARK: Fahrkarte

    private var preisText: String {
        plus.produkt?.displayPrice ?? "–"
    }

    private var fahrkarte: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: HTStyle.Mass.eng) {
                Text(preisText)
                    .font(HTStyle.Schrift.preis)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .layoutPriority(1)
                    .accessibilityLabel(Text(plus.produkt == nil ? T("pay.loading") : preisText))
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(T("pay.once.word"))
                        .font(HTStyle.Schrift.regelStark)
                    Text(T("pay.once.detail"))
                        .font(HTStyle.Schrift.klein)
                }
                .foregroundStyle(HTStyle.Farbe.text)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, HTStyle.Mass.abstand)
            .background(GeometryReader { g in
                Color.clear.onAppear { kopfHoehe = g.size.height }
                    .onChange(of: g.size.height) { _, neu in kopfHoehe = neu }
            })
            GestrichelteLinie()
                .stroke(HTStyle.Farbe.linie, style: StrokeStyle(lineWidth: HTStyle.Mass.rahmen, dash: [6, 4]))
                .frame(height: HTStyle.Mass.rahmen)
            HStack(alignment: .top, spacing: 0) {
                spalte(T("pay.col.free"), ["pay.list.free.1", "pay.list.free.2", "pay.list.free.3"])
                Rectangle().fill(HTStyle.Farbe.haar).frame(width: HTStyle.Mass.linie)
                spalte(T("pay.col.plus"), ["pay.list.plus.1", "pay.list.plus.2", "pay.list.plus.3"])
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .background(HTStyle.Farbe.flaeche)
        .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
        .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
        .overlay(alignment: .topLeading) { kerbe.offset(x: -11, y: kopfHoehe - 9) }
        .overlay(alignment: .topTrailing) { kerbe.offset(x: 11, y: kopfHoehe - 9) }
    }

    /// Halbrunde Kerbe an der Abrisslinie (Kreis in Hintergrundfarbe mit Rahmen).
    private var kerbe: some View {
        Circle()
            .fill(HTStyle.Farbe.grund)
            .overlay(Circle().stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
            .frame(width: 18, height: 18)
            .accessibilityHidden(true)
    }

    private func spalte(_ titel: String, _ keys: [String]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titel)
                .font(HTStyle.Schrift.miniStark)
                .foregroundStyle(HTStyle.Farbe.leise)
                .padding(.bottom, 2)
            ForEach(keys, id: \.self) { key in
                Text(T(key))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Fakten

    private var fakten: some View {
        VStack(spacing: 0) {
            fakt(T("pay.fact.server"), T("pay.fact.server.value"))
            fakt(T("pay.fact.account"), T("pay.fact.account.value"))
            fakt(T("pay.fact.who"), T("pay.fact.who.value"))
        }
    }

    private func fakt(_ titel: String, _ wert: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(titel)
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: HTStyle.Mass.eng)
                Text(wert)
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 8)
            Haarlinie()
        }
        .accessibilityElement(children: .combine)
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
                        Text(T("pay.buy.price", p.displayPrice))
                    } else {
                        Text(T("pay.loading"))
                    }
                }
                .buttonStyle(HTHauptKnopf(aktiv: plus.produkt != nil))
                .disabled(plus.produkt == nil || plus.kaufLaeuft)
                HStack(spacing: 10) {
                    Button(T("pay.free.continue")) { schliessen() }
                        .buttonStyle(HTNebenKnopf())
                    Button(T("pay.restore")) { Task { await plus.wiederherstellen() } }
                        .buttonStyle(HTNebenKnopf())
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
