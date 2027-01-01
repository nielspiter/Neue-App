import SwiftData
import SwiftUI
import UIKit
import PhotoCore

/// Beispiel-Fund (Marienkäfer) in der gewählten Sprache: nur für Bildschirmfotos und Tests.
/// Ohne eingerichteten Vermittler zeigt die App nie ein Beispiel als eigenes Ergebnis, sondern sagt, dass es gerade nicht geht.
enum DemoData {
    /// Beispiel für den Kern: nur im Bildschirmfoto-Lauf (die Schalter gibt es nur in Test-Fassungen).
    static var forShots: Data? { ShotArgs.flag("shotScan") || ShotArgs.flag("seedDemo") ? result() : nil }

    static func result(for language: String = AppLang.effective) -> Data? {
        let name = language == "de" ? "DemoFind" : "DemoFind-\(language)"
        let url = Bundle.main.url(forResource: name, withExtension: "json") ?? Bundle.main.url(forResource: "DemoFind", withExtension: "json")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    static func find(for language: String = AppLang.effective) -> FindAnalysis? {
        result(for: language).flatMap { try? JSONDecoder().decode(FindAnalysis.self, from: $0) }?.cleaned
    }

    /// Bildschirmfotos: `-shotResult harmless` zeigt einen sicher harmlosen Fund, `-shotResult danger` das Schild bei erkannter Gefahr.
    static func shotVariant(of demo: FindAnalysis) -> FindAnalysis {
        guard let shot = ShotArgs.string("shotResult") else { return demo }
        switch shot {
        case "long":
            // Langer Name, damit Umbruch und Schriftgröße zu sehen sind.
            var find = demo
            find.name = "Siebenpunkt-Marienkäferlarve"
            find.displayName = "eine Siebenpunkt-Marienkäferlarve"
            return find.cleaned
        case "plant":
            var find = demo.renamed(to: T("seed.dandelion"))
            find.origin = nil
            find.subjectKind = "plant"
            find.category = FindCategory.plants.rawValue
            find.traits = ["grows", "alive", "outdoors"]
            find.confidence = Certainty.fairlySure.rawValue
            return find.cleaned
        case "unclear":
            var find = demo
            find.subjectKind = "unclear"
            return find.cleaned
        default:
            break
        }
        var find = demo.renamed(to: T(shot == "danger" ? "seed.battery" : "seed.chair"))
        find.origin = nil
        find.subjectKind = "thing"
        find.traits = []
        find.confidence = Certainty.sure.rawValue
        find.category = (shot == "danger" ? FindCategory.tech : .home).rawValue
        find.safety = (shot == "danger" ? SafetyLevel.askAdult : .none).rawValue
        return find.cleaned
    }

    static var shotSticker: String {
        switch ShotArgs.string("shotResult") {
        case "danger": return "battery"
        case "harmless": return "chair"
        case "plant": return "dandelion"
        default: return "ladybird"
        }
    }

    /// Echtes, frei nutzbares Foto (Herkunft: Resources/DemoPhotos/LIZENZEN.md).
    static func photo(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    }

    /// Von Hand freigestelltes Motiv.
    static func sticker(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: "cut-\(name)", withExtension: "png")
            .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:)).map(StickerMaker.fitted)
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab album`).
@MainActor
enum ScreenshotSupport {
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard ShotArgs.flag("seedDemo"), let demo = DemoData.find() else { return }
        // Immer frisch: Die Beispiele ersetzen alles, was vorher im Bau lag (auch das vorige Bildschirmfoto).
        for find in (try? context.fetch(FetchDescriptor<Find>())) ?? [] { context.delete(find) }
        PendingPhotos.clear()
        DailyAllowance.clear()
        QuizLog.clear()
        MissionLog.clear()
        if !ParentConsent.isGiven, !ShotArgs.flag("shotConsent") { ParentConsent.give(core: nil) }
        struct Sample {
            let id: String
            let kind: FindCategory
            let traits: [String]
            let daysAgo: Int
        }
        let samples = [
            Sample(id: "dandelion", kind: .plants, traits: ["grows", "alive", "outdoors", "round", "soft"], daysAgo: 1),
            Sample(id: "cat", kind: .animals, traits: ["alive", "soft", "has_legs"], daysAgo: 1),
            Sample(id: "watch", kind: .tech, traits: ["made_of_metal", "round", "shiny"], daysAgo: 3),
            Sample(id: "chair", kind: .home, traits: ["indoors", "has_legs"], daysAgo: 5),
            Sample(id: "perch", kind: .animals, traits: ["alive", "lives_in_water"], daysAgo: 9)
        ]
        func insert(_ analysis: FindAnalysis, sticker: String, daysAgo: Int) {
            let find = Find(analysis: analysis, photo: DemoData.sticker(sticker)?.pngData())
            find.date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
            find.firstDate = find.date
            find.quizAsked = 3
            find.quizCorrect = daysAgo % 2 == 0 ? 3 : 2
            context.insert(find)
        }
        for sample in samples {
            var analysis = demo.renamed(to: T("seed.\(sample.id)"))
            analysis.safety = SafetyLevel.none.rawValue
            analysis.category = sample.kind.rawValue
            analysis.traits = sample.traits
            analysis.subjectKind = sample.kind == .animals ? "animal" : sample.kind == .plants ? "plant" : "thing"
            analysis.confidence = (sample.id == "chair" ? Certainty.sure : .fairlySure).rawValue
            analysis.origin = nil
            insert(analysis, sticker: sample.id, daysAgo: sample.daysAgo)
        }
        // `-shotBefore YES`: Der Käfer von heute fehlt noch, die Aufgabe ist offen.
        if !ShotArgs.flag("shotBefore") {
            insert(demo, sticker: "ladybird", daysAgo: 0)
            DailyAllowance.record()
        }
        for right in [true, true, false, true, true] { QuizLog.record(right: right) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Funde aus älteren Fassungen einmal nach den heutigen Regeln umschreiben: Name, Schutzstufe und Texte.
enum FindRules {
    static let version = 5
    private static let key = "kids.findRules"

    @MainActor
    static func applyOnce(context: ModelContext, defaults: UserDefaults = .standard) {
        guard defaults.integer(forKey: key) < version, let finds = try? context.fetch(FetchDescriptor<Find>()) else { return }
        for find in finds { find.applyRules() }
        do {
            try context.save()
            defaults.set(version, forKey: key)
        } catch {
            // Beim nächsten Start noch einmal; gezeigt wird ohnehin immer `Find.analysis` nach den heutigen Regeln.
        }
    }
}

/// Fotos, die ohne Internet entstanden sind: höchstens fünf, nur auf diesem iPhone, bis der Fuchs sie angeschaut hat.
enum PendingPhotos {
    static let limit = 5

    private static var folder: URL {
        URL.applicationSupportDirectory.appending(path: "wartende-fotos", directoryHint: .isDirectory)
    }

    static func all() -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.pathExtension == "jpg" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    /// `false`, wenn schon fünf Fotos warten oder das Speichern scheitert.
    @discardableResult
    static func add(_ image: UIImage, now: Date = .now) -> Bool {
        guard all().count < limit, let data = ImagePrep.uploadJPEG(image) else { return false }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let name = String(format: "%013.0f.jpg", now.timeIntervalSince1970 * 1000)
            // Bei gesperrtem iPhone verschlüsselt und nicht im Backup: Das ist noch das ganze Foto.
            try data.write(to: folder.appending(path: name), options: [.atomic, .completeFileProtection])
            var place = folder
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? place.setResourceValues(values)
            return true
        } catch {
            return false
        }
    }

    static func remove(_ url: URL) { try? FileManager.default.removeItem(at: url) }
    static func clear() { try? FileManager.default.removeItem(at: folder) }
}
