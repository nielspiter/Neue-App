import Foundation
import SwiftData
import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

// Sichern und Wiederherstellen des Fangbuchs. Alles bleibt in der Hand des Nutzers: Die Datei entsteht auf dem iPhone und
// wird nur dort abgelegt, wo der Nutzer sie im Apple-Dateifenster hinlegt. Kein Server, keine Zwischendatei der App.

/// Ein Fang in der Sicherungsdatei: alle Felder von `Catch`.
struct CatchRecord: Codable, Equatable {
    var uid: String
    var date: Date
    var species: String
    var speciesID: String
    var latinName: String
    var confidence: String
    var alternativesRaw: String
    var regionRaw: String
    var lengthCm: Double
    var measured: Bool
    var weightG: Double
    var baitRaw: String
    var water: String
    var released: Bool
    var note: String
    var rig: String
    var minSizeCm: Double
    var weatherTempC: Double?
    var pressureHPa: Double?
    var skyRaw: String
    var pressureTrendRaw: String
    var weatherAuto: Bool
    var latitude: Double?
    var longitude: Double?
    /// Seit 28.12.2026. In älteren Sicherungen fehlen beide, sie bleiben darum lesbar.
    var placeFromPhoto: Bool?
    var autoDate: Date?
    /// Fehlt in Sicherungen vor der Ortszeit des Gewässers; dann folgt sie aus Ort und Region.
    var zoneID: String?
    var verdictRaw: String
    var analysisData: Data?
    var photo: Data?

    init(_ item: Catch) {
        uid = item.uid
        date = item.date
        species = item.species
        speciesID = item.speciesID
        latinName = item.latinName
        confidence = item.confidence
        alternativesRaw = item.alternativesRaw
        regionRaw = item.regionRaw
        lengthCm = item.lengthCm
        measured = item.measured
        weightG = item.weightG
        baitRaw = item.baitRaw
        water = item.water
        released = item.released
        note = item.note
        rig = item.rig
        minSizeCm = item.minSizeCm
        weatherTempC = item.weatherTempC
        pressureHPa = item.pressureHPa
        skyRaw = item.skyRaw
        pressureTrendRaw = item.pressureTrendRaw
        weatherAuto = item.weatherAuto
        latitude = item.latitude
        longitude = item.longitude
        placeFromPhoto = item.placeFromPhoto
        autoDate = item.autoDate
        zoneID = item.zoneID
        verdictRaw = item.verdictRaw
        analysisData = item.analysisData
        photo = item.photo
    }

    func makeCatch() -> Catch {
        let id = FishSpecies(rawValue: speciesID) ?? .other
        let item = Catch(analysis: .manual(species: id, name: species, lengthCm: lengthCm),
                         region: FishingRegion(rawValue: regionRaw) ?? .other, lengthCm: lengthCm, measured: measured,
                         bait: Bait(rawValue: baitRaw) ?? .other, water: water, released: released, photo: photo, date: date)
        if !uid.isEmpty { item.uid = uid }
        item.species = species
        item.speciesID = speciesID
        item.latinName = latinName
        item.confidence = confidence
        item.alternativesRaw = alternativesRaw
        item.weightG = weightG
        item.note = note
        item.rig = rig
        item.weatherTempC = weatherTempC
        item.pressureHPa = pressureHPa
        item.skyRaw = skyRaw
        item.pressureTrendRaw = pressureTrendRaw
        item.weatherAuto = weatherAuto
        item.latitude = latitude
        item.longitude = longitude
        item.placeFromPhoto = placeFromPhoto ?? false
        item.autoDate = autoDate
        if let zoneID { item.zoneID = zoneID }
        item.analysisData = analysisData
        // Nicht das alte Urteil übernehmen, sondern mit der heutigen Tabelle neu rechnen.
        item.refreshVerdict()
        return item
    }

    /// Gleicher Fang? Zuerst über die Kennung, bei alten Fängen ohne Kennung über den Inhalt.
    static func contentKey(date: Date, speciesID: String, lengthCm: Double) -> String {
        "\(Int((date.timeIntervalSince1970 * 1000).rounded()))|\(speciesID)|\(lengthCm)"
    }
}

/// Inhalt der Sicherungsdatei.
struct BackupFile: Codable {
    static let appName = "finmetra"
    static let currentVersion = 1

    var app: String
    var version: Int
    var created: Date
    var catches: [CatchRecord]
    var clubRules: [String: ClubRule]
    /// Antworten aus dem Fragebogen: Bundesland, Zielfische, Köder.
    var region: String
    var targets: [String]
    var baits: [String]
}

enum CatchBackup {
    enum BackupError: Error { case notOurs, tooNew }

    struct Outcome: Equatable {
        var added: Int
        var skipped: Int
    }

    static func make(_ catches: [Catch], profile: AnglerProfile, clubRules: [String: ClubRule] = ClubRules.all(),
                     now: Date = .now) -> BackupFile {
        BackupFile(app: BackupFile.appName, version: BackupFile.currentVersion, created: now,
                   catches: catches.map(CatchRecord.init), clubRules: clubRules, region: profile.region.rawValue,
                   targets: profile.targets.map(\.rawValue), baits: profile.baits.map(\.rawValue))
    }

    static func encode(_ file: BackupFile) throws -> Data { try JSONEncoder().encode(file) }

    static func decode(_ data: Data) throws -> BackupFile {
        struct Head: Decodable { var app: String; var version: Int }
        guard let head = try? JSONDecoder().decode(Head.self, from: data), head.app == BackupFile.appName else {
            throw BackupError.notOurs
        }
        guard head.version <= BackupFile.currentVersion else { throw BackupError.tooNew }
        return try JSONDecoder().decode(BackupFile.self, from: data)
    }

    /// Fänge einlesen. Vorhandene bleiben unverändert, Doppelte werden übersprungen.
    static func restore(_ file: BackupFile, into context: ModelContext,
                        commit: (ModelContext) throws -> Void = { try $0.save() }) throws -> Outcome {
        let existing = try context.fetch(FetchDescriptor<Catch>())
        var ids = Set(existing.map(\.uid).filter { !$0.isEmpty })
        var contents = Set(existing.filter { $0.uid.isEmpty }.map {
            CatchRecord.contentKey(date: $0.date, speciesID: $0.speciesID, lengthCm: $0.lengthCm)
        })
        var added: [Catch] = []
        for record in file.catches {
            let content = CatchRecord.contentKey(date: record.date, speciesID: record.speciesID, lengthCm: record.lengthCm)
            if !record.uid.isEmpty, ids.contains(record.uid) { continue }
            if contents.contains(content) { continue }
            let item = record.makeCatch()
            context.insert(item)
            added.append(item)
            ids.insert(item.uid)
            if record.uid.isEmpty { contents.insert(content) }
        }
        do {
            try commit(context)
        } catch {
            for item in added { context.delete(item) }
            throw error
        }
        return Outcome(added: added.count, skipped: file.catches.count - added.count)
    }

    /// Fänge aus älteren Fassungen bekommen eine Kennung, bevor sie gesichert werden.
    static func assignMissingIDs(context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        for item in all where item.uid.isEmpty { item.uid = UUID().uuidString }
        if context.hasChanges { try? context.save() }
    }

    /// Alle Fänge als Tabelle (CSV mit Semikolon, öffnet sich in Numbers und Excel). Ohne Koordinaten und ohne Fotos.
    static func table(_ catches: [Catch], calendar: Calendar? = nil) -> String {
        let head: [String] = [T("detail.date"), T("table.time"), T("table.species"), T("table.cm"), T("result.length.measured"),
                    T("result.log.water"), T("result.log.bait"), T("table.rig"), T("result.log.released"), T("catch.note"), "°C", "hPa"]
        var lines = [head.map(field).joined(separator: ";")]
        for item in catches.sorted(by: { $0.date < $1.date }) {
            let parts = (calendar ?? item.clock).dateComponents([.year, .month, .day, .hour, .minute], from: item.date)
            let day = String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
            let time = String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
            let row: [String] = [
                day, time, plain(item.displaySpecies), item.lengthCm > 0 ? CatchInsights.exact(item.lengthCm) : "", item.lengthMeasured ? "x" : "",
                plain(item.water), item.bait == .other ? "" : item.bait.title, plain(item.rig), item.released ? "x" : "", plain(item.note),
                number(item.weatherTempC), number(item.pressureHPa)
            ]
            lines.append(row.map(field).joined(separator: ";"))
        }
        return lines.joined(separator: "\r\n") + "\r\n"
    }

    /// Mit Kennzeichen am Anfang, damit Excel die Umlaute richtig liest.
    static func tableData(_ catches: [Catch]) -> Data { Data([0xEF, 0xBB, 0xBF]) + Data(TableRegion.adapted(table(catches)).utf8) }

    private static func number(_ value: Double?) -> String {
        guard let value else { return "" }
        return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never).locale(FangLanguage.locale))
    }

    /// Eigener Text, der wie eine Formel beginnt („-2 m tief“, „=…“), bekommt ein Hochkomma, sonst rechnet Excel ihn aus. Nicht für Zahlen.
    private static func plain(_ text: String) -> String {
        guard let first = text.first, "=+-@\t".contains(first) else { return text }
        return "'" + text
    }

    static func field(_ text: String) -> String {
        guard text.contains(where: { $0 == ";" || $0 == "\"" || $0.isNewline }) else { return text }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Dateiname mit Datum, z. B. „Finmetra-Sicherung-2026-12-22“.
    static func fileName(_ word: String, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let parts = FangLanguage.calendar(device: calendar).dateComponents([.year, .month, .day], from: now)
        return "Finmetra-" + word + String(format: "-%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}

/// Datei für Apples Dateifenster (Sicherung oder Tabelle).
struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json, .commaSeparatedText] }
    let data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

/// „Sichern und ausgeben“: Fangliste eines Jahres teilen, Tabelle aller Fänge, Sicherungsdatei anlegen und einlesen.
struct BackupView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]

    private enum Kind { case backup, table }

    @State private var year = WaterTime.calendar.component(.year, from: .now)
    @State private var kind = Kind.backup
    @State private var document: ExportDocument?
    @State private var exporting = false
    @State private var importing = false
    @State private var message: String?

    var body: some View {
        List {
            if !catches.isEmpty {
                listSection
                tableSection
            }
            backupSection
        }
        .labelStyle(.titleOnly)
        .contentMargins(.horizontal, 4, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .fangBackground()
        .fangSubpage(T("backup.title"))
        .onAppear {
            let years = CatchInsights.years(catches)
            if let newest = years.first, !years.contains(year) { year = newest }
        }
        .fileExporter(isPresented: $exporting, document: document,
                      contentType: kind == .backup ? .json : .commaSeparatedText,
                      defaultFilename: CatchBackup.fileName(kind == .backup ? T("backup.file") : T("backup.table.file"))) { result in
            document = nil
            switch result {
            case .success: message = T("backup.saved")
            case .failure: message = T("backup.failed")
            }
        }
        .alert(T("backup.title"), isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.close"), role: .cancel) { message = nil }
        } message: {
            Text(message ?? "")
        }
    }

    private var listSection: some View {
        Section {
            Picker(T("backup.year"), selection: $year) {
                ForEach(CatchInsights.years(catches), id: \.self) { Text(verbatim: String($0)).tag($0) }
            }
            .tint(FangStyle.sub)
            ShareLink(item: CatchInsights.seasonList(catches, year: year)) {
                Label(T("log.export"), systemImage: "square.and.arrow.up")
            }
        } footer: {
            Text(T("log.export.hint"))
        }
    }

    private var tableSection: some View {
        Section {
            Button {
                export(.table) { CatchBackup.tableData(catches) }
            } label: {
                Label(T("backup.table"), systemImage: "tablecells")
            }
        } footer: {
            Text(T("backup.table.hint"))
        }
    }

    private var backupSection: some View {
        Section {
            if !catches.isEmpty {
                Button {
                    CatchBackup.assignMissingIDs(context: context)
                    let profile = AnglerProfile(answers: OnboardingStore.load())
                    export(.backup) { try CatchBackup.encode(CatchBackup.make(catches, profile: profile)) }
                } label: {
                    Label(T("backup.make"), systemImage: "arrow.down.doc")
                }
            }
            Button { importing = true } label: {
                Label(T("backup.restore"), systemImage: "arrow.up.doc")
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url): restore(url)
                case .failure(let error):
                    // Selbst abgebrochen ist kein Fehler.
                    if (error as? CocoaError)?.code != .userCancelled { message = Self.message(reading: error) }
                }
            }
        } footer: {
            Text(T("backup.hint"))
        }
    }

    private func export(_ new: Kind, _ data: () throws -> Data) {
        do {
            document = ExportDocument(data: try data())
            kind = new
            exporting = true
        } catch {
            message = T("backup.failed")
        }
    }

    private func restore(_ url: URL) {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let file: BackupFile
        do {
            file = try CatchBackup.decode(Data(contentsOf: url))
        } catch {
            message = Self.message(reading: error)
            return
        }
        do {
            let wasEmpty = catches.isEmpty
            let outcome = try CatchBackup.restore(file, into: context)
            // Eigene Vereinsregeln und Angaben auf diesem iPhone gehen vor.
            for (key, rule) in file.clubRules {
                if let species = FishSpecies(rawValue: key), ClubRules.rule(for: species) == nil { ClubRules.set(rule, for: species) }
            }
            if wasEmpty {
                var answers = OnboardingStore.load()
                AnglerProfile(region: FishingRegion(rawValue: file.region) ?? .other,
                              targets: file.targets.compactMap(FishSpecies.init(rawValue:)),
                              baits: file.baits.compactMap(Bait.init(rawValue:))).apply(to: &answers)
                OnboardingStore.save(answers)
            }
            Achievements.refreshVerdicts(context: context)
            Achievements.evaluate(context: context, badges: badges)
            message = T("backup.restored", outcome.added, outcome.skipped)
        } catch {
            // Die Datei war lesbar, nur das Speichern auf dem iPhone ist gescheitert.
            message = T("backup.restore.failed")
        }
    }

    /// Meldung, wenn die Datei selbst nicht zu lesen ist.
    static func message(reading error: Error) -> String {
        if case CatchBackup.BackupError.tooNew = error { return T("backup.tooNew") }
        // Der Inhalt passt nicht. Zuerst fragen: Auch dieser Fehler gehört zu Apples Fehlerbereich `CocoaError`.
        if error is DecodingError { return T("backup.unreadable") }
        // Die Datei ging gar nicht erst auf (iCloud ohne Netz, kein Zugriff): Über ihren Inhalt sagt das nichts.
        if error is CocoaError { return T("backup.unopened") }
        return T("backup.unreadable")
    }
}
