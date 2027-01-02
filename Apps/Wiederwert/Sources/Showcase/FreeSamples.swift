import SwiftData
import SwiftUI
import UIKit
import PhotoCore

/// Beispielbestand der neuen Gestaltung (`-seedDemo YES -newSurface YES -lookVariant bold`, nur Belegbilder). Jedes Teil hat ein eigenes,
/// passendes Bild. Der Simulator kann nicht freistellen; darum liegen fertige Ausschnitte bei (`Resources/Samples/frei-*.png`, Herkunft in
/// `LIZENZEN.md`). Schnürschuhe und Sakko haben keinen: Ihr Foto schneidet das Teil ab, sie zeigen das runde Foto.
struct FreeSample: Equatable {
    enum State: Equatable {
        case started(Boerse.ID)
        case online(Boerse.ID)
        case sold(Boerse.ID)
    }

    let title: String
    let category: String
    let group: String
    let price: Double
    /// Datei des Ausschnitts und des Fotos (`nil` = Ausschnitt auf hellem Grund als Foto).
    let cutout: String?
    let photo: String?
    let state: State

    /// Name in der Sprache der App.
    var name: String { FreeSamples.name(title) }
}

@MainActor
enum FreeSamples {
    nonisolated static let pullover = "frei-pullover"

    /// Zu sehen neben dem Aran-Pullover, dem noch die Größe fehlt.
    nonisolated static let few: [FreeSample] = [
        FreeSample(title: "Küchenstuhl", category: "Stuhl", group: "other", price: 25, cutout: "frei-stuhl", photo: "show-stuhl", state: .started(.vinted)),
        FreeSample(title: "Taschenuhr", category: "Uhr", group: "other", price: 120, cutout: "frei-uhr", photo: "show-uhr", state: .online(.ebay)),
    ]

    nonisolated static let sold: [FreeSample] = [
        FreeSample(title: "Stoffsneaker", category: "Sneaker", group: "sneakers_shoes", price: 28, cutout: "frei-sneaker", photo: "sample-3",
                   state: .sold(.kleinanzeigen)),
        FreeSample(title: "Handtasche", category: "Tasche", group: "other", price: 55, cutout: "frei-tasche", photo: nil, state: .sold(.vinted)),
    ]

    /// Dazu bei `-shotStock 12` und `30`; mehr verschiedene Bilder gibt es nicht, darum zeigen beide zwölf offene Teile.
    nonisolated static let more: [FreeSample] = [
        FreeSample(title: "Blaues Hemd", category: "Hemd", group: "shirt_blouse", price: 18, cutout: "frei-hemd", photo: nil, state: .started(.kleinanzeigen)),
        FreeSample(title: "Schnürschuhe", category: "Halbschuhe", group: "sneakers_shoes", price: 45, cutout: nil, photo: "sample-2", state: .online(.vinted)),
        FreeSample(title: "Gelbes Kleid", category: "Kleid", group: "dress_skirt", price: 35, cutout: "frei-kleid", photo: nil, state: .online(.vinted)),
        FreeSample(title: "Porzellanvase", category: "Vase", group: "other", price: 90, cutout: "frei-vase", photo: nil, state: .online(.ebay)),
        FreeSample(title: "Dunkelblaue Jeans", category: "Jeans", group: "jeans_trousers", price: 32, cutout: "frei-jeans", photo: nil,
                   state: .started(.vinted)),
        FreeSample(title: "Grauer Schal", category: "Schal", group: "other", price: 15, cutout: "frei-schal", photo: nil, state: .started(.kleinanzeigen)),
        FreeSample(title: "Nadelstreifen-Sakko", category: "Sakko", group: "blazer_suit", price: 40, cutout: nil, photo: "sample-5", state: .started(.vinted)),
        FreeSample(title: "Blaue Chinohose", category: "Hose", group: "jeans_trousers", price: 22, cutout: "frei-chino", photo: nil, state: .online(.vinted)),
        FreeSample(title: "Heller Pullover", category: "Pullover", group: "knitwear", price: 28, cutout: "frei-strick", photo: nil,
                   state: .online(.kleinanzeigen)),
    ]

    /// Die Beispielteile heißen in jeder Sprache richtig; der deutsche Name steht im Code, die Übersetzung unter `sample.name.*`.
    nonisolated static let nameKeys: [String: String] = [
        "Aran-Pullover": "aran",
        "Schnürschuhe": "laceup",
        "Schwarze Sneaker": "blackSneaker",
        "Kroko-Stiefel": "croco",
        "Nadelstreifen-Sakko": "pinstripe",
        "Küchenstuhl": "chair",
        "Taschenuhr": "watch",
        "Stoffsneaker": "canvas",
        "Handtasche": "bag",
        "Blaues Hemd": "shirt",
        "Gelbes Kleid": "dress",
        "Porzellanvase": "vase",
        "Dunkelblaue Jeans": "jeans",
        "Grauer Schal": "scarf",
        "Blaue Chinohose": "chino",
        "Heller Pullover": "knit"
    ]

    nonisolated static func name(_ german: String) -> String {
        nameKeys[german].map { T("sample.name.\($0)") } ?? german
    }

    static var isOn: Bool {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), NewSurface.isOn else { return false }
        return LookVariant.shown(defaults.string(forKey: LookVariant.storageKey) ?? "") == .bold
    }

    static func cutoutData(_ name: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: "png").flatMap { try? Data(contentsOf: $0) }
    }

    /// Nach `fillStockIfRequested`: Das Pullover-Teil bleibt, die übrigen vier werden die Teile des Entwurfs.
    static func apply(context: ModelContext) {
        guard isOn else { return }
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
        let stock = TaskShots.stock ?? ""
        if stock == "moebel" || stock == "geraet", let first = all.first {
            place(stock == "moebel" ? "frei-stuhl" : "frei-uhr", for: first)
        } else if stock != "dunkel", let first = all.first {
            place(pullover, for: first)
        }
        guard ["schaufenster", "12", "30", "moebel", "geraet", "dunkel"].contains(stock), all.count == 5 else { return }
        // Reihenfolge des Beispielbestands: Pullover, Schuhe, Sneaker, Stiefel, Sakko. Steht vorn schon Stuhl oder Uhr, kommt Neues dazu.
        var others = few
        if stock == "moebel" { others[0] = more[0] }
        if stock == "geraet" { others[1] = more[2] }
        become(others[0], all[4], daysBack: 0)
        become(others[1], all[1], daysBack: 0)
        become(sold[0], all[2], daysBack: 4)
        become(sold[1], all[3], daysBack: 6)
        if stock == "12" || stock == "30", let analysis = all[0].analysis {
            for (index, sample) in more.enumerated() {
                let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
                item.createdAt = Calendar.app.date(byAdding: .day, value: -20 - index, to: .now) ?? .now
                context.insert(item)
                become(sample, item, daysBack: 0)
            }
        }
        shape(all[0])
        if UserDefaults.standard.bool(forKey: "shotAllSold") {
            for item in all where !item.stage.isSold {
                item.soldPrice = item.askingPrice
                item.soldAt = soldDate(daysBack: 1)
                item.stage = .done
            }
        }
        context.keep()
    }

    /// Weitere Zustände des ersten Teils: `-shotPiece shoes | trousers` (Größe fehlt), `-shotUnsure brand | condition`,
    /// `-shotNoCutout YES` (Freistellen gelingt nicht, das Foto bleibt).
    private static func shape(_ item: ClosetItem) {
        let defaults = UserDefaults.standard
        if let piece = defaults.string(forKey: "shotPiece"), var analysis = item.analysis {
            let shoes = piece == "shoes"
            let sample = shoes ? sold[0] : more[4]
            analysis.item.title = sample.name
            analysis.item.category = sample.category
            analysis.item.brand = ""
            analysis.item.color = ""
            analysis.itemGroup = sample.group
            analysis.condition.flaws = []
            analysis.listing.title = sample.name
            analysis.price = TaskShots.estimate(around: sample.price)
            item.analysisData = try? JSONEncoder().encode(analysis)
            item.title = sample.name
            item.photo = photo(sample)
            item.scanPhotosData = nil
            item.croppedPhoto = nil
            PriceStep.apply(PriceDecision(askingPrice: sample.price, origin: .own, kind: .negotiable), to: item)
            if let name = sample.cutout { place(name, for: item) }
        }
        if let unsure = defaults.string(forKey: "shotUnsure"), var analysis = item.analysis {
            if unsure == "brand" { analysis.brandConfidence = "low" } else { analysis.condition.grade = "new_with_tags" }
            item.analysisData = try? JSONEncoder().encode(analysis)
        }
        if defaults.bool(forKey: "shotNoCutout"), let source = CutoutSource.data(item) {
            CutoutStore.shared.save(nil, item: item.id, source: source, ticket: CutoutStore.shared.ticket(item.id))
        }
    }

    /// Das Beispiel nach dem Foto ist noch kein gespeichertes Teil: sein Ausschnitt liegt unter der Kennung der Aufnahme.
    static func placeDemo(_ id: UUID, source: Data) {
        guard isOn, let png = cutoutData(pullover) else { return }
        CutoutStore.shared.save(png, item: id, source: source, ticket: CutoutStore.shared.ticket(id))
    }

    /// Verkauft wird immer im laufenden Monat, sonst wäre der Streifen am Monatsanfang leer.
    nonisolated static func soldDate(daysBack: Int, now: Date = .now, calendar: Calendar = .app) -> Date {
        let day = calendar.date(byAdding: .day, value: -daysBack, to: now) ?? now
        guard let start = EarningsPeriod.month.start(now: now, calendar: calendar), day < start else { return day }
        return start
    }

    private static func become(_ sample: FreeSample, _ item: ClosetItem, daysBack: Int) {
        guard var analysis = item.analysis else { return }
        analysis.item.title = sample.name
        analysis.item.category = sample.category
        analysis.item.color = ""
        analysis.item.size = ""
        analysis.itemGroup = sample.group
        analysis.condition.flaws = []
        analysis.listing.title = sample.name
        analysis.price = TaskShots.estimate(around: sample.price)
        item.analysisData = try? JSONEncoder().encode(analysis)
        if Selling.needsSize(analysis) {
            item.analysisData = try? JSONEncoder().encode(PriceStep.withSize(analysis, size: sample.group == "sneakers_shoes" ? "43" : "M"))
        }
        item.title = sample.name
        item.photo = photo(sample)
        item.scanPhotosData = nil
        item.croppedPhoto = nil
        item.useStudioPhoto = false
        item.confirmedFacts = ["size", "condition"]
        item.listings = []
        item.listedBoersenRaw = ""
        item.listedAt = nil
        item.listingReadyAt = .now
        PriceStep.apply(PriceDecision(askingPrice: sample.price, origin: .own, kind: .negotiable), to: item)
        switch sample.state {
        case .started(let id):
            item.stage = .priced
            item.recordHandedOver(id, now: .now, values: [:])
        case .online(let id):
            item.stage = .listed
            item.listedAt = .now
            item.recordListed(id, listed: true, now: .now)
        case .sold(let id):
            item.stage = .done
            item.soldPrice = sample.price + (UserDefaults.standard.bool(forKey: "shotCents") && daysBack == 4 ? 0.5 : 0)
            item.soldAt = soldDate(daysBack: daysBack)
            item.soldPlatformRaw = id.rawValue
        }
        if let name = sample.cutout { place(name, for: item) }
    }

    /// Das Foto des Teils: das Beispielfoto oder der Ausschnitt auf hellem Grund.
    private static func photo(_ sample: FreeSample) -> Data? {
        if let name = sample.photo { return TaskShots.samplePhoto(name) }
        guard let name = sample.cutout, let image = cutoutData(name).flatMap(UIImage.init(data:))?.cgImage else { return nil }
        return ImagePrep.thumbnailJPEG(PhotoStudio.compose(image, backdrop: .lightGray))
    }

    /// Den fertigen Ausschnitt so ablegen, als hätte ihn das iPhone gerechnet.
    private static func place(_ name: String, for item: ClosetItem) {
        guard let png = cutoutData(name), let source = CutoutSource.data(item) else { return }
        CutoutStore.shared.save(png, item: item.id, source: source, ticket: CutoutStore.shared.ticket(item.id))
    }
}
