import Foundation
import ImageIO
import Vision

// Paket WW-0095 (Soll Fassung 3: „30 Fotos aus der Galerie, die App sortiert sie selbst zu Artikeln“). Nur der Baustein,
// noch ohne Oberfläche (die kommt mit WW-0082). Alles auf dem Gerät: Aufnahmezeit aus den Bilddaten und Apples
// Bildmerkmale (Vision, Merkmalsabdruck). Keine KI-Anfrage, kein Server, nichts wird übertragen.
//
// Regel (Annahme, an echten Fotostapeln zu eichen): Fotos eines Artikels entstehen kurz hintereinander (Vorderseite,
// Etikett, Mangel). Ein großer Zeitabstand beginnt einen neuen Artikel; bei mittlerem oder unbekanntem Abstand entscheidet
// die Ähnlichkeit zu den Fotos der laufenden Gruppe. Knappe Entscheidungen sind „unsicher“, damit der Nutzer prüft.

enum PhotoGrouping {
    /// Bis zu diesem Abstand gehört ein Foto sicher zum vorigen Artikel.
    static let sameItemGap: TimeInterval = 20
    /// Ab diesem Abstand beginnt sicher ein neuer Artikel.
    static let newItemGap: TimeInterval = 90
    /// Abstand der Bildmerkmale, bis zu dem zwei Fotos als dasselbe Teil gelten (Annahme, vor Start eichen).
    static let similar: Float = 0.6
    /// Spielraum um `similar`, in dem die Entscheidung als unsicher gilt.
    static let margin: Float = 0.1
    /// Höchstens so viele Fotos je Artikel (wie `ItemPhotos.maxPhotos`).
    static let maxPerItem = ItemPhotos.maxPhotos

    struct Group: Equatable {
        /// Stellen der Fotos in der Eingabe, in Aufnahme-Reihenfolge.
        var indices: [Int]
        /// Mindestens eine Zuordnung war knapp: die Oberfläche bittet um einen Blick.
        var uncertain: Bool
    }

    /// Teilt Fotos in Artikel. `dates`: Aufnahmezeit je Foto (`nil` = unbekannt). `distance(i, j)`: Abstand der
    /// Bildmerkmale zweier Fotos (`nil` = nicht bestimmbar). Reihenfolge: nach Zeit, unbekannte Zeiten in Eingabe-Reihenfolge.
    static func groups(count: Int, dates: [Date?], distance: (Int, Int) -> Float?) -> [Group] {
        guard count > 0 else { return [] }
        let order = (0..<count).sorted { a, b in
            switch (dates[safe: a] ?? nil, dates[safe: b] ?? nil) {
            case let (x?, y?): return x == y ? a < b : x < y
            default: return a < b
            }
        }
        var result: [Group] = []
        var current = Group(indices: [order[0]], uncertain: false)
        for index in order.dropFirst() {
            let previous = current.indices.last!
            let gap: TimeInterval? = {
                guard let a = dates[safe: previous] ?? nil, let b = dates[safe: index] ?? nil else { return nil }
                return b.timeIntervalSince(a)
            }()
            let closest = current.indices.compactMap { distance($0, index) }.min()
            var joins: Bool
            var unsure = false
            if current.indices.count >= maxPerItem {
                joins = false
            } else if let gap, gap <= sameItemGap {
                joins = true
                if let closest, closest > similar + margin { unsure = true }
            } else if let gap, gap >= newItemGap {
                joins = false
                if let closest, closest < similar - margin { unsure = true }
            } else if let closest {
                joins = closest <= similar
                unsure = abs(closest - similar) < margin
            } else {
                // Weder Zeit noch Merkmale: lieber ein eigener Artikel, aber unsicher.
                joins = false
                unsure = true
            }
            if joins {
                current.indices.append(index)
                current.uncertain = current.uncertain || unsure
            } else {
                result.append(current)
                current = Group(indices: [index], uncertain: unsure)
            }
        }
        result.append(current)
        return result
    }

    // MARK: Auf dem Gerät: Aufnahmezeit und Bildmerkmale

    /// Aufnahmezeit aus den Bilddaten (EXIF „DateTimeOriginal“); fehlt sie: `nil`. Zeitzone der Kamera ist unbekannt,
    /// darum fest UTC: Es zählen nur Abstände innerhalb eines Stapels.
    static func captureDate(of data: Data) -> Date? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any],
              let text = exif[kCGImagePropertyExifDateTimeOriginal] as? String else { return nil }
        return exifFormatter.date(from: text)
    }

    static let exifFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return formatter
    }()

    /// Merkmalsabdruck eines Fotos (Vision, auf dem Gerät).
    static func featurePrint(of data: Data) -> VNFeaturePrintObservation? {
        let request = VNGenerateImageFeaturePrintRequest()
        let handler = VNImageRequestHandler(data: data, options: [:])
        try? handler.perform([request])
        return request.results?.first as? VNFeaturePrintObservation
    }

    /// Ganzer Ablauf für echte Fotos: Zeiten lesen, Merkmale bilden, gruppieren.
    static func groups(of photos: [Data]) -> [Group] {
        let dates = photos.map(captureDate(of:))
        let prints = photos.map(featurePrint(of:))
        return groups(count: photos.count, dates: dates) { a, b in
            guard let x = prints[a], let y = prints[b] else { return nil }
            var value: Float = 0
            guard (try? x.computeDistance(&value, to: y)) != nil else { return nil }
            return value
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
