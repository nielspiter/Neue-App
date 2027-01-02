import Foundation

/// Woran man einen Auftrag wiedererkennt: das eigene Foto von der Baustelle; ohne Foto die gemessene Wand in ihrem
/// Maß; ohne Aufmaß eine einfache Zeichnung der Leistung. `none`, wenn es kein Dokument gibt.
enum WorkPicture: Equatable, Sendable {
    case photo(String)
    case sketch(SiteMeasurement)
    case drawing(WorkDrawing)
    case none

    /// `documents`: alles, was zum selben Auftrag gehört, das gezeigte Dokument zuerst.
    init(_ documents: [BillingDocument]) {
        if let name = documents.lazy.compactMap(\.photoFileNames.first).first {
            self = .photo(name)
        } else if let sketch = documents.lazy.compactMap(\.mainSketch).first {
            self = .sketch(sketch)
        } else if let first = documents.first {
            self = .drawing(WorkDrawing(title: first.workTitle))
        } else {
            self = .none
        }
    }

    /// Für die kleinen Bilder der Angebotsliste: Eine gemessene Wand wäre so klein nur ein grüner Balken, darum steht dort das Zeichen
    /// der Leistung. Fotos bleiben.
    func inRow(title: String) -> WorkPicture {
        if case .sketch = self { return .drawing(WorkDrawing(title: title)) }
        return self
    }
}

/// Zeichen für eine Leistung ohne Foto und ohne Aufmaß, erkannt am Namen der Arbeit in den acht Sprachen der App. Was kein Wort
/// trifft, bekommt das Werkzeug.
enum WorkDrawing: String, CaseIterable, Sendable {
    case paint, wood, tiles, electric, water, tool

    init(title: String) {
        let folded = title.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).replacingOccurrences(of: "ł", with: "l")
        let words = Set(folded.split { !$0.isLetter }.map(String.init))
        // Kurze Wörter zählen nur ganz: „tap“ steckt sonst auch in „Tapete“.
        self = Self.allCases.first { kind in
            kind.keywords.contains { $0.count < 5 ? words.contains($0) : folded.contains($0) }
        } ?? .tool
    }

    var symbol: String {
        switch self {
        case .paint: "paintbrush"
        case .wood: "hammer"
        case .tiles: "square.grid.3x3"
        case .electric: "bolt"
        case .water: "spigot"
        case .tool: "wrench.adjustable"
        }
    }

    private var keywords: [String] {
        switch self {
        case .paint: ["streichen", "anstrich", "maler", "lackier", "tapezier", "tapete", "paint", "wallpaper", "pintar", "pintura", "peindre",
                      "peinture", "dipinger", "tintegg", "imbianc", "schilder", "verven", "behang", "malowan", "tapetow"]
        case .wood: ["terras", "terrac", "terraza", "terraz", "dielen", "parkett", "holz", "decking", "wood", "madera", "tarima", "bois",
                     "parquet", "legno", "houten", "vlonder", "drewn", "tarasu", "taras", "soalho", "madeira"]
        case .tiles: ["fliese", "tile", "tiles", "tiling", "azulej", "alicat", "carrelage", "piastrell", "tegel", "plytek", "plytki"]
        case .electric: ["elektr", "steckdose", "electr", "elettric", "eletric", "socket", "enchufe", "stopcontact", "gniazd"]
        case .water: ["armatur", "mischer", "wasser", "sanitar", "tap", "taps", "faucet", "mixer", "shower", "plumb", "grifo", "grifos",
                      "robinet", "mitigeur", "miscelator", "rubinett", "kraan", "kranen", "bateri", "torneira"]
        case .tool: []
        }
    }
}

extension BillingDocument {
    private var ownItems: [LineItem] { items.filter { !$0.isSuggestion && $0.quantityMilli > 0 } }

    /// Die größte gemessene Fläche.
    fileprivate var mainSketch: SiteMeasurement? {
        ownItems.filter { $0.sketch != nil }.max { $0.netCents < $1.netCents }?.sketch
    }
}

extension BillingStore {
    /// Das Bild zu einem Dokument, auch aus dem Angebot und den übrigen Rechnungen desselben Auftrags.
    func workPicture(for id: UUID?) -> WorkPicture {
        guard let id, let doc = document(id) else { return .none }
        let offerID = doc.kind == .offer ? doc.id : doc.convertedFrom
        let related = offerID.map { offer in [document(offer)].compactMap { $0 } + invoices(fromOffer: offer) } ?? []
        return WorkPicture([doc] + related.filter { $0.id != id })
    }
}
