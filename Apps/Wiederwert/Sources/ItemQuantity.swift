import Foundation

/// DA-Z2-0012 (Lücken L6/L7, nur mit `NewSurface.isOn`): Menge je Teil und Maße im Inserat.
/// Alles bleibt lokal am Teil. Ältere Teile haben Menge 1 und keine Maße (Standardwerte, keine Datenänderung nötig).
enum ItemQuantity {
    static let maxQuantity = 99

    static func clamp(_ value: Int) -> Int { min(max(value, 1), maxQuantity) }

    /// Stückzahl, die zählt: ohne neue Oberfläche immer 1 (alte Oberfläche unverändert).
    static func units(of item: ClosetItem, newSurface: Bool = NewSurface.isOn) -> Int {
        newSurface ? clamp(item.quantity) : 1
    }

    static func setQuantity(_ value: Int, on item: ClosetItem) {
        item.quantity = clamp(value)
    }

    /// Verkauf je Stück gilt nur mit neuer Oberfläche, bei mehr als einem Stück und noch nicht verkauftem Teil.
    static func sellsPerPiece(_ item: ClosetItem, newSurface: Bool = NewSurface.isOn) -> Bool {
        units(of: item, newSurface: newSurface) > 1 && !item.stage.isSold
    }

    /// Ein Stück verkaufen: legt ein eigenes, verkauftes Teil (Menge 1) mit denselben Angaben an und verringert die Menge
    /// des Originals um 1; das Original bleibt in seiner Stufe (Inserat bleibt online). `nil`, wenn nichts zu teilen ist
    /// (nur ein Stück oder keine Auswertung): dann wird das ganze Teil wie bisher verkauft. Einfügen in die Ablage macht der Aufrufer.
    /// WW-0258 (N-2, nur Vorschau „Nach dem Übergeben“, Aufrufer schaltet): `soldPlatformRaw` = gewählte Börse des Verkaufs
    /// (leer = nicht angegeben); vorher ging sie verloren und „Erlös je Börse“ zeigte „Börse nicht angegeben“.
    /// `sharesPurchase`: Das verkaufte Stück bekommt seinen Anteil am Einkaufspreis (Einkaufspreis ÷ Stückzahl, auf Cent),
    /// der Rest bleibt am Original; so zählt der Gewinn je Stück und nichts doppelt. „Noch online auf“ bekommt das Stück
    /// bewusst nicht: Dort steht die Anzeige für die übrigen Stücke, eine Löschbitte wäre falsch.
    static func splitSold(from item: ClosetItem, price: Double, at date: Date = .now, newSurface: Bool = NewSurface.isOn,
                          soldPlatformRaw: String? = nil, sharesPurchase: Bool = false) -> ClosetItem? {
        guard sellsPerPiece(item, newSurface: newSurface), let analysis = item.analysis else { return nil }
        let sold = ClosetItem(analysis: analysis, photo: item.photo, strategy: item.strategy)
        sold.analysisData = item.analysisData
        sold.title = item.title
        sold.brand = item.brand
        sold.studioPhoto = item.studioPhoto
        sold.useStudioPhoto = item.useStudioPhoto
        sold.askingPrice = item.askingPrice
        sold.priceOrigin = item.priceOrigin
        sold.marketplace = item.marketplace
        sold.listedAt = item.listedAt
        sold.listingReadyAt = item.listingReadyAt
        sold.parcelSize = item.parcelSize
        sold.shippingIncluded = item.shippingIncluded
        sold.confirmedFactsRaw = item.confirmedFactsRaw
        sold.priceKindRaw = item.priceKindRaw
        sold.lengthCm = item.lengthCm
        sold.widthCm = item.widthCm
        sold.heightCm = item.heightCm
        sold.quantity = 1
        sold.soldPrice = price
        sold.soldAt = date
        sold.stage = .sold
        if let soldPlatformRaw { sold.soldPlatformRaw = soldPlatformRaw }
        if sharesPurchase { StackItemEdit.splitPurchase(from: item, to: sold, units: units(of: item, newSurface: newSurface)) }
        item.quantity = units(of: item, newSurface: newSurface) - 1
        return sold
    }
}

/// Maße in cm, nur aus der Eingabe des Verkäufers (Belegregel: nichts schätzen). 0 = nicht angegeben.
enum ItemDimensions {
    static let maxCm = 1000.0

    /// Zahl aus dem Eingabefeld (Komma oder Punkt). Leer, ungültig, nicht positiv oder zu groß heißt 0 (nicht angegeben).
    static func parse(_ text: String) -> Double {
        let cleaned = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        guard let value = Double(cleaned), value.isFinite, value > 0, value <= maxCm else { return 0 }
        return (value * 10).rounded() / 10
    }

    static func apply(length: String, width: String, height: String, to item: ClosetItem) {
        item.lengthCm = parse(length)
        item.widthCm = parse(width)
        item.heightCm = parse(height)
    }

    /// Zahl für das Eingabefeld; 0 = leeres Feld.
    static func fieldText(_ value: Double) -> String { value > 0 ? number(value) : "" }

    static func number(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 1
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    /// Zeilen fürs Inserat: Maße und, bei Geräten, „Funktion: …“ (beides nur aus der Eingabe des Verkäufers).
    static func listingLine(of item: ClosetItem, facts: Set<String>) -> String? {
        let lines = [line(of: item), ItemFunction.line(facts)].compactMap { $0 }
        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }

    /// Zeile fürs Inserat („Maße: Länge 60 cm, Breite 40 cm“); `nil`, wenn der Verkäufer nichts eingetragen hat.
    static func line(of item: ClosetItem) -> String? {
        var parts: [String] = []
        if item.lengthCm > 0 { parts.append(T("dims.length", number(item.lengthCm))) }
        if item.widthCm > 0 { parts.append(T("dims.width", number(item.widthCm))) }
        if item.heightCm > 0 { parts.append(T("dims.height", number(item.heightCm))) }
        return parts.isEmpty ? nil : T("listing.f.dims", parts.joined(separator: ", "))
    }
}
