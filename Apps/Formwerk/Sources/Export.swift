import CoreTransferable
import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Check-ins als Tabelle (CSV), immer frei. Fotos bleiben bewusst auf dem iPhone (Messlatte A17).
struct CheckInExport: Transferable {
    let csv: String

    static func make(checkIns: [CheckIn], measures: [BodyMeasure] = [], hidesBodyFat: Bool = false) -> CheckInExport {
        let regions = BodyRegion.allCases
        var header = [T("export.col.date"), T("export.col.bf"), T("export.col.weight"), T("export.col.waist")]
        header += regions.map(\.title)
        var lines = [header.joined(separator: ";")]
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        day.locale = Locale(identifier: "en_US_POSIX")
        for checkIn in checkIns.sorted(by: { $0.date < $1.date }) {
            var row = [day.string(from: checkIn.date),
                       checkIn.bfHigh > 0 && !hidesBodyFat ? checkIn.bodyFat.text : "",
                       checkIn.weightKg > 0 ? checkIn.weightKg.oneDecimalPlain : "", ""]
            row += regions.map { region in
                checkIn.score(for: region.rawValue).map { RegionLevel(score: $0).title } ?? ""
            }
            lines.append(row.joined(separator: ";"))
        }
        for measure in measures.sorted(by: { $0.date < $1.date }) {
            var row = [day.string(from: measure.date), "",
                       measure.weightKg > 0 ? measure.weightKg.oneDecimalPlain : "",
                       measure.waistCm > 0 ? measure.waistCm.oneDecimalPlain : ""]
            row += regions.map { _ in "" }
            lines.append(row.joined(separator: ";"))
        }
        // Kennzeichen am Anfang: Sonst zeigt Excel Umlaute und „–“ als Zeichensalat.
        return CheckInExport(csv: "\u{FEFF}" + lines.joined(separator: "\n") + "\n")
    }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { export in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Formwerk.csv")
            try Data(TableRegion.adapted(export.csv).utf8).write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}
