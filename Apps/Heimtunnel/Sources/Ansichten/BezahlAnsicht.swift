import SwiftUI
import StoreKit

/// Ehrliche Bezahlseite, Entwurf „Zahlungsplan: heute Preis, danach nichts“ (Fassung 2): Kopf mit einem Satz zum Auto-Schutz,
/// Preis aus StoreKit groß und leicht, Zahlungsplan als feine Zeitleiste (heute · in einem Jahr · später: nichts mehr),
/// Wortspalten „Bleibt gratis“ | „Plus gibt dazu“, Zeilen Server-Abo 0 € / Konto / Wer sieht den Verkehr.
/// Knöpfe: Kaufen (volle Breite), darunter „Gratis weiter“ und „Kauf wiederherstellen“ gleich gut erreichbar.
struct BezahlAnsicht: View {
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand + 8)
                preisZeile
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 22)
                zahlungsplan
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 22)
                HStack(alignment: .top, spacing: 18) {
                    spalte(T("pay.col.free"), ["pay.list.free.1", "pay.list.free.2", "pay.list.free.3"], plus: false)
                    spalte(T("pay.col.plus"), ["pay.list.plus.1", "pay.list.plus.2", "pay.list.plus.3"], plus: true)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, 28)
                fakten
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 22)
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

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("profile.plus"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            Text(T("pay.title"))
                .font(HTStyle.Schrift.titel)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("pay.auto.lead"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    // MARK: Preis und Zahlungsplan

    private var preisText: String {
        plus.produkt?.displayPrice ?? "–"
    }

    /// „0 €“ in der Währung des App Stores (aus StoreKit), solange der Preis fehlt „–“.
    private var nullText: String {
        guard let p = plus.produkt else { return "–" }
        return Decimal(0).formatted(p.priceFormatStyle)
    }

    /// Monat und Jahr in einem Jahr („Dez. 2027“) in der gewählten Sprache.
    private var inEinemJahr: String {
        let datum = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
        return datum.formatted(.dateTime.month(.abbreviated).year().locale(AppLanguageChoice.locale))
    }

    private var preisZeile: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(preisText)
                .font(HTStyle.Schrift.preis)
                .foregroundStyle(HTStyle.Farbe.text)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .layoutPriority(1)
                .accessibilityLabel(Text(plus.produkt == nil ? T("pay.loading") : preisText))
            Text(T("pay.once.short"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Feine Zeitleiste: ein voller Punkt „heute“, danach gestrichelt und leer – keine weitere Abbuchung.
    private var zahlungsplan: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                Text(T("pay.plan.norenewal"))
                    .frame(maxWidth: .infinity)
                Text(T("pay.plan.notrial"))
                    .frame(maxWidth: .infinity)
            }
            .font(HTStyle.Schrift.klein)
            .foregroundStyle(HTStyle.Farbe.leise)
            .multilineTextAlignment(.center)
            HStack(spacing: 0) {
                Circle()
                    .fill(HTStyle.Farbe.akzent)
                    .frame(width: 14, height: 14)
                planStrich
                planHalt
                planStrich
                planHalt
            }
            .frame(height: 14)
            HStack(alignment: .top, spacing: 4) {
                planText(T("pay.plan.today"), preisText, ausrichtung: .leading)
                planText(inEinemJahr, nullText, ausrichtung: .center)
                planText(T("pay.plan.later"), nullText, ausrichtung: .trailing)
            }
            .padding(.top, 2)
        }
        .accessibilityElement(children: .combine)
    }

    private var planStrich: some View {
        GestrichelteLinie()
            .stroke(HTStyle.Farbe.leise, style: StrokeStyle(lineWidth: HTStyle.Mass.linie, lineCap: .round, dash: [2, 5]))
            .frame(maxWidth: .infinity)
            .frame(height: 14)
    }

    private var planHalt: some View {
        Circle()
            .fill(HTStyle.Farbe.grund)
            .overlay(Circle().stroke(HTStyle.Farbe.leise, lineWidth: HTStyle.Mass.linie))
            .frame(width: 8, height: 8)
    }

    private func planText(_ wann: String, _ betrag: String, ausrichtung: TextAlignment) -> some View {
        let rahmen: Alignment = ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center)
        let spalte: HorizontalAlignment = ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center)
        return VStack(alignment: spalte, spacing: 2) {
            Text(wann)
                .font(HTStyle.Schrift.zeileMittel)
                .foregroundStyle(HTStyle.Farbe.text)
            Text(betrag)
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
        }
        .multilineTextAlignment(ausrichtung)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, alignment: rahmen)
    }

    // MARK: Wortspalten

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
                HStack(spacing: HTStyle.Mass.eng) {
                    Button(T("pay.free.continue")) { schliessen() }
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
