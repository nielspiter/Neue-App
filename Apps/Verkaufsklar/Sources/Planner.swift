import Foundation
import UIKit
import PhotoCore

/// Die drei Plattformen der App, in fester Reihenfolge.
enum Platforms {
    static let all = ["vinted", "kleinanzeigen", "ebay"]

    static func name(_ id: String) -> String {
        Marketplaces.find(id)?.name ?? id.capitalized
    }

    /// Sinnvolle Länge für den Titel (eBay erlaubt 80 Zeichen, die anderen sind kürzer am besten lesbar).
    static func titleLimit(_ id: String) -> Int {
        switch id {
        case "ebay": return 80
        case "kleinanzeigen": return 65
        default: return 60
        }
    }

    static func ordered(_ ids: [String]) -> [String] {
        all.filter { ids.contains($0) }
    }

    /// Adresse zum Einstellen eines Inserats.
    static func sellURL(_ id: String) -> URL? {
        switch id {
        case "vinted": return URL(string: "https://www.vinted.de/items/new")
        case "kleinanzeigen": return URL(string: "https://www.kleinanzeigen.de/p-anzeige-aufgeben.html")
        case "ebay": return URL(string: "https://www.ebay.de/sl/sell")
        default: return nil
        }
    }

    static func symbol(forKind kind: String) -> String {
        switch kind {
        case "fashion": return "tshirt.fill"
        case "electronics": return "headphones"
        case "home": return "lamp.table.fill"
        case "furniture": return "sofa.fill"
        case "kids": return "teddybear.fill"
        case "media": return "book.fill"
        case "sports": return "bicycle"
        case "hobby": return "paintpalette.fill"
        case "vehicle_parts": return "car.fill"
        default: return "shippingbox.fill"
        }
    }

    static func fitTitle(_ fit: String) -> String {
        T("fit.\(["great", "ok", "poor"].contains(fit) ? fit : "ok")")
    }
}

/// Rechenlogik rund um den Verkauf (ohne Oberfläche, damit sie sich gut testen lässt).
enum Planner {
    static func initialAskingPrice(_ analysis: ListingAnalysis) -> Double {
        let estimate = analysis.price.normalized
        let asked = analysis.askingPrice.isFinite && analysis.askingPrice > 0
            ? analysis.askingPrice
            : estimate.listingPrice(for: .fair)
        return Money.roundedToFriendly(max(asked, estimate.low))
    }

    static func initialMinPrice(_ analysis: ListingAnalysis) -> Double {
        let estimate = analysis.price.normalized
        let floor = analysis.minPrice.isFinite && analysis.minPrice > 0 ? analysis.minPrice : estimate.low
        return Money.roundedToFriendly(min(max(floor, estimate.low), initialAskingPrice(analysis)))
    }

    /// Plattformen sortiert: empfohlene zuerst, dann nach Eignung.
    static func orderedPlatforms(_ analysis: ListingAnalysis) -> [String] {
        let rank = ["great": 0, "ok": 1, "poor": 2]
        return Platforms.all.sorted { lhs, rhs in
            if (lhs == analysis.bestMarket) != (rhs == analysis.bestMarket) { return lhs == analysis.bestMarket }
            let l = rank[analysis.listing(for: lhs)?.fit ?? "ok"] ?? 1
            let r = rank[analysis.listing(for: rhs)?.fit ?? "ok"] ?? 1
            if l != r { return l < r }
            return (Platforms.all.firstIndex(of: lhs) ?? 0) < (Platforms.all.firstIndex(of: rhs) ?? 0)
        }
    }

    /// Erwartete Tage bis zum Verkauf auf den Plattformen, auf denen das Inserat online ist.
    static func expectedDays(_ item: SaleItem) -> Int {
        guard let analysis = item.analysis else { return 14 }
        let days = item.posted.compactMap { analysis.quote(for: $0)?.sellDays }.filter { $0 > 0 }
        return min(max(days.min() ?? 14, 3), 45)
    }

    /// Tage seit dem Einstellen bzw. seit der letzten Preisänderung.
    static func daysWaiting(_ item: SaleItem, now: Date = .now) -> Int {
        guard let start = [item.listedAt, item.priceChangedAt].compactMap({ $0 }).max() else { return 0 }
        return max(Calendar.current.dateComponents([.day], from: start, to: now).day ?? 0, 0)
    }

    /// Neuer Preis, wenn sich das Inserat zu lange nicht verkauft; `nil`, wenn eine Senkung nicht sinnvoll ist.
    static func suggestedPriceDrop(_ item: SaleItem, now: Date = .now) -> Double? {
        guard item.stage == .listed, daysWaiting(item, now: now) > expectedDays(item) else { return nil }
        let lower = Money.roundedToFriendly(max(item.askingPrice * 0.9, item.minPrice))
        return lower < item.askingPrice ? lower : nil
    }

    /// Kennzahlen für den Start.
    struct Summary: Equatable {
        var ready = 0
        var listed = 0
        var sold = 0
        var earned: Double = 0
        var openValue: Double = 0
    }

    static func summary(of items: [SaleItem]) -> Summary {
        var result = Summary()
        for item in items {
            switch item.stage {
            case .ready: result.ready += 1; result.openValue += item.askingPrice
            case .listed: result.listed += 1; result.openValue += item.askingPrice
            case .sold, .done: result.sold += 1; result.earned += item.soldPrice
            }
        }
        return result
    }

    /// Eine Aufgabe auf der Startseite.
    struct Action: Identifiable, Equatable {
        enum Kind: Equatable {
            case post(String)
            case lowerPrice(Double)
            case handOver
            case remove(String)
        }

        let item: SaleItem
        let kind: Kind
        var id: String { "\(item.id.uuidString)-\(String(describing: kind))" }

        /// Kleinere Zahl = dringender.
        var priority: Int {
            switch kind {
            case .remove: return 0
            case .handOver: return 1
            case .lowerPrice: return 2
            case .post: return 3
            }
        }

        static func == (lhs: Action, rhs: Action) -> Bool { lhs.id == rhs.id }
    }

    /// Was als Nächstes zu tun ist, das Dringendste zuerst.
    static func actions(for items: [SaleItem], now: Date = .now) -> [Action] {
        var result: [Action] = []
        for item in items {
            switch item.stage {
            case .ready:
                let first = item.analysis.map { orderedPlatforms($0).first ?? "vinted" } ?? "vinted"
                result.append(Action(item: item, kind: .post(first)))
            case .listed:
                if let lower = suggestedPriceDrop(item, now: now) {
                    result.append(Action(item: item, kind: .lowerPrice(lower)))
                }
            case .sold:
                for platform in item.leftToRemove { result.append(Action(item: item, kind: .remove(platform))) }
                result.append(Action(item: item, kind: .handOver))
            case .done:
                for platform in item.leftToRemove { result.append(Action(item: item, kind: .remove(platform))) }
            }
        }
        return result.sorted {
            if $0.priority != $1.priority { return $0.priority < $1.priority }
            return $0.item.createdAt > $1.item.createdAt
        }
    }

    /// Text, der beim Teilen in die Zwischenablage kommt: Titel, Beschreibung, Preis.
    static func clipboardText(title: String, description: String, price: Double, currency: String, platform: String) -> String {
        let priceLine = platform == "kleinanzeigen"
            ? T("copy.price.vb", Money.format(price, currency: currency))
            : T("copy.price", Money.format(price, currency: currency))
        return [title, description, priceLine].filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    /// Antwort-Vorlage mit den Angaben eines Inserats ausfüllen.
    static func fill(_ template: String, item: SaleItem?) -> String {
        let currency = item?.analysis?.currency ?? "EUR"
        let replacements: [String: String] = [
            "[ARTIKEL]": item?.title ?? T("reply.generic.item"),
            "[PREIS]": item.map { Money.format($0.askingPrice, currency: currency) } ?? T("reply.generic.price"),
            "[MINDESTPREIS]": item.map { Money.format($0.minPrice, currency: currency) } ?? T("reply.generic.price")
        ]
        var text = template
        // Steht der Gegenstand am Satzanfang, beginnt er groß ("Das Teil gebe ich ...").
        if text.hasPrefix("[ARTIKEL]"), let name = replacements["[ARTIKEL]"], let first = name.first {
            text = first.uppercased() + name.dropFirst() + text.dropFirst("[ARTIKEL]".count)
        }
        return replacements.reduce(text) { $0.replacingOccurrences(of: $1.key, with: $1.value) }
    }

    /// Inseratspreis je nach Wunsch "schnell weg", "fair" oder "geduldig" (Soll V3).
    static func askingPrice(_ analysis: ListingAnalysis, pace: PriceStrategy) -> Double {
        switch pace {
        case .fair: return initialAskingPrice(analysis)
        case .quick: return Money.roundedToFriendly(max(analysis.price.normalized.low, initialMinPrice(analysis)))
        case .patient: return max(analysis.price.normalized.listingPrice(for: .patient), initialAskingPrice(analysis))
        }
    }

    /// Wie sicher ist der Preis? Unsichere Notiz oder schwache Fotos senken die Stufe.
    static func confidence(_ analysis: ListingAnalysis) -> Confidence {
        var level = 3
        if !analysis.note.isEmpty { level -= 1 }
        if analysis.item.brand.isEmpty && analysis.item.model.isEmpty { level -= 1 }
        if analysis.photoCheck.clampedScore < 50 { level -= 1 }
        switch level {
        case 3...: return .high
        case 2: return .medium
        default: return .low
        }
    }

    /// Bei diesen Arten fragt die App, ob der Gegenstand funktioniert.
    static func asksFunction(_ kind: String) -> Bool {
        ["electronics", "home", "hobby", "kids", "sports", "vehicle_parts", "other"].contains(kind)
    }

    /// Antworten aus "Kurz nachgefragt" als Angaben für die KI.
    static func quickFacts(condition: String?, function: String?, flaws: String?) -> [String: String] {
        var result: [String: String] = [:]
        if let condition { result[T("ask.condition")] = T("condition.\(condition)") }
        if let function { result[T("ask.function")] = T("ask.function.\(function)") }
        if let flaws { result[T("ask.flaws")] = T("ask.flaws.\(flaws)") }
        return result
    }

    /// Wie viele Tage es vom ersten Einstellen bis zum Verkauf gedauert hat.
    static func daysToSell(_ item: SaleItem) -> Int? {
        guard let listed = item.listedAt, let sold = item.soldAt else { return nil }
        return max(Calendar.current.dateComponents([.day], from: listed, to: sold).day ?? 0, 0)
    }
}

/// Fotos der Inserate als Dateien im App-Ordner (nur auf diesem iPhone, nicht in iCloud).
enum PhotoStore {
    private static var root: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("ListingPhotos", isDirectory: true)
    }

    private static func folder(_ id: UUID) -> URL { root.appendingPathComponent(id.uuidString, isDirectory: true) }

    /// Speichert die Fotos in guter Qualität für das Inserat (lange Seite 1600 px, ohne Standortdaten).
    static func save(_ images: [UIImage], for id: UUID) {
        let dir = folder(id)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        var url = root
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? url.setResourceValues(values)
        for (index, image) in images.prefix(4).enumerated() {
            guard let data = ImagePrep.resized(image, maxSide: 1600).jpegData(compressionQuality: 0.85) else { continue }
            try? data.write(to: dir.appendingPathComponent("\(index).jpg"), options: .completeFileProtection)
        }
    }

    static func load(_ id: UUID) -> [UIImage] {
        (0..<4).compactMap { index in
            let url = folder(id).appendingPathComponent("\(index).jpg")
            return (try? Data(contentsOf: url)).flatMap(UIImage.init(data:))
        }
    }

    static func delete(_ id: UUID) {
        try? FileManager.default.removeItem(at: folder(id))
    }

    static func deleteAll() {
        try? FileManager.default.removeItem(at: root)
    }
}
