import Foundation
import SwiftData
import UIKit
import PhotoCore

/// Muskelgruppen, die die KI bewertet.
enum BodyRegion: String, CaseIterable, Codable {
    case shoulders, chest, back, arms, core, legs, glutes

    /// Auswahl im Fragebogen (Gesäß zählt dort zu den Beinen).
    static let selectable: [BodyRegion] = [.shoulders, .chest, .back, .arms, .core, .legs]

    var title: String {
        switch self {
        case .shoulders: return T("region.shoulders")
        case .chest: return T("region.chest")
        case .back: return T("region.back")
        case .arms: return T("region.arms")
        case .core: return T("region.core")
        case .legs: return T("region.legs")
        case .glutes: return T("region.glutes")
        }
    }

    static func title(for raw: String) -> String {
        BodyRegion(rawValue: raw)?.title ?? raw.capitalized
    }
}

/// Antwort der KI (Format: proxy/src/recipes/physique.ts).
struct PhysiqueAnalysis: Codable, Equatable {
    var usable: Bool
    var issue: String
    var bodyFat: BodyFatRange
    var confidence: String
    var summary: String
    var regions: [RegionRating]
    var strengths: [String]
    var focus: [FocusArea]
    var posture: String
    var changeVsPrevious: String
    var wellbeingFlag: Bool
    var note: String

    enum CodingKeys: String, CodingKey {
        case usable, issue, bodyFat = "body_fat", confidence, summary, regions, strengths, focus, posture
        case changeVsPrevious = "change_vs_previous", wellbeingFlag = "wellbeing_flag", note
    }

    /// Ergebnis zählt nur, wenn ein Mensch gut erkennbar war und eine Spanne geliefert wurde.
    var isUsable: Bool { usable && issue == "none" && bodyFat.high > 0 }

    /// Nur sichtbare Bereiche (Bewertung 1 bis 10), in fester Reihenfolge.
    var visibleRegions: [RegionRating] {
        let order = BodyRegion.allCases.map(\.rawValue)
        return regions
            .filter { $0.score >= 1 }
            .sorted { (order.firstIndex(of: $0.region) ?? 99) < (order.firstIndex(of: $1.region) ?? 99) }
    }

    /// Nur noch intern (alte Check-ins, Schnitt im Speicher). Wird nie als Note angezeigt:
    /// Formwerk vergibt keine Zahl für den ganzen Körper (Messlatte A20, B3.3).
    var formIndex: Double {
        let visible = visibleRegions
        guard !visible.isEmpty else { return 0 }
        return visible.reduce(0) { $0 + min($1.score, 10) } / Double(visible.count)
    }
}

/// Stand einer Muskelgruppe in Worten statt als Note (Soll P1, Messlatte A12).
enum RegionLevel: Int, Comparable {
    case room = 1, balanced, ahead

    init(score: Double) {
        if score >= 7 { self = .ahead } else if score >= 4 { self = .balanced } else { self = .room }
    }

    static func < (a: RegionLevel, b: RegionLevel) -> Bool { a.rawValue < b.rawValue }

    var title: String {
        switch self {
        case .ahead: return T("level.ahead")
        case .balanced: return T("level.balanced")
        case .room: return T("level.room")
        }
    }
}

/// Veränderung zwischen zwei Check-ins in Worten. Eine Note Unterschied gilt als „etwa gleich“:
/// So viel schwankt die Schätzung auch bei unverändertem Körper.
enum Trend {
    case up, same, down

    static let step = 2.0

    init(before: Double, after: Double) {
        let delta = after - before
        if delta >= Self.step { self = .up } else if delta <= -Self.step { self = .down } else { self = .same }
    }

    var title: String {
        switch self {
        case .up: return T("trend.up")
        case .same: return T("trend.same")
        case .down: return T("trend.down")
        }
    }

    var symbol: String {
        switch self {
        case .up: return "arrow.up.right"
        case .same: return "arrow.right"
        case .down: return "arrow.down.right"
        }
    }
}

/// Körperfett-Veränderung in Worten statt „−3,0 %“.
enum BodyFatChange {
    /// „21–25 % → 16–20 %“: am Ergebnis und im Vergleich dieselbe Angabe. Liegt der Unterschied in der Schwankung, steht „etwa gleich“:
    /// Zwei Spannen mit Pfeil sähen dort nach einer Veränderung aus, die ein Foto nicht belegt.
    static func spans(before: BodyFatRange, after: BodyFatRange) -> String {
        spans(before: before, after: after, .changed(step(before: before, after: after)))
    }

    /// Was zwei Fotos über das Körperfett sagen, nach der Bestätigung durch ein weiteres (`PhotoSeries.bodyFat`).
    enum Verdict: Equatable {
        case same
        /// Das Foto zeigt einen Unterschied, aber noch kein zweites.
        case open
        case changed(Int)

        var text: String {
            switch self {
            case .same: return T("bfchange.same")
            case .open: return T("measure.unsure")
            case .changed(let step): return BodyFatChange.text(step)
            }
        }

        var isChange: Bool {
            if case .changed(let step) = self { return step != 0 }
            return false
        }
    }

    static func spans(before: BodyFatRange, after: BodyFatRange, _ verdict: Verdict) -> String {
        verdict.isChange ? before.text + " → " + after.text : verdict.text
    }

    static func text(before: BodyFatRange, after: BodyFatRange) -> String { text(step(before: before, after: after)) }

    static func text(_ step: Int) -> String {
        switch step {
        case -2: return T("bfchange.muchLower")
        case -1: return T("bfchange.lower")
        case 0: return T("bfchange.same")
        case 1: return T("bfchange.higher")
        default: return T("bfchange.muchHigher")
        }
    }

    /// -2 deutlich niedriger … 2 deutlich höher. Solange sich die gezeigten Spannen überlappen oder berühren, 0: Der Wert kann gleich sein.
    static func step(before: BodyFatRange, after: BodyFatRange) -> Int {
        let old = before.shown, new = after.shown
        let gap = new.low > old.high ? new.low - old.high : new.high < old.low ? new.high - old.low : 0
        guard gap != 0 else { return 0 }
        return (gap > 0 ? 1 : -1) * (abs(gap) > 3 ? 2 : 1)
    }
}

struct BodyFatRange: Codable, Equatable {
    var low: Double
    var high: Double

    /// Schmaler zeigt die App nie: Genauer gibt ein Foto es nicht her.
    static let minimumWidth = 4.0

    var mid: Double { (low + high) / 2 }

    /// Spanne, wie sie gezeigt wird: ganze Zahlen, mindestens vier Punkte breit, zwischen 3 und 60.
    var shown: BodyFatRange {
        let ordered = low <= high ? self : BodyFatRange(low: high, high: low)
        let missing = max(0, Self.minimumWidth - (ordered.high - ordered.low))
        let bottom = min(60 - Self.minimumWidth, max(3, (ordered.low - missing / 2).rounded(.down)))
        let top = min(60, max(bottom + Self.minimumWidth, (ordered.high + missing / 2).rounded()))
        return BodyFatRange(low: bottom, high: top)
    }

    var text: String { "\(Int(shown.low))–\(Int(shown.high)) %" }
}

struct RegionRating: Codable, Equatable, Identifiable {
    var id: String { region }
    var region: String
    var score: Double
    var comment: String
}

struct FocusArea: Codable, Equatable, Identifiable {
    var id: String { region }
    var region: String
    var why: String
    var exercises: [String]
}

/// Ein gespeicherter Check-in. Fotos, Körperlinie und Werte liegen nur auf dem iPhone.
@Model
final class CheckIn {
    var id: UUID = UUID()
    var date: Date = Date()
    /// Nur noch für Check-ins aus früheren Fassungen (Foto in der Datenbank). Neu: `photoFile` im geschützten Ordner.
    @Attribute(.externalStorage) var photo: Data?
    @Attribute(.externalStorage) var extraPhotos: Data?
    var photoFile: String = ""
    /// Seite und Rücken, durch Komma getrennt.
    var extraFiles: String = ""
    /// Körperlinie des Fotos von vorn (`BodyOutline`), auf dem iPhone berechnet.
    var outlineData: Data?
    /// Die Linie wurde schon gesucht (auch wenn keine gefunden wurde).
    var outlineChecked: Bool = false
    var bfLow: Double = 0
    var bfHigh: Double = 0
    var formIndex: Double = 0
    /// 0 = nicht eingetragen.
    var weightKg: Double = 0
    /// `nil` = ohne KI gespeichert oder altes Foto eingelesen.
    var analysisData: Data?
    /// Von Hand nachgestellter Ausschnitt im Vergleich (`PhotoNudge`); `nil` = automatisch.
    var nudgeData: Data?

    init(date: Date = .now, photo: Data? = nil, photoFile: String = "", extraFiles: [String] = [], outline: BodyOutline? = nil,
         analysis: PhysiqueAnalysis?, weightKg: Double = 0) {
        self.date = date
        self.photo = photo
        self.photoFile = photoFile
        self.extraFiles = extraFiles.joined(separator: ",")
        self.outlineData = outline.flatMap { try? JSONEncoder().encode($0) }
        self.outlineChecked = outline != nil
        self.bfLow = analysis?.bodyFat.low ?? 0
        self.bfHigh = analysis?.bodyFat.high ?? 0
        self.formIndex = analysis?.formIndex ?? 0
        self.weightKg = weightKg
        self.analysisData = analysis.flatMap { try? JSONEncoder().encode($0) }
    }

    var analysis: PhysiqueAnalysis? {
        guard let analysisData else { return nil }
        return try? JSONDecoder().decode(PhysiqueAnalysis.self, from: analysisData)
    }

    var outline: BodyOutline? {
        guard let outlineData else { return nil }
        return OutlineCache.shared.outline(outlineData)
    }

    var nudge: PhotoNudge {
        get { nudgeData.flatMap { try? JSONDecoder().decode(PhotoNudge.self, from: $0) } ?? PhotoNudge() }
        set { nudgeData = newValue == PhotoNudge() ? nil : try? JSONEncoder().encode(newValue) }
    }

    /// Kleidung nachtragen, wenn jemand bei einem späteren Foto „dasselbe wie an diesem Tag“ antwortet.
    func setOutfit(_ outfit: String) {
        guard var line = outline else { return }
        var capture = line.capture ?? CaptureInfo()
        capture.outfit = outfit
        line.capture = capture
        if let data = try? JSONEncoder().encode(line) { outlineData = data }
    }

    /// Für jeden Vergleich in der App (`PhotoSeries`).
    var bodyPhoto: BodyPhoto { BodyPhoto(date: date, outline: outline) }

    var photoData: Data? { PhotoVault.load(photoFile) ?? photo }

    var extraPhotoData: [Data] {
        let files = extraFileNames.compactMap { PhotoVault.load($0) }
        if !files.isEmpty { return files }
        guard let extraPhotos else { return [] }
        return (try? JSONDecoder().decode([Data].self, from: extraPhotos)) ?? []
    }

    var extraFileNames: [String] { extraFiles.split(separator: ",").map(String.init) }
    var allFileNames: [String] { ([photoFile] + extraFileNames).filter { !$0.isEmpty } }

    var bodyFat: BodyFatRange { BodyFatRange(low: bfLow, high: bfHigh) }
    /// `nil` ohne Auswertung.
    var assessedBodyFat: BodyFatRange? { bfHigh > 0 ? bodyFat : nil }

    func score(for region: String) -> Double? {
        analysis?.regions.first { $0.region == region && $0.score >= 1 }?.score
    }
}

/// Speichern und Löschen von Check-ins samt Fotos, Zwischenspeicher und Linie.
@MainActor
enum CheckInStore {
    /// Kennung zu einer gewählten Kleidung. Hat das ältere Foto noch keine, bekommen beide jetzt dieselbe.
    static func outfit(for option: OutfitOption, in checkIns: [CheckIn], context: ModelContext) -> String {
        if let known = option.outfit { return known }
        let id = OutfitOption.newID()
        checkIns.last { $0.date == option.date }?.setOutfit(id)
        context.keep(tells: false)
        return id
    }

    /// Fotos in den geschützten Ordner schreiben und den Check-in anlegen. Scheitert etwas, bleibt nichts Halbes liegen.
    static func add(images: [UIImage], date: Date = .now, outline: BodyOutline?, analysis: PhysiqueAnalysis?, weightKg: Double = 0,
                    in context: ModelContext) throws {
        var names: [String] = []
        do {
            for (index, image) in images.prefix(3).enumerated() {
                let side: CGFloat = index == 0 ? 1280 : 900
                guard let data = ImagePrep.resized(image, maxSide: side).jpegData(compressionQuality: 0.78) else { throw CocoaError(.fileWriteUnknown) }
                names.append(try PhotoVault.save(data))
            }
            let checkIn = CheckIn(date: date, photoFile: names.first ?? "", extraFiles: Array(names.dropFirst()), outline: outline,
                                  analysis: analysis, weightKg: weightKg)
            context.insert(checkIn)
            do {
                try context.save()
            } catch {
                context.delete(checkIn)
                throw error
            }
        } catch {
            PhotoVault.remove(names)
            throw error
        }
    }

    /// Löscht Eintrag, Fotodateien und die zwischengespeicherten KI-Antworten.
    /// Lässt sich das Löschen nicht sichern, bleibt alles stehen: Ein Eintrag ohne seine Fotos wäre schlimmer.
    static func delete(_ checkIn: CheckIn, in context: ModelContext, saving write: ((ModelContext) throws -> Void)? = nil) {
        let names = checkIn.allFileNames
        context.delete(checkIn)
        guard context.keep(by: write) else { return }
        PhotoVault.remove(names)
        PhotoVault.clearCaches()
        PhotoCache.shared.clear()
        OutlineCache.shared.clear()
    }

    /// `false` = ließ sich nicht löschen. Dann bleibt alles stehen, auch die Fotos, und die App sagt es.
    @discardableResult
    static func deleteEverything(in context: ModelContext, saving write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let isGone = context.keep(by: { store in
            // Einzeln löschen: So verschwinden auch ausgelagerte Fotos aus früheren Fassungen sicher.
            for checkIn in try store.fetch(FetchDescriptor<CheckIn>()) { store.delete(checkIn) }
            for workout in try store.fetch(FetchDescriptor<Workout>()) { store.delete(workout) }
            for measure in try store.fetch(FetchDescriptor<BodyMeasure>()) { store.delete(measure) }
            if let write { try write(store) } else { try store.save() }
        })
        guard isGone else { return false }
        PhotoVault.removeAll()
        PhotoVault.clearCaches()
        PhotoCache.shared.clear()
        OutlineCache.shared.clear()
        return true
    }

    /// Alle Fotos eines Check-ins als Dateien ablegen, ganz oder gar nicht: Gelingt eines nicht (voller Speicher), bleiben sie in der
    /// Datenbank und ziehen beim nächsten Start um.
    static func moveOut(_ photos: [Data], save: (Data) throws -> String, remove: ([String]) -> Void) -> [String]? {
        var names: [String] = []
        do {
            for photo in photos { names.append(try save(photo)) }
        } catch {
            remove(names)
            return nil
        }
        return names.isEmpty ? nil : names
    }

    /// Fotos aus früheren Fassungen in den geschützten Ordner umziehen und fehlende Körperlinien nachziehen.
    /// - Parameter find: sucht die Linie; nur in Tests ersetzt.
    static func bringUpToDate(in context: ModelContext,
                              find: (UIImage) async -> BodyOutline? = { await OutlineVision.outline(from: $0) }) async {
        let all = (try? context.fetch(FetchDescriptor<CheckIn>())) ?? []
        for checkIn in all where checkIn.photoFile.isEmpty {
            guard let old = checkIn.photo, let names = moveOut([old] + checkIn.extraPhotoData, save: { try PhotoVault.save($0) },
                                                               remove: { PhotoVault.remove($0) }) else { continue }
            checkIn.photoFile = names[0]
            checkIn.extraFiles = names.dropFirst().joined(separator: ",")
            checkIn.photo = nil
            checkIn.extraPhotos = nil
            context.keep(tells: false)
        }
        for checkIn in all {
            // Während die vorige Linie gesucht wurde, kann der Nutzer diesen Eintrag gelöscht haben: Dann nichts mehr daraus lesen.
            guard !checkIn.isGone, !checkIn.outlineChecked, let image = checkIn.photoData.flatMap({ UIImage(data: $0) }) else { continue }
            let outline = await find(image)
            guard !checkIn.isGone else { continue }
            checkIn.outlineData = outline.flatMap { try? JSONEncoder().encode($0) }
            checkIn.outlineChecked = true
            try? context.save()
        }
    }
}

/// Hält geladene Fotos kurz im Arbeitsspeicher, damit Listen flüssig bleiben. Schreibt nichts auf die Platte.
final class PhotoCache: @unchecked Sendable {
    static let shared = PhotoCache()
    private let images = NSCache<NSString, UIImage>()

    func image(for checkIn: CheckIn) -> UIImage? {
        let key = checkIn.id.uuidString as NSString
        if let known = images.object(forKey: key) { return known }
        guard let image = checkIn.photoData.flatMap({ UIImage(data: $0) }) else { return nil }
        images.setObject(image, forKey: key)
        return image
    }

    func clear() { images.removeAllObjects() }
}

/// Gelesene Körperlinien im Arbeitsspeicher: Der Vergleich sieht bei jedem Zeichnen alle Fotos durch.
final class OutlineCache: @unchecked Sendable {
    static let shared = OutlineCache()
    private final class Entry {
        let outline: BodyOutline?
        init(_ outline: BodyOutline?) { self.outline = outline }
    }
    private let entries = NSCache<NSData, Entry>()

    func outline(_ data: Data) -> BodyOutline? {
        let key = data as NSData
        if let known = entries.object(forKey: key) { return known.outline }
        let outline = try? JSONDecoder().decode(BodyOutline.self, from: data)
        entries.setObject(Entry(outline), forKey: key)
        return outline
    }

    func clear() { entries.removeAllObjects() }
}

/// Von Hand eingetragenes Gewicht oder Taillenmaß (Maßband), ohne Foto.
@Model
final class BodyMeasure {
    var date: Date = Date()
    /// 0 = nicht eingetragen.
    var weightKg: Double = 0
    var waistCm: Double = 0

    init(date: Date = .now, weightKg: Double = 0, waistCm: Double = 0) {
        self.date = date
        self.weightKg = weightKg
        self.waistCm = waistCm
    }
}

/// Eine erledigte Trainingseinheit.
@Model
final class Workout {
    var date: Date = Date()
    /// Komma-Liste der trainierten Bereiche (kann leer sein).
    var focus: String = ""

    init(date: Date = .now, focus: [String] = []) {
        self.date = date
        self.focus = focus.joined(separator: ",")
    }

    /// Ein zweiter Tipp innerhalb weniger Sekunden meint dieselbe Einheit.
    static func isDoubleTap(last: Date?, now: Date) -> Bool {
        guard let last else { return false }
        let gap = now.timeIntervalSince(last)
        return gap >= 0 && gap < 3
    }
}

extension PhotoSeries {
    /// - Parameter checkIns: ältester zuerst.
    init(_ checkIns: [CheckIn]) { photos = checkIns.map(\.bodyPhoto) }
}

extension LineStory {
    /// - Parameter checkIns: ältester zuerst. `nil`, wenn es noch keine brauchbare Linie gibt.
    init?(_ checkIns: [CheckIn]) { self.init(PhotoSeries(checkIns)) }
}

extension Array where Element == Workout {
    func inWeek(of day: Date, calendar: Calendar = TextLanguage.calendar) -> [Workout] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: day) else { return [] }
        return filter { week.contains($0.date) }
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
extension PersistentModel {
    var isGone: Bool { isDeleted || modelContext == nil }
}
