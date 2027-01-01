import Foundation

/// Rechnungsliste als CSV für den Steuerberater (Abgleich mit 46 Videos, Verbesserung Nr. 9; Leitbild „Export as Spreadsheet“).
/// Semikolon als Trenner und Komma als Dezimalzeichen (öffnet in deutschem Excel/Numbers direkt), UTF-8 mit BOM.
/// Die Datei entsteht nur auf dem Gerät; der Nutzer teilt sie selbst.
enum CSVExport {
    /// Nur was gilt: gesendete Rechnungen, Stornos und Rechnungen, auf die schon Geld eingegangen ist. Entwürfe nie.
    static func belongs(_ doc: BillingDocument) -> Bool { doc.kind.isInvoice && doc.isLocked }

    static func invoices(_ documents: [BillingDocument], year: Int, calendar: Calendar = .inApp) -> String {
        let rows = documents
            .filter { belongs($0) && calendar.component(.year, from: $0.issueDate) == year }
            .sorted { ($0.issueDate, $0.number) < ($1.issueDate, $1.number) }
            .map { doc -> [String] in
                let t = doc.totals
                // Schlussrechnung: nur der Rest nach Abzug der Abschläge, denn die stehen schon in eigenen Zeilen.
                // Stornorechnung: mit Minus, damit sich Original und Storno in der Summe aufheben.
                let isStorno = doc.cancelsNumber != nil
                let sign = isStorno ? -1 : 1
                let split = doc.deductions != nil
                let net = sign * (split ? doc.remainder.reduce(0) { $0 + $1.netCents } : t.taxBasisCents)
                let tax = sign * (split ? doc.remainder.reduce(0) { $0 + $1.taxCents } : t.taxCents)
                let paid = isStorno ? 0 : doc.paidCents + (split ? 0 : doc.prepaidCents)
                // Gewährter Skonto steht für sich; Netto, Steuer und Brutto bleiben die der gestellten Rechnung.
                let skonto = doc.skontoParts
                let open = isStorno || doc.cancelledByNumber != nil ? 0 : t.dueCents
                return [
                    doc.number,
                    DocumentPDF.title(doc),
                    XRechnungCII.germanDate(doc.issueDate),
                    doc.serviceText(XRechnungCII.germanDate) ?? "",
                    doc.dueDate.map(XRechnungCII.germanDate) ?? "",
                    doc.customer.name,
                    doc.customer.vatID,
                    Money.germanText(net),
                    Money.germanText(tax),
                    Money.germanText(net + tax),
                    Money.germanText(paid),
                    Money.germanText(open),
                    skonto.isEmpty ? DocumentStatus.of(doc).title : T("status.paidSkonto"),
                    doc.sentAt.map(XRechnungCII.germanDate) ?? "",
                    doc.payments.map(\.date).max().map(XRechnungCII.germanDate) ?? "",
                    Money.germanText(skonto.reduce(0) { $0 + $1.netCents }),
                    Money.germanText(skonto.reduce(0) { $0 + $1.taxCents }),
                    skonto.map { "\($0.rate.shortText): \(Money.germanText($0.netCents)) + \(Money.germanText($0.taxCents))" }.joined(separator: " | ")
                ]
            }
        let header = T("csv.header").components(separatedBy: ";")
        return "\u{FEFF}" + ([header] + rows).map { $0.map(field).joined(separator: ";") }.joined(separator: "\r\n") + "\r\n"
    }

    /// Feld mit Anführungszeichen, wenn es Trenner, Anführungszeichen oder Zeilenumbruch enthält.
    static func field(_ value: String) -> String {
        guard value.contains(where: { $0 == ";" || $0 == "\"" || $0 == "\n" || $0 == "\r" }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func write(_ csv: String, year: Int) -> URL? {
        SharedFiles.write(Data(TableRegion.adapted(csv).utf8), name: "Rechnungen_\(year).csv", folder: "csv")
    }

    /// Jahre, in denen es Rechnungen gibt (neueste zuerst).
    static func years(_ documents: [BillingDocument], calendar: Calendar = .inApp) -> [Int] {
        Array(Set(documents.filter(belongs).map { calendar.component(.year, from: $0.issueDate) })).sorted(by: >)
    }
}
