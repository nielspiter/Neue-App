import Foundation
import PhotoCore
import SwiftUI

/// Tagebuch und Gewicht als Tabelle (CSV) zum Mitnehmen, immer frei, auch ohne Abo (Messlatte A17).
struct DiaryExport {
    let csv: String
    var fileName = "\(AppName.display).csv"

    /// Zeitraum der Tabelle (Vorlage MacroFactor „Datenexport“): letzte 7 oder 30 Tage oder alles.
    enum Period: String, CaseIterable, Identifiable {
        case week, month, all
        var id: String { rawValue }
        /// Anzahl Kalendertage einschließlich heute; nil = alles.
        var days: Int? {
            switch self {
            case .week: return 7
            case .month: return 30
            case .all: return nil
            }
        }
        var title: String {
            switch self {
            case .week: return T("export.period.week")
            case .month: return T("export.period.month")
            case .all: return T("export.period.all")
            }
        }
    }

    /// Schnell = eine Zeile je Tag (Summen), ausführlich = jede Mahlzeit und jede Wiegung.
    enum Style: String, CaseIterable, Identifiable {
        case quick, detailed
        var id: String { rawValue }
        var title: String { self == .quick ? T("export.style.quick") : T("export.style.detailed") }
    }

    /// Erster Tag, der im Zeitraum noch mitzählt (Tagesbeginn); nil = alles.
    static func start(of period: Period, now: Date = .now, calendar: Calendar = .app) -> Date? {
        guard let days = period.days else { return nil }
        return calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now))
    }

    static func make(meals: [Meal], weights: [WeightEntry], period: Period, style: Style,
                     now: Date = .now, calendar: Calendar = .app) -> DiaryExport {
        let from = start(of: period, now: now, calendar: calendar)
        let m = from.map { f in meals.filter { $0.date >= f } } ?? meals
        let w = from.map { f in weights.filter { $0.date >= f } } ?? weights
        var export = style == .quick ? daily(meals: m, weights: w, calendar: calendar) : make(meals: m, weights: w, timeZone: calendar.timeZone)
        export.fileName = "\(AppName.display)-\(style.rawValue)-\(period.rawValue).csv"
        return export
    }

    /// Eine Zeile je Tag mit Mahlzeit oder Wiegung: Summen mit Spanne (eine Schätzung bleibt eine Spanne),
    /// Anzahl der Mahlzeiten und das letzte Gewicht des Tages.
    static func daily(meals: [Meal], weights: [WeightEntry], calendar: Calendar = .app) -> DiaryExport {
        var lines = ["\(T("export.col.date"));kcal;\(T("export.col.low"));\(T("export.col.high"));\(T("macro.protein")) g;\(T("export.col.proteinLow"));\(T("export.col.proteinHigh"));\(T("macro.carbs")) g;\(T("macro.fat")) g;\(T("export.col.meals"));kg"]
        let days = Set(meals.map { calendar.startOfDay(for: $0.date) } + weights.map { calendar.startOfDay(for: $0.date) })
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        // Einmal nach Tag gruppieren: sonst durchsucht jeder Tag die ganze Geschichte (ein Jahr = viele Sekunden).
        let mealsByDay: [Date: [Meal]] = Dictionary(grouping: meals) { calendar.startOfDay(for: $0.date) }
        let weightsByDay: [Date: [WeightEntry]] = Dictionary(grouping: weights) { calendar.startOfDay(for: $0.date) }
        for day in days.sorted() {
            let dayMeals = mealsByDay[day] ?? []
            let total = dayMeals.totals
            let kcal = dayMeals.kcalSpan
            let protein = dayMeals.proteinSpan
            let weight = (weightsByDay[day] ?? []).max { $0.date < $1.date }
            // Gerundet wie in der App, mit „ca.“ (Prüfer 2.12.2026, Punkt 6); von/bis bleiben als Daten.
            let estimate: Bool = dayMeals.hasEstimates
            let kcalCell: String = ApproxDisplay.exportCell(total.kcal, estimate: estimate, isKcal: true)
            let proteinCell: String = ApproxDisplay.exportCell(total.protein, estimate: dayMeals.hasProteinEstimates, isKcal: false)
            let carbsCell: String = ApproxDisplay.exportCell(total.carbs, estimate: estimate, isKcal: false)
            let fatCell: String = ApproxDisplay.exportCell(total.fat, estimate: estimate, isKcal: false)
            lines.append([formatter.string(from: day), kcalCell, num(kcal.low), num(kcal.high),
                          proteinCell, num(protein.low), num(protein.high), carbsCell, fatCell,
                          String(dayMeals.filter { !$0.isDaySummary }.count), weight.map { decimal($0.kg) } ?? ""].joined(separator: ";"))
        }
        return DiaryExport(csv: lines.joined(separator: "\n") + "\n")
    }

    static func make(meals: [Meal], weights: [WeightEntry], timeZone: TimeZone = Calendar.app.timeZone) -> DiaryExport {
        var lines = ["\(T("export.col.type"));\(T("export.col.date"));\(T("export.col.name"));kcal;\(T("export.col.low"));\(T("export.col.high"));\(T("export.col.origin"));\(T("macro.protein")) g;\(T("export.col.proteinLow"));\(T("export.col.proteinHigh"));\(T("macro.carbs")) g;\(T("macro.fat")) g;kg"]
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withFullDate, .withTime, .withColonSeparatorInTime]
        // Ohne diese Angabe schreibt der Formatierer die Uhrzeit von Greenwich: Ein später Eintrag stünde am falschen Tag.
        iso.timeZone = timeZone
        for meal in meals.sorted(by: { $0.date < $1.date }) {
            // Gleiche Spanne und Herkunft wie in der App: eine Schätzung wird in der Tabelle nicht zur festen Zahl.
            let span = meal.kcalSpan
            let protein = meal.proteinSpan
            // Gerundet wie in der App, mit „ca.“, auch Kohlenhydrate und Fett einer Schätzung (Prüfer 2.12.2026, Punkt 6).
            let estimate: Bool = meal.isEstimate
            let kcalCell: String = ApproxDisplay.exportCell(meal.kcal, estimate: estimate, isKcal: true)
            let proteinCell: String = ApproxDisplay.exportCell(meal.protein, estimate: meal.proteinIsEstimate, isKcal: false)
            let carbsCell: String = ApproxDisplay.exportCell(meal.carbs, estimate: estimate, isKcal: false)
            let fatCell: String = ApproxDisplay.exportCell(meal.fat, estimate: estimate, isKcal: false)
            lines.append([T("export.meal"), iso.string(from: meal.date), clean(meal.name), kcalCell, num(span.low), num(span.high),
                          clean(meal.originText), proteinCell, num(protein.low), num(protein.high), carbsCell, fatCell, ""].joined(separator: ";"))
        }
        for entry in weights.sorted(by: { $0.date < $1.date }) {
            lines.append([T("export.weight"), iso.string(from: entry.date), "", "", "", "", "", "", "", "", "", "", decimal(entry.kg)].joined(separator: ";"))
        }
        return DiaryExport(csv: lines.joined(separator: "\n") + "\n")
    }

    /// Zahl mit Nachkommastellen, mit dem Dezimalzeichen der Region: Excel liest „70.5“ auf einem deutschen Rechner sonst als
    /// Datum oder Text. Ohne Tausenderpunkt; das „;“ zwischen den Spalten passt zu beidem.
    static func decimal(_ value: Double, digits: Int = 1, locale: Locale = .current) -> String {
        // Mit Region gruppiert das iPhone auch Tausender, Excel läse dann Text. Darum ohne Region schreiben und nur das Komma setzen.
        let plain: String = String(format: "%.\(digits)f", value)
        return plain.replacingOccurrences(of: ".", with: locale.decimalSeparator ?? ".")
    }

    private static func num(_ value: Double) -> String { String(Int(value.rounded())) }

    /// Schätzwert mit „ca.“ (Gegenprüfung G-15 Fassung d: „ca.“ auch im Export); die Spalten von/bis bleiben als Daten.
    static func approx(_ cell: String, _ estimate: Bool) -> String { estimate ? T("one.ca", cell) : cell }

    /// Freier Text als Zelle: eine Zeile, kein Trennzeichen. Ein Name wie „+Protein Riegel“ oder „=…“ gilt Excel sonst als Formel und
    /// wird zum Fehler; Anführungszeichen nach der CSV-Regel.
    static func clean(_ text: String) -> String {
        let line: String = text.components(separatedBy: .newlines).joined(separator: " ").replacingOccurrences(of: ";", with: ",")
        let isFormula: Bool = line.first.map { "=+-@".contains($0) } ?? false
        let safe: String = isFormula ? "'" + line : line
        guard safe.contains("\"") else { return safe }
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Inhalt der Datei. Ohne das Kennzeichen am Anfang zeigt Excel Umlaute als Zeichensalat.
    var fileData: Data { Data(("\u{FEFF}" + TableRegion.adapted(csv)).utf8) }

    /// Schreibt die Datei zum Teilen in den Zwischenordner (aufgeräumt von `AppDataWipe`).
    func write(to folder: URL = FileManager.default.temporaryDirectory) throws -> URL {
        let url = folder.appendingPathComponent(fileName)
        try fileData.write(to: url, options: .atomic)
        return url
    }
}

/// „Teilen“ für eine Datei, die erst beim Tippen entsteht. Anders als bei `ShareLink` erfährt die Person, wenn sie sich nicht
/// schreiben lässt (Speicher voll), und kann es gleich noch einmal versuchen.
struct ShareFileButton<Title: View>: View {
    let write: () throws -> URL
    @ViewBuilder let title: Title
    @State private var file: SharedFile?
    @State private var failed = false

    private struct SharedFile: Identifiable {
        let id = UUID()
        let url: URL
    }

    var body: some View {
        Button {
            do { file = SharedFile(url: try write()) } catch { failed = true }
        } label: {
            title
        }
        .sheet(item: $file) { item in
            ShareSheet(items: [item.url]) { _ in file = nil }
                .presentationDetents([.medium, .large])
                .ignoresSafeArea()
        }
        .alert(T("export.failed.title"), isPresented: $failed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("export.failed"))
        }
    }
}

/// Export im Profil: Zeitraum und Art wählen, dann teilen. Immer frei.
struct ExportOptions: View {
    let meals: [Meal]
    let weights: [WeightEntry]
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var period: DiaryExport.Period = .all
    @State private var style: DiaryExport.Style = .detailed
    /// Zahlenarm und Schutzfall (V3): Zahlen erst nach ausdrücklichem „Werte einschließen“. Wechselt der Zustand bei
    /// offener Seite, zeichnet sie neu und teilt nichts, bevor die Person es bestätigt.
    @State private var includeValues = false

    private var needsConsent: Bool {
        let gate = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
        return !ProtectionGate.showsNumbers(.shareExport, gate)
    }

    var body: some View {
        Group {
            if needsConsent {
                Toggle(T("prot4.export.include"), isOn: $includeValues)
                Text(T("prot4.export.include.d"))
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !needsConsent || includeValues {
                shareControls
            }
        }
    }

    @ViewBuilder private var shareControls: some View {
        Group {
            Picker(T("export.period"), selection: $period) {
                ForEach(DiaryExport.Period.allCases) { Text($0.title).tag($0) }
            }
            Picker(T("export.style"), selection: $style) {
                ForEach(DiaryExport.Style.allCases) { Text($0.title).tag($0) }
            }
            let file = DiaryExport.make(meals: meals, weights: weights, period: period, style: style)
            ShareFileButton(write: { try file.write() }) {
                Label(T("export.button"), systemImage: "square.and.arrow.up")
            }
            .disabled(meals.isEmpty && weights.isEmpty)
            // Paket P5 (Nr. 29): komplette Tabelle mit freiem Zeitraum, hinter derselben Zustimmung.
            FullExportControls(meals: meals, weights: weights)
        }
    }
}

/// D107 (GP-0007): Was die Export-Datei enthält, bevor man sie teilt. Abgeleitet aus der Datei selbst, die der Export
/// erzeugt (ausführlich, alles: die Voreinstellung der Export-Seite), nicht fest geschrieben: jede Datenzeile trägt in
/// der ersten Spalte ihre Art (Mahlzeit, Gewicht). Kommt eine neue Art dazu, fällt sie in `unknownRows` auf.
struct ExportPreview: Equatable {
    /// Bereiche, die der Export schreibt, in der Reihenfolge der Datei.
    enum Area: String, CaseIterable {
        case meals, weights
        /// Inhalt der ersten Spalte im Export (`DiaryExport.make`).
        var rowType: String { self == .meals ? T("export.meal") : T("export.weight") }
        var title: String { self == .meals ? T("gp7.area.meals") : T("gp7.area.weights") }
    }

    /// Anzahl der Zeilen je Bereich; nur Bereiche mit mindestens einer Zeile.
    let counts: [Area: Int]
    /// Datenzeilen, deren Art keinem Bereich entspricht (soll immer 0 sein).
    let unknownRows: Int

    var areas: [Area] { Area.allCases.filter { (counts[$0] ?? 0) > 0 } }

    /// Liest die Bereiche aus einer fertigen Export-Datei (Kopfzeile wird übersprungen).
    static func read(csv: String) -> ExportPreview {
        var counts: [Area: Int] = [:]
        var unknown = 0
        for line in csv.split(separator: "\n").dropFirst() {
            let type = String(line.split(separator: ";", maxSplits: 1, omittingEmptySubsequences: false).first ?? "")
            if let area = Area.allCases.first(where: { $0.rowType == type }) {
                counts[area, default: 0] += 1
            } else {
                unknown += 1
            }
        }
        return ExportPreview(counts: counts, unknownRows: unknown)
    }

    /// Vorschau für genau die Datei, die die Export-Seite ab Werk erzeugt.
    static func make(meals: [Meal], weights: [WeightEntry]) -> ExportPreview {
        read(csv: DiaryExport.make(meals: meals, weights: weights).csv)
    }

    /// Kurzer Text für die Zeile „Export“. Ohne Zahlen, wenn Zahlen gerade ausgeblendet sind (Schutz, zahlenarm).
    func text(showCounts: Bool) -> String {
        if areas.isEmpty { return T("gp7.preview.empty") }
        let parts: [String] = areas.map { area in
            showCounts ? T("gp7.preview.count", area.title, counts[area] ?? 0) : area.title
        }
        return T("gp7.preview", parts.joined(separator: ", "))
    }
}
