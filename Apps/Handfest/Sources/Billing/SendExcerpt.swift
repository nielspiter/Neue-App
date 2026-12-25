import Foundation

/// Der lesbare Auszug vor dem Senden: Empfänger, Positionen und Summen aus genau dem Dokument, das verschickt wird.
/// Nur Anzeige; PDF und XRechnung entstehen unabhängig davon. Ohne Oberfläche, damit er getestet werden kann.
struct SendExcerpt: Equatable {
    struct Line: Equatable {
        var title: String
        /// Menge × Preis; leer bei genau einem Stück, dann steht der Preis schon rechts.
        var detail: String
        var cents: Int
        /// Das Aufmaß, aus dem die Menge stammt.
        var sketch: SiteMeasurement?
    }

    /// So viele Positionen stehen da, bevor der Rest zusammengefasst wird.
    static let limit = 4

    let lines: [Line]
    /// Positionen, die nur auf der ganzen Rechnung stehen (0 oder mindestens 2).
    let hidden: Int
    /// Summe der Positionen nach Rabatt, ohne Steuer.
    let netCents: Int
    let sums: [DocumentSums.Row]
    let total: DocumentSums.Row
    /// Die große Zahl oben ist dann nicht einfach Netto plus Steuer und braucht ihren Namen.
    let showsTotal: Bool

    init(_ doc: BillingDocument) {
        let all = doc.items.filter { !$0.isSuggestion }.map { item in
            Line(title: item.title.isEmpty ? T("item.untitled") : item.title,
                        detail: item.quantityMilli == 1000 ? "" : item.quantityText + " × " + item.unitPriceCents.euro.unbroken, cents: item.netCents, sketch: item.sketch)
        }
        lines = all.count > Self.limit ? Array(all.prefix(Self.limit - 1)) : all
        hidden = all.count - lines.count
        netCents = doc.totals.taxBasisCents
        let parts = DocumentSums(doc) { $0.euroInText }
        var rows = parts.head
        if !parts.deductions.isEmpty {
            let covered = parts.deductions.reduce(0) { $0 + $1.grossCents }
            rows.append(DocumentSums.Row(title: T("sum.deductions"), cents: -covered))
        }
        sums = rows + parts.rest
        total = parts.total
        showsTotal = !parts.deductions.isEmpty || !parts.rest.isEmpty || parts.head.contains(where: \.strong) || doc.cancelsNumber != nil
    }

    /// Alle Positionen in einer Zeile: „3 Positionen, 977,58 € netto“. Leer ohne Positionen.
    var summary: String {
        let count = lines.count + hidden
        guard count > 0 else { return "" }
        let net = netCents.euro.unbroken
        return count == 1 ? T("send.items.one", net) : T("send.items", count, net)
    }
}

extension LineItem {
    /// „10,11 m²“, „2,5 Std.“: Flächen immer mit zwei Stellen. Nur für die Anzeige in der App.
    var quantityText: String {
        let number = unit == .squareMetre ? SiteMeasurement.metres(quantityMilli) : Input.text(milli: quantityMilli)
        return (number + " " + DocumentPDF.unitText(unit)).unbroken
    }
}
