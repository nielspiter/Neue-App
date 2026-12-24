import Foundation
import SwiftUI
import UIKit
import PhotoCore

/// Testprotokoll zum Tiefensensor (Entscheidung des Inhabers 2.12.2026, 16:16 UTC; Format mit dem Test-Strang
/// abgestimmt): Je Motiv schätzt die Test-Fassung selbst zweimal mit Tiefe und zweimal ohne. Das CSV hält je Schätzung
/// Variante, Tiefen-Text, geschätzte Gramm und kcal (roh und angezeigt) und die Rückfrage fest, je Motiv dazu die
/// gewogenen Gramm, Tellerdurchmesser und das iPhone-Modell. Keine Fotos, keine Namen, kein Ort. Alles bleibt auf dem
/// iPhone, bis der Tester das CSV teilt. Zeigt die Auswertung, dass Tiefe hilft, wird
/// `DepthSetting.defaultOnForDepthDevices` eingeschaltet.
struct DepthTestRun: Codable, Equatable {
    var withDepth: Bool
    /// 1 oder 2 je Variante.
    var repetition: Int
    /// Text, der als `scene_size` mitging (leer ohne Tiefe).
    var depthText: String
    var grams: Double
    var kcalRaw: Double
    var kcalShown: Double
    /// `main_uncertainty` der KI, wie die App sie als Frage stellt („portion“, „plate“, „fat“, „none“).
    var question: String
    /// Antwort des Testers; nur bei der Schätzung, die die App gezeigt hat, sonst leer.
    var answer: String = ""
    /// Die Schätzung, die die App gezeigt hat (die anderen liefen im Hintergrund).
    var shown: Bool = false
}

struct DepthTestMotif: Codable, Identifiable, Equatable {
    var id = UUID()
    var number: Int
    var date: Date
    var deviceModel: String
    var runs: [DepthTestRun] = []
    /// Vom Tester gewogen, in Gramm; `nil`, solange nichts eingegeben ist.
    var weighedGrams: Double? = nil
    var plateCm: Double? = nil
    /// Freiwillig: gewogene Gramm je Bestandteil als Stichworte („Reis 180, Hähnchen 140“).
    var components: String = ""
}

enum DepthTestLog {
    /// Nur in der Test-Fassung (TestFlight oder Entwicklung), nie in der App-Store-Fassung.
    static var isAvailable: Bool {
        // GP-0320: zweite Sperre (Konstante im Quelltext), vor der Einreichung aus.
        guard TestFeatures.inThisBuild else { return false }
        #if DEBUG
        return true
        #else
        return Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
        #endif
    }

    /// Schalter „Testmodus Tiefe“: je Teller-Foto vier Schätzungen statt einer. Ab Werk aus (kostet vier Aufrufe).
    static let modeKey = "gain.depthTest.mode"

    static func isRecording(_ defaults: UserDefaults = .standard) -> Bool {
        isAvailable && defaults.bool(forKey: modeKey)
    }

    /// Je Variante so viele Schätzungen.
    static let repetitions = 2
    static let maxMotifs = 200

    /// Kennung des iPhones, z. B. „iPhone16,1“ (iPhone 15 Pro); im Simulator die simulierte Kennung.
    static var deviceModel: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulated }
        var info = utsname()
        uname(&info)
        let mirror = Mirror(reflecting: info.machine)
        let bytes: [UInt8] = mirror.children.compactMap { ($0.value as? Int8).map { UInt8(bitPattern: $0) } }
        return String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
    }

    // MARK: Messung zwischen Kamera und Ergebnis

    private static let lock = NSLock()
    private static var pending: (sent: String?, reliable: Bool)?

    /// Vom Tiefen-Zusammenhang (`DepthSetting.context`) gerufen, sobald der Kern gemessen hat.
    static func noteReading(sent: String?, reliable: Bool) {
        lock.lock(); defer { lock.unlock() }
        pending = (sent, reliable)
    }

    /// Holt die letzte Messung und vergisst sie, damit das nächste Foto nicht dieselbe bekommt.
    static func takeReading() -> (sent: String?, reliable: Bool)? {
        lock.lock(); defer { lock.unlock() }
        let value = pending
        pending = nil
        return value
    }

    // MARK: Schätzungen je Motiv

    /// Eine Schätzung als Zeile. Gramm sind die Summe der Posten.
    static func run(_ analysis: MealAnalysis, withDepth: Bool, repetition: Int, depthText: String) -> DepthTestRun {
        let grams: Double = analysis.items.reduce(0.0) { $0 + $1.grams }
        let question: PlateQuestion = PlateQuestion.pick(for: analysis, includingSmallPortions: true)
        return DepthTestRun(withDepth: withDepth, repetition: repetition, depthText: withDepth ? depthText : "",
                            grams: grams, kcalRaw: analysis.total.kcal, kcalShown: ApproxDisplay.kcal(analysis.total.kcal),
                            question: question.rawValue)
    }

    /// Welche Schätzungen fehlen noch, nachdem die App eine gezeigt hat? Mit Tiefen-Text: einmal mit, zweimal ohne;
    /// ohne Tiefen-Text (kein LiDAR, Messung unsicher oder Schalter aus): nur einmal ohne.
    static func missingRuns(shownWithDepth: Bool) -> [(withDepth: Bool, repetition: Int)] {
        var result: [(withDepth: Bool, repetition: Int)] = []
        for withDepth in (shownWithDepth ? [true, false] : [false]) {
            let start: Int = withDepth == shownWithDepth ? 2 : 1
            guard start <= repetitions else { continue }
            for repetition in start...repetitions { result.append((withDepth, repetition)) }
        }
        return result
    }

    /// Zusammenhang einer zusätzlichen Schätzung. `test_run` macht jede Schätzung einzeln (sonst käme die gespeicherte
    /// Antwort zurück); der Vermittler gibt den Schlüssel nicht an die KI weiter.
    static func context(base: [String: String], withDepth: Bool, depthText: String, repetition: Int) -> [String: String] {
        var context = base
        context.removeValue(forKey: DepthSetting.contextKey)
        if withDepth && !depthText.isEmpty { context[DepthSetting.contextKey] = depthText }
        context["test_run"] = "\(withDepth ? "d" : "n")\(repetition)"
        return context
    }

    // MARK: Speicher (Datei auf dem iPhone)

    static var fileURL: URL {
        let base: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("gain-depth-test.json")
    }

    static func load(from url: URL = fileURL) -> [DepthTestMotif] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([DepthTestMotif].self, from: data)) ?? []
    }

    static func save(_ motifs: [DepthTestMotif], to url: URL = fileURL) {
        let kept: [DepthTestMotif] = Array(motifs.suffix(maxMotifs))
        guard let data = try? JSONEncoder().encode(kept) else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    /// Neues Motiv mit der nächsten Nummer.
    static func newMotif(date: Date = .now, in url: URL = fileURL) -> DepthTestMotif {
        let next: Int = (load(from: url).map(\.number).max() ?? 0) + 1
        return DepthTestMotif(number: next, date: date, deviceModel: deviceModel)
    }

    /// Motiv speichern oder ersetzen (gleiche Kennung).
    static func upsert(_ motif: DepthTestMotif, in url: URL = fileURL) {
        var all: [DepthTestMotif] = load(from: url)
        if let index = all.firstIndex(where: { $0.id == motif.id }) { all[index] = motif } else { all.append(motif) }
        save(all, to: url)
    }

    static func update(_ id: UUID, in url: URL = fileURL, _ change: (inout DepthTestMotif) -> Void) {
        var all: [DepthTestMotif] = load(from: url)
        guard let index = all.firstIndex(where: { $0.id == id }) else { return }
        change(&all[index])
        save(all, to: url)
    }

    static func clear(_ url: URL = fileURL) {
        try? FileManager.default.removeItem(at: url)
    }

    // MARK: Export

    static let csvColumns: [String] = [
        "motiv", "variante", "wiederholung", "gezeigt", "tiefen_text", "modell_rezept", "gramm_geschaetzt", "kcal_roh",
        "kcal_angezeigt", "rueckfrage", "antwort", "gewogen_g", "bestandteile_gewogen", "teller_cm", "iphone", "datum"
    ]
    static var csvHeader: String { csvColumns.joined(separator: ";") }

    /// CSV mit Semikolon, Punkt als Dezimalzeichen, Texte in Anführungszeichen; eine Zeile je Schätzung.
    /// `modell_rezept` bleibt leer: Modell und Rezept-Stand meldet nur der Vermittler, die App sieht sie nicht.
    static func csv(_ motifs: [DepthTestMotif]) -> String {
        let formatter = ISO8601DateFormatter()
        var lines: [String] = [csvHeader]
        for m in motifs {
            let weighed: String = m.weighedGrams.map { String(Int($0.rounded())) } ?? ""
            let plate: String = m.plateCm.map { String(Int($0.rounded())) } ?? ""
            for r in m.runs {
                let fields: [String] = [
                    String(m.number), r.withDepth ? "mit" : "ohne", String(r.repetition), r.shown ? "1" : "0",
                    quoted(r.depthText), "", String(Int(r.grams.rounded())), String(Int(r.kcalRaw.rounded())),
                    String(Int(r.kcalShown.rounded())), r.question, quoted(r.answer), weighed, quoted(m.components), plate,
                    quoted(m.deviceModel), formatter.string(from: m.date)
                ]
                lines.append(fields.joined(separator: ";"))
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func quoted(_ text: String) -> String {
        "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Schreibt die CSV in den temporären Ordner und gibt die Adresse zum Teilen zurück.
    static func exportFile(_ motifs: [DepthTestMotif]) -> URL? {
        let url: URL = FileManager.default.temporaryDirectory.appendingPathComponent("gainplate-tiefe-test.csv")
        do {
            try csv(motifs).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    // MARK: Ablauf nach dem gezeigten Ergebnis

    /// Legt das Motiv mit der gezeigten Schätzung an und holt die fehlenden im Hintergrund. Zählt nicht zur
    /// Tagesgrenze (nur Test-Fassung, eigener Schalter). Gibt die Kennung des Motivs zurück.
    @MainActor
    static func record(shown analysis: MealAnalysis, image: UIImage, depthText: String?, core: CoreServices) -> UUID {
        let text: String = depthText ?? ""
        let shownWithDepth: Bool = !text.isEmpty
        var motif = newMotif()
        var first = run(analysis, withDepth: shownWithDepth, repetition: 1, depthText: text)
        first.shown = true
        motif.runs = [first]
        upsert(motif)
        let id: UUID = motif.id
        let base: [String: String] = [:]
        guard let jpeg = ImagePrep.uploadJPEG(image) else { return id }
        let client = core.analysis
        Task {
            for missing in missingRuns(shownWithDepth: shownWithDepth) {
                let context = Self.context(base: base, withDepth: missing.withDepth, depthText: text,
                                           repetition: missing.repetition)
                guard let result = try? await client.analyze(MealAnalysis.self, imageJPEG: jpeg, context: context) else {
                    continue
                }
                let row = run(result, withDepth: missing.withDepth, repetition: missing.repetition, depthText: text)
                update(id) { $0.runs.append(row) }
            }
        }
        return id
    }
}

/// Liste des Testprotokolls: je Motiv die Schätzungen und Felder für Gewicht, Teller und Bestandteile; Teilen als CSV.
struct DepthTestLogView: View {
    @AppStorage(DepthTestLog.modeKey) private var recording = false
    @State private var motifs: [DepthTestMotif] = DepthTestLog.load()

    var body: some View {
        List {
            Section {
                Toggle(T("dlog.mode"), isOn: $recording)
            } footer: {
                Text(T("dlog.mode.d"))
            }
            if motifs.isEmpty {
                Text(T("dlog.empty")).foregroundStyle(Color.surfaceSecondary)
            } else {
                Section {
                    if let url = DepthTestLog.exportFile(motifs) {
                        ShareLink(item: url) { Label(T("dlog.export"), systemImage: "square.and.arrow.up") }
                    }
                }
                Section {
                    ForEach($motifs) { $motif in
                        row($motif)
                    }
                }
                Section {
                    Button(T("dlog.clear"), role: .destructive) {
                        motifs = []
                        DepthTestLog.clear()
                    }
                }
            }
        }
        .navigationTitle(T("dlog.title"))
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { motifs = DepthTestLog.load() }
        .onAppear { motifs = DepthTestLog.load() }
        .onChange(of: motifs) { _, new in
            // Nur die Eingaben des Testers zurückschreiben; Schätzungen, die inzwischen dazukamen, bleiben.
            for m in new {
                DepthTestLog.update(m.id) {
                    $0.weighedGrams = m.weighedGrams
                    $0.plateCm = m.plateCm
                    $0.components = m.components
                }
            }
        }
    }

    private func row(_ motif: Binding<DepthTestMotif>) -> some View {
        let m: DepthTestMotif = motif.wrappedValue
        let with: Int = m.runs.filter(\.withDepth).count
        let without: Int = m.runs.count - with
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("dlog.motif", String(m.number))).font(GPText.section.font)
            Text(m.date.formatted(date: .abbreviated, time: .shortened))
                .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            Text(T("dlog.runs", String(with), String(without)))
                .font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
            numberField(T("dlog.weight"), value: motif.weighedGrams)
            numberField(T("dlog.plate"), value: motif.plateCm)
            TextField(T("dlog.components"), text: motif.components, axis: .vertical)
                .font(GPText.caption.font)
                .lineLimit(1...3)
        }
    }

    private func numberField(_ title: String, value: Binding<Double?>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 100)
        }
    }
}
