import SwiftUI
import PhotoCore

// Neue Gestaltung des Ergebnisses (`LookVariant.bold`): Das Brett ist der Preis. Oben die Spanne, darunter groß das eigene Stück auf
// seinem blauen Teil, dann der Schalter für den Zustand. Er bewegt Zahl, Stück und Blau zusammen, nur mit Spannen aus der Auswertung.

/// Teilt das erste Bild auf: Das Stück bekommt den ganzen Platz, den Kopf und die ersten Zeilen übrig lassen. Alles Weitere beginnt
/// genau darunter, nichts steht halb verdeckt über dem Knopf.
/// Reihenfolge der Teile: Messmuster der ersten Zeilen (unsichtbar, immer zugeklappt), Kopf, Stück, alle Zeilen. Dank des Messmusters
/// bleibt das Stück gleich groß, wenn man eine Zeile aufklappt.
struct Brettaufteilung: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let ausschnitt: CGFloat

    /// Niedriger wird der Platz für Stück und Brett nie; dann rollt die Seite.
    static let mindestens: CGFloat = 140

    static func buehne(ausschnitt: CGFloat, kopf: CGFloat, zeilen: CGFloat) -> CGFloat {
        max(ausschnitt - kopf - zeilen, mindestens)
    }

    private func hoehen(_ subviews: Subviews, _ breite: CGFloat) -> (kopf: CGFloat, buehne: CGFloat, zeilen: CGFloat) {
        let vorschlag = ProposedViewSize(width: breite, height: nil)
        let muster: CGFloat = subviews[0].sizeThatFits(vorschlag).height
        let kopf: CGFloat = subviews[1].sizeThatFits(vorschlag).height
        let zeilen: CGFloat = subviews[3].sizeThatFits(vorschlag).height
        return (kopf, Self.buehne(ausschnitt: ausschnitt, kopf: kopf, zeilen: muster), zeilen)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite: CGFloat = proposal.width ?? 320
        guard subviews.count == 4 else { return CGSize(width: breite, height: 0) }
        let teile = hoehen(subviews, breite)
        return CGSize(width: breite, height: teile.kopf + teile.buehne + teile.zeilen)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 4 else { return }
        let teile = hoehen(subviews, bounds.width)
        let frei = ProposedViewSize(width: bounds.width, height: nil)
        let buehneOben: CGFloat = bounds.minY + teile.kopf
        let zeilenOben: CGFloat = buehneOben + teile.buehne
        subviews[0].place(at: CGPoint(x: bounds.minX, y: zeilenOben), anchor: .topLeading, proposal: frei)
        subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading, proposal: frei)
        subviews[2].place(at: CGPoint(x: bounds.minX, y: buehneOben), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: teile.buehne))
        subviews[3].place(at: CGPoint(x: bounds.minX, y: zeilenOben), anchor: .topLeading, proposal: frei)
    }
}

/// Spanne, Name und Zeit. Für jeden Zustand ist gleich viel Platz frei, damit beim Umschalten nichts springt.
struct Brettkopf: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let analysis: AntiqueAnalysis
    let stage: String

    private var unklar: Bool { Valuation.isValueUnclear(analysis) }
    private var stufen: [Brettstufe] { Valuation.stufen(analysis) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                ForEach(stufen) { zahl($0.wert).hidden() }
                zahl(Valuation.range(for: analysis, stage: stage))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(analysis.object.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader)
                if unklar { StatusPunkt(text: T("row.unclear"), color: Inv.offen) }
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

    private func zahl(_ wert: PriceEstimate) -> some View {
        WertZahl(estimate: wert, size: Bildschirm.hoehe < 750 ? 52 : 66, color: unklar ? Inv.blue : Inv.ink)
    }

    /// Gilt der große Preis nicht für das Foto, steht dabei, für welchen Zustand er gilt.
    private func zeile(_ stage: String) -> some View {
        Text(Valuation.zustandszeile(analysis, stage: stage))
            .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
    }
}

/// Das Stück auf seinem blauen Teil, so groß wie der Platz es erlaubt. Ließ es sich nicht freistellen, steht das ganze Foto auf dem Brett.
struct Brettbuehne: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let foto: StueckFoto
    let analysis: AntiqueAnalysis
    let stage: String

    /// Höher wird ein Stück auch auf dem größten iPhone nicht.
    static let hoechstens: CGFloat = 420
    /// So klein darf das Stück auf einer schmalen Spanne werden. Das Blau bleibt an der Vorderkante immer ganz zu sehen.
    static let kleinstes: CGFloat = 0.7

    static func stueckhoehe(platz: CGFloat, tiefe: CGFloat, kante: CGFloat) -> CGFloat {
        let brett: CGFloat = StueckAufBrett.hoehe(0, tiefe: tiefe, kante: kante)
        return min(max(platz - brett, 1), hoechstens)
    }

    private var teil: Preisteil? {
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

/// Unter dem Brett: 0, das Ende der Skala und, solange der Zustand vom Foto gewählt ist, „wie auf dem Foto“ unter dem Blau.
struct Brettskala: View {
    let analysis: AntiqueAnalysis
    let stage: String

    var body: some View {
        let skala = Preisskala.zustaende(analysis)
        let eigene: String = Valuation.conditionStage(analysis.condition)
        // Der Platz richtet sich immer nach dem Foto-Zustand und bleibt auch leer frei: Darunter springt nichts.
        let mitte: CGFloat = skala.teil(Valuation.range(for: analysis, stage: eigene))?.mitte ?? 0.5
        Skalenzeile(mitte: mitte) {
            Text(Geld.format(0, currency: skala.currency))
            Text(Geld.format(skala.ende, currency: skala.currency))
            if Valuation.hasStages(analysis) { Text(T("vitrine.photo")).opacity(stage == eigene ? 1 : 0) }
        }
        .font(InvFont.text(13, relativeTo: .footnote)).monospacedDigit()
        .foregroundStyle(Inv.blue)
        .accessibilityHidden(true)
    }
}

/// 0 links, Ende der Skala rechts, dazwischen das Wort unter seinem Blau. Passt es nicht dazwischen, steht es eine Zeile tiefer.
struct Skalenzeile: Layout {
    /// Mitte des blauen Teils, Anteil der Breite.
    var mitte: CGFloat

    static let luft: CGFloat = 10

    /// Linke Kante des Worts und ob es neben 0 und dem Ende Platz hat.
    static func ort(mitte: CGFloat, breite: CGFloat, wort: CGFloat, null: CGFloat, ende: CGFloat) -> (x: CGFloat, daneben: Bool) {
        let wunsch: CGFloat = mitte * breite - wort / 2
        let von: CGFloat = null + luft
        let bis: CGFloat = breite - ende - luft - wort
        if von <= bis { return (min(max(wunsch, von), bis), true) }
        return (min(max(wunsch, 0), max(breite - wort, 0)), false)
    }

    private func messen(_ subviews: Subviews, _ breite: CGFloat) -> [CGSize] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: breite, height: nil)) }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite: CGFloat = proposal.width ?? 320
        let masse: [CGSize] = messen(subviews, breite)
        guard masse.count >= 2 else { return CGSize(width: breite, height: 0) }
        let zeile: CGFloat = max(masse[0].height, masse[1].height)
        guard masse.count > 2 else { return CGSize(width: breite, height: zeile) }
        let ort = Self.ort(mitte: mitte, breite: breite, wort: masse[2].width, null: masse[0].width, ende: masse[1].width)
        let hoehe: CGFloat = ort.daneben ? max(zeile, masse[2].height) : zeile + 2 + masse[2].height
        return CGSize(width: breite, height: hoehe)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let breite: CGFloat = bounds.width
        let masse: [CGSize] = messen(subviews, breite)
        guard masse.count >= 2 else { return }
        let vorschlag = ProposedViewSize(width: breite, height: nil)
        subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading, proposal: vorschlag)
        subviews[1].place(at: CGPoint(x: bounds.maxX, y: bounds.minY), anchor: .topTrailing, proposal: vorschlag)
        guard masse.count > 2 else { return }
        let ort = Self.ort(mitte: mitte, breite: breite, wort: masse[2].width, null: masse[0].width, ende: masse[1].width)
        let y: CGFloat = ort.daneben ? bounds.minY : bounds.minY + max(masse[0].height, masse[1].height) + 2
        subviews[2].place(at: CGPoint(x: bounds.minX + ort.x, y: y), anchor: .topLeading, proposal: vorschlag)
    }
}

/// Zustand von schlecht nach gut als ein Schalter. Passen die Wörter nicht nebeneinander, werden sie kleiner, dann zweizeilig, zuletzt
/// (und immer bei größter Schrift) steht jeder Zustand in einer eigenen Zeile. Kein Wort bricht im Wort.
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
            liste
        } else {
            ViewThatFits(in: .horizontal) {
                reihe(15, zweizeilig: false)
                reihe(14, zweizeilig: false)
                reihe(13, zweizeilig: true)
                liste
            }
        }
    }

    private var liste: some View {
        Stufenwahl(stufen: stufen, eigene: eigene, auswahl: $auswahl, untereinander: true)
    }

    private func reihe(_ groesse: CGFloat, zweizeilig: Bool) -> some View {
        let gewaehlt: Int = stufen.firstIndex { $0.id == auswahl } ?? 0
        return Schalterreihe(gewaehlt: gewaehlt) {
            RoundedRectangle(cornerRadius: 19, style: .continuous).fill(Inv.wahl)
                .shadow(color: Inv.brettSchatten, radius: 2, y: 1)
            ForEach(stufen) { knopf($0, groesse, zweizeilig: zweizeilig) }
        }
        .background(Inv.tint, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: auswahl)
    }

    /// „stark beschädigt“ in zwei Zeilen: getrennt wird nur am ersten Leerzeichen.
    static func umbrochen(_ titel: String) -> String {
        guard let luecke = titel.firstIndex(of: " ") else { return titel }
        return String(titel[..<luecke]) + "\n" + String(titel[titel.index(after: luecke)...])
    }

    private func knopf(_ stufe: Brettstufe, _ groesse: CGFloat, zweizeilig: Bool) -> some View {
        let gewaehlt: Bool = stufe.id == auswahl
        let titel: String = zweizeilig ? Self.umbrochen(stufe.titel) : stufe.titel
        let vorgelesen: [String] = [stufe.titel, Money.span(stufe.wert), stufe.id == eigene ? T("vitrine.photo") : ""]
        return Button { waehle(stufe.id) } label: {
            ZStack {
                // Fett ist breiter: Der Platz dafür ist immer frei, sonst rücken die Nachbarn beim Umschalten.
                Text(titel).font(InvFont.text(groesse, relativeTo: .subheadline, weight: .semibold)).hidden()
                Text(titel).font(InvFont.text(groesse, relativeTo: .subheadline, weight: gewaehlt ? .semibold : .regular))
                    .foregroundStyle(gewaehlt ? Inv.ink : Inv.blue)
            }
            .multilineTextAlignment(.center)
            .fixedSize()
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity)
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
