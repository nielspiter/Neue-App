import UIKit
import CoreImage.CIFilterBuiltins

/// Zahlcode (GiroCode, EPC-QR nach EPC069-12, Version 002) für Überweisungen: Banking-Apps lesen Empfänger, IBAN,
/// Betrag und Verwendungszweck aus dem Bild. Entsteht nur auf dem Gerät (Abgleich mit 46 Videos, Verbesserung Nr. 5).
enum GiroCode {
    /// Text des Codes, oder `nil`, wenn eine Angabe fehlt (IBAN, Name, Betrag > 0).
    static func payload(name: String, iban: String, bic: String, amountCents: Int, reference: String) -> String? {
        let cleanIBAN = iban.replacingOccurrences(of: " ", with: "").uppercased()
        let cleanName = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(70))
        guard !cleanIBAN.isEmpty, !cleanName.isEmpty, amountCents > 0, amountCents <= 99_999_999_999 else { return nil }
        let euros = amountCents / 100, cents = amountCents % 100
        let amount = "EUR\(euros).\(cents < 10 ? "0" : "")\(cents)"
        return [
            "BCD", "002", "1", "SCT",
            bic.replacingOccurrences(of: " ", with: "").uppercased(),
            cleanName,
            cleanIBAN,
            amount,
            "",                                   // Zweck-Code (leer)
            "",                                   // strukturierte Referenz (leer)
            String(reference.prefix(140))         // Verwendungszweck, z. B. Rechnungsnummer
        ].joined(separator: "\n")
    }

    static func payload(for doc: BillingDocument, company: Company) -> String? {
        guard doc.kind.isInvoice, doc.cancelsNumber == nil, doc.cancelledByNumber == nil else { return nil }
        return payload(name: company.party.name, iban: company.iban, bic: company.bic,
                       amountCents: doc.totals.dueCents, reference: doc.number)
    }

    /// QR-Bild (Fehlerkorrektur M, wie im Standard verlangt).
    static func image(_ text: String, side: CGFloat = 300) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage, output.extent.width > 0 else { return nil }
        let scale = side / output.extent.width
        let scaled = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        guard let cg = CIContext().createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}
