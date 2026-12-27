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
    /// Notenwert, den `tempoBpm` zählt („dotted_quarter“); leer bei älteren Antworten.
    var tempoUnit: String
    var totalBars: Int
    /// Wird das Stück gedruckt von vorn nach hinten durchgespielt? „straight“, „not_straight“ (Wiederholung, Sprung, Auftakt, Taktwechsel)
    /// oder „unknown“, auch bei älteren Antworten.
    var barFlow: String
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
        case timeSignature = "time_signature", tempoMarking = "tempo_marking", tempoBpm = "tempo_bpm", tempoUnit = "tempo_unit"
        case totalBars = "total_bars", barFlow = "bar_flow", pagesSeen = "pages_seen", level, sections, hardSpots = "hard_spots"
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
        tempoUnit = try c.decodeIfPresent(String.self, forKey: .tempoUnit) ?? ""
        totalBars = try c.decodeIfPresent(Int.self, forKey: .totalBars) ?? 0
        barFlow = try c.decodeIfPresent(String.self, forKey: .barFlow) ?? "unknown"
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

    /// `true` nur, wenn das Blatt gut und vollständig lesbar war; `nil` = keine Aussage.
    var isStraight: Bool? {
        switch barFlow {
        case "straight": return confidence == "high" && missingPhoto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case "not_straight": return false
        default: return nil
        }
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
    /// Erster und letzter Takt, die `area` wirklich zeigt, sobald sie von `fromBar` und `toBar` abweichen; `nil` = dieselben, leer =
    /// unbekannt. Gelesen wird das nur über `shownBars`.
    private(set) var areaBars: [Int]? = nil

    /// Der Ausschnitt zeigt genau die Takte dieses Abschnitts. Nur dann dürfen die Noten mitlaufen.
    var showsItsBars: Bool { areaBars == nil || areaBars == [fromBar, toBar] }

    /// Welche Takte der Ausschnitt zeigt; `nil` = unbekannt. Gespeichert sein kann auch eine leere Liste.
    private var shownBars: ClosedRange<Int>? {
        let bars = areaBars ?? [fromBar, toBar]
        guard bars.count == 2, bars[0] <= bars[1] else { return nil }
        return bars[0]...bars[1]
    }

    /// „Zu sehen: Takte 9–16“, wenn das nicht die Takte dieses Abschnitts sind; `nil` = es sind genau seine, oder man weiß es nicht.
    var shownText: String? {
        guard area != nil, !showsItsBars, let bars = shownBars else { return nil }
        return T("sheet.shows", Self.text(bars.lowerBound, bars.upperBound))
    }

    /// Neu markiert: Der Ausschnitt gilt für die Takte, die der Abschnitt jetzt hat.
    mutating func mark(_ new: PhotoArea?) {
        area = new
        areaBars = nil
    }

    /// Andere Grenzen: Der Ausschnitt zeigt weiter die alten Takte.
    fileprivate mutating func setBars(_ from: Int, _ to: Int) {
        if area != nil, areaBars == nil, [from, to] != [fromBar, toBar] { areaBars = [fromBar, toBar] }
        fromBar = from
        toBar = to
    }

    /// Der Ausschnitt des folgenden Abschnitts kommt dazu, wenn er auf derselben Seite liegt. Beide zusammen zeigen alles vom kleinsten bis
    /// zum größten Takt, wenn sie sich überlappen oder aneinanderstoßen. Fehlt dazwischen etwas, ist es unbekannt, und das bleibt es.
    /// Hat nur der folgende einen, gilt dieser weiter, mit den Takten, die er zeigt.
    fileprivate mutating func joinArea(of next: PieceSection) {
        guard let b = next.area else { return }
        guard let a = area else {
            area = b
            areaBars = next.shownBars.map { [$0.lowerBound, $0.upperBound] } ?? []
            return
        }
        guard a.pageIndex == b.pageIndex else { return }
        let mine = shownBars, other = next.shownBars
        area = PhotoArea(pageIndex: a.pageIndex, top: min(a.top, b.top), bottom: max(a.bottom, b.bottom))
        if let mine, let other, other.lowerBound <= mine.upperBound + 1, mine.lowerBound <= other.upperBound + 1 {
            areaBars = [min(mine.lowerBound, other.lowerBound), max(mine.upperBound, other.upperBound)]
        } else {
            areaBars = []
        }
    }

    /// Derselbe Abschnitt mit genauerer Lage: Hat er inzwischen andere Grenzen, zeigt der Ausschnitt weiter die Takte von `other`.
    fileprivate mutating func takeArea(of other: PieceSection) {
        area = other.area
        areaBars = other.areaBars
        if area != nil, areaBars == nil, [other.fromBar, other.toBar] != [fromBar, toBar] { areaBars = [other.fromBar, other.toBar] }
    }

    var bars: Int { max(1, toBar - fromBar + 1) }

    /// „Takte 9–16“.
    var barsText: String { Self.text(fromBar, toBar) }

    private static func text(_ from: Int, _ to: Int) -> String { from == to ? T("section.bar", from) : T("section.bars", from, to) }

    /// Umschließt dieser Abschnitt den nächsten (1–8 und 5–6), endet er davor, und der nächste übernimmt den Rest (1–4 und 5–8). Zu sehen
    /// ist dort dann der größere Ausschnitt. Beginnen beide am selben Takt, gibt es keine Grenze: Dann wird nichts geteilt.
    fileprivate mutating func hand(over next: inout PieceSection) {
        guard next.fromBar > fromBar, next.toBar < toBar else { return }
        let whole = self
        setBars(fromBar, next.fromBar - 1)
        next.setBars(next.fromBar, whole.toBar)
        if whole.area != nil { next.takeArea(of: whole) }
    }

    /// „Thema · Takte 1–8“, ohne Namen nur die Takte.
    var title: String {
        let name = label.trimmingCharacters(in: .whitespacesAndNewlines)
        // „Takte 9–16“ bleibt beim Umbruch zusammen.
        let bars = barsText.replacingOccurrences(of: " ", with: "\u{00A0}")
        return name.isEmpty || name == barsText ? bars : "\(name) · \(bars)"
    }

    /// Dasselbe für Fließtext: Auch am Strich bricht nichts um.
    var titleInText: String { title.replacingOccurrences(of: "–", with: "\u{2060}–\u{2060}") }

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
    /// Beispielstück, zählt nicht zum Gratis-Stück.
    var isExample: Bool = false
    /// Dateinamen der Notenfotos im Ordner „Pages“ (nur auf diesem iPhone), in Reihenfolge der Seiten.
    var photoFiles: [String]? = nil
    /// Welche Note das Tempo zählt. `nil` bei älteren Stücken: Es klickt wie bisher so oft, wie die obere Zahl der Taktart sagt;
    /// eine andere Vorgabe würde ein schon geübtes Tempo über Nacht verändern.
    var tempoUnit: TempoUnit? = nil
    /// Jeder gedruckte Takt wird genau einmal gespielt, der Reihe nach, alle gleich lang. Nur dann laufen die Noten beim Üben mit.
    /// `nil` bei älteren und selbst angelegten Stücken: Niemand weiß es, also blättert der Spieler selbst.
    var isStraight: Bool? = nil

    /// Ob beim Üben die Noten mitlaufen dürfen: beim ganzen Stück nach der Auswertung, bei einem Abschnitt nur, solange sein Ausschnitt
    /// auch seine Takte zeigt.
    func isStraight(in section: PieceSection?) -> Bool? { section?.showsItsBars == false ? nil : isStraight }

    /// Klicks je Takt für das Metronom.
    var beatsPerBar: Int { tempoUnit.flatMap { Meter.clicks(timeSignature, unit: $0) } ?? Meter.beats(timeSignature) }

    /// Die Note, die das Tempo wirklich zählt, auch bei älteren Stücken.
    var clickUnit: TempoUnit? {
        if let tempoUnit, Meter.clicks(timeSignature, unit: tempoUnit) != nil { return tempoUnit }
        return TempoUnit.allCases.first { Meter.clicks(timeSignature, unit: $0) == Meter.beats(timeSignature) }
    }

    /// Taktart wechseln: Es zählt die Note, nach der man diesen Takt üblicherweise fühlt. Dieselbe noch einmal zu wählen ändert nichts.
    mutating func setMeter(_ signature: String) {
        guard signature != timeSignature else { return }
        timeSignature = signature
        tempoUnit = Meter.usualUnit(signature)
        // War die Taktart falsch gelesen, gilt auch die übrige Aussage über die Takte nicht mehr.
        isStraight = nil
    }

    /// Dasselbe Tempo, in einer anderen Note gezählt: punktierte Viertel 60 = Achtel 180.
    private static func converted(_ bpm: Int, from old: TempoUnit, to new: TempoUnit) -> Int {
        Int((Double(bpm) * Double(old.eighths) / Double(new.eighths)).rounded())
    }

    /// Das Tempo, das mit dieser Note am weitesten außerhalb des Metronoms (30 bis 240) läge; `nil` = alles passt.
    /// Gekappt wird nie: Sonst würde das Stück still schneller oder langsamer und ließe sich nicht zurückstellen.
    func conflict(with unit: TempoUnit) -> Int? {
        guard let old = clickUnit, old != unit else { return nil }
        let all = [targetBpm] + (printedBpm > 0 ? [printedBpm] : []) + sections.flatMap { [$0.startBpm, $0.state.currentBpm] }
        let range = TempoLadder.bpmRange
        func outside(_ bpm: Int) -> Int { max(range.lowerBound - bpm, bpm - range.upperBound, 0) }
        guard let worst = all.map({ Self.converted($0, from: old, to: unit) }).max(by: { outside($0) < outside($1) }), outside(worst) > 0 else { return nil }
        return worst
    }

    /// Eine andere Note zählen, ohne dass das Stück schneller oder langsamer wird. Passt sie nicht, ändert sich nichts.
    mutating func setUnit(_ unit: TempoUnit) {
        guard conflict(with: unit) == nil else { return }
        let old = clickUnit
        tempoUnit = unit
        guard let old, old != unit else { return }
        targetBpm = Self.converted(targetBpm, from: old, to: unit)
        if printedBpm > 0 { printedBpm = Self.converted(printedBpm, from: old, to: unit) }
        for i in sections.indices {
            sections[i].startBpm = Self.converted(sections[i].startBpm, from: old, to: unit)
            sections[i].state.currentBpm = Self.converted(sections[i].state.currentBpm, from: old, to: unit)
        }
    }

    var displayTitle: String {
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? T("piece.untitled") : name
    }

    /// Titel für Überschriften: „op. 36“, „Nr. 1“ und „1. Satz“ bleiben beim Umbruch zusammen.
    var headline: String {
        displayTitle.replacingOccurrences(of: "(\\b(?:[Oo]p|[Nn]r|[Nn]o|[Nn]|[0-9]+)\\.) (?=\\S)", with: "$1\u{00A0}", options: .regularExpression)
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

    /// Alle Abschnitte im Zieltempo sauber: Dann ist das ganze Stück dran.
    var isDone: Bool { !sections.isEmpty && nextSection == nil }

    /// „Takte 1–32“.
    var allBarsText: String {
        let last = max(totalBars, sections.last?.toBar ?? 1)
        return last == 1 ? T("section.bar", 1) : T("section.bars", 1, last)
    }

    func count(_ status: SectionStatus) -> Int { sections.filter { $0.state.status == status }.count }

    func spots(in section: PieceSection) -> [HardSpot] {
        hardSpots.filter { section.contains(bar: $0.bar) }
    }

    /// Vorgeschlagenes Starttempo ohne Auswertung: 60 % des Ziels.
    static func defaultStart(_ target: Int) -> Int { TempoLadder.clamp(Int((Double(TempoLadder.clamp(target)) * 0.6).rounded())) }

    /// Zieltempo eines neuen Stücks: Der vorgeschlagene Start zieht mit, selbst eingestellte Abschnitte bleiben.
    mutating func setTargetOfNew(_ bpm: Int) {
        let old = Self.defaultStart(targetBpm), new = Self.defaultStart(bpm)
        for i in sections.indices where sections[i].startBpm == old && sections[i].state.currentBpm == old {
            sections[i].startBpm = new
            sections[i].state.currentBpm = new
        }
        setTarget(bpm)
    }

    /// Seite entfernen: Abschnitte darauf verlieren ihre Klammer, spätere Seiten rücken nach.
    mutating func removePage(_ index: Int) {
        guard var files = photoFiles, files.indices.contains(index) else { return }
        files.remove(at: index)
        photoFiles = files.isEmpty ? nil : files
        for i in sections.indices {
            guard let page = sections[i].area?.pageIndex else { continue }
            if page == index { sections[i].mark(nil) } else if page > index { sections[i].area?.pageIndex = page - 1 }
        }
    }

    /// Seite mit der daneben tauschen; die Klammern wandern mit.
    mutating func swapPages(_ a: Int, _ b: Int) {
        guard var files = photoFiles, files.indices.contains(a), files.indices.contains(b), a != b else { return }
        files.swapAt(a, b)
        photoFiles = files
        for i in sections.indices {
            guard let page = sections[i].area?.pageIndex else { continue }
            if page == a { sections[i].area?.pageIndex = b } else if page == b { sections[i].area?.pageIndex = a }
        }
    }

    /// Die gerichteten Lagen aus `ready` übernehmen, sonst nichts: Titel, Takte und Einteilung kann der Nutzer inzwischen geändert haben.
    mutating func takeAreas(from ready: Piece) {
        let left = Set(sections.map(\.id))
        for i in sections.indices {
            guard let same = ready.section(sections[i].id) else { continue }
            sections[i].takeArea(of: same)
            // Inzwischen verbunden: Die Ausschnitte der verschwundenen Abschnitte gehören dazu.
            for gone in ready.sections where !left.contains(gone.id) && sections[i].contains(bar: gone.fromBar) { sections[i].joinArea(of: gone) }
        }
    }

    /// Neues Stück aus einer Auswertung.
    static func from(_ analysis: SheetMusicAnalysis, now: Date = Date()) -> Piece {
        let target = TempoLadder.clamp(analysis.tempoBpm > 0 ? analysis.tempoBpm : Meter.defaultTarget)
        var suggestions = analysis.sections.filter { $0.toBar >= $0.fromBar && $0.fromBar > 0 }
        if suggestions.isEmpty, analysis.totalBars > 0 {
            suggestions = Meter.autoSections(totalBars: analysis.totalBars)
        }
        // Beginnen zwei am selben Takt, gilt der kürzere zuerst, der längere beginnt danach; steht einer doppelt da, zählt er einmal.
        suggestions.sort { ($0.fromBar, $0.toBar) < ($1.fromBar, $1.toBar) }
        var sections = suggestions.map { suggestion -> PieceSection in
            let start = suggestion.startBpm > 0
                ? min(TempoLadder.clamp(suggestion.startBpm), target)
                : TempoLadder.clamp(Int((Double(target) * 0.6).rounded()))
            return PieceSection(
                fromBar: suggestion.fromBar, toBar: suggestion.toBar, label: suggestion.label,
                difficulty: min(max(suggestion.difficulty, 1), 5), startBpm: start, tip: suggestion.tip,
                state: SectionState(currentBpm: start), area: suggestion.area
            )
        }
        sections = Self.untangled(sections)
        let bars = max(analysis.totalBars, sections.map(\.toBar).max() ?? 0)
        return Piece(
            title: analysis.title, composer: analysis.composer, instrument: analysis.instrument, key: analysis.key,
            timeSignature: analysis.timeSignature, tempoMarking: analysis.tempoMarking, printedBpm: max(analysis.tempoBpm, 0),
            totalBars: bars, level: analysis.level, sections: sections,
            hardSpots: analysis.hardSpots.map { HardSpot(bar: $0.bar, kind: $0.kind, what: $0.what, howToPractice: $0.howToPractice) },
            targetBpm: target, performanceDate: nil, firstStep: analysis.firstStep, createdAt: now,
            tempoUnit: TempoUnit(rawValue: analysis.tempoUnit).flatMap { Meter.clicks(analysis.timeSignature, unit: $0) == nil ? nil : $0 },
            isStraight: analysis.isStraight
        )
    }

    /// Kein gelesener Abschnitt liegt in einem anderen: Sonst spränge sein Ende beim ersten Tipp auf „−“, und Takte gehörten zu keinem mehr.
    /// Teilen sich zwei Nachbarn nur die Takte an der Grenze (1–8 und 8–16), bleibt das, wie es gelesen ist.
    private static func untangled(_ sections: [PieceSection]) -> [PieceSection] {
        var out: [PieceSection] = []
        for section in sections {
            var next = section
            if var last = out.last {
                if next.fromBar <= last.fromBar {
                    guard next.toBar > last.toBar else { continue }
                    next.setBars(last.toBar + 1, next.toBar)
                }
                last.hand(over: &next)
                out[out.count - 1] = last
            }
            out.append(next)
        }
        return out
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

    /// „Sichern“ im Blatt eines Abschnitts: Name, Tempo und letzter Takt. Das Ende gilt nur, wenn es dort geändert wurde: Umschließt ein
    /// gelesener Abschnitt den nächsten, würde er sonst schon beim Umbenennen kürzer.
    mutating func apply(_ edited: PieceSection) {
        guard let index = sections.firstIndex(where: { $0.id == edited.id }) else { return }
        sections[index].label = edited.label
        setCurrent(edited.state.currentBpm, sectionID: edited.id)
        if edited.toBar != sections[index].toBar { setEnd(edited.id, bar: edited.toBar) }
    }

    /// Neues Stück ohne Foto: Abschnitte zu acht Takten, Start bei 60 % des Zieltempos.
    static func manual(title: String, composer: String = "", bars: Int, timeSignature: String, target: Int, instrument: String = "",
                       now: Date = Date()) -> Piece {
        let target = TempoLadder.clamp(target)
        let start = defaultStart(target)
        let bars = min(max(bars, 1), 2000)
        let sections = Meter.autoSections(totalBars: bars).map {
            PieceSection(fromBar: $0.fromBar, toBar: $0.toBar, label: "", difficulty: 0, startBpm: start, tip: "", state: SectionState(currentBpm: start))
        }
        return Piece(title: title, composer: composer, instrument: instrument, key: "", timeSignature: timeSignature, tempoMarking: "", printedBpm: 0,
                     totalBars: bars, level: "unknown", sections: sections, hardSpots: [], targetBpm: target, performanceDate: nil, firstStep: "",
                     createdAt: now, tempoUnit: Meter.usualUnit(timeSignature))
    }

    /// Teilt einen Abschnitt nach dem Takt `bar`. Beide Hälften behalten den Übe-Stand.
    mutating func split(_ id: UUID, after bar: Int) {
        guard let index = sections.firstIndex(where: { $0.id == id }), bar >= sections[index].fromBar, bar < sections[index].toBar else { return }
        var second = sections[index]
        second.id = UUID()
        second.fromBar = bar + 1
        second.label = ""
        second.mark(nil)
        sections[index].setBars(sections[index].fromBar, bar)
        sections.insert(second, at: index + 1)
    }

    /// Verbindet einen Abschnitt mit dem nächsten. Es gilt der schwächere Stand: Neues ist erst sauber, wenn alles sauber ist.
    mutating func mergeWithNext(_ id: UUID) {
        guard let index = sections.firstIndex(where: { $0.id == id }), index + 1 < sections.count else { return }
        let next = sections[index + 1]
        var merged = sections[index]
        merged.setBars(merged.fromBar, max(merged.toBar, next.toBar))
        merged.difficulty = max(merged.difficulty, next.difficulty)
        merged.startBpm = min(merged.startBpm, next.startBpm)
        merged.tip = [merged.tip, next.tip].filter { !$0.isEmpty }.joined(separator: " ")
        merged.state.currentBpm = min(merged.state.currentBpm, next.state.currentBpm)
        merged.state.status = merged.state.status == next.state.status ? merged.state.status : .shaky
        merged.state.cleanPasses = min(merged.state.cleanPasses, next.state.cleanPasses)
        merged.joinArea(of: next)
        sections[index] = merged
        sections.remove(at: index + 1)
    }

    /// Letzter Takt eines Abschnitts; der folgende beginnt danach. Kein Abschnitt verliert seinen letzten Takt.
    mutating func setEnd(_ id: UUID, bar: Int) {
        guard let index = sections.firstIndex(where: { $0.id == id }) else { return }
        if index + 1 < sections.count {
            // Überschneiden sich gelesene Abschnitte, ist dazwischen vielleicht kein Platz für eine Grenze.
            guard sections[index + 1].toBar > sections[index].fromBar else { return }
            let value = min(max(bar, sections[index].fromBar), sections[index + 1].toBar - 1)
            sections[index].setBars(sections[index].fromBar, value)
            sections[index + 1].setBars(value + 1, sections[index + 1].toBar)
        } else {
            sections[index].setBars(sections[index].fromBar, max(bar, sections[index].fromBar))
            changeTotal(max(sections[index].toBar, 1))
        }
    }

    /// Neue Taktzahl für ein vorhandenes Stück: Der letzte Abschnitt wächst oder endet früher; ganz überzählige fallen weg.
    mutating func setTotalBars(_ count: Int) {
        let count = min(max(count, 1), 2000)
        sections.removeAll { $0.fromBar > count }
        if let last = sections.indices.last { sections[last].setBars(sections[last].fromBar, count) }
        hardSpots.removeAll { $0.bar > count }
        changeTotal(count)
    }

    /// War die Taktzahl falsch gelesen, stimmt auch die Aussage nicht mehr, dass das Stück durchgeht.
    private mutating func changeTotal(_ count: Int) {
        if count != totalBars { isStraight = nil }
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

/// Notenwert, den eine Tempozahl zählt. Namen wie im Rezept `sheetmusic` (Feld `tempo_unit`).
enum TempoUnit: String, Codable, CaseIterable {
    case eighth, quarter, dottedQuarter = "dotted_quarter", half, dottedHalf = "dotted_half"

    /// Länge in Achteln.
    var eighths: Int {
        switch self {
        case .eighth: return 1
        case .quarter: return 2
        case .dottedQuarter: return 3
        case .half: return 4
        case .dottedHalf: return 6
        }
    }

    /// „Punktierte Viertel“.
    var title: String { T("unit.\(rawValue)") }
}

/// „Klick auf“ hin und her: Gerechnet wird immer von den Werten vor der ersten Umstellung aus. So kommt beim Zurückstellen genau
/// derselbe Stand heraus, nicht ein gerundeter. Hat sich dazwischen ein Tempo geändert, gelten die neuen Werte.
struct UnitSwitch {
    private struct Values: Equatable {
        let unit: TempoUnit?
        let meter: String
        let target: Int
        let printed: Int
        let tempos: [UUID: [Int]]

        init(_ piece: Piece) {
            unit = piece.tempoUnit
            meter = piece.timeSignature
            target = piece.targetBpm
            printed = piece.printedBpm
            tempos = Dictionary(piece.sections.map { ($0.id, [$0.startBpm, $0.state.currentBpm]) }, uniquingKeysWith: { a, _ in a })
        }

        func write(to piece: inout Piece) {
            piece.tempoUnit = unit
            piece.targetBpm = target
            piece.printedBpm = printed
            for i in piece.sections.indices {
                guard let values = tempos[piece.sections[i].id] else { continue }
                piece.sections[i].startBpm = values[0]
                piece.sections[i].state.currentBpm = values[1]
            }
        }
    }

    private var first: Values?
    private var last: Values?

    /// Das Stück mit den Werten, von denen aus gerechnet wird.
    private func base(_ piece: Piece) -> Piece {
        guard let first, last == Values(piece) else { return piece }
        var out = piece
        first.write(to: &out)
        return out
    }

    func conflict(with unit: TempoUnit, in piece: Piece) -> Int? { base(piece).conflict(with: unit) }

    mutating func set(_ unit: TempoUnit, on piece: inout Piece) {
        var next = base(piece)
        first = Values(next)
        if unit != next.clickUnit { next.setUnit(unit) }
        piece = next
        last = Values(piece)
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

    private static func parts(_ signature: String) -> (top: Int, bottom: Int)? {
        let text = signature.trimmingCharacters(in: .whitespacesAndNewlines)
        if text == "C" || text == "c" { return (4, 4) }
        if text == "¢" || text.uppercased() == "ALLA BREVE" { return (2, 2) }
        let numbers = text.split(separator: "/").map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard numbers.count == 2, let top = numbers[0], let bottom = numbers[1], top > 0, [1, 2, 4, 8, 16].contains(bottom) else { return nil }
        return (top, bottom)
    }

    /// Klicks je Takt, wenn `unit` zählt; `nil`, wenn die Note nicht glatt in den Takt passt.
    static func clicks(_ signature: String, unit: TempoUnit) -> Int? {
        guard let (top, bottom) = parts(signature) else { return nil }
        // In Sechzehnteln gerechnet, damit auch 3/16 aufgeht.
        let bar = top * 16 / bottom, note = unit.eighths * 2
        guard bar % note == 0 else { return nil }
        let count = bar / note
        return (1...16).contains(count) ? count : nil
    }

    /// Übliche Zählnote: 6/8, 9/8 und 12/8 in punktierten Vierteln, sonst der Nenner der Taktart.
    static func usualUnit(_ signature: String) -> TempoUnit? {
        guard let (top, bottom) = parts(signature) else { return nil }
        switch bottom {
        case 2: return .half
        case 4: return .quarter
        case 8: return top > 3 && top % 3 == 0 ? .dottedQuarter : .eighth
        default: return nil
        }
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
    /// Erster und letzter Takt, der zu hören ist; `nil` beim ganzen Stück. Der Abschnitt kann später andere Grenzen bekommen.
    var bars: [Int]? = nil
}
