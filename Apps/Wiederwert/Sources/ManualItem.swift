import Foundation
import UIKit
import PhotoCore

/// „Selbst ausfüllen“ (F3, Entscheidung 23.12.2026): ein Teil ohne Foto-Erkennung anlegen, z. B. wenn sie pausiert oder kein Netz da
/// ist. Alles stammt vom Verkäufer: Nichts wird geschätzt, ergänzt oder gesendet, und es zählt nicht als Auswertung. Danach gilt
/// derselbe Weg wie für jedes andere Teil (Angebot erstellen, veröffentlichen, Verkauf eintragen).
struct ManualItem: Equatable {
    /// Kennung in `ResaleAnalysis.priceSource`: Diese Angaben hat der Verkäufer selbst eingetragen.
    static let source = "own"

    enum Field: Equatable { case photo, title, condition, price }

    var photos: [UIImage] = []
    var title = ""
    var text = ""
    /// Stufe aus `FactPick.grades`; leer = noch nicht gewählt.
    var grade = ""
    var price = ""

    private static func trimmed(_ value: String) -> String { value.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Eingetippter Preis; `nil` = leer oder kein Betrag.
    var amount: Double? { Selling.parsePrice(price) }

    /// Was zum Anlegen fehlt. Der Text darf leer bleiben, der Preis nicht unbemerkt: Er steht hier, bis ein Betrag dasteht.
    var missing: [Field] {
        var list: [Field] = []
        if photos.isEmpty { list.append(.photo) }
        if Self.trimmed(title).isEmpty { list.append(.title) }
        if !FactPick.grades.contains(grade) { list.append(.condition) }
        if amount == nil { list.append(.price) }
        return list
    }

    static func name(_ field: Field) -> String {
        switch field {
        case .photo: return T("form.photos.title")
        case .title: return T("boerse.field.title")
        case .condition: return T("boerse.field.condition")
        case .price: return T("boerse.field.price")
        }
    }

    /// Schon etwas eingetragen? Dann fragt „Schließen“ nach.
    var isEmpty: Bool { photos.isEmpty && [title, text, grade, price].allSatisfy { Self.trimmed($0).isEmpty } }

    /// Die Angaben in der Form, mit der die ganze App arbeitet. Preisspanne, Marktplätze und Tipps bleiben leer: Es gibt keine.
    func analysis(currency: String) -> ResaleAnalysis {
        let name = String(Self.trimmed(title).prefix(StackItemEdit.maxTitleLength))
        return ResaleAnalysis(
            isFashionItem: true,
            item: ItemFacts(title: name, brand: "", category: "", size: "", color: "", material: "", audience: ""),
            brandConfidence: "low",
            condition: Condition(grade: grade, flaws: [], summary: ""),
            price: PriceEstimate(low: 0, typical: 0, high: 0, currency: currency),
            markets: [], bestMarket: "",
            listing: ListingText(title: name, description: Self.trimmed(text), hashtags: []),
            tips: [], searchQuery: name, note: "",
            evidence: FactEvidence(kind: T("evidence.user"), brand: nil, size: nil, material: nil, model: nil),
            priceSource: Self.source, itemGroup: "other")
    }

    /// Fertiges Teil (noch nicht im Bestand). `nil`, solange etwas fehlt.
    func makeItem(country: BoerseCountry = .current) -> ClosetItem? {
        guard missing.isEmpty, let amount else { return nil }
        let analysis = self.analysis(currency: country == .ch ? "CHF" : "EUR")
        let item = ClosetItem(analysis: analysis, photo: photos.first.flatMap { ImagePrep.thumbnailJPEG($0) }, strategy: .fair)
        item.scanPhotos = ItemPhotos.stored(from: photos)
        // Was der Verkäufer selbst eingetragen hat, muss er nicht noch einmal bestätigen.
        item.confirmedFacts = Selling.bulkConfirm(analysis, alreadyConfirmed: [])
        PriceStep.apply(PriceDecision(askingPrice: amount, origin: .own), to: item)
        return item
    }
}

extension ResaleAnalysis {
    /// Vom Verkäufer selbst ausgefüllt, nicht aus einem Foto erkannt.
    var isOwnEntry: Bool { priceSource == ManualItem.source }
}
