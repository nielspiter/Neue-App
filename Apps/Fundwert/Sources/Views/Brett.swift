import SwiftUI
import PhotoCore

// Das Preisbrett (25.12.2026): Jedes Stück steht auf einem Glasbrett. Links der kleinste, rechts der größte Preis.
// Steht ein Stück allein, ist sein Brett immer gleich lang. Nur wo etwas verglichen wird (Zustand, Preis am Stand),
// liegen die Bretter auf einer gleichmäßigen Skala ab 0.

/// Glasbrett aus Fläche und Vorderkante, von schräg oben gesehen.
struct Preisbrett: View {
    enum Art {
        /// Geschätzte Spanne.
        case glas
        /// Dieselbe Spanne in einem anderen Zustand oder ein unklarer Wert.
        case blass
        /// Schwarzer Sockel: ein Betrag, der nicht geschätzt ist (Gutachten, selbst nachgesehen).
        case sockel
    }

    @Environment(\.colorScheme) private var scheme
    var art: Art = .glas
    var tiefe: CGFloat = 36
    var kante: CGFloat = 10

    private var dark: Bool { scheme == .dark }
    private var hinten: Color { dark ? Color(hex: 0x9CCBFA).opacity(0.28) : Color(hex: 0xBBD9F5).opacity(0.5) }
    private var vorne: Color { dark ? Color(hex: 0x6FB0F2).opacity(0.6) : Color(hex: 0x7FB6E8).opacity(0.78) }

    /// Farbverlauf der Vorderkante: oben ein heller Streifen, dann satt, unten dunkler.
    private var stufen: [Gradient.Stop] {
        let farben: [UInt32] = dark ? [0x8CC2F8, 0x5AA2EC, 0x3F87D2] : [0x3E8FDD, 0x1466B8, 0x0E559E]
        let orte: [CGFloat] = [0, 0.25, 1]
        return farben.indices.map { Gradient.Stop(color: Color(hex: farben[$0]), location: orte[$0]) }
    }

    var body: some View {
        VStack(spacing: 0) {
            oben.frame(height: tiefe)
            vorn.frame(height: kante)
        }
        .background(alignment: .bottom) {
            if art == .glas {
                Capsule().fill(Inv.schein).frame(height: 8).padding(.horizontal, 8).offset(y: 10).blur(radius: 6)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var oben: some View {
        switch art {
        case .glas:
            BrettFlaeche()
                .fill(LinearGradient(colors: [hinten, vorne], startPoint: .top, endPoint: .bottom))
                .overlay(alignment: .top) {
                    Rectangle().fill(Inv.stamp.opacity(0.35)).frame(height: 1).padding(.horizontal, tiefe * BrettFlaeche.einzug)
                }
        case .blass:
            BrettFlaeche().fill(Inv.stamp.opacity(0.07))
                .overlay { BrettFlaeche().stroke(Inv.stamp.opacity(0.35), lineWidth: 1) }
        case .sockel:
            BrettFlaeche().fill(Inv.ink.opacity(dark ? 0.72 : 0.78))
        }
    }

    @ViewBuilder
    private var vorn: some View {
        let form = RoundedRectangle(cornerRadius: 1.5)
        switch art {
        case .glas:
            form.fill(LinearGradient(stops: stufen, startPoint: .top, endPoint: .bottom))
                .overlay { form.fill(glanz) }
                .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.55)).frame(height: 1).padding(.horizontal, 1) }
        case .blass:
            form.fill(Inv.stamp.opacity(0.16)).overlay { form.strokeBorder(Inv.stamp.opacity(0.5), lineWidth: 1) }
        case .sockel:
            form.fill(Inv.ink)
        }
    }

    /// Lichtreflex auf der Glaskante: helle Enden und ein weicher Glanz links der Mitte.
    private var glanz: LinearGradient {
        LinearGradient(stops: [
            .init(color: .white.opacity(0.45), location: 0), .init(color: .white.opacity(0.05), location: 0.03),
            .init(color: .white.opacity(0), location: 0.3), .init(color: .white.opacity(0.22), location: 0.42),
            .init(color: .white.opacity(0), location: 0.5), .init(color: .white.opacity(0.05), location: 0.97),
            .init(color: .white.opacity(0.45), location: 1)
        ], startPoint: .leading, endPoint: .trailing)
    }
}

/// Oberseite des Bretts: hinten schmaler als vorn.
struct BrettFlaeche: Shape {
    /// Einzug je Seite als Anteil der Tiefe.
    static let einzug: CGFloat = 0.42

    func path(in rect: CGRect) -> Path {
        let inset = min(rect.height * Self.einzug, rect.width / 3)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Preise an den beiden Enden eines Bretts: links der kleinste, rechts der größte. Gleiche Werte und eigene Beträge stehen einmal in der Mitte.
struct Brettpreise<Mitte: View>: View {
    let wert: Stueckwert
    var groesse: CGFloat = 36
    /// Bekommt die Ausrichtung: mittig zwischen den Preisen, links, wenn der Text darunter steht.
    @ViewBuilder let mitte: (HorizontalAlignment) -> Mitte

    var body: some View {
        Group {
            if let ende = wert.enden {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        zahl(ende.low)
                        Spacer(minLength: 0)
                        mitte(.center).fixedSize()
                        Spacer(minLength: 0)
                        zahl(ende.high)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            zahl(ende.low, schrumpft: true)
                            Spacer(minLength: 0)
                            zahl(ende.high, schrumpft: true)
                        }
                        mitte(.leading)
                    }
                }
            } else {
                VStack(spacing: 4) {
                    Text(wert.text).font(wert.betrag ? InvFont.wert(groesse) : InvFont.text(17)).lineLimit(wert.betrag ? 1 : 2).minimumScaleFactor(0.6)
                    mitte(.center)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(wert.unklar ? Inv.blue : Inv.ink)
    }

    private func zahl(_ text: String, schrumpft: Bool = false) -> some View {
        Text(text).font(InvFont.wert(groesse)).lineLimit(1).minimumScaleFactor(schrumpft ? 0.5 : 1)
            .fixedSize(horizontal: !schrumpft, vertical: true)
    }
}

/// Was ein Stück wert ist, so wie es gezeigt wird.
struct Stueckwert: Equatable {
    /// Geschätzte Spanne oder ein eigener Betrag (dann sind beide Enden gleich); `nil` = noch kein Wert.
    var spanne: PriceEstimate?
    var eigen = false
    var unklar = false
    /// Kleines Wort dazu, z. B. „Schätzung“ oder „Gutachten“.
    var hinweis = ""

    var art: Preisbrett.Art? {
        guard spanne != nil else { return nil }
        return eigen ? .sockel : unklar ? .blass : .glas
    }

    /// Beträge für die beiden Enden; `nil`, wenn nur ein Betrag oder keiner da ist.
    var enden: (low: String, high: String)? {
        guard let value = spanne?.normalized, !eigen, value.low < value.high else { return nil }
        return (Money.format(value.low, currency: value.currency), Money.format(value.high, currency: value.currency))
    }

    var betrag: Bool { spanne != nil }
    var text: String { spanne.map(Money.span) ?? hinweis }

    static func von(_ find: Find) -> Stueckwert {
        let row = Valuation.rowValue(find)
        guard let analysis = find.analysis else { return Stueckwert(hinweis: row.note) }
        let currency = analysis.value.normalized.currency
        let own = Valuation.ownValue(find)
        if own > 0 {
            return Stueckwert(spanne: PriceEstimate(low: own, typical: own, high: own, currency: currency), eigen: true, hinweis: row.note)
        }
        guard !row.amount.isEmpty else { return Stueckwert(unklar: true, hinweis: row.note) }
        return Stueckwert(spanne: analysis.value.normalized, unklar: row.unclear, hinweis: row.note)
    }

    static func von(_ piece: Piece) -> Stueckwert {
        guard let analysis = piece.effectiveAnalysis else { return Stueckwert(hinweis: T("row.unclear")) }
        let value = analysis.value.asIs.normalized
        if piece.decision == .sold {
            // Ohne eingetragenen Verkaufspreis steht nur „verkauft“ da, nie „0 €“.
            guard piece.soldPrice > 0 else { return Stueckwert(hinweis: T("mw.pieces.sold.for")) }
            let sold = PriceEstimate(low: piece.soldPrice, typical: piece.soldPrice, high: piece.soldPrice, currency: value.currency)
            return Stueckwert(spanne: sold, eigen: true, hinweis: T("mw.pieces.sold.for"))
        }
        let unclear = FurnitureCertainty.level(analysis.valueConfidence, photoCount: piece.photoCount) == "low"
        return Stueckwert(spanne: value, unklar: unclear,
                          hinweis: unclear ? T("row.unclear") : piece.decision == .open ? T("row.estimate") : piece.decision.title)
    }
}

/// Ein Fundstück oder Möbel, so weit es Start, Sammlung und Bezahlseite zum Zeigen brauchen.
struct Schaustueck: Identifiable {
    let id: UUID
    let titel: String
    let zeit: String
    let datum: Date
    let wert: Stueckwert
    let foto: StueckFoto
    var find: Find?
    var piece: Piece?

    init(_ find: Find) {
        id = find.id
        titel = find.title
        zeit = find.analysis?.period.label ?? ""
        datum = find.createdAt
        wert = .von(find)
        foto = StueckFoto(find: find)
        self.find = find
    }

    init(_ piece: Piece) {
        id = piece.id
        titel = piece.title
        zeit = piece.ownEra.isEmpty ? piece.effectiveAnalysis?.piece.era ?? "" : piece.ownEra
        datum = piece.createdAt
        wert = .von(piece)
        foto = StueckFoto(piece: piece)
        self.piece = piece
    }

    private init(_ beispiel: Beispielstueck) {
        id = beispiel.id
        titel = beispiel.titel
        zeit = beispiel.zeit
        datum = .distantPast
        wert = Stueckwert(spanne: beispiel.spanne, hinweis: T("sample.word"))
        foto = StueckFoto(beispiel: beispiel)
    }

    static func beispiel(_ name: Beispielstueck) -> Schaustueck { Schaustueck(name) }

    /// Die jüngsten Stücke aus Fundstücken und Möbeln, Stücke der Sammlung zuerst. Nur gemerkte Flohmarkt-Funde stehen erst dann da,
    /// wenn es sonst nichts gibt.
    static func juengste(_ finds: [Find], _ pieces: [Piece], _ count: Int) -> [Schaustueck] {
        let owned = finds.filter(\.inCollection).map { Schaustueck($0) } + pieces.map { Schaustueck($0) }
        let all = owned.isEmpty ? finds.map { Schaustueck($0) } : owned
        return Array(all.sorted { $0.datum > $1.datum }.prefix(count))
    }

    var vorlesen: String { [titel, zeit, wert.vorlesen].filter { !$0.isEmpty }.joined(separator: ", ") }

    /// Zeit und, wo der Betrag keine gewöhnliche Schätzung ist, was er ist („Gutachten“, „Wert unklar“).
    var nebenzeile: String {
        [zeit, wert.betrag && (wert.eigen || wert.unklar) ? wert.hinweis : ""].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Seite des Stücks.
    @ViewBuilder
    var seite: some View {
        if let find { FindDetailView(find: find) } else if let piece { PieceDetailView(piece: piece) }
    }
}

extension Stueckwert {
    var vorlesen: String {
        guard let ende = enden else { return [text, betrag ? hinweis : ""].filter { !$0.isEmpty }.joined(separator: ", ") }
        return T("inv.value.a11y", ende.low, ende.high) + (unklar ? ", " + hinweis : "")
    }
}

/// Die drei Beispielstücke (freie Fotos, Herkunft in Resources/DemoPhotos/LIZENZEN.md). Immer als Beispiel beschriftet, nie als eigene Funde.
enum Beispielstueck: String, CaseIterable {
    case uhr, stuhl, vase

    /// Feste Kennung, damit Listen beim Neuzeichnen nicht flackern.
    var id: UUID {
        let last: UInt8 = self == .uhr ? 1 : self == .stuhl ? 2 : 3
        return UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, last))
    }

    var titel: String {
        switch self {
        case .vase: return T("sample.1.k")
        case .stuhl: return T("sample.2.k")
        case .uhr: return T("sample.4.k")
        }
    }

    var zeit: String {
        switch self {
        case .vase: return T("sample.1.p")
        case .stuhl: return T("sample.2.p")
        case .uhr: return T("sample.4.p")
        }
    }

    var spanne: PriceEstimate {
        switch self {
        case .vase: return PriceEstimate(low: 150, typical: 250, high: 400, currency: "EUR")
        case .stuhl: return PriceEstimate(low: 60, typical: 90, high: 150, currency: "EUR")
        case .uhr: return PriceEstimate(low: 15, typical: 25, high: 40, currency: "EUR")
        }
    }

    /// Vorab freigestelltes Bild. `kasten` = Ausschnitt, den die Vase im ganzen Beispielfoto einnimmt (für die Schadstelle).
    @MainActor
    var frei: FreiesFoto? {
        if let found = Self.geladen[self] { return found }
        guard let data = ScreenshotSupport.demoData("frei-\(rawValue)", "png"), let image = UIImage(data: data)?.cgImage else { return nil }
        let kasten = self == .vase ? CGRect(x: 0.2573, y: 0.1406, width: 0.4885, height: 0.7813) : CGRect(x: 0, y: 0, width: 1, height: 1)
        let made = Freisteller.fertig(image, box: kasten)
        Self.geladen[self] = made
        return made
    }

    @MainActor private static var geladen: [Beispielstueck: FreiesFoto] = [:]
}

/// Gleichmäßige Skala ab 0 mit runden Teilen.
struct Preisskala: Equatable {
    let ende: Double

    /// Zahl der gleich großen Teile, damit an jedem Strich eine runde Zahl steht.
    var teile: Int {
        guard ende > 0 else { return 1 }
        let step = (ende / pow(10, floor(log10(ende)))).rounded()
        switch step {
        case 3, 6: return 3
        case 5: return 5
        default: return 4
        }
    }

    /// Ort eines Betrags zwischen 0 und 1.
    func ort(_ value: Double) -> CGFloat {
        guard ende > 0, value.isFinite else { return 0 }
        return CGFloat(min(max(value / ende, 0), 1))
    }

    /// Schmaler als das passt kein Stück mehr darauf: Dann steht es frei darüber.
    static let schmal: CGFloat = 96
    /// Mindestbreite eines Bretts, damit es sichtbar bleibt.
    static let kleinste: CGFloat = 16

    /// Linke Kante und Breite des Bretts in Punkten; bleibt immer in der Fläche.
    func brett(_ value: PriceEstimate, breite: CGFloat) -> (x: CGFloat, w: CGFloat) {
        let value = value.normalized
        let w = min(max((ort(value.high) - ort(value.low)) * breite, Self.kleinste), breite)
        return (min(ort(value.low) * breite, breite - w), w)
    }
}

/// Achse unter den Brettern: feine Linie, Striche nur an der Achse, Zahlen darunter.
struct SkalaAchse: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let skala: Preisskala
    let currency: String

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .bottomLeading) {
                    Rectangle().fill(Inv.schiene).frame(height: 1)
                    ForEach(0...skala.teile, id: \.self) { index in
                        Rectangle().fill(Inv.schiene).frame(width: 1.5, height: 7)
                            .offset(x: CGFloat(index) / CGFloat(skala.teile) * (geo.size.width - 1.5))
                    }
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .frame(height: 7)
            HStack(spacing: 0) {
                // Zwischenzahlen nur, wenn alle nebeneinander passen. Erste und letzte Zahl sitzen bündig an den Enden.
                let inner = typeSize.isAccessibilitySize || skala.ende >= 100_000 ? [] : Array(1..<skala.teile)
                ZStack {
                    HStack {
                        Text(Money.format(0, currency: currency))
                        Spacer(minLength: 0)
                        Text(inner.isEmpty ? Money.format(skala.ende, currency: currency) : skala.ende.whole)
                    }
                    GeometryReader { geo in
                        ForEach(inner, id: \.self) { index in
                            let value = skala.ende * Double(index) / Double(skala.teile)
                            Text(value.rounded() == value ? value.whole : value.oneDecimal)
                                .fixedSize()
                                .position(x: CGFloat(index) / CGFloat(skala.teile) * geo.size.width, y: geo.size.height / 2)
                        }
                    }
                }
            }
            .font(InvFont.text(13, relativeTo: .footnote)).monospacedDigit()
            .foregroundStyle(Inv.blue)
            .lineLimit(1)
        }
        .accessibilityHidden(true)
    }
}

/// Eine Möglichkeit im Vergleich: Zustand eines Fundstücks oder Weg bei einem Möbel.
struct Brettstufe: Identifiable, Equatable {
    let id: String
    let titel: String
    let wert: PriceEstimate
}

/// Vergleich auf einer Skala: Das Stück steht auf dem Brett seines Zustands, die anderen Zustände liegen blass darunter.
/// Antippen zeigt ihren Preis groß; das gewählte Brett wird blau.
struct Brettvergleich: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let foto: StueckFoto
    let stufen: [Brettstufe]
    /// Stufe, die das Foto zeigt.
    let eigene: String
    let skala: Preisskala
    @Binding var auswahl: String
    var unklar = false
    var waechst = false

    @State private var breite: CGFloat = 0

    /// Die Stufe vom Foto oben, darunter die übrigen, die teuerste zuerst.
    private var folge: [Brettstufe] {
        stufen.filter { $0.id == eigene } + stufen.filter { $0.id != eigene }.sorted { $0.wert.normalized.high > $1.wert.normalized.high }
    }

    private var currency: String { stufen.first?.wert.normalized.currency ?? "EUR" }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
                .background { GeometryReader { geo in Color.clear.onAppear { breite = geo.size.width }.onChange(of: geo.size.width) { _, new in breite = new } } }
            if breite > 0 {
                ForEach(folge) { stufe in
                    if stufe.id == eigene { eigeneZeile(stufe) } else { zeile(stufe) }
                }
                SkalaAchse(skala: skala, currency: currency).padding(.top, 14)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: auswahl)
    }

    private func art(_ stufe: Brettstufe) -> Preisbrett.Art { stufe.id == auswahl && !unklar ? .glas : .blass }

    @ViewBuilder
    private func eigeneZeile(_ stufe: Brettstufe) -> some View {
        let ort = skala.brett(stufe.wert, breite: breite)
        if ort.w < Preisskala.schmal {
            // Zu schmal für das Stück: Es steht frei darüber, sein Brett liegt als schmaler Streifen auf der Skala.
            VStack(spacing: 8) {
                StueckAufBrett(foto: foto, art: nil, hoehe: 150, breite: 180, tiefe: 0, kante: 0, waechst: waechst)
                zeile(stufe)
            }
        } else {
            let rechts = breite - ort.x - ort.w - 12, links = ort.x - 12
            let daneben = !typeSize.isAccessibilitySize && max(rechts, links) >= 100 && stufen.count > 1
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .bottomLeading) {
                    StueckAufBrett(foto: foto, art: art(stufe), hoehe: 184, breite: ort.w * 0.92, tiefe: 32, kante: 10, waechst: waechst)
                        .frame(width: ort.w)
                        .offset(x: ort.x)
                    if daneben {
                        // Auf der freieren Seite, auf Höhe des Bretts.
                        aufschrift(stufe, rechts >= links ? .leading : .trailing)
                            .frame(width: max(rechts, links), alignment: rechts >= links ? .leading : .trailing)
                            .offset(x: rechts >= links ? ort.x + ort.w + 12 : 0)
                    }
                }
                .frame(width: breite, alignment: .bottomLeading)
                if !daneben, stufen.count > 1 { aufschrift(stufe, .leading) }
            }
            .contentShape(Rectangle())
            .onTapGesture { waehle(stufe.id) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(vorlesen(stufe))
            .accessibilityAddTraits(auswahl == stufe.id ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { waehle(stufe.id) }
        }
    }

    private func aufschrift(_ stufe: Brettstufe, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 1) {
            Text(stufe.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
            Text(Money.span(stufe.wert)).font(InvFont.text(15, relativeTo: .subheadline)).monospacedDigit().foregroundStyle(Inv.ink)
            Text(T("vitrine.photo")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
        }
        .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
        .minimumScaleFactor(0.7)
    }

    /// Schmales Brett mit Wort und Spanne auf der freieren Seite; bei großer Schrift stehen die Wörter darüber.
    private func zeile(_ stufe: Brettstufe) -> some View {
        let ort = skala.brett(stufe.wert, breite: breite)
        let rechts = breite - ort.x - ort.w - 12, links = ort.x - 12
        let platz = max(rechts, links)
        let daneben = !typeSize.isAccessibilitySize && platz >= 150
        return Button { waehle(stufe.id) } label: {
            VStack(alignment: .leading, spacing: 4) {
                if !daneben { wort(stufe) }
                ZStack(alignment: .leading) {
                    Preisbrett(art: art(stufe), tiefe: 12, kante: 8)
                        .frame(width: ort.w)
                        .offset(x: ort.x)
                    if daneben {
                        wort(stufe)
                            .frame(width: platz, alignment: rechts >= links ? .leading : .trailing)
                            .offset(x: rechts >= links ? ort.x + ort.w + 12 : 0)
                    }
                }
                .frame(width: breite, alignment: .leading)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorlesen(stufe))
        .accessibilityAddTraits(auswahl == stufe.id ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { waehle(stufe.id) }
    }

    private func wort(_ stufe: Brettstufe) -> some View {
        let gewaehlt = stufe.id == auswahl
        return (Text(stufe.titel).fontWeight(.semibold).foregroundStyle(gewaehlt ? Inv.ink : Inv.stamp)
            + Text(verbatim: " ") + Text(Money.span(stufe.wert)).foregroundStyle(Inv.blue))
            .font(InvFont.text(15, relativeTo: .subheadline)).monospacedDigit()
            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
            .minimumScaleFactor(0.75)
            .multilineTextAlignment(.leading)
    }

    private func vorlesen(_ stufe: Brettstufe) -> String {
        [stufe.titel, Money.span(stufe.wert), stufe.id == eigene ? T("vitrine.photo") : ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    private func waehle(_ id: String) {
        guard id != auswahl else { return }
        Haptics.tick()
        auswahl = id
    }
}

/// Preis am Stand gegen den geschätzten Wert: schwarzes Schild auf einer Stange, daneben das Stück auf seinem Brett.
struct Standvergleich: View {
    let foto: StueckFoto
    let wert: PriceEstimate
    let verlangt: Double
    var unklar = false
    @State private var breite: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let hoehe: CGFloat = 204
    private var value: PriceEstimate { wert.normalized }
    private var skala: Preisskala { Preisskala(ende: Valuation.niceMax(max(value.high, verlangt * 1.1))) }
    private var schildbreite: CGFloat { typeSize.isAccessibilitySize ? 132 : 96 }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
                .background { GeometryReader { geo in Color.clear.onAppear { breite = geo.size.width }.onChange(of: geo.size.width) { _, new in breite = new } } }
            if breite > 0 {
                let ort = skala.brett(value, breite: breite)
                // Zu schmal oder stünde das Schild vor dem Stück: Es steht frei darüber.
                let schmal = ort.w < Preisskala.schmal
                    || abs(skala.ort(verlangt) * breite - ort.x - ort.w / 2) < (min(ort.w * 0.92, 140) + schildbreite) / 2
                if schmal { StueckAufBrett(foto: foto, art: nil, hoehe: 130, breite: 180, tiefe: 0, kante: 0).padding(.bottom, 10) }
                ZStack(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 8) {
                        if schmal {
                            Preisbrett(art: unklar ? .blass : .glas, tiefe: 14, kante: 9).frame(width: ort.w).offset(x: ort.x)
                        } else {
                            StueckAufBrett(foto: foto, art: unklar ? .blass : .glas, hoehe: Self.hoehe, breite: ort.w * 0.92, tiefe: 36, kante: 11)
                                .frame(width: ort.w).offset(x: ort.x)
                        }
                        enden(ort)
                    }
                    .padding(.bottom, 14)
                    schild(stange: schmal ? 92 : 120)
                }
                .frame(width: breite, alignment: .bottomLeading)
                .frame(minHeight: schmal ? 172 : nil, alignment: .bottomLeading)
                SkalaAchse(skala: skala, currency: value.currency)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("inv.ruler.a11y.asking", Money.span(value), Money.format(verlangt, currency: value.currency)))
    }

    /// Kleinster und größter Preis unter dem Brett; ist es zu schmal, steht die Spanne als ein Text darunter.
    @ViewBuilder
    private func enden(_ ort: (x: CGFloat, w: CGFloat)) -> some View {
        if ort.w >= 130, !typeSize.isAccessibilitySize {
            HStack {
                Text(Money.format(value.low, currency: value.currency))
                Spacer(minLength: 4)
                Text(Money.format(value.high, currency: value.currency))
            }
            .font(InvFont.wert(20, relativeTo: .title3)).foregroundStyle(Inv.ink).lineLimit(1).minimumScaleFactor(0.6)
            .frame(width: ort.w).offset(x: ort.x)
        } else {
            let rechts = ort.x + ort.w / 2 > breite / 2
            Text(Money.span(value)).font(InvFont.wert(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: rechts ? ort.x + ort.w : breite - ort.x, alignment: rechts ? .trailing : .leading)
                .offset(x: rechts ? 0 : ort.x)
        }
    }

    /// Die Stange steht genau am verlangten Preis, das Schild rückt höchstens bis zum Rand.
    private func schild(stange: CGFloat) -> some View {
        let x = skala.ort(verlangt) * breite
        let links = min(max(x - schildbreite / 2, 0), breite - schildbreite)
        return ZStack(alignment: .bottomLeading) {
            Capsule().fill(Inv.ink).frame(width: 3, height: stange + 8)
                .overlay { Capsule().stroke(Inv.paper, lineWidth: 1.5).padding(-1.5) }
                .offset(x: min(max(x - 1.5, 0), breite - 3), y: 6)
            VStack(spacing: 4) {
                Text(T("flea.sign")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(Money.format(verlangt, currency: value.currency))
                    .font(InvFont.wert(28, relativeTo: .title)).foregroundStyle(Inv.paper)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .padding(.horizontal, 8)
                    .frame(width: schildbreite, height: 54)
                    .background(Inv.ink, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .frame(width: schildbreite)
            .offset(x: links, y: -stange)
        }
        .frame(width: breite, alignment: .bottomLeading)
    }
}
