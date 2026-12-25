import Foundation

/// Woran man einen Auftrag wiedererkennt: das eigene Foto von der Baustelle; ohne Foto die gemessene Wand in ihrem
/// Maß; ohne Aufmaß die Menge der Arbeit („3 Stk.“). `none`, wenn nur Pauschalen dastehen.
enum WorkPicture: Equatable, Sendable {
    case photo(String)
    case sketch(SiteMeasurement)
    case amount(number: String, unit: String)
    case none

    /// `documents`: alles, was zum selben Auftrag gehört, das gezeigte Dokument zuerst. `prefersSketch`: Das Aufmaß geht dem Foto vor
    /// (Kundenliste, dort sind die Arbeiten als Wände vergleichbar).
    init(_ documents: [BillingDocument], prefersSketch: Bool = false) {
        let sketch = documents.lazy.compactMap(\.mainSketch).first
        if prefersSketch, let sketch {
            self = .sketch(sketch)
        } else if let name = documents.lazy.compactMap(\.photoFileNames.first).first {
            self = .photo(name)
        } else if let sketch {
            self = .sketch(sketch)
        } else if let item = documents.lazy.compactMap(\.mainItem).first {
            let number = item.unit == .squareMetre ? SiteMeasurement.metres(item.quantityMilli) : Input.text(milli: item.quantityMilli)
            self = .amount(number: number, unit: DocumentPDF.unitText(item.unit))
        } else {
            self = .none
        }
    }
}

extension BillingDocument {
    private var ownItems: [LineItem] { items.filter { !$0.isSuggestion && $0.quantityMilli > 0 } }

    /// Die Position mit dem höchsten Betrag, die etwas misst: keine Pauschale, und Stunden nur, wenn es nichts anderes gibt.
    fileprivate var mainItem: LineItem? {
        let measured = ownItems.filter { $0.unit != .lumpSum }
        let work = measured.filter { $0.unit != .hour }
        return (work.isEmpty ? measured : work).max { $0.netCents < $1.netCents }
    }

    /// Die größte gemessene Fläche.
    fileprivate var mainSketch: SiteMeasurement? {
        ownItems.filter { $0.sketch != nil }.max { $0.netCents < $1.netCents }?.sketch
    }
}

extension BillingStore {
    /// Das Bild zu einem Dokument, auch aus dem Angebot und den übrigen Rechnungen desselben Auftrags.
    func workPicture(for id: UUID?, prefersSketch: Bool = false) -> WorkPicture {
        guard let id, let doc = document(id) else { return .none }
        let offerID = doc.kind == .offer ? doc.id : doc.convertedFrom
        let related = offerID.map { offer in [document(offer)].compactMap { $0 } + invoices(fromOffer: offer) } ?? []
        return WorkPicture([doc] + related.filter { $0.id != id }, prefersSketch: prefersSketch)
    }
}
