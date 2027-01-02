import SwiftUI
import PhotoCore

// Neue Gestaltung des Ergebnisses (`LookVariant.bold`): Das Brett ist der Preis. Oben die Spanne, darunter groß das eigene Stück auf
// seinem blauen Teil, dann der Schalter für den Zustand. Er bewegt Zahl, Stück und Blau zusammen, nur mit Spannen aus der Auswertung.

/// Teilt das erste Bild auf: Das Stück bekommt den ganzen Platz, den Kopf und die ersten Zeilen übrig lassen. Alles Weitere beginnt
/// genau darunter, nichts steht halb verdeckt über dem Knopf.
/// Reihenfolge der Teile: Messmuster von Hinweis und ersten Zeilen (unsichtbar, immer zugeklappt), Kopf, Hinweis zur Behörde (oft leer),
/// Stück, alle Zeilen. Dank des Messmusters bleibt das Stück gleich groß, wenn man etwas aufklappt.
struct Brettaufteilung: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let ausschnitt: CGFloat

    /// Niedriger wird der Platz für Stück und Brett nie; dann rollt die Seite.
    var unten: CGFloat = Brettaufteilung.mindestens

    static let mindestens: CGFloat = 140
    /// In größter Schrift: lieber ein kleineres Stück, damit auch die Wahl des Zustands ins erste Bild passt.
    static let mindestensGross: CGFloat = 110

    static func buehne(ausschnitt: CGFloat, kopf: CGFloat, zeilen: CGFloat, mindestens: CGFloat = Brettaufteilung.mindestens) -> CGFloat {
        max(ausschnitt - kopf - zeilen, mindestens)
    }

    private func hoehen(_ subviews: Subviews, _ breite: CGFloat) -> (kopf: CGFloat, hinweis: CGFloat, buehne: CGFloat, zeilen: CGFloat) {
        let vorschlag = ProposedViewSize(width: breite, height: nil)
        let muster: CGFloat = subviews[0].sizeThatFits(vorschlag).height
        let kopf: CGFloat = subviews[1].sizeThatFits(vorschlag).height
        let hinweis: CGFloat = subviews[2].sizeThatFits(vorschlag).height
        let zeilen: CGFloat = subviews[4].sizeThatFits(vorschlag).height
        return (kopf, hinweis, Self.buehne(ausschnitt: ausschnitt, kopf: kopf, zeilen: muster, mindestens: unten), zeilen)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite: CGFloat = proposal.width ?? 320
        guard subviews.count == 5 else { return CGSize(width: breite, height: 0) }
        let teile = hoehen(subviews, breite)
        return CGSize(width: breite, height: teile.kopf + teile.hinweis + teile.buehne + teile.zeilen)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 5 else { return }
        let teile = hoehen(subviews, bounds.width)
        let frei = ProposedViewSize(width: bounds.width, height: nil)
        let hinweisOben: CGFloat = bounds.minY + teile.kopf
        let buehneOben: CGFloat = hinweisOben + teile.hinweis
        let zeilenOben: CGFloat = buehneOben + teile.buehne
        subviews[0].place(at: CGPoint(x: bounds.minX, y: zeilenOben), anchor: .topLeading, proposal: frei)
        subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading, proposal: frei)
        subviews[2].place(at: CGPoint(x: bounds.minX, y: hinweisOben), anchor: .topLeading, proposal: frei)
        subviews[3].place(at: CGPoint(x: bounds.minX, y: buehneOben), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: teile.buehne))
        subviews[4].place(at: CGPoint(x: bounds.minX, y: zeilenOben), anchor: .topLeading, proposal: frei)
    }
}

/// Spanne, Name und Zeit. Für jeden Zustand ist gleich viel Platz frei, damit beim Umschalten nichts springt. Ohne Preis steht an seiner
/// Stelle „Preis offen“; Name und Zeit bleiben, wo sie immer stehen.
struct Brettkopf: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let analysis: AntiqueAnalysis
    let stage: String
    /// Vor dem Verkauf ist etwas mit einer Behörde zu klären: Bis zur Antwort steht hier kein Preis.
    var erstKlaeren = false

    private var unklar: Bool { Valuation.isValueUnclear(analysis) }
    private var stufen: [Brettstufe] { Valuation.stufen(analysis) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: erstKlaeren ? .leading : .topLeading) {
                ForEach(stufen) { zahl($0.wert).hidden() }
                if erstKlaeren { offen } else { zahl(Valuation.range(for: analysis, stage: stage)) }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(analysis.object.title).font(InvFont.begrenzt(17, bis: 30, weight: .semibold)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader)
                if unklar, !erstKlaeren { StatusPunkt(text: T("row.unclear"), color: Inv.offen) }
                ZStack(alignment: .topLeading) {
                    ForEach(stufen) { zeile($0.id).hidden() }
                    zeile(stage)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: stage)
    }

    private var groesse: CGFloat { Bildschirm.hoehe < 750 ? 52 : 66 }

    private var offen: some View {
        Text(T("clear.price")).font(InvFont.wert(groesse)).foregroundStyle(Inv.blue)
            .lineLimit(1).minimumScaleFactor(0.4)
    }

    private func zahl(_ wert: PriceEstimate) -> some View {
        WertZahl(estimate: wert, size: groesse, color: unklar ? Inv.blue : Inv.ink)
    }

    /// Gilt der große Preis nicht für das Foto, steht dabei, für welchen Zustand er gilt.
    private func zeile(_ stage: String) -> some View {
        Text(Valuation.zustandszeile(analysis, stage: stage))
            .font(InvFont.begrenzt(15, bis: 24, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
    }
}

/// Das Stück auf seinem blauen Teil, so groß wie der Platz es erlaubt. Ließ es sich nicht freistellen, steht das ganze Foto auf dem Brett.
struct Brettbuehne: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let foto: StueckFoto
    let analysis: AntiqueAnalysis
    let stage: String
    /// Ohne Preis ist das Brett nur ein Brett, ohne blauen Teil.
    var erstKlaeren = false

    /// Höher wird ein Stück auch auf dem größten iPhone nicht.
    static let hoechstens: CGFloat = 420
    /// So klein darf das Stück auf einer schmalen Spanne werden. Das Blau bleibt an der Vorderkante immer ganz zu sehen.
    static let kleinstes: CGFloat = 0.7

    static func stueckhoehe(platz: CGFloat, tiefe: CGFloat, kante: CGFloat) -> CGFloat {
        let brett: CGFloat = StueckAufBrett.hoehe(0, tiefe: tiefe, kante: kante)
        return min(max(platz - brett, 1), hoechstens)
    }

    var teil: Preisteil? {
        if erstKlaeren { return nil }
        let art: Preisteil.Art = Valuation.isValueUnclear(analysis) ? .blass : .glas
        return Preisskala.zustaende(analysis).teil(Valuation.range(for: analysis, stage: stage), art: art)
    }

    var body: some View {
        let klein: Bool = Bildschirm.hoehe < 750
        let tiefe: CGFloat = klein ? 28 : 36
        let kante: CGFloat = klein ? 11 : 14
        GeometryReader { geo in
            StueckAufBrett(foto: foto, teil: teil, hoehe: Self.stueckhoehe(platz: geo.size.height, tiefe: tiefe, kante: kante),
                           breite: 380, tiefe: tiefe, kante: kante, waechst: true, nachFuss: true, kleinste: Self.kleinstes)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: stage)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
        }
    }
}

extension Preisskala {
    /// Eine Skala für alle Zustände eines Stücks: Beim Umschalten bewegt sich nur das Blau.
    static func zustaende(_ analysis: AntiqueAnalysis) -> Preisskala {
        Preisskala(ende: Valuation.scaleMax(for: analysis), currency: analysis.value.normalized.currency)
    }
}

/// Unter dem Brett die Preisspanne: kleinster und größter Preis unter den Enden des Blaus, kleiner am Rand 0 und das Ende der Skala.
struct Brettskala: View {
    /// Abstand der Zahlen zum Brett.
    static let luft: CGFloat = 8
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let analysis: AntiqueAnalysis
    let stage: String

    var body: some View {
        let skala = Preisskala.zustaende(analysis)
        let wert: PriceEstimate = Valuation.range(for: analysis, stage: stage).normalized
        let farbe: Color = Valuation.isValueUnclear(analysis) ? Inv.blue : Inv.ink
        if let teil = skala.teil(wert) {
            Spannenzeile(von: teil.von, bis: teil.bis, hatEnde: wert.high < skala.ende, hatNull: wert.low > 0) {
                rand(0, skala.currency)
                rand(skala.ende, skala.currency)
                preis(wert.low, skala.currency, farbe)
                preis(wert.high, skala.currency, farbe).opacity(wert.low < wert.high ? 1 : 0)
            }
            .monospacedDigit()
            .overlay(alignment: .top) {
                // Von den Kanten des Blaus hinunter zu ihren Zahlen: So gehört jede Zahl sichtbar zu einem Ende.
                Kantenstriche(von: teil.von, bis: teil.bis).fill(Inv.stamp)
                    .frame(height: Self.luft + 3).offset(y: -Self.luft)
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: stage)
            .accessibilityHidden(true)
        }
    }

    private func rand(_ value: Double, _ currency: String) -> some View {
        Text(Geld.format(value, currency: currency)).font(InvFont.begrenzt(16, bis: 20, relativeTo: .subheadline, weight: .medium)).foregroundStyle(Inv.ink)
            .lineLimit(1).minimumScaleFactor(0.5)
    }

    private func preis(_ value: Double, _ currency: String, _ farbe: Color) -> some View {
        Text(Geld.format(value, currency: currency)).font(InvFont.begrenzt(19, bis: 26, weight: .semibold)).foregroundStyle(farbe)
            .lineLimit(1).minimumScaleFactor(0.5)
    }
}

/// Erklärt das Blau gleich unter seinen Zahlen: wofür der Preis geschätzt ist und wie sicher. Nur was die Auswertung nennt
/// (`value` = Preis bei privatem Verkauf, `value_confidence`); die Grundlage im Wortlaut steht unter „Woran erkannt“.
struct Blaulegende: View {
    let sicherheit: Certainty

    static func satz(_ sicherheit: Certainty) -> String { T("scale.note.\(sicherheit.rawValue)") }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            zeile(15).lineLimit(1)
            zeile(14).lineLimit(1)
            zeile(13).lineLimit(1)
            zeile(14).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func zeile(_ groesse: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            // So blass wie der Teil auf dem Brett, wenn der Wert unklar ist.
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Inv.stamp.opacity(sicherheit == .low ? 0.4 : 1))
                .frame(width: 11, height: 11).accessibilityHidden(true)
            Text(Self.satz(sicherheit)).font(InvFont.begrenzt(groesse, bis: 20, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
        }
    }
}

/// Zwei kurze Striche, bündig mit den Enden des Blaus an der Vorderkante des Bretts.
struct Kantenstriche: Shape {
    static let dicke: CGFloat = 2
    var von: CGFloat
    var bis: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(von, bis) }
        set {
            von = newValue.first
            bis = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let ort = Preisteil.kanten(von: von, bis: bis, breite: rect.width)
        var path = Path()
        path.addRect(CGRect(x: rect.minX + ort.links, y: rect.minY, width: Self.dicke, height: rect.height))
        path.addRect(CGRect(x: rect.minX + ort.rechts - Self.dicke, y: rect.minY, width: Self.dicke, height: rect.height))
        return path
    }
}

/// Die beiden Preise unter den Enden des Blaus; auf einer schmalen Spanne rücken sie auseinander, stehen aber immer da. 0 und das Ende der
/// Skala nur, wo daneben Platz ist. Das Wort hat eine eigene Zeile unter dem Blau.
/// Reihenfolge der Teile: 0, Ende der Skala, kleinster Preis, größter Preis, Wort.
struct Spannenzeile: Layout {
    /// Enden des Blaus, Anteil der Breite.
    var von: CGFloat
    var bis: CGFloat
    /// Der größte Preis ist nicht schon das Ende der Skala, der kleinste nicht schon 0.
    var hatEnde = true
    var hatNull = true
    var hatWort = false

    static let zeilenluft: CGFloat = 2

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(von, bis) }
        set {
            von = newValue.first
            bis = newValue.second
        }
    }

    /// Linke Kante des Worts: mittig unter dem Blau, nie über den Rand hinaus.
    static func wort(mitte: CGFloat, breite: CGFloat, wort: CGFloat) -> CGFloat {
        min(max(mitte * breite - wort / 2, 0), max(breite - wort, 0))
    }

    private func vorschlag(_ index: Int, _ breite: CGFloat) -> ProposedViewSize {
        let platz: CGFloat = index == 4 ? breite : max((breite - Kantenpreise.luft) / 2, 0)
        return ProposedViewSize(width: platz, height: nil)
    }

    private func messen(_ subviews: Subviews, _ breite: CGFloat) -> [CGSize] {
        subviews.indices.map { index in subviews[index].sizeThatFits(vorschlag(index, breite)) }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite: CGFloat = proposal.width ?? 320
        let masse: [CGSize] = messen(subviews, breite)
        guard masse.count >= 4 else { return CGSize(width: breite, height: 0) }
        let zeile: CGFloat = max(masse[2].height, masse[3].height)
        guard hatWort, masse.count > 4 else { return CGSize(width: breite, height: zeile) }
        return CGSize(width: breite, height: zeile + Self.zeilenluft + masse[4].height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let breite: CGFloat = bounds.width
        let masse: [CGSize] = messen(subviews, breite)
        guard masse.count >= 4 else { return }
        let ort = Kantenpreise.orte(von: von, bis: bis, breite: breite, klein: masse[2].width, gross: masse[3].width)
        let zeile: CGFloat = max(masse[2].height, masse[3].height)
        // Was keinen Platz hat, liegt weit außerhalb des Bildschirms.
        let weg: CGFloat = -10_000
        let nullPasst: Bool = hatNull && masse[0].width + Kantenpreise.luft <= ort.klein
        let endePasst: Bool = hatEnde && ort.gross + masse[3].width + Kantenpreise.luft <= breite - masse[1].width
        var xs: [CGFloat] = [nullPasst ? 0 : weg, endePasst ? breite - masse[1].width : weg, ort.klein, ort.gross]
        // Die kleineren Randzahlen stehen auf derselben Mitte wie die Preise.
        var ys: [CGFloat] = [(zeile - masse[0].height) / 2, (zeile - masse[1].height) / 2, 0, 0]
        if masse.count > 4 {
            xs.append(Self.wort(mitte: (von + bis) / 2, breite: breite, wort: masse[4].width))
            ys.append(zeile + Self.zeilenluft)
        }
        for index in xs.indices {
            let punkt = CGPoint(x: bounds.minX + xs[index], y: bounds.minY + ys[index])
            subviews[index].place(at: punkt, anchor: .topLeading, proposal: vorschlag(index, breite))
        }
    }
}

/// „Zustand“ über dem Schalter; solange der vom Foto gewählt ist, steht daneben „wie auf dem Foto“.
struct Zustandstitel: View {
    let wieFoto: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(T("result.condition")).font(InvFont.begrenzt(15, bis: 22, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                .accessibilityAddTraits(.isHeader)
            // Der Platz bleibt auch leer frei: Darunter springt nichts. Vorgelesen wird es beim gewählten Zustand.
            Text(T("vitrine.photo")).font(InvFont.begrenzt(15, bis: 22, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .opacity(wieFoto ? 1 : 0).accessibilityHidden(true)
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zustand von schlecht nach gut als ein Schalter; unter jedem Wort steht seine Spanne aus der Auswertung.
/// Passen die Wörter nicht nebeneinander, werden sie kleiner, dann zweizeilig, zuletzt steht jeder Zustand in einer eigenen Zeile.
/// Kein Wort bricht im Wort.
struct Zustandsschalter: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let stufen: [Brettstufe]
    /// Zustand, den das Foto zeigt.
    let eigene: String
    @Binding var auswahl: String

    @ViewBuilder
    var body: some View {
        if typeSize.isAccessibilitySize {
            // Auch in größter Schrift ein Schalter: Drei hohe Zeilen wären unten abgeschnitten.
            ViewThatFits(in: .horizontal) {
                reihe(22, zweizeilig: true, fest: true)
                reihe(20, zweizeilig: true, fest: true)
                reihe(18, zweizeilig: true, fest: true)
                liste
            }
        } else {
            ViewThatFits(in: .horizontal) {
                reihe(15, zweizeilig: false)
                reihe(14, zweizeilig: false)
                reihe(13, zweizeilig: false)
                reihe(13, zweizeilig: true)
                liste
            }
        }
    }

    private var liste: some View {
        Stufenwahl(stufen: stufen, eigene: eigene, auswahl: $auswahl, untereinander: true)
    }

    /// - Parameter fest: Die Größe gilt, wie sie ist, und wächst nicht weiter mit.
    private func reihe(_ groesse: CGFloat, zweizeilig: Bool, fest: Bool = false) -> some View {
        let gewaehlt: Int = stufen.firstIndex { $0.id == auswahl } ?? 0
        return Schalterreihe(gewaehlt: gewaehlt) {
            RoundedRectangle(cornerRadius: 19, style: .continuous).fill(Inv.wahl)
                .shadow(color: Inv.brettSchatten, radius: 2, y: 1)
            ForEach(stufen) { knopf($0, groesse, zweizeilig: zweizeilig, fest: fest) }
        }
        .background(Inv.tint, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: auswahl)
    }

    /// „stark beschädigt“ in zwei Zeilen: getrennt wird nur am ersten Leerzeichen.
    static func umbrochen(_ titel: String) -> String {
        guard let luecke = titel.firstIndex(of: " ") else { return titel }
        return String(titel[..<luecke]) + "\n" + String(titel[titel.index(after: luecke)...])
    }

    private func knopf(_ stufe: Brettstufe, _ groesse: CGFloat, zweizeilig: Bool, fest: Bool) -> some View {
        let hoechstens: CGFloat = fest ? groesse : 100
        let gewaehlt: Bool = stufe.id == auswahl
        let titel: String = zweizeilig ? Self.umbrochen(stufe.titel) : stufe.titel
        let vorgelesen: [String] = [stufe.titel, Money.span(stufe.wert), stufe.id == eigene ? T("vitrine.photo") : ""]
        return Button { waehle(stufe.id) } label: {
            VStack(spacing: 1) {
                ZStack {
                    // Fett ist breiter: Der Platz dafür ist immer frei, sonst rücken die Nachbarn beim Umschalten.
                    Text(titel).font(InvFont.begrenzt(groesse, bis: hoechstens, relativeTo: .subheadline, weight: .semibold)).hidden()
                    Text(titel).font(InvFont.begrenzt(groesse, bis: hoechstens, relativeTo: .subheadline, weight: gewaehlt ? .semibold : .regular))
                        // Auch die anderen Zustände sind wählbar: volle Tinte, den gewählten zeigen Feld und fette Schrift.
                        .foregroundStyle(Inv.ink)
                }
                Text(Money.span(stufe.wert)).monospacedDigit()
                    .font(InvFont.begrenzt(13, bis: fest ? 16 : 100, relativeTo: .footnote))
                    .foregroundStyle(gewaehlt ? Inv.ink : Inv.blue)
            }
            .multilineTextAlignment(.center)
            .fixedSize()
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 48, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorgelesen.filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityAddTraits(gewaehlt ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { waehle(stufe.id) }
    }

    private func waehle(_ id: String) {
        guard id != auswahl else { return }
        Haptics.tick()
        auswahl = id
    }
}

/// Felder nebeneinander, jedes so breit wie sein Wort plus gleich viel Luft. Der erste Teil ist die Markierung hinter dem gewählten Feld;
/// sie gleitet beim Umschalten hinüber.
struct Schalterreihe: Layout {
    let gewaehlt: Int

    static let rand: CGFloat = 3

    /// Breite jedes Felds, zusammen so breit wie die Reihe.
    static func breiten(_ woerter: [CGFloat], breite: CGFloat) -> [CGFloat] {
        guard !woerter.isEmpty else { return [] }
        let summe: CGFloat = woerter.reduce(0, +)
        let luft: CGFloat = max(breite - summe, 0) / CGFloat(woerter.count)
        return woerter.map { $0 + luft }
    }

    private func felder(_ subviews: Subviews) -> [CGSize] { subviews.dropFirst().map { $0.sizeThatFits(.unspecified) } }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let masse: [CGSize] = felder(subviews)
        let summe: CGFloat = masse.map(\.width).reduce(0, +)
        let hoehe: CGFloat = masse.map(\.height).max() ?? 0
        return CGSize(width: max(proposal.width ?? summe, summe), height: hoehe)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let breiten: [CGFloat] = Self.breiten(felder(subviews).map(\.width), breite: bounds.width)
        var x: CGFloat = bounds.minX
        for (index, breite) in breiten.enumerated() {
            if index == gewaehlt {
                let innen = ProposedViewSize(width: max(breite - 2 * Self.rand, 0), height: max(bounds.height - 2 * Self.rand, 0))
                subviews[0].place(at: CGPoint(x: x + Self.rand, y: bounds.minY + Self.rand), anchor: .topLeading, proposal: innen)
            }
            subviews[index + 1].place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading,
                                      proposal: ProposedViewSize(width: breite, height: bounds.height))
            x += breite
        }
    }
}
