import Foundation
import SwiftUI
import PhotoCore

/// Testprotokoll zum Tiefensensor (Entscheidung des Inhabers 2.12.2026, 16:16 UTC): In der Test-Fassung hält GainPlate
/// zu jedem Teller-Foto fest, ob mit oder ohne Tiefe geschätzt wurde, den Tiefen-Text, die Schätzung und das Gewicht,
/// das der Tester selbst gewogen hat. Damit lässt sich prüfen, ob die Tiefe die Schätzung verbessert (dann wird
/// `DepthSetting.defaultOnForDepthDevices` eingeschaltet). Alles bleibt auf dem iPhone, bis der Tester es teilt.
struct DepthTestEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var withDepth: Bool
    /// Text, der als `scene_size` mitging (leer ohne verlässliche Messung).
    var depthText: String
    var mealName: String
    var estimateKcal: Double
    var estimateProtein: Double
    var estimateGrams: Double
    /// „Reis 180 g; Hähnchen 150 g“.
    var items: String
    /// Vom Tester gewogen, in Gramm; `nil`, solange nichts eingegeben ist.
    var weighedGrams: Double?
}

enum DepthTestLog {
    /// Nur in der Test-Fassung (TestFlight oder Entwicklung), nie in der App-Store-Fassung.
    static var isAvailable: Bool {
        #if DEBUG
        return true
        #else
        return Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
        #endif
    }

    static let maxEntries = 500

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

    /// Eintrag aus einer Teller-Schätzung. „Mit Tiefe“ heißt: Der Größen-Text ging wirklich mit.
    static func entry(for analysis: MealAnalysis, reading: (sent: String?, reliable: Bool)?, date: Date = .now) -> DepthTestEntry {
        let sent: String = reading?.sent ?? ""
        let grams: Double = analysis.items.reduce(0.0) { $0 + $1.grams }
        let items: String = analysis.items.map { "\($0.name) \(Int($0.grams.rounded())) g" }.joined(separator: "; ")
        return DepthTestEntry(date: date, withDepth: !sent.isEmpty, depthText: sent, mealName: analysis.mealName,
                              estimateKcal: analysis.total.kcal, estimateProtein: analysis.total.protein,
                              estimateGrams: grams, items: items, weighedGrams: nil)
    }

    // MARK: Speicher (Datei auf dem iPhone)

    static var fileURL: URL {
        let base: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("gain-depth-test-log.json")
    }

    static func load(from url: URL = fileURL) -> [DepthTestEntry] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([DepthTestEntry].self, from: data)) ?? []
    }

    static func save(_ entries: [DepthTestEntry], to url: URL = fileURL) {
        let kept: [DepthTestEntry] = Array(entries.suffix(maxEntries))
        guard let data = try? JSONEncoder().encode(kept) else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    static func append(_ entry: DepthTestEntry, to url: URL = fileURL) {
        var all: [DepthTestEntry] = load(from: url)
        all.append(entry)
        save(all, to: url)
    }

    // MARK: Export

    static let csvHeader = "datum;mit_tiefe;tiefen_text;gericht;schaetzung_kcal;schaetzung_eiweiss_g;schaetzung_gramm;gewogen_g;lebensmittel"

    /// CSV mit Semikolon (Excel in DE/AT/CH), Punkt als Dezimalzeichen, Felder in Anführungszeichen.
    static func csv(_ entries: [DepthTestEntry]) -> String {
        let formatter = ISO8601DateFormatter()
        var lines: [String] = [csvHeader]
        for e in entries {
            let weighed: String = e.weighedGrams.map { String(Int($0.rounded())) } ?? ""
            let fields: [String] = [
                formatter.string(from: e.date), e.withDepth ? "1" : "0", quoted(e.depthText), quoted(e.mealName),
                String(Int(e.estimateKcal.rounded())), String(Int(e.estimateProtein.rounded())),
                String(Int(e.estimateGrams.rounded())), weighed, quoted(e.items)
            ]
            lines.append(fields.joined(separator: ";"))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func quoted(_ text: String) -> String {
        "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Schreibt die CSV in den temporären Ordner und gibt die Adresse zum Teilen zurück.
    static func exportFile(_ entries: [DepthTestEntry]) -> URL? {
        let url: URL = FileManager.default.temporaryDirectory.appendingPathComponent("gainplate-tiefe-test.csv")
        do {
            try csv(entries).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}

/// Liste des Testprotokolls: je Foto Schätzung und ein Feld für das gewogene Gewicht; Teilen als CSV.
struct DepthTestLogView: View {
    @State private var entries: [DepthTestEntry] = DepthTestLog.load()

    var body: some View {
        List {
            if entries.isEmpty {
                Text(T("dlog.empty")).foregroundStyle(.secondary)
            } else {
                Section {
                    if let url = DepthTestLog.exportFile(entries) {
                        ShareLink(item: url) { Label(T("dlog.export"), systemImage: "square.and.arrow.up") }
                    }
                }
                Section {
                    ForEach($entries) { $entry in
                        row($entry)
                    }
                }
                Section {
                    Button(T("dlog.clear"), role: .destructive) {
                        entries = []
                        DepthTestLog.save([])
                    }
                }
            }
        }
        .navigationTitle(T("dlog.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: entries) { _, new in DepthTestLog.save(new) }
    }

    private func row(_ entry: Binding<DepthTestEntry>) -> some View {
        let e: DepthTestEntry = entry.wrappedValue
        return VStack(alignment: .leading, spacing: 4) {
            Text(e.mealName).font(GPText.section.font)
            Text(e.date.formatted(date: .abbreviated, time: .shortened))
                .font(GPText.caption.font).foregroundStyle(.secondary)
            Text(e.withDepth ? T("dlog.withDepth") : T("dlog.withoutDepth"))
                .font(GPText.caption.font).foregroundStyle(.secondary)
            if !e.depthText.isEmpty {
                Text(e.depthText).font(GPText.caption.font).foregroundStyle(.secondary)
            }
            Text(T("dlog.estimate", Units.energyText(e.estimateKcal), String(Int(e.estimateGrams.rounded()))))
                .font(GPText.caption.font.monospacedDigit())
            HStack {
                Text(T("dlog.weight"))
                Spacer()
                TextField("0", value: entry.weighedGrams, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 100)
            }
        }
    }
}
