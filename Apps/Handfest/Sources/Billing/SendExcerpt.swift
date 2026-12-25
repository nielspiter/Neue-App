import Foundation

/// Was neben dem Blatt vor dem Senden steht: die Summen aus genau dem Dokument, das verschickt wird.
/// Nur Anzeige; PDF und XRechnung entstehen unabhängig davon. Ohne Oberfläche, damit er getestet werden kann.
struct SendExcerpt: Equatable {
    let sums: [DocumentSums.Row]
    let total: DocumentSums.Row
    /// Die große Zahl oben ist dann nicht einfach Netto plus Steuer und braucht ihren Namen.
    let showsTotal: Bool
    /// Nur Netto und höchstens ein Steuersatz: passt neben das Blatt. Alles andere steht vollständig darunter.
    var fitsBeside: Bool { !showsTotal && sums.count <= 2 }

    init(_ doc: BillingDocument) {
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
}

extension LineItem {
    /// „10,11 m²“, „2,5 Std.“: Flächen immer mit zwei Stellen. Nur für die Anzeige in der App.
    var quantityText: String {
        let number = unit == .squareMetre ? SiteMeasurement.metres(quantityMilli) : Input.text(milli: quantityMilli)
        return (number + " " + DocumentPDF.unitText(unit)).unbroken
    }
}
