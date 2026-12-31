import SwiftUI
import PhotoCore

// „Ergebnis“ in der neuen Gestaltung (`LookVariant.bold`): Jeder Zustand ist ein Klotz über seiner Preisspanne, das Stück steht auf dem,
// der zum Foto passt. Passt das nicht (`Klotzplan` ist `nil`), bleibt es beim Brett (`Wertblock`).

/// Preis, Name und Zeit, darunter die Klötze mit dem Stück. Name und Spanne jedes Zustands stehen auf seinem Klotz.
struct Klotzergebnis: View {
    let analysis: AntiqueAnalysis
    let foto: StueckFoto
    let plan: Klotzplan
    /// Gewählter Zustand: `damaged`, `used` oder `very_good`.
    @Binding var stage: String

    var body: some View {
        // Die Klötze wachsen mit ihrer Schrift.
        let schrift: CGFloat = UIFontMetrics(forTextStyle: .footnote).scaledValue(for: 13) / 13
        let masse = Klotzmasse(bildschirm: Bildschirm.hoehe, schrift: min(max(schrift, 1), 1.6))
        return VStack(alignment: .leading, spacing: 0) {
            WertZahl(estimate: Valuation.range(for: analysis, stage: stage), size: Bildschirm.hoehe < 750 ? 48 : 60)
            VStack(alignment: .leading, spacing: 2) {
                Text(analysis.object.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(Valuation.zustandszeile(analysis, stage: stage)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                Text(T("result.hint.short")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
            Klotzszene(foto: foto, plan: plan, masse: masse, eigene: Valuation.conditionStage(analysis.condition), auswahl: $stage)
                .padding(.top, 8)
            Klotzachse(plan: plan, auswahl: stage).padding(.top, 4)
        }
        // Luft zu den runden Knöpfen darüber.
        .padding(.top, Bildschirm.hoehe < 750 ? 6 : 12)
    }
}

/// Die Klötze mit dem Stück. Jede Reihe ist ein Knopf und setzt das Stück auf ihren Klotz.
struct Klotzszene: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let foto: StueckFoto
    let plan: Klotzplan
    let masse: Klotzmasse
    /// Zustand auf dem Foto.
    let eigene: String
    @Binding var auswahl: String

    private var gewaehlt: Klotzplan.Klotz? { plan.kloetze.first { $0.id == auswahl } ?? plan.kloetze.first }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                Rectangle().fill(Inv.card).frame(height: masse.reihe * 3)
                if let gewaehlt { linien(gewaehlt, geo.size.width) }
                VStack(spacing: 0) {
                    // Der beste Zustand liegt hinten, also oben.
                    ForEach(plan.kloetze.reversed()) { klotz in
                        Klotzreihe(klotz: klotz, masse: masse, an: klotz.id == gewaehlt?.id, eigene: klotz.id == eigene) { waehle(klotz.id) }
                    }
                }
                if let gewaehlt { stueck(gewaehlt, geo.size.width) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: auswahl)
        }
        .frame(height: masse.szene)
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.brettUnten).frame(height: 1) }
        .accessibilityElement(children: .contain)
    }

    /// Von den Kanten des gewählten Klotzes führen feine Linien hinunter zu ihren Beträgen; Klötze davor verdecken sie.
    private func linien(_ klotz: Klotzplan.Klotz, _ breite: CGFloat) -> some View {
        let hoehe: CGFloat = CGFloat(klotz.stufe) * masse.reihe
        let links: CGFloat = klotz.von * breite
        let rechts: CGFloat = klotz.bis * breite - 1
        return ZStack(alignment: .bottomLeading) {
            Rectangle().fill(Inv.stamp).frame(width: 1, height: hoehe).offset(x: links)
            Rectangle().fill(Inv.stamp).frame(width: 1, height: hoehe).offset(x: rechts)
        }
        .opacity(0.5)
        .accessibilityHidden(true)
    }

    private func stueck(_ klotz: Klotzplan.Klotz, _ breite: CGFloat) -> some View {
        let platz = klotz.stueckplatz
        let fuss: CGFloat = (klotz.frei.upperBound - klotz.frei.lowerBound) * breite * 0.9
        return StueckAufBrett(foto: foto, stelle: platz.mitte, brett: false, hoehe: masse.stueck(klotz.stufe), breite: platz.breite * breite * 0.96,
                              waechst: true, standfeld: CGSize(width: fuss, height: masse.tiefe))
            .padding(.bottom, masse.stand(klotz.stufe))
            .allowsHitTesting(false)
            .accessibilitySortPriority(1)
    }

    private func waehle(_ id: String) {
        guard id != auswahl else { return }
        Haptics.tick()
        auswahl = id
    }
}

/// Eine Reihe: der Klotz über seiner Spanne mit Name und Spanne, über die ganze Breite antippbar.
private struct Klotzreihe: View {
    let klotz: Klotzplan.Klotz
    let masse: Klotzmasse
    let an: Bool
    /// `true` = diesen Zustand zeigt das Foto.
    let eigene: Bool
    let waehlen: () -> Void

    /// Rechts neben der Schrift auf dem Klotz ist Platz für „wie auf dem Foto“.
    private var notizDaneben: Bool { eigene && klotz.schrift == .auf && 1 - klotz.bis >= 0.3 }

    var body: some View {
        Button(action: waehlen) {
            GeometryReader { geo in
                ZStack(alignment: .bottomLeading) {
                    Klotzbild(klotz: klotz, masse: masse, an: an)
                    aufschrift(geo.size.width)
                    if notizDaneben { notiz(geo.size.width) }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
                .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
        .frame(height: masse.reihe)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorlesen)
        .accessibilityAddTraits(an ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { waehlen() }
        .accessibilitySortPriority(Double(-klotz.stufe))
    }

    private func aufschrift(_ breite: CGFloat) -> some View {
        let auf: Bool = klotz.schrift == .auf
        let start: CGFloat = (auf ? klotz.von : klotz.bis) * breite + 8
        let ende: CGFloat = (auf ? klotz.bis : 1) * breite - 4
        return VStack(alignment: .leading, spacing: 0) {
            name
            Text(Money.span(klotz.wert)).font(InvFont.text(13, relativeTo: .footnote)).monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(auf && an ? Inv.onStamp : Inv.ink)
        // Die feinen Linien laufen nicht durch die Schrift.
        .background(auf ? Color.clear : Inv.card)
        .frame(width: max(ende - start, 1), height: masse.vorn, alignment: .leading)
        .offset(x: start)
    }

    private var name: some View {
        let schrift: Font = InvFont.text(13, relativeTo: .footnote, weight: .semibold)
        return ViewThatFits(in: .horizontal) {
            if eigene, !notizDaneben { Text(klotz.titel + ", " + T("vitrine.photo")).font(schrift) }
            Text(klotz.titel).font(schrift)
        }
    }

    private func notiz(_ breite: CGFloat) -> some View {
        let start: CGFloat = klotz.bis * breite + 8
        return Text(T("vitrine.photo")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
            .lineLimit(2).minimumScaleFactor(0.6)
            .multilineTextAlignment(.leading)
            .frame(width: max(breite - start, 1), height: masse.vorn, alignment: .leading)
            .offset(x: start)
    }

    private var vorlesen: String {
        let teile: [String] = [klotz.titel, Money.span(klotz.wert), eigene ? T("vitrine.photo") : ""]
        return teile.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Ein Klotz: Oberseite und Vorderseite über seiner Spanne. Gewählt ist er blau, sonst hell mit feinem Rand.
private struct Klotzbild: View {
    let klotz: Klotzplan.Klotz
    let masse: Klotzmasse
    let an: Bool

    var body: some View {
        VStack(spacing: 0) {
            oben.frame(height: masse.tiefe)
            vorn.frame(height: masse.vorn)
        }
    }

    private var oben: some View {
        let form = BrettOben(von: klotz.von, bis: klotz.bis)
        return ZStack {
            form.fill(Inv.brettMitte)
            form.stroke(Inv.brettUnten, lineWidth: 1)
            form.fill(LinearGradient(colors: [Inv.glasHinten, Inv.glasVorn], startPoint: .top, endPoint: .bottom)).opacity(an ? 1 : 0)
        }
    }

    private var vorn: some View {
        let form = BrettVorn(von: klotz.von, bis: klotz.bis)
        return ZStack {
            form.fill(LinearGradient(colors: [Inv.brettHinten, Inv.brettMitte], startPoint: .top, endPoint: .bottom))
            form.stroke(Inv.brettUnten, lineWidth: 1)
            form.fill(LinearGradient(colors: [Inv.stamp, Inv.kanteUnten], startPoint: .top, endPoint: .bottom)).opacity(an ? 1 : 0)
        }
    }
}

/// Beträge unter den Klötzen: die Kanten des gewählten Zustands fett, die übrigen Kanten, 0 und das Ende der Skala leise, soweit Platz ist.
struct Klotzachse: View {
    let plan: Klotzplan
    let auswahl: String

    private var currency: String { plan.skala.currency.isEmpty ? "EUR" : plan.skala.currency }

    @ViewBuilder
    var body: some View {
        if let klotz = plan.kloetze.first(where: { $0.id == auswahl }) ?? plan.kloetze.first {
            let werte: [Double] = leise(klotz.wert)
            Klotzbetraege(von: klotz.von, bis: klotz.bis, leise: werte.map { plan.skala.ort($0) }) {
                fett(Geld.format(klotz.wert.low, currency: currency))
                fett(Geld.format(klotz.wert.high, currency: currency))
                fett(Money.span(klotz.wert))
                ForEach(werte, id: \.self) { wert in
                    Text(text(wert)).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                }
            }
            .monospacedDigit()
            .lineLimit(1)
            .accessibilityHidden(true)
        }
    }

    private func fett(_ text: String) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline, weight: .bold)).foregroundStyle(Inv.ink)
    }

    /// Das Wichtigste zuerst: Was später kommt, fällt bei Platzmangel weg.
    private func leise(_ wert: PriceEstimate) -> [Double] {
        let ende: Double = plan.skala.ende
        let innen: [Double] = plan.kanten.filter { $0 > 0 && $0 < ende }
        let alle: [Double] = [ende] + innen + [0]
        return alle.filter { $0 != wert.low && $0 != wert.high }
    }

    private func text(_ wert: Double) -> String {
        if wert == plan.skala.ende { return Geld.format(wert, currency: currency) }
        return wert.rounded() == wert ? wert.whole : wert.oneDecimal
    }
}

/// Setzt die Beträge nach `Kantenorte`. Reihenfolge der Teile: kleinster und größter Preis, beide zusammen, dann die leisen.
private struct Klotzbetraege: Layout {
    let von: CGFloat
    let bis: CGFloat
    /// Orte der leisen Beträge auf der Skala.
    let leise: [CGFloat]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite: CGFloat = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 0)).width
        let hoehe: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
        return CGSize(width: breite, height: hoehe)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == leise.count + 3 else { return }
        let breiten: [CGFloat] = subviews.map { $0.sizeThatFits(.unspecified).width }
        var uebrige: [Kantenorte.Betrag] = []
        for index in leise.indices { uebrige.append(Kantenorte.Betrag(ort: leise[index], breite: breiten[index + 3])) }
        let orte = Kantenorte(klein: Kantenorte.Betrag(ort: von, breite: breiten[0]), gross: Kantenorte.Betrag(ort: bis, breite: breiten[1]),
                              spanne: breiten[2], leise: uebrige, breite: bounds.width)
        let zwei: Bool = orte.fett.count == 2
        var links: [CGFloat?] = [zwei ? orte.fett[0] : nil, zwei ? orte.fett[1] : nil, zwei ? nil : orte.fett[0]]
        links.append(contentsOf: orte.leise)
        for index in subviews.indices {
            // Was keinen Platz hat, liegt weit außerhalb des Bildschirms.
            let x: CGFloat = links[index].map { bounds.minX + $0 } ?? -10_000
            subviews[index].place(at: CGPoint(x: x, y: bounds.midY), anchor: .leading, proposal: .unspecified)
        }
    }
}

/// „Noch dieses Foto machen: …“ als Zeile zum Antippen, mit Pfeil wie die anderen Zeilen.
struct Fotozeile: View {
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "camera").font(.system(size: 18, weight: .medium)).foregroundStyle(Inv.ink).accessibilityHidden(true)
            Text(title).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue).accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}
