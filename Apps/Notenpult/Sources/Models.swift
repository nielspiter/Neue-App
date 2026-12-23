import Foundation

// MARK: - Antwort der Auswertung

/// Antwort des Rezepts „sheetmusic“ (proxy/src/recipes/sheetmusic.ts). Das Schema ist streng, trotzdem dekodiert die App
/// fehlende Felder mit leeren Werten, damit eine leicht abweichende Antwort nicht die ganze Auswertung kostet.
struct SheetMusicAnalysis: Codable, Equatable {
    struct SectionSuggestion: Codable, Equatable {
        var fromBar: Int
        var toBar: Int
        var label: String
        var difficulty: Int
        var startBpm: Int
        var tip: String
        /// Lage auf den Fotos: Foto-Nummer (ab 1) und obere/untere Kante in Prozent der Fotohöhe; 0 = unbekannt.
        var page: Int = 0
        var yTop: Int = 0
        var yBottom: Int = 0

        enum CodingKeys: String, CodingKey {
            case fromBar = "from_bar", toBar = "to_bar", label, difficulty, startBpm = "start_bpm", tip
            case page, yTop = "y_top", yBottom = "y_bottom"
        }

        init(fromBar: Int, toBar: Int, label: String, difficulty: Int, startBpm: Int, tip: String,
             page: Int = 0, yTop: Int = 0, yBottom: Int = 0) {
            self.fromBar = fromBar
            self.toBar = toBar
            self.label = label
            self.difficulty = difficulty
            self.startBpm = startBpm
            self.tip = tip
            self.page = page
            self.yTop = yTop
            self.yBottom = yBottom
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            fromBar = try c.decodeIfPresent(Int.self, forKey: .fromBar) ?? 1
            toBar = try c.decodeIfPresent(Int.self, forKey: .toBar) ?? fromBar
            label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            difficulty = try c.decodeIfPresent(Int.self, forKey: .difficulty) ?? 3
            startBpm = try c.decodeIfPresent(Int.self, forKey: .startBpm) ?? 0
            tip = try c.decodeIfPresent(String.self, forKey: .tip) ?? ""
            page = try c.decodeIfPresent(Int.self, forKey: .page) ?? 0
            yTop = try c.decodeIfPresent(Int.self, forKey: .yTop) ?? 0
            yBottom = try c.decodeIfPresent(Int.self, forKey: .yBottom) ?? 0
        }

        /// Lage auf dem Foto, falls die Auswertung sie geliefert hat und sie stimmig ist.
        var area: PhotoArea? { PhotoArea(page: page, top: yTop, bottom: yBottom) }
    }

    struct Spot: Codable, Equatable {
        var bar: Int
        var kind: String
        var what: String
        var howToPractice: String

        enum CodingKeys: String, CodingKey {
            case bar, kind, what, howToPractice = "how_to_practice"
        }

        init(bar: Int, kind: String, what: String, howToPractice: String) {
            self.bar = bar
            self.kind = kind
            self.what = what
            self.howToPractice = howToPractice
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            bar = try c.decodeIfPresent(Int.self, forKey: .bar) ?? 0
            kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "other"
            what = try c.decodeIfPresent(String.self, forKey: .what) ?? ""
            howToPractice = try c.decodeIfPresent(String.self, forKey: .howToPractice) ?? ""
        }
    }

    var isSheetMusic: Bool
    var title: String
    var composer: String
    var instrument: String
    var key: String
    var timeSignature: String
    var tempoMarking: String
    var tempoBpm: Int
    var totalBars: Int
    var pagesSeen: Int
    var level: String
    var sections: [SectionSuggestion]
    var hardSpots: [Spot]
    var firstStep: String
    var confidence: String
    var missingPhoto: String
    var note: String
    var answer: String

    enum CodingKeys: String, CodingKey {
        case isSheetMusic = "is_sheet_music", title, composer, instrument, key
        case timeSignature = "time_signature", tempoMarking = "tempo_marking", tempoBpm = "tempo_bpm"
        case totalBars = "total_bars", pagesSeen = "pages_seen", level, sections, hardSpots = "hard_spots"
        case firstStep = "first_step", confidence, missingPhoto = "missing_photo", note, answer
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isSheetMusic = try c.decodeIfPresent(Bool.self, forKey: .isSheetMusic) ?? false
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        composer = try c.decodeIfPresent(String.self, forKey: .composer) ?? ""
        instrument = try c.decodeIfPresent(String.self, forKey: .instrument) ?? ""
        key = try c.decodeIfPresent(String.self, forKey: .key) ?? ""
        timeSignature = try c.decodeIfPresent(String.self, forKey: .timeSignature) ?? ""
        tempoMarking = try c.decodeIfPresent(String.self, forKey: .tempoMarking) ?? ""
        tempoBpm = try c.decodeIfPresent(Int.self, forKey: .tempoBpm) ?? 0
        totalBars = try c.decodeIfPresent(Int.self, forKey: .totalBars) ?? 0
        pagesSeen = try c.decodeIfPresent(Int.self, forKey: .pagesSeen) ?? 0
        level = try c.decodeIfPresent(String.self, forKey: .level) ?? "unknown"
        sections = try c.decodeIfPresent([SectionSuggestion].self, forKey: .sections) ?? []
        hardSpots = try c.decodeIfPresent([Spot].self, forKey: .hardSpots) ?? []
        firstStep = try c.decodeIfPresent(String.self, forKey: .firstStep) ?? ""
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "low"
        missingPhoto = try c.decodeIfPresent(String.self, forKey: .missingPhoto) ?? ""
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        answer = try c.decodeIfPresent(String.self, forKey: .answer) ?? ""
    }

    /// Brauchbar: Noten erkannt und mindestens Takte oder Abschnitte gefunden.
    var isUsable: Bool { isSheetMusic && (totalBars > 0 || !sections.isEmpty) }
}

// MARK: - Stücke und Abschnitte (nur auf dem iPhone)

/// Stand eines Abschnitts: offen (noch nicht geübt), wackelig (geübt, Zieltempo noch nicht sauber), sauber.
enum SectionStatus: String, Codable, CaseIterable {
    case open, shaky, clean
}

struct SectionState: Codable, Equatable {
    var status: SectionStatus = .open
    /// Tempo, bei dem gerade geübt wird.
    var currentBpm: Int
    /// „Nochmal“ in Folge seit dem letzten sauberen Durchgang.
    var againInRow: Int = 0
    /// Saubere Durchgänge insgesamt.
    var cleanPasses: Int = 0
    var lastPracticed: Date?
}

struct PieceSection: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var fromBar: Int
    var toBar: Int
    /// Name aus der Auswertung („Thema“, „Mittelteil“); kann leer sein.
    var label: String
    /// 1 bis 5.
    var difficulty: Int
    var startBpm: Int
    var tip: String
    var state: SectionState
    /// Wo der Abschnitt auf dem eigenen Notenfoto steht (nil = unbekannt, dann nur Notenlinien-Leiste).
    var area: PhotoArea? = nil

    var bars: Int { max(1, toBar - fromBar + 1) }

    /// „Takte 9–16“.
    var barsText: String { fromBar == toBar ? T("section.bar", fromBar) : T("section.bars", fromBar, toBar) }

    /// „Thema · Takte 1–8“, ohne Namen nur die Takte.
    var title: String {
        let name = label.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty || name == barsText ? barsText : "\(name) · \(barsText)"
    }

    func contains(bar: Int) -> Bool { bar >= fromBar && bar <= toBar }
}

/// Lage eines Abschnitts auf einem Notenfoto: Foto-Index (ab 0) und senkrechter Bereich (0 bis 1).
struct PhotoArea: Codable, Equatable {
    var pageIndex: Int
    var top: Double
    var bottom: Double

    init(pageIndex: Int, top: Double, bottom: Double) {
        self.pageIndex = pageIndex
        self.top = top
        self.bottom = bottom
    }

    /// Aus den Angaben der Auswertung (Seite ab 1, Prozent); nil, wenn unbekannt oder unstimmig.
    init?(page: Int, top: Int, bottom: Int) {
        guard page >= 1, top >= 0, bottom <= 100, bottom - top >= 3 else { return nil }
        self.init(pageIndex: page - 1, top: Double(top) / 100, bottom: Double(bottom) / 100)
    }
}

struct HardSpot: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var bar: Int
    /// Art aus dem Rezept (`DIFFICULTY_KINDS`): fast_run, leap, accidentals, rhythm …
    var kind: String
    var what: String
    var howToPractice: String
}

struct Piece: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var title: String
    var composer: String
    var instrument: String
    var key: String
    var timeSignature: String
    var tempoMarking: String
    /// Gedruckte Metronomzahl (0 = keine).
    var printedBpm: Int
    var totalBars: Int
    var level: String
    var sections: [PieceSection]
    var hardSpots: [HardSpot]
    /// Zieltempo der Tempo-Leiter (anfangs die gedruckte Zahl).
    var targetBpm: Int
    /// Auftritt, Vorspiel oder nächste Stunde.
    var performanceDate: Date?
    var firstStep: String
    var createdAt: Date
    /// Beispielstück (Clementi), zählt nicht zum Gratis-Stück.
    var isExample: Bool = false
    /// Dateinamen der Notenfotos im Ordner „Pages“ (nur auf diesem iPhone), in Reihenfolge der Seiten.
    var photoFiles: [String]? = nil

    var beatsPerBar: Int { Meter.beats(timeSignature) }

    var displayTitle: String {
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? T("piece.untitled") : name
    }

    /// Tempo-Leiter eines Abschnitts.
    func ladder(for section: PieceSection) -> TempoLadder {
        TempoLadder(start: section.startBpm, target: targetBpm)
    }

    func section(_ id: UUID?) -> PieceSection? {
        guard let id else { return nil }
        return sections.first { $0.id == id }
    }

    /// Nächster Abschnitt zum Üben: zuerst ein wackeliger, dann ein offener (in Reihenfolge der Takte).
    var nextSection: PieceSection? {
        sections.first { $0.state.status == .shaky } ?? sections.first { $0.state.status == .open }
    }

    /// Fortschritt des ganzen Stücks (0 bis 1), gewichtet nach Taktzahl.
    var progress: Double {
        let total = sections.reduce(0) { $0 + $1.bars }
        guard total > 0 else { return 0 }
        let done = sections.reduce(0.0) { $0 + ladder(for: $1).progress($1.state) * Double($1.bars) }
        return done / Double(total)
    }

    func count(_ status: SectionStatus) -> Int { sections.filter { $0.state.status == status }.count }

    func spots(in section: PieceSection) -> [HardSpot] {
        hardSpots.filter { section.contains(bar: $0.bar) }
    }

    /// Neues Stück aus einer Auswertung.
    static func from(_ analysis: SheetMusicAnalysis, now: Date = Date()) -> Piece {
        let target = TempoLadder.clamp(analysis.tempoBpm > 0 ? analysis.tempoBpm : Meter.defaultTarget)
        var suggestions = analysis.sections.filter { $0.toBar >= $0.fromBar && $0.fromBar > 0 }
        if suggestions.isEmpty, analysis.totalBars > 0 {
            suggestions = Meter.autoSections(totalBars: analysis.totalBars)
        }
        let sections = suggestions.sorted { $0.fromBar < $1.fromBar }.map { suggestion -> PieceSection in
            let start = suggestion.startBpm > 0
                ? min(TempoLadder.clamp(suggestion.startBpm), target)
                : TempoLadder.clamp(Int((Double(target) * 0.6).rounded()))
            return PieceSection(
                fromBar: suggestion.fromBar, toBar: suggestion.toBar, label: suggestion.label,
                difficulty: min(max(suggestion.difficulty, 1), 5), startBpm: start, tip: suggestion.tip,
                state: SectionState(currentBpm: start), area: suggestion.area
            )
        }
        let bars = max(analysis.totalBars, sections.map(\.toBar).max() ?? 0)
        return Piece(
            title: analysis.title, composer: analysis.composer, instrument: analysis.instrument, key: analysis.key,
            timeSignature: analysis.timeSignature, tempoMarking: analysis.tempoMarking, printedBpm: max(analysis.tempoBpm, 0),
            totalBars: bars, level: analysis.level, sections: sections,
            hardSpots: analysis.hardSpots.map { HardSpot(bar: $0.bar, kind: $0.kind, what: $0.what, howToPractice: $0.howToPractice) },
            targetBpm: target, performanceDate: nil, firstStep: analysis.firstStep, createdAt: now
        )
    }

    /// Tempo eines Abschnitts von Hand: Liegt es unter dem Start, beginnt die Leiter dort.
    mutating func setCurrent(_ bpm: Int, sectionID: UUID) {
        guard let index = sections.firstIndex(where: { $0.id == sectionID }) else { return }
        let value = min(TempoLadder.clamp(bpm), targetBpm)
        sections[index].startBpm = min(sections[index].startBpm, value)
        sections[index].state.currentBpm = value
        if sections[index].state.status == .clean, value < targetBpm { sections[index].state.status = .shaky }
    }

    // MARK: Abschnitte von Hand

    /// Neues Stück ohne Foto: Abschnitte zu acht Takten, Start bei 60 % des Zieltempos.
    static func manual(title: String, composer: String = "", bars: Int, timeSignature: String, target: Int, instrument: String = "",
                       now: Date = Date()) -> Piece {
        let target = TempoLadder.clamp(target)
        let start = TempoLadder.clamp(Int((Double(target) * 0.6).rounded()))
        let bars = min(max(bars, 1), 2000)
        let sections = Meter.autoSections(totalBars: bars).map {
            PieceSection(fromBar: $0.fromBar, toBar: $0.toBar, label: "", difficulty: 0, startBpm: start, tip: "", state: SectionState(currentBpm: start))
        }
        return Piece(title: title, composer: composer, instrument: instrument, key: "", timeSignature: timeSignature, tempoMarking: "", printedBpm: 0,
                     totalBars: bars, level: "unknown", sections: sections, hardSpots: [], targetBpm: target, performanceDate: nil, firstStep: "",
                     createdAt: now)
    }

    /// Teilt einen Abschnitt nach dem Takt `bar`. Beide Hälften behalten den Übe-Stand.
    mutating func split(_ id: UUID, after bar: Int) {
        guard let index = sections.firstIndex(where: { $0.id == id }), bar >= sections[index].fromBar, bar < sections[index].toBar else { return }
        var second = sections[index]
        second.id = UUID()
        second.fromBar = bar + 1
        second.label = ""
        second.area = nil
        sections[index].toBar = bar
        sections.insert(second, at: index + 1)
    }

    /// Verbindet einen Abschnitt mit dem nächsten. Es gilt der schwächere Stand: Neues ist erst sauber, wenn alles sauber ist.
    mutating func mergeWithNext(_ id: UUID) {
        guard let index = sections.firstIndex(where: { $0.id == id }), index + 1 < sections.count else { return }
        let next = sections[index + 1]
        var merged = sections[index]
        merged.toBar = next.toBar
        merged.difficulty = max(merged.difficulty, next.difficulty)
        merged.startBpm = min(merged.startBpm, next.startBpm)
        merged.tip = [merged.tip, next.tip].filter { !$0.isEmpty }.joined(separator: " ")
        merged.state.currentBpm = min(merged.state.currentBpm, next.state.currentBpm)
        merged.state.status = merged.state.status == next.state.status ? merged.state.status : .shaky
        merged.state.cleanPasses = min(merged.state.cleanPasses, next.state.cleanPasses)
        if let a = merged.area, let b = next.area, a.pageIndex == b.pageIndex {
            merged.area = PhotoArea(pageIndex: a.pageIndex, top: min(a.top, b.top), bottom: max(a.bottom, b.bottom))
        }
        sections[index] = merged
        sections.remove(at: index + 1)
    }

    /// Letzter Takt eines Abschnitts; der folgende beginnt danach. Kein Abschnitt verliert seinen letzten Takt.
    mutating func setEnd(_ id: UUID, bar: Int) {
        guard let index = sections.firstIndex(where: { $0.id == id }) else { return }
        if index + 1 < sections.count {
            let value = min(max(bar, sections[index].fromBar), sections[index + 1].toBar - 1)
            sections[index].toBar = value
            sections[index + 1].fromBar = value + 1
        } else {
            sections[index].toBar = max(bar, sections[index].fromBar)
            totalBars = max(sections[index].toBar, 1)
        }
    }

    /// Neue Taktzahl für ein vorhandenes Stück: Der letzte Abschnitt wächst oder endet früher; ganz überzählige fallen weg.
    mutating func setTotalBars(_ count: Int) {
        let count = min(max(count, 1), 2000)
        sections.removeAll { $0.fromBar > count }
        if let last = sections.indices.last { sections[last].toBar = count }
        hardSpots.removeAll { $0.bar > count }
        totalBars = count
    }

    /// Zieltempo ändern: Startwerte und aktuelles Tempo der Abschnitte bleiben innerhalb der neuen Leiter.
    mutating func setTarget(_ bpm: Int) {
        targetBpm = TempoLadder.clamp(bpm)
        for index in sections.indices {
            sections[index].startBpm = min(sections[index].startBpm, targetBpm)
            let ladder = self.ladder(for: sections[index])
            sections[index].state = ladder.clamped(sections[index].state)
        }
    }
}

/// Taktart: Schläge je Takt für das Metronom (Betonung auf Schlag 1).
enum Meter {
    static let defaultTarget = 96

    static func beats(_ signature: String) -> Int {
        let text = signature.trimmingCharacters(in: .whitespacesAndNewlines)
        if text == "C" || text == "c" { return 4 }
        if text == "¢" || text.uppercased() == "ALLA BREVE" { return 2 }
        let parts = text.split(separator: "/")
        guard let first = parts.first, let beats = Int(first.trimmingCharacters(in: .whitespaces)) else { return 4 }
        return min(max(beats, 1), 16)
    }

    /// Ohne Vorschlag der Auswertung: Abschnitte zu je 8 Takten, der letzte nimmt den Rest (bei unter 4 Takten angehängt).
    static func autoSections(totalBars: Int, size: Int = 8) -> [SheetMusicAnalysis.SectionSuggestion] {
        guard totalBars > 0 else { return [] }
        var result: [SheetMusicAnalysis.SectionSuggestion] = []
        var from = 1
        while from <= totalBars {
            var to = min(from + size - 1, totalBars)
            if totalBars - to < 4 { to = totalBars }
            result.append(.init(fromBar: from, toBar: to, label: "", difficulty: 3, startBpm: 0, tip: ""))
            from = to + 1
        }
        return result
    }
}

// MARK: - Tagebuch und Aufnahmen

struct PracticeSession: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var minutes: Int
    var pieceID: UUID?
    var pieceTitle: String
    var sectionID: UUID?
    var sectionLabel: String
    /// Erreichtes Tempo (0 = keine Angabe).
    var bpm: Int
    var note: String
    /// Notiz vom Lehrer statt Übe-Einheit.
    var isTeacherNote: Bool = false
}

/// Aufnahme eines Durchgangs (Datei im App-Ordner, verlässt das iPhone nie).
struct Take: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var pieceID: UUID
    var sectionID: UUID?
    var bpm: Int
    var fileName: String
    var seconds: Double
}
