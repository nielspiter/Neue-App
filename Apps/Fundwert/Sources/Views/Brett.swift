import SwiftUI
import PhotoCore

// Das Preisbrett (26.12.2026): Das weiße Brett ist das Regal und zugleich die Preisskala ab 0. Der blaue Teil, oben Glas und vorn die satte
// Kante, reicht vom kleinsten bis zum größten Schätzpreis; beide Preise stehen an seinen Enden, 0 und das Ende der Skala immer dabei.
// Blau steht nur für eine Preisspanne, nie als Schmuck. Bretter, die zusammen gezeigt werden, haben dieselbe Skala.
// Das Stück steht auf seinem blauen Teil und ist schmaler als er, damit links und rechts Blau zu sehen bleibt; wechselt der Zustand, wandern
// beide zusammen.

/// Farbiger Teil eines Bretts, Anteile der Brettlänge von 0 bis 1.
struct Preisteil: Equatable {
    enum Art {
        /// Geschätzte Spanne: blaues Glas.
        case glas
        /// Unklarer Wert: nur der Umriss.
        case blass
        /// Ein Betrag, der nicht geschätzt ist (Gutachten, selbst nachgesehen): schwarz.
        case sockel
    }

    var von: CGFloat
    var bis: CGFloat
    var art: Art = .glas

    var mitte: CGFloat { (von + bis) / 2 }

    /// Anfang und Ende in Punkten, mindestens `Preisskala.kleinste` breit und nie über das Brett hinaus.
    static func kanten(von: CGFloat, bis: CGFloat, breite: CGFloat) -> (links: CGFloat, rechts: CGFloat) {
        let w = min(max((bis - von) * breite, Preisskala.kleinste), breite)
        let links = min(max((von + bis) / 2 * breite - w / 2, 0), breite - w)
        return (links, links + w)
    }
}

/// Weißes Brett von schräg oben gesehen, darin der farbige Preisteil.
struct Preisbrett: View {
    var teil: Preisteil?
    var tiefe: CGFloat = 26
    var kante: CGFloat = 10

    var body: some View {
        VStack(spacing: 0) {
            oben.frame(height: tiefe)
            vorn.frame(height: kante)
        }
        .background(alignment: .bottom) {
            Capsule().fill(Inv.brettSchatten).frame(height: 8).padding(.horizontal, 6).offset(y: 7).blur(radius: 5)
        }
        .accessibilityHidden(true)
    }

    private var oben: some View {
        BrettOben(von: 0, bis: 1)
            .fill(LinearGradient(colors: [Inv.brettHinten, Inv.brettMitte], startPoint: .top, endPoint: .bottom))
            .overlay {
                if let teil {
                    let form = BrettOben(von: teil.von, bis: teil.bis)
                    switch teil.art {
                    case .glas: form.fill(LinearGradient(colors: [Inv.glasHinten, Inv.glasVorn], startPoint: .top, endPoint: .bottom))
                    case .blass: form.fill(Inv.stamp.opacity(0.10)).overlay { form.stroke(Inv.stamp.opacity(0.45), lineWidth: 1) }
                    case .sockel: form.fill(Inv.ink.opacity(0.8))
                    }
                }
            }
    }

    private var vorn: some View {
        BrettVorn(von: 0, bis: 1)
            .fill(LinearGradient(colors: [Inv.brettKante, Inv.brettUnten], startPoint: .top, endPoint: .bottom))
            .overlay {
                if let teil {
                    let form = BrettVorn(von: teil.von, bis: teil.bis)
                    switch teil.art {
                    case .glas: form.fill(LinearGradient(stops: Self.stufen, startPoint: .top, endPoint: .bottom))
                    case .blass: form.fill(Inv.stamp.opacity(0.18)).overlay { form.stroke(Inv.stamp.opacity(0.6), lineWidth: 1) }
                    case .sockel: form.fill(Inv.ink)
                    }
                }
            }
            .overlay(alignment: .top) { Rectangle().fill(Inv.brettLicht).frame(height: 1) }
    }

    /// Blaue Vorderkante: oben ein heller Streifen, dann satt, unten dunkler.
    private static let stufen: [Gradient.Stop] = [
        Gradient.Stop(color: Inv.kanteOben, location: 0), Gradient.Stop(color: Inv.stamp, location: 0.25),
        Gradient.Stop(color: Inv.kanteUnten, location: 1)
    ]
}

/// Oberseite des Bretts zwischen zwei Anteilen seiner Länge: hinten schmaler als vorn.
struct BrettOben: Shape {
    /// Einzug je Seite als Anteil der Tiefe.
    static let einzug: CGFloat = 0.42
    var von: CGFloat
    var bis: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(von, bis) }
        set { von = newValue.first; bis = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        guard rect.width > 0 else { return Path() }
        let inset = min(rect.height * Self.einzug, rect.width / 3)
        let ort = Preisteil.kanten(von: von, bis: bis, breite: rect.width)
        // Hinten liegt derselbe Preis näher zur Mitte.
        let hinten = { (x: CGFloat) in rect.minX + inset + x * (rect.width - 2 * inset) / rect.width }
        var path = Path()
        path.move(to: CGPoint(x: hinten(ort.links), y: rect.minY))
        path.addLine(to: CGPoint(x: hinten(ort.rechts), y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + ort.rechts, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + ort.links, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Vorderkante des Bretts zwischen zwei Anteilen seiner Länge.
struct BrettVorn: Shape {
    var von: CGFloat
    var bis: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(von, bis) }
        set { von = newValue.first; bis = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        guard rect.width > 0 else { return Path() }
        let ort = Preisteil.kanten(von: von, bis: bis, breite: rect.width)
        return Path(CGRect(x: rect.minX + ort.links, y: rect.minY, width: ort.rechts - ort.links, height: rect.height))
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

    var art: Preisteil.Art? {
        guard spanne != nil else { return nil }
        return eigen ? .sockel : unklar ? .blass : .glas
    }

    /// Beträge für die beiden Enden; `nil`, wenn nur ein Betrag oder keiner da ist.
    var enden: (low: String, high: String)? {
        guard let value = spanne?.normalized, !eigen, value.low < value.high else { return nil }
        return (Geld.format(value.low, currency: value.currency), Geld.format(value.high, currency: value.currency))
    }

    var betrag: Bool { spanne != nil }

    /// Der farbige Teil auf einer Skala; `nil` ohne Betrag oder bei anderer Währung.
    func teil(_ skala: Preisskala) -> Preisteil? {
        guard let spanne, let art else { return nil }
        return skala.teil(spanne, art: art)
    }

    var text: String { spanne.map(Money.span) ?? hinweis }

    /// Werte aller Stücke, die dem Besitzer gehören, für die gemeinsame Skala.
    static func sammlung(_ finds: [Find], _ pieces: [Piece]) -> [Stueckwert] {
        finds.filter(\.inCollection).map { Stueckwert.von($0) } + pieces.map { Stueckwert.von($0) }
    }

    static func von(_ find: Find) -> Stueckwert {
        let row = Valuation.rowValue(find)
        guard let analysis = find.analysis else { return Stueckwert(hinweis: row.note) }
        let currency = analysis.value.normalized.currency
        let own = find.beispiel ? 0 : Valuation.ownValue(find)
        if own > 0 {
            return Stueckwert(spanne: PriceEstimate(low: own, typical: own, high: own, currency: currency), eigen: true, hinweis: row.note)
        }
        guard !row.amount.isEmpty else { return Stueckwert(unklar: true, hinweis: row.note) }
        return Stueckwert(spanne: analysis.value.normalized, unklar: row.unclear, hinweis: row.note)
    }

    static func von(_ piece: Piece) -> Stueckwert {
        guard let analysis = piece.effectiveAnalysis else { return Stueckwert(hinweis: T("row.unclear")) }
        if piece.beispiel { return Stueckwert(unklar: true, hinweis: T("row.example")) }
        let value = analysis.value.asIs.normalized
        if piece.decision == .sold {
            // Ohne eingetragenen Verkaufspreis steht nur „verkauft“ da, nie „0 €“.
            guard piece.soldPrice > 0 else { return Stueckwert(hinweis: T("mw.pieces.sold.for")) }
            let sold = PriceEstimate(low: piece.soldPrice, typical: piece.soldPrice, high: piece.soldPrice, currency: value.currency)
            return Stueckwert(spanne: sold, eigen: true, hinweis: T("mw.pieces.sold.for"))
        }
        if piece.checkedValue > 0, let own = Selling.wert(piece) { return Stueckwert(spanne: own, eigen: true, hinweis: T("row.checked")) }
        let unclear = Selling.isUnclear(piece)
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
    /// Größe im Vergleich mit anderen Stücken: Eine Taschenuhr steht kleiner da als ein Stuhl.
    let mass: CGFloat
    var find: Find?
    var piece: Piece?

    init(_ find: Find) {
        id = find.id
        titel = find.title
        zeit = find.analysis?.period.label ?? ""
        datum = find.createdAt
        wert = .von(find)
        foto = StueckFoto(find: find)
        mass = Self.mass(find.analysis?.object.category ?? "other")
        self.find = find
    }

    init(_ piece: Piece) {
        id = piece.id
        titel = piece.title
        zeit = piece.ownEra.isEmpty ? piece.effectiveAnalysis?.piece.era ?? "" : piece.ownEra
        datum = piece.createdAt
        wert = .von(piece)
        foto = StueckFoto(piece: piece)
        mass = 1
        self.piece = piece
    }

    private init(_ beispiel: Beispielstueck) {
        id = beispiel.id
        titel = beispiel.titel
        zeit = beispiel.zeit
        datum = .distantPast
        wert = Stueckwert(spanne: beispiel.spanne, hinweis: T("sample.word"))
        foto = StueckFoto(beispiel: beispiel)
        mass = Self.mass(beispiel.art)
    }

    /// Grobe Größe je Art; genaue Maße kennt die App nicht.
    static func mass(_ category: String) -> CGFloat {
        switch category {
        case "jewelry": return 0.5
        case "clock_watch", "toy": return 0.62
        case "book_paper", "silver_metal": return 0.75
        case "other", "glass": return 0.88
        default: return 1
        }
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

    /// Zeit und, wo der Betrag keine gewöhnliche Schätzung ist, was er ist („Gutachten“, „Wert unklar“); bei Möbeln auch, was mit ihnen geschieht.
    var nebenzeile: String {
        let entschieden = piece.map { $0.decision != .open } ?? false
        let sagen = wert.betrag && (wert.eigen || wert.unklar || entschieden)
        return [zeit, sagen ? wert.hinweis : ""].filter { !$0.isEmpty }.joined(separator: " · ")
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

/// Die Beispielstücke (Beispielbilder, Herkunft in Resources/DemoPhotos/LIZENZEN.md). Immer als Beispiel beschriftet, nie als eigene Funde.
enum Beispielstueck: String, CaseIterable {
    case uhr, stuhl, vase, lampe, auto, kamera, krug

    /// Feste Kennung, damit Listen beim Neuzeichnen nicht flackern.
    var id: UUID {
        let last = UInt8((Self.allCases.firstIndex(of: self) ?? 0) + 1)
        return UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, last))
    }

    /// Stamm der Texte: ganzer Name, `.k` kurzer Name, `.p` Zeit.
    private var text: String {
        switch self {
        case .vase: return "sample.1"
        case .stuhl: return "sample.2"
        case .lampe: return "sample.3"
        case .uhr: return "sample.4"
        case .auto: return "sample.5"
        case .kamera: return "sample.6"
        case .krug: return "sample.7"
        }
    }

    var name: String { T(text) }
    var titel: String { T(text + ".k") }
    var zeit: String { T(text + ".p") }

    /// Art wie in `ObjectFacts.categories`.
    var art: String {
        switch self {
        case .vase, .krug: return "porcelain_ceramics"
        case .stuhl: return "furniture"
        case .uhr: return "clock_watch"
        case .auto: return "toy"
        case .lampe, .kamera: return "other"
        }
    }

    var jahre: (von: Int, bis: Int) {
        switch self {
        case .vase: return (1950, 1970)
        case .stuhl: return (1900, 1930)
        case .lampe: return (1955, 1965)
        case .uhr: return (1900, 1920)
        case .auto: return (1950, 1959)
        case .kamera: return (1960, 1969)
        case .krug: return (1890, 1910)
        }
    }

    /// Beispielpreise, keine echten Verkaufsdaten.
    var spanne: PriceEstimate {
        switch self {
        case .vase: return Self.euro(150, 250, 400)
        case .stuhl: return Self.euro(60, 90, 150)
        case .uhr: return Self.euro(60, 90, 140)
        case .lampe: return Self.euro(40, 70, 110)
        case .auto: return Self.euro(40, 70, 120)
        case .kamera: return Self.euro(50, 80, 120)
        case .krug: return Self.euro(80, 130, 200)
        }
    }

    private static func euro(_ low: Double, _ typical: Double, _ high: Double) -> PriceEstimate {
        PriceEstimate(low: low, typical: typical, high: high, currency: "EUR")
    }

    /// Breite durch Höhe des ganzen Beispielfotos (`demo-<name>.jpg`), bei jedem Stück anders.
    var verhaeltnis: CGFloat {
        switch self {
        case .stuhl: return 800.0 / 1200
        case .lampe: return 1000.0 / 1200
        case .krug: return 1100.0 / 1200
        case .vase: return 1
        case .auto: return 1.2
        case .kamera: return 1200.0 / 900
        case .uhr: return 1.5
        }
    }

    /// Das Beispiel zu einem Beispielfoto. Nur für Bildschirmfotos: Der Simulator kann nicht freistellen.
    static func zu(verhaeltnis: CGFloat) -> Beispielstueck {
        allCases.min { abs($0.verhaeltnis - verhaeltnis) < abs($1.verhaeltnis - verhaeltnis) } ?? .vase
    }

    /// Vorab freigestelltes Bild. `kasten` = Ausschnitt, den die Vase im ganzen Beispielfoto einnimmt (für die Schadstellen).
    @MainActor
    var frei: FreiesFoto? {
        if let found = Self.geladen[self] { return found }
        guard let data = ScreenshotSupport.demoData("frei-\(rawValue)", "png"), let image = UIImage(data: data)?.cgImage else { return nil }
        let kasten = self == .vase ? CGRect(x: 0.2725, y: 0.155, width: 0.4542, height: 0.75) : CGRect(x: 0, y: 0, width: 1, height: 1)
        var made = Freisteller.fertig(image, box: kasten)
        // Von vorn liegen die hinteren Stuhlbeine dicht neben den vorderen, im Umriss sind sie keine eigenen Füße: am Bild gemessen.
        if self == .stuhl {
            made.fuesse = [Fuss(x: 0.082, y: 1, breite: 0.066), Fuss(x: 0.162, y: 0.862, breite: 0.05),
                           Fuss(x: 0.833, y: 0.862, breite: 0.05), Fuss(x: 0.922, y: 1, breite: 0.066)]
        }
        Self.geladen[self] = made
        return made
    }

    @MainActor private static var geladen: [Beispielstueck: FreiesFoto] = [:]
}

/// Gleichmäßige Skala ab 0 mit runden Teilen.
struct Preisskala: Equatable {
    let ende: Double
    /// Währung der Skala; Beträge in anderer Währung bekommen keinen Preisteil. Leer = nicht geprüft.
    var currency = ""

    /// Eine Skala für alle gezeigten Stücke, damit ihre Bretter vergleichbar sind; `nil`, wenn keines einen Betrag hat.
    /// `sammlung` = alle Stücke des Besitzers: Mit ihnen steht dasselbe Stück auf Start und in der Sammlung auf derselben Skala.
    static func gemeinsam(_ werte: [Stueckwert], sammlung: [Stueckwert] = []) -> Preisskala? {
        let gezeigt = werte.compactMap { $0.spanne?.normalized }.filter { $0.high > 0 }
        guard let currency = gezeigt.first?.currency else { return nil }
        let alle = gezeigt + sammlung.compactMap { $0.spanne?.normalized }
        let top = alle.filter { $0.currency == currency }.map(\.high).max() ?? 0
        return Preisskala(ende: Valuation.niceMax(top), currency: currency)
    }

    /// Skala für ein einzelnes Stück, mit etwas Platz über dem größten Preis.
    static func einzeln(_ wert: PriceEstimate) -> Preisskala {
        let value = wert.normalized
        return Preisskala(ende: Valuation.niceMax(value.high * 1.25), currency: value.currency)
    }

    /// Der farbige Teil des Bretts für eine Spanne.
    func teil(_ wert: PriceEstimate, art: Preisteil.Art = .glas) -> Preisteil? {
        let value = wert.normalized
        guard value.high > 0, currency.isEmpty || value.currency == currency else { return nil }
        return Preisteil(von: ort(value.low), bis: ort(value.high), art: art)
    }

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

    /// Mindestbreite des Preisteils, damit er sichtbar bleibt.
    static let kleinste: CGFloat = 16
}

/// Beträge unter der Vorderkante: bei einem einzelnen Brett der kleinste und der größte Preis an den Enden des farbigen Teils, dazu immer 0 und
/// das Ende der Skala, bei wenig Platz in einer zweiten Zeile. Jeder Betrag trägt sein Währungszeichen. Passen die beiden Preise nicht mittig unter ihre Enden (schmale Spanne, Spanne am Rand),
/// stehen nur die runden Beträge der Skala da; der Preis steht ohnehin groß darüber. Ebenso unter mehreren Brettern mit einer Skala.
struct SkalaAchse: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let skala: Preisskala
    /// Spanne des Bretts direkt darüber; `nil` = die Skala gilt für mehrere Bretter.
    var wert: PriceEstimate?
    var unklar = false

    private var currency: String { skala.currency.isEmpty ? "EUR" : skala.currency }

    /// Zwischenzahlen nur, wenn alle nebeneinander passen.
    private var innen: [Int] {
        if typeSize.isAccessibilitySize || skala.ende >= 100_000 { return [] }
        return Array(1..<skala.teile)
    }

    var body: some View {
        if let value = wert?.normalized, let teil = skala.teil(value) {
            enden(value, teil)
        } else {
            runde
        }
    }

    private func enden(_ value: PriceEstimate, _ teil: Preisteil) -> some View {
        Kantenpreise(von: teil.von, bis: teil.bis, nullSteht: value.low <= 0, endeSteht: value.high >= skala.ende) {
            Text(Geld.format(0, currency: currency)).foregroundStyle(Inv.blue)
            Text(Geld.format(skala.ende, currency: currency)).foregroundStyle(Inv.blue)
            runde
            preis(value.low)
            if value.low < value.high { preis(value.high) }
        }
        .font(InvFont.text(15, relativeTo: .subheadline)).monospacedDigit()
        .lineLimit(1).minimumScaleFactor(0.5)
        .accessibilityHidden(true)
    }

    private func preis(_ value: Double) -> some View {
        Text(Geld.format(value, currency: currency)).fontWeight(.bold).foregroundStyle(unklar ? Inv.blue : Inv.ink)
    }

    private var runde: some View {
        // Erste und letzte Zahl sitzen bündig an den Enden.
        // Die Zwischenzahlen liegen darüber: Ein GeometryReader daneben würde in einer Fußleiste die ganze Höhe nehmen.
        HStack {
            Text(Geld.format(0, currency: currency))
            Spacer(minLength: 0)
            Text(innen.isEmpty ? Geld.format(skala.ende, currency: currency) : skala.ende.whole)
        }
        .overlay {
            GeometryReader { geo in
                ForEach(innen, id: \.self) { index in
                    let value = skala.ende * Double(index) / Double(skala.teile)
                    Text(value.rounded() == value ? value.whole : value.oneDecimal)
                        .fixedSize()
                        .position(x: CGFloat(index) / CGFloat(skala.teile) * geo.size.width, y: geo.size.height / 2)
                }
            }
        }
        .font(InvFont.text(13, relativeTo: .footnote)).monospacedDigit()
        .foregroundStyle(Inv.blue)
        .lineLimit(1).minimumScaleFactor(0.5)
        .accessibilityHidden(true)
    }
}

/// Setzt die Preise mittig unter die Enden des farbigen Teils, wenn möglich in einer Zeile mit 0 und dem Ende der Skala.
/// Ist es eng, rücken die Preise zusammen und 0 und das Ende in eine zweite Zeile; lassen sich die Preise gar nicht mittig setzen, steht nur
/// die runde Skala da. Reihenfolge der Teile: 0, Ende der Skala, runde Skala, dann die Preise (einer oder zwei).
struct Kantenpreise: Layout {
    var von: CGFloat
    var bis: CGFloat
    /// Der kleinste Preis ist schon 0, der größte schon das Ende der Skala: Derselbe Betrag steht nicht doppelt da.
    var nullSteht = false
    var endeSteht = false

    /// Mindestabstand zwischen zwei Beträgen.
    static let luft: CGFloat = 12
    /// Mindestabstand auf einer schmalen Spanne.
    static let eng: CGFloat = 5
    /// Abstand zwischen den beiden Zeilen.
    static let zeilenluft: CGFloat = 2
    /// So weit darf ein Preis neben der Mitte seines Endes stehen, ohne dass man es sieht.
    static let spiel: CGFloat = 4
    /// Dasselbe auf einer schmalen Spanne, wo zwei Preise dicht nebeneinander stehen.
    static let engesSpiel: CGFloat = 6
    /// Zahl der Teile vor den Preisen.
    private static let vorne = 3

    /// Welche Beträge gezeigt werden.
    enum Fassung: Equatable {
        case einzeilig, zweizeilig, rund
    }

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(von, bis) }
        set { von = newValue.first; bis = newValue.second }
    }

    /// Linke Kanten der beiden Beträge mit den Breiten `klein` und `gross`: nie übereinander, nie über den Rand hinaus.
    static func orte(von: CGFloat, bis: CGFloat, breite: CGFloat, klein: CGFloat, gross: CGFloat,
                     luft: CGFloat = Kantenpreise.luft) -> (klein: CGFloat, gross: CGFloat) {
        let kanten = Preisteil.kanten(von: von, bis: bis, breite: breite)
        var links = kanten.links - klein / 2
        var rechts = kanten.rechts - gross / 2
        let fehlt = links + klein + luft - rechts
        if fehlt > 0 {
            links -= fehlt / 2
            rechts += fehlt / 2
        }
        links = max(links, 0)
        rechts = max(rechts, links + klein + luft)
        rechts = min(rechts, breite - gross)
        links = max(min(links, rechts - luft - klein), 0)
        return (links, rechts)
    }

    /// Stehen beide Preise mittig unter ihren Enden? 0 und das Ende der Skala stehen dagegen bündig am Rand.
    static func mittig(von: CGFloat, bis: CGFloat, breite: CGFloat, klein: CGFloat, gross: CGFloat,
                       nullSteht: Bool = false, endeSteht: Bool = false, luft: CGFloat = Kantenpreise.luft,
                       spiel: CGFloat = Kantenpreise.spiel) -> Bool {
        let kanten = Preisteil.kanten(von: von, bis: bis, breite: breite)
        let ort = orte(von: von, bis: bis, breite: breite, klein: klein, gross: gross, luft: luft)
        let links: CGFloat = nullSteht ? 0 : kanten.links - klein / 2
        let rechts: CGFloat = endeSteht ? breite - gross : kanten.rechts - gross / 2
        return abs(ort.klein - links) <= spiel && abs(ort.gross - rechts) <= spiel
    }

    /// Haben 0 (Breite `null`) und das Ende der Skala (Breite `letzte`) neben den Preisen Platz? Breite 0 = der Betrag steht schon da.
    static func passt(start: CGFloat, ende: CGFloat, breite: CGFloat, null: CGFloat, letzte: CGFloat,
                      luft: CGFloat = Kantenpreise.luft) -> Bool {
        let links = null <= 0 || null + luft <= start
        let rechts = letzte <= 0 || ende + luft <= breite - letzte
        return links && rechts
    }

    /// Wo die Preise stehen: linke Kanten, Anfang und Ende des belegten Stücks der Zeile, und ob sie mittig unter ihren Enden stehen.
    struct Preiszeile: Equatable {
        var orte: [CGFloat]
        var start: CGFloat
        var ende: CGFloat
        var mittig: Bool
    }

    /// `preise` = Breiten des einen oder der beiden Preise.
    func preiszeile(_ preise: [CGFloat], _ breite: CGFloat, luft: CGFloat, spiel: CGFloat = Kantenpreise.spiel) -> Preiszeile {
        let klein = preise.first ?? 0
        if preise.count > 1 {
            let gross = preise[1]
            let ort = Self.orte(von: von, bis: bis, breite: breite, klein: klein, gross: gross, luft: luft)
            let mittig = Self.mittig(von: von, bis: bis, breite: breite, klein: klein, gross: gross,
                                     nullSteht: nullSteht, endeSteht: endeSteht, luft: luft, spiel: spiel)
            return Preiszeile(orte: [ort.klein, ort.gross], start: ort.klein, ende: ort.gross + gross, mittig: mittig)
        }
        let kanten = Preisteil.kanten(von: von, bis: bis, breite: breite)
        let mitte = (kanten.links + kanten.rechts) / 2
        let start = max(min(mitte - klein / 2, breite - klein), 0)
        return Preiszeile(orte: [start], start: start, ende: start + klein, mittig: true)
    }

    /// Die beste Fassung zu den Breiten aller Teile, und wo ihre Preise stehen.
    func waehle(_ breiten: [CGFloat], _ breite: CGFloat) -> (fassung: Fassung, zeile: Preiszeile) {
        let preise = Array(breiten[Self.vorne...])
        let null: CGFloat = nullSteht ? 0 : breiten[0]
        let letzte: CGFloat = endeSteht ? 0 : breiten[1]
        let zeile = preiszeile(preise, breite, luft: Self.luft)
        if zeile.mittig, Self.passt(start: zeile.start, ende: zeile.ende, breite: breite, null: null, letzte: letzte) {
            return (.einzeilig, zeile)
        }
        if zeile.mittig { return (.zweizeilig, zeile) }
        let enge = preiszeile(preise, breite, luft: Self.eng, spiel: Self.engesSpiel)
        guard enge.mittig else { return (.rund, zeile) }
        let passt = Self.passt(start: enge.start, ende: enge.ende, breite: breite, null: null, letzte: letzte, luft: Self.eng)
        return (passt ? .einzeilig : .zweizeilig, enge)
    }

    /// Die runde Skala nimmt die ganze Breite, jeder Betrag höchstens die halbe.
    private func messen(_ subviews: Subviews, _ breite: CGFloat) -> [CGSize] {
        subviews.indices.map { index in subviews[index].sizeThatFits(vorschlag(index, breite)) }
    }

    private func vorschlag(_ index: Int, _ breite: CGFloat) -> ProposedViewSize {
        let platz: CGFloat = index == 2 ? breite : max((breite - Self.luft) / 2, 0)
        return ProposedViewSize(width: platz, height: nil)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 0)).width
        guard subviews.count > Self.vorne else { return CGSize(width: breite, height: 0) }
        let masse: [CGSize] = messen(subviews, breite)
        let oben: CGFloat = masse.dropFirst(Self.vorne).map(\.height).max() ?? 0
        let unten: CGFloat = max(masse[0].height, masse[1].height)
        guard breite.isFinite else { return CGSize(width: breite, height: max(oben, unten)) }
        let hoehe: CGFloat
        switch waehle(masse.map(\.width), breite).fassung {
        case .einzeilig: hoehe = max(oben, unten)
        case .zweizeilig: hoehe = oben + Self.zeilenluft + unten
        case .rund: hoehe = masse[2].height
        }
        return CGSize(width: breite, height: hoehe)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count > Self.vorne else { return }
        let breite = bounds.width
        let masse: [CGSize] = messen(subviews, breite)
        let gewaehlt = waehle(masse.map(\.width), breite)
        let zeile = gewaehlt.zeile
        // Was gerade nicht gebraucht wird, liegt weit außerhalb des Bildschirms.
        let weg: CGFloat = -10_000
        var orte = [CGPoint](repeating: CGPoint(x: weg, y: 0), count: subviews.count)
        if gewaehlt.fassung == .rund {
            orte[2] = .zero
        } else {
            for (index, ort) in zeile.orte.enumerated() { orte[Self.vorne + index] = CGPoint(x: ort, y: 0) }
            let oben: CGFloat = masse.dropFirst(Self.vorne).map(\.height).max() ?? 0
            let y: CGFloat = gewaehlt.fassung == .zweizeilig ? oben + Self.zeilenluft : 0
            if !nullSteht { orte[0] = CGPoint(x: 0, y: y) }
            if !endeSteht { orte[1] = CGPoint(x: breite - masse[1].width, y: y) }
        }
        for index in subviews.indices {
            let ort = CGPoint(x: bounds.minX + orte[index].x, y: bounds.minY + orte[index].y)
            subviews[index].place(at: ort, anchor: .topLeading, proposal: vorschlag(index, breite))
        }
    }
}

/// Eine Möglichkeit im Vergleich: Zustand eines Fundstücks oder Weg bei einem Möbel.
struct Brettstufe: Identifiable, Equatable {
    let id: String
    let titel: String
    let wert: PriceEstimate
}

/// Vergleich auf einem einzigen Brett: Beim Umschalten wandert der blaue Preisteil und das Stück mit ihm; auf einer schmalen Spanne steht es kleiner.
/// Darunter die Auswahl von schlecht nach gut mit Name und Spanne.
struct Brettvergleich: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let foto: StueckFoto
    /// In der Reihenfolge, in der sie nebeneinander stehen.
    let stufen: [Brettstufe]
    /// Stufe, die das Foto zeigt; so beschriftet in der Auswahl.
    let eigene: String
    let skala: Preisskala
    @Binding var auswahl: String
    var unklar = false
    var waechst = false
    /// Neue Gestaltung: Das Stück steht größer da, nur sein Fuß muss auf den blauen Teil passen.
    var grossesStueck = false

    /// Höhe des Stücks: So passen auf üblichen iPhones auch die Zeilen „Nachbau“ und „So verkaufen“ ins erste Bild; auf kleinen steht es niedriger.
    static func hoehe(gross: Bool, bildschirm: CGFloat) -> CGFloat { gross ? 160 : bildschirm < 750 ? 120 : 176 }

    /// Dasselbe in der neuen Gestaltung: nie kleiner als bisher, auf hohen Bildschirmen deutlich größer.
    static func grosseHoehe(bildschirm: CGFloat) -> CGFloat {
        let bisher: CGFloat = hoehe(gross: false, bildschirm: bildschirm)
        return max(bisher, min(bildschirm - 692, 230))
    }

    private var gross: Bool { typeSize.isAccessibilitySize }
    private var stueckhoehe: CGFloat {
        grossesStueck && !gross ? Self.grosseHoehe(bildschirm: Bildschirm.hoehe) : Self.hoehe(gross: gross, bildschirm: Bildschirm.hoehe)
    }

    private func teil(_ id: String) -> Preisteil? {
        stufen.first { $0.id == id }.flatMap { skala.teil($0.wert, art: unklar ? .blass : .glas) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StueckAufBrett(foto: foto, teil: teil(auswahl), hoehe: stueckhoehe, tiefe: 28, kante: 11, waechst: waechst,
                           nachFuss: grossesStueck)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: auswahl)
            achse.padding(.top, 8)
            if stufen.count > 1 { Stufenwahl(stufen: stufen, eigene: eigene, auswahl: $auswahl, alsTasten: grossesStueck).padding(.top, 8) }
        }
    }

    /// So hoch wie die höchste Achse aller Stufen: Beim Umschalten bleibt die Auswahl darunter stehen.
    private var achse: some View {
        ZStack(alignment: .top) {
            ForEach(stufen) { SkalaAchse(skala: skala, wert: $0.wert, unklar: unklar).hidden() }
            SkalaAchse(skala: skala, wert: stufen.first { $0.id == auswahl }?.wert, unklar: unklar)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: auswahl)
        }
    }
}

/// Auswahl unter dem Vergleich von schlecht nach gut mit Name und Spanne, je Stufe ein Knopf.
struct Stufenwahl: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let stufen: [Brettstufe]
    let eigene: String
    @Binding var auswahl: String
    /// Neue Gestaltung: jede Stufe als Taste, die gewählte gefüllt, die anderen mit Rand. Sonst nur eine Linie darüber.
    var alsTasten = false

    private var tasten: Bool { alsTasten && !gross }
    private var gross: Bool { typeSize.isAccessibilitySize }

    @ViewBuilder
    var body: some View {
        if gross {
            VStack(spacing: 0) { ForEach(stufen) { knopf($0) } }
        } else if tasten {
            // Alle Tasten gleich hoch.
            HStack(alignment: .top, spacing: 6) { ForEach(stufen) { knopf($0) } }
                .fixedSize(horizontal: false, vertical: true)
        } else {
            HStack(alignment: .top, spacing: 10) { ForEach(stufen) { knopf($0) } }
        }
    }

    private func knopf(_ stufe: Brettstufe) -> some View {
        let gewaehlt = stufe.id == auswahl
        return Button { waehle(stufe.id) } label: {
            HStack(alignment: .top, spacing: 14) {
                if gross { Haken(an: gewaehlt).padding(.top, 6) }
                aufschrift(stufe, gewaehlt)
            }
            .padding(.vertical, gross ? 10 : 8)
            .padding(.horizontal, tasten ? 6 : 0)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: tasten ? .infinity : nil, alignment: .topLeading)
            .background { if tasten { tastenform(gewaehlt) } }
            .overlay(alignment: .top) {
                if !tasten { Rectangle().fill(gewaehlt && !gross ? Inv.ink : Inv.line).frame(height: gewaehlt && !gross ? 3 : 1) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorlesen(stufe))
        .accessibilityAddTraits(gewaehlt ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { waehle(stufe.id) }
    }

    private func tastenform(_ gewaehlt: Bool) -> some View {
        let form = RoundedRectangle(cornerRadius: 10, style: .continuous)
        return form.fill(gewaehlt ? Inv.tint : Inv.paper)
            .overlay { form.strokeBorder(gewaehlt ? Inv.ink : Inv.offen.opacity(0.6), lineWidth: gewaehlt ? 1.5 : 1) }
    }

    private func name(_ stufe: Brettstufe, _ gewaehlt: Bool, groesse: CGFloat = 15) -> Text {
        Text(stufe.titel).font(InvFont.text(groesse, relativeTo: .subheadline, weight: gewaehlt ? .semibold : .regular))
    }

    private func aufschrift(_ stufe: Brettstufe, _ gewaehlt: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            if tasten {
                // Der Rand kostet Breite: lieber etwas kleiner als eine zweite Zeile, die „So verkaufen“ aus dem Bild schiebt.
                ViewThatFits(in: .horizontal) {
                    name(stufe, gewaehlt).lineLimit(1).fixedSize()
                    name(stufe, gewaehlt, groesse: 13).lineLimit(1).fixedSize()
                    name(stufe, gewaehlt).lineLimit(2)
                }
            } else {
                name(stufe, gewaehlt).lineLimit(2)
            }
            Text(Money.span(stufe.wert)).font(InvFont.text(15, relativeTo: .subheadline)).monospacedDigit()
                .lineLimit(1)
            if stufe.id == eigene {
                Text(T("vitrine.photo")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .lineLimit(gross ? 2 : 1)
            }
        }
        .foregroundStyle(gewaehlt ? Inv.ink : Inv.blue)
        .minimumScaleFactor(0.7)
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

/// Preis am Stand gegen den geschätzten Wert: Das schwarze Schild steht am verlangten Preis auf dem Brett, das Stück daneben.
struct Standvergleich: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let foto: StueckFoto
    let wert: PriceEstimate
    let verlangt: Double
    var unklar = false

    private static let stueckbreite: CGFloat = 130
    private static let tiefe: CGFloat = 28
    private static let kante: CGFloat = 11
    private static let stange: CGFloat = 112

    private var value: PriceEstimate { wert.normalized }
    private var skala: Preisskala { Preisskala(ende: Valuation.niceMax(max(value.high, verlangt * 1.1)), currency: value.currency) }
    private var schildbreite: CGFloat { typeSize.isAccessibilitySize ? 132 : 96 }

    /// Mitte des Stücks in Punkten: auf seinem Preis; stünde das Schild davor, rückt es auf die freiere Seite.
    static func stelle(mitte: CGFloat, schild: CGFloat, schildbreite: CGFloat, breite: CGFloat) -> CGFloat {
        let halb = stueckbreite / 2
        let rand = { (x: CGFloat) in min(max(x, halb), max(breite - halb, halb)) }
        let schildmitte = min(max(schild, schildbreite / 2), max(breite - schildbreite / 2, schildbreite / 2))
        let abstand = halb + schildbreite / 2 + 6
        let ort = rand(mitte)
        guard abs(ort - schildmitte) < abstand else { return ort }
        return rand(schildmitte < breite / 2 ? schildmitte + abstand : schildmitte - abstand)
    }

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                let breite = geo.size.width
                let teil = skala.teil(value, art: unklar ? .blass : .glas)
                let x = skala.ort(verlangt) * breite
                let ort = Self.stelle(mitte: (teil?.mitte ?? 0.5) * breite, schild: x, schildbreite: schildbreite, breite: breite)
                ZStack(alignment: .bottomLeading) {
                    StueckAufBrett(foto: foto, teil: teil, stelle: ort / max(breite, 1), hoehe: 214, breite: Self.stueckbreite,
                                   tiefe: Self.tiefe, kante: Self.kante)
                    schild(x, breite)
                }
            }
            .frame(height: StueckAufBrett.hoehe(214, tiefe: Self.tiefe, kante: Self.kante))
            SkalaAchse(skala: skala, wert: value, unklar: unklar)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("inv.ruler.a11y.asking", Money.span(value), Geld.format(verlangt, currency: value.currency)))
    }

    /// Die Stange steht genau am verlangten Preis, das Schild rückt höchstens bis zum Rand.
    private func schild(_ x: CGFloat, _ breite: CGFloat) -> some View {
        let links = min(max(x - schildbreite / 2, 0), max(breite - schildbreite, 0))
        return ZStack(alignment: .bottomLeading) {
            // Der helle Rand trennt die Stange vom Stück dahinter; vor dem Brett hört er auf, dort sähe man ihn als Saum.
            Capsule().fill(Inv.ink).frame(width: 3, height: Self.stange + 8)
                .background(alignment: .top) { Rectangle().fill(Inv.paper).frame(width: 6, height: Self.stange + 8 - Self.tiefe) }
                .offset(x: min(max(x - 1.5, 0), breite - 3))
            VStack(spacing: 4) {
                Text(T("flea.sign")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(Geld.format(verlangt, currency: value.currency))
                    .font(InvFont.wert(28, relativeTo: .title)).foregroundStyle(Inv.paper)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .padding(.horizontal, 8)
                    .frame(width: schildbreite, height: 54)
                    .background(Inv.ink, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .frame(width: schildbreite)
            .offset(x: links, y: -Self.stange)
        }
        .frame(width: breite, alignment: .bottomLeading)
        // Unten steht die Stange auf dem Brett, nicht an dessen Kante.
        .padding(.bottom, Self.kante + Self.tiefe * 0.4)
    }
}

/// Verlangter oder bezahlter Preis als kleines schwarzes Schild, das unter der Vorderkante hängt; die Kante bleibt frei.
/// Der Strich darüber steht genau am Preis, das Schild rückt höchstens bis zum Rand.
struct Preisschild: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let preis: Double
    let skala: Preisskala

    private var gross: Bool { typeSize.isAccessibilitySize }
    private var breite: CGFloat { gross ? 72 : 50 }
    private var hoehe: CGFloat { gross ? 26 : 20 }
    private static let strich: CGFloat = 5

    /// Höhe mit dem Strich darüber.
    static func hoehe(gross: Bool) -> CGFloat { (gross ? 26 : 20) + strich }

    var body: some View {
        GeometryReader { geo in
            let x = skala.ort(preis) * geo.size.width
            let links = min(max(x - breite / 2, 0), max(geo.size.width - breite, 0))
            ZStack(alignment: .bottomLeading) {
                Rectangle().fill(Inv.ink).frame(width: 3, height: hoehe + Self.strich)
                    .offset(x: min(max(x - 1.5, 0), geo.size.width - 3))
                Text(Geld.format(preis, currency: skala.currency))
                    .font(.system(size: gross ? 18 : 13, weight: .semibold)).monospacedDigit().foregroundStyle(Inv.paper)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .padding(.horizontal, 5)
                    .frame(width: breite, height: hoehe)
                    .background(Inv.ink, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .offset(x: links)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
        }
        .frame(height: Self.hoehe(gross: gross))
    }
}

/// Ein Beispielstück mit Brett, Skala und Preis (Begrüßung, leerer Start, Profil). Immer mit dem Wort „Beispiel“.
struct Beispielbrett: View {
    let stueck: Beispielstueck
    let hoehe: CGFloat
    var tiefe: CGFloat = 30
    var kante: CGFloat = 11
    /// Größer: Nur der Fuß steht auf dem blauen Teil.
    var nachFuss = false
    /// Kleines iPhone in größter Schrift: ohne Zahlen unter dem Brett, der Preis kleiner. So passt der Titel darunter noch ins Bild.
    var knapp = false

    var body: some View {
        let skala = Preisskala.einzeln(stueck.spanne)
        VStack(alignment: .leading, spacing: 0) {
            StueckAufBrett(foto: StueckFoto(beispiel: stueck), teil: skala.teil(stueck.spanne), hoehe: hoehe, tiefe: tiefe, kante: kante,
                           nachFuss: nachFuss)
            if !knapp { SkalaAchse(skala: skala, wert: stueck.spanne).padding(.top, 8) }
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(Money.span(stueck.spanne)).font(InvFont.wert(knapp ? 28 : 40)).foregroundStyle(Inv.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(T("sample.word")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("sample.word") + ": " + Schaustueck.beispiel(stueck).vorlesen)
    }
}
