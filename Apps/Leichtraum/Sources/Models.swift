import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/declutter.ts).
struct DeclutterPlan: Codable, Equatable {
    var isSpace: Bool
    var photoProblem: String
    var space: SpaceFacts
    var zones: [Zone]
    var tasks: [PlanTask]
    var items: [PlanItem]
    var changes: [String]
    var storageTip: String
    var encouragement: String
    /// Nur beim Nachher-Foto: Zeigen beide Fotos denselben Raum? Ohne Vergleich oder ohne Antwort `unclear`.
    var sameSpace: SameSpace

    enum CodingKeys: String, CodingKey {
        case sameSpace = "same_space"
        case isSpace = "is_space", photoProblem = "photo_problem", space, zones, tasks, items, changes
        case storageTip = "storage_tip", encouragement
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isSpace = try c.decode(Bool.self, forKey: .isSpace)
        photoProblem = try c.decodeIfPresent(String.self, forKey: .photoProblem) ?? "none"
        space = try c.decode(SpaceFacts.self, forKey: .space)
        zones = try c.decodeIfPresent([Zone].self, forKey: .zones) ?? []
        tasks = try c.decodeIfPresent([PlanTask].self, forKey: .tasks) ?? []
        items = try c.decodeIfPresent([PlanItem].self, forKey: .items) ?? []
        changes = try c.decodeIfPresent([String].self, forKey: .changes) ?? []
        storageTip = try c.decodeIfPresent(String.self, forKey: .storageTip) ?? ""
        encouragement = try c.decodeIfPresent(String.self, forKey: .encouragement) ?? ""
        sameSpace = (try? c.decode(SameSpace.self, forKey: .sameSpace)) ?? .unclear
    }

    /// Brauchbar heißt: ein Raum wurde erkannt und es gibt einen Plan oder (beim Nachher-Foto) Veränderungen.
    var isUsable: Bool { isSpace && (!tasks.isEmpty || !items.isEmpty || !changes.isEmpty) }

    /// Ein Nachher-Foto ist auch ohne neue Aufgaben und ohne Veränderungen brauchbar: Dann ist einfach nichts mehr zu tun.
    func isUsable(after: Bool) -> Bool { after ? isSpace : isUsable }

    /// Der Plan, wie ihn die App zeigt und speichert: Vorsicht-Regel, keine zwei gleichen Namen.
    func prepared(_ words: CareWords? = CareGuard.words) -> DeclutterPlan {
        var plan = self
        plan.items = Tally.numbered(items.map { CareGuard.item($0, words) }, name: \.name, zone: \.zone)
        plan.tasks = Tally.numbered(tasks.map { CareGuard.task($0, words) }, name: \.title, zone: \.zone)
        var names = Set<String>()
        plan.zones = zones.filter { names.insert($0.name).inserted }
        if CareGuard.isTrashAdvice(storageTip, words) { plan.storageTip = "" }
        return plan
    }
}

enum SameSpace: String, Codable {
    case yes, no, unclear
}

struct SpaceFacts: Codable, Equatable {
    var name: String
    var kind: String
    var summary: String
    /// Was das Foto nicht zeigen kann (geschlossene Schränke, Kisten). Leer, wenn nichts.
    var hiddenNote: String

    enum CodingKeys: String, CodingKey {
        case name, kind, summary, hiddenNote = "hidden_note"
    }

    init(name: String, kind: String, summary: String, hiddenNote: String = "") {
        self.name = name; self.kind = kind; self.summary = summary; self.hiddenNote = hiddenNote
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "other"
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        hiddenNote = try c.decodeIfPresent(String.self, forKey: .hiddenNote) ?? ""
    }
}

/// Lage im Foto als Anteil von Breite und Höhe (0 bis 1, Ursprung oben links). Im JSON stehen ganze Prozent.
struct PhotoBox: Codable, Equatable, Hashable {
    var left: Double
    var top: Double
    var width: Double
    var height: Double

    var right: Double { left + width }
    var bottom: Double { top + height }

    enum CodingKeys: String, CodingKey { case left, top, width, height }

    init(left: Double, top: Double, width: Double, height: Double) {
        self.left = left; self.top = top; self.width = width; self.height = height
    }

    /// Wirft, wenn ein Wert fehlt oder die Fläche keine ist (die KI schickt 0, wenn sie den Ort nicht kennt).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func share(_ key: CodingKeys) throws -> Double { min(1, max(0, try c.decode(Double.self, forKey: key) / 100)) }
        left = try share(.left)
        top = try share(.top)
        width = min(try share(.width), 1 - left)
        height = min(try share(.height), 1 - top)
        guard width >= 0.03, height >= 0.03 else {
            throw DecodingError.dataCorruptedError(forKey: .width, in: c, debugDescription: "empty box")
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(left * 100, forKey: .left)
        try c.encode(top * 100, forKey: .top)
        try c.encode(width * 100, forKey: .width)
        try c.encode(height * 100, forKey: .height)
    }
}

struct Zone: Codable, Equatable, Hashable {
    var name: String
    var note: String
    /// Wo die Zone im Foto liegt. `nil` bei älteren Räumen und wenn die KI den Ort nicht kennt.
    var box: PhotoBox?
    /// Nur in den Beispielen: Umriss entlang der Gegenstände, je Punkt [x, y] in Prozent. Ohne ihn gilt `box`.
    var outline: [[Double]]?
    /// Nur in den Beispielen: Was von der Zone stehen bleibt, solange sie offen ist, während ringsum das aufgeräumte Foto zu sehen ist.
    /// Ohne ihn gilt `outline`.
    var keep: [[Double]]?
    /// Nur in den Beispielen: Platz des Schilds [x, y] in Prozent. Ohne ihn oben links an der Zone.
    var label: [Double]?
    /// Nur in den Beispielen: gerader Streifen [oben, Höhe] in Prozent für „Heute“ und „Räume“.
    var band: [Double]?
    /// Nur in den Beispielen: Name des mitgelieferten Freistellers der ganzen Zone.
    var cutout: String?

    /// Die Zone als gerader Streifen über die ganze Breite, sonst unverändert.
    var flat: Zone {
        guard let band else { return self }
        return Zone(name: name, note: note, box: PhotoBox(left: 0, top: band[0] / 100, width: 1, height: band[1] / 100))
    }

    /// Die Zone mit dem Umriss dessen, was stehen bleibt.
    var kept: Zone {
        guard let keep else { return self }
        var zone = self
        zone.outline = keep
        return zone
    }

    /// Für nahe Ausschnitte: Ein Umriss, der bis zum unteren Fotorand reicht, füllt auch die Ecke links davon. Was dort nur hereinragt
    /// (im Beispiel die Bettdecke), stünde im Ausschnitt sonst als unverständlicher Rest.
    var closed: Zone {
        guard let outline, let edge = outline.firstIndex(where: { $0[1] >= 100 }) else { return self }
        var zone = self
        zone.outline = Array(outline[...edge]) + [[0, 100]]
        return zone
    }

    enum CodingKeys: String, CodingKey { case name, note, outline, keep, label, band, cutout }

    init(name: String, note: String = "", box: PhotoBox? = nil, outline: [[Double]]? = nil) {
        self.name = name; self.note = note; self.box = box; self.outline = outline
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        outline = Self.clean(try? c.decodeIfPresent([[Double]].self, forKey: .outline))
        keep = Self.clean(try? c.decodeIfPresent([[Double]].self, forKey: .keep))
        label = (try? c.decodeIfPresent([Double].self, forKey: .label)).flatMap { $0.count == 2 ? $0 : nil }
        band = (try? c.decodeIfPresent([Double].self, forKey: .band)).flatMap { $0.count == 2 ? $0 : nil }
        cutout = try? c.decodeIfPresent(String.self, forKey: .cutout)
        box = try? PhotoBox(from: decoder)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(note, forKey: .note)
        try c.encodeIfPresent(outline, forKey: .outline)
        try c.encodeIfPresent(keep, forKey: .keep)
        try c.encodeIfPresent(label, forKey: .label)
        try c.encodeIfPresent(band, forKey: .band)
        try c.encodeIfPresent(cutout, forKey: .cutout)
        try box?.encode(to: encoder)
    }

    /// Ein Umriss braucht mindestens drei Punkte aus je zwei Zahlen.
    private static func clean(_ points: [[Double]]?) -> [[Double]]? {
        guard let points, points.count >= 3, points.allSatisfy({ $0.count == 2 }) else { return nil }
        return points
    }
}

/// Die vier Stapel beim Ausmisten. Entscheiden tut immer der Mensch.
enum Decision: String, Codable, CaseIterable, Identifiable {
    case keep, sell, donate, trash

    var id: String { rawValue }
    var title: String { T("decision.\(rawValue)") }

    /// „noch verkaufen“: was mit einem entschiedenen Ding noch zu tun ist.
    var todo: String { T("decision.\(rawValue).todo") }
    /// „verkauft“: wohin es gegangen ist.
    var gone: String { T("decision.\(rawValue).gone") }

    /// Beschriftung des Hakens "erledigt" je Stapel.
    var doneLabel: String { T("decision.\(rawValue).done") }
}

struct PlanItem: Codable, Equatable, Hashable, Identifiable {
    var name: String
    var zone: String
    /// Hat die KI es sicher erkannt?
    var sure: Bool
    /// Hilfsfrage, damit der Mensch selbst entscheidet.
    var question: String
    /// Vorschlag der KI (nur Hinweis).
    var suggestion: Decision
    var reason: String
    /// "Könnte sich lohnen, genauer ansehen" (ohne Geldbetrag).
    var worthALook: Bool
    /// Entscheidung des Menschen; `nil` = noch offen.
    var decision: Decision?
    /// Erledigt (weggebracht, verkauft, eingeräumt).
    var isDone: Bool = false
    /// Wo das Ding im Foto liegt (`nil`, wenn unbekannt).
    var box: PhotoBox?
    /// Braucht das Ding Vorsicht (Batterie, Medikament, Ausweis …)? Dann schlägt die App nie „Entsorgen“ vor.
    var care: Care?
    /// Gefahrgruppe, wie die KI sie gemeldet hat; `nil`, wenn die Antwort das Feld noch nicht hatte.
    var hazard: Hazard?
    /// Nur in den Beispielen: Name des mitgelieferten Freistellers. Er füllt `box` genau aus.
    /// Leer heißt: Vom Ding ist zu wenig zu sehen, es bleibt beim rechteckigen Ausschnitt.
    var cutout: String?

    var id: String { name + "|" + zone }
    /// Was als Vorschlag dasteht. Bei Batterien, Medikamenten, Farben, Geräten und Fremdem steht statt „Behalten“ nur, wohin damit.
    var shownSuggestion: Decision? { care?.hidesKeep == true && suggestion == .keep ? nil : suggestion }
    /// Entschieden, aber noch nicht weggebracht.
    var isWaiting: Bool { !isDone && (decision ?? .keep) != .keep }
    /// Entschieden und weg.
    var isGone: Bool { isDone && (decision ?? .keep) != .keep }

    enum CodingKeys: String, CodingKey {
        case name, zone, sure, question, suggestion, reason, worthALook = "worth_a_look", decision, isDone = "is_done", cutout, care, hazard
    }

    init(name: String, zone: String, sure: Bool = true, question: String = "", suggestion: Decision = .keep,
         reason: String = "", worthALook: Bool = false, decision: Decision? = nil, isDone: Bool = false, box: PhotoBox? = nil) {
        self.box = box
        self.name = name; self.zone = zone; self.sure = sure; self.question = question; self.suggestion = suggestion
        self.reason = reason; self.worthALook = worthALook; self.decision = decision; self.isDone = isDone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        zone = try c.decodeIfPresent(String.self, forKey: .zone) ?? ""
        sure = try c.decodeIfPresent(Bool.self, forKey: .sure) ?? true
        question = try c.decodeIfPresent(String.self, forKey: .question) ?? ""
        // Unbekannter Vorschlag: lieber "behalten" als etwas Falsches vorschlagen.
        suggestion = (try? c.decode(Decision.self, forKey: .suggestion)) ?? .keep
        reason = try c.decodeIfPresent(String.self, forKey: .reason) ?? ""
        worthALook = try c.decodeIfPresent(Bool.self, forKey: .worthALook) ?? false
        decision = try? c.decodeIfPresent(Decision.self, forKey: .decision)
        isDone = try c.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
        cutout = try c.decodeIfPresent(String.self, forKey: .cutout)
        care = Care.told(try? c.decodeIfPresent(String.self, forKey: .care))
        hazard = try? c.decodeIfPresent(Hazard.self, forKey: .hazard)
        box = try? PhotoBox(from: decoder)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(zone, forKey: .zone)
        try c.encode(sure, forKey: .sure)
        try c.encode(question, forKey: .question)
        try c.encode(suggestion, forKey: .suggestion)
        try c.encode(reason, forKey: .reason)
        try c.encode(worthALook, forKey: .worthALook)
        try c.encodeIfPresent(decision, forKey: .decision)
        try c.encode(isDone, forKey: .isDone)
        try c.encodeIfPresent(cutout, forKey: .cutout)
        try c.encodeIfPresent(care, forKey: .care)
        try c.encodeIfPresent(hazard, forKey: .hazard)
        try box?.encode(to: encoder)
    }
}

struct PlanTask: Codable, Equatable, Hashable, Identifiable {
    var title: String
    var zone: String
    var why: String
    var minutesMin: Int
    var minutesMax: Int
    var steps: [String]
    /// Nur in der App: erledigt.
    var isDone: Bool = false
    /// Nur in der App: selbst hinzugefügt.
    var isOwn: Bool = false
    /// Kommt darin etwas vor, das Vorsicht braucht? Dann steht der Satz dazu bei der Aufgabe.
    var care: Care?
    /// Gefahrgruppe, wie die KI sie gemeldet hat; `nil`, wenn die Antwort das Feld noch nicht hatte.
    var hazard: Hazard?

    var id: String { title + "|" + zone }

    enum CodingKeys: String, CodingKey {
        case title, zone, why, minutesMin = "minutes_min", minutesMax = "minutes_max", steps, isDone = "is_done", isOwn = "is_own", care, hazard
    }

    init(title: String, zone: String, why: String = "", minutesMin: Int = 10, minutesMax: Int = 15, steps: [String] = [],
         isDone: Bool = false, isOwn: Bool = false) {
        self.title = title; self.zone = zone; self.why = why; self.steps = steps; self.isDone = isDone; self.isOwn = isOwn
        (self.minutesMin, self.minutesMax) = Tally.cleanRange(minutesMin, minutesMax)
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decode(String.self, forKey: .title)
        zone = try c.decodeIfPresent(String.self, forKey: .zone) ?? ""
        why = try c.decodeIfPresent(String.self, forKey: .why) ?? ""
        steps = try c.decodeIfPresent([String].self, forKey: .steps) ?? []
        isDone = try c.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
        isOwn = try c.decodeIfPresent(Bool.self, forKey: .isOwn) ?? false
        care = Care.told(try? c.decodeIfPresent(String.self, forKey: .care))
        hazard = try? c.decodeIfPresent(Hazard.self, forKey: .hazard)
        (minutesMin, minutesMax) = Tally.cleanRange(
            try c.decodeIfPresent(Int.self, forKey: .minutesMin) ?? 10,
            try c.decodeIfPresent(Int.self, forKey: .minutesMax) ?? 15
        )
    }

    /// Länge des Uhr-Blocks: die obere Grenze der Spanne.
    var timerMinutes: Int { minutesMax }
}

/// Ein Raum (Zimmer, Schrank, Ecke). Liegt nur auf dem iPhone.
@Model
final class Space {
    var name: String = ""
    var kind: String = "other"
    var summary: String = ""
    var hiddenNote: String = ""
    var createdAt: Date = Date()
    var finishedAt: Date?
    var storageTip: String = ""
    var changesData: Data?
    var itemsData: Data?
    var tasksData: Data?
    var zonesData: Data?
    /// Zonen, deren letzte Aufgabe gestrichen wurde, ohne dass dort etwas getan war.
    var struckData: Data?
    @Attribute(.externalStorage) var beforePhoto: Data?
    @Attribute(.externalStorage) var afterPhoto: Data?

    init(plan raw: DeclutterPlan, photo: Data?) {
        let plan = raw.prepared()
        name = plan.space.name
        kind = plan.space.kind
        summary = plan.space.summary
        hiddenNote = plan.space.hiddenNote
        storageTip = plan.storageTip
        beforePhoto = photo
        items = plan.items
        tasks = plan.tasks
        zones = plan.zones
    }

    var items: [PlanItem] {
        get { itemsData.flatMap { try? JSONDecoder().decode([PlanItem].self, from: $0) } ?? [] }
        set { itemsData = try? JSONEncoder().encode(newValue) }
    }

    var tasks: [PlanTask] {
        get { tasksData.flatMap { try? JSONDecoder().decode([PlanTask].self, from: $0) } ?? [] }
        set { tasksData = try? JSONEncoder().encode(newValue) }
    }

    var zones: [Zone] {
        get { zonesData.flatMap { try? JSONDecoder().decode([Zone].self, from: $0) } ?? [] }
        set { zonesData = try? JSONEncoder().encode(newValue) }
    }

    /// Was das Nachher-Foto an Veränderung zeigt.
    var changes: [String] {
        get { changesData.flatMap { try? JSONDecoder().decode([String].self, from: $0) } ?? [] }
        set { changesData = try? JSONEncoder().encode(newValue) }
    }

    var struckZones: [String] {
        get { struckData.flatMap { try? JSONDecoder().decode([String].self, from: $0) } ?? [] }
        set { struckData = try? JSONEncoder().encode(newValue) }
    }

    var isFinished: Bool { finishedAt != nil }

    var openTasks: Int { tasks.filter { !$0.isDone }.count }
    /// Es gab Aufgaben und alle sind abgehakt. Ein leerer Plan ist nicht „erledigt“.
    var isAllDone: Bool { !tasks.isEmpty && nextTask == nil }

    var nextTask: PlanTask? { tasks.first { !$0.isDone } }

    /// Die Zone, die gerade dran ist (die der nächsten Aufgabe).
    var currentZone: String? { nextTask?.zone }

    var letGoDone: Int { Tally.letGo(items) }

    /// Geschaffte Zonen: Sie verschwinden aus dem Foto.
    var goneZones: Set<String> { Tally.goneZones(zones: zones, tasks: tasks, struck: struckZones) }

    /// Geschaffte Zonen, die sich im Foto abdecken lassen. Leer, wenn die Lage unbekannt oder unklar ist.
    var goneAreas: [Zone] {
        guard ZoneLayout.of(zones) != .whole else { return [] }
        let gone = goneZones
        return zones.filter { gone.contains($0.name) }
    }

    /// Im Beispiel gibt es zum Vorher-Foto ein deckungsgleiches aufgeräumtes. Sobald eine Zone geschafft ist, zeigt der nahe Ausschnitt
    /// es überall außer in den offenen Zonen. `nil` bei eigenen Fotos und solange nichts geschafft ist.
    func tidy(showing zone: String? = nil) -> TidyPhoto? {
        let all = zones
        guard all.contains(where: { $0.keep != nil }) else { return nil }
        let gone = goneZones
        let open = all.filter { $0.name == zone || !gone.contains($0.name) }
        guard !open.isEmpty, open.count < all.count, let image = Demo.image(.cornerAfter) else { return nil }
        return TidyPhoto(image: image, open: open.map(\.kept))
    }

    /// Die Zonen für „Heute“ und „Räume“: gerade Streifen, wo es welche gibt.
    var flatZones: [Zone] { zones.map(\.flat) }

    /// Nahaufnahmen je Zone, für den Fall, dass nur noch eine offen ist.
    var closeUps: [String: PhotoBox] {
        let things = items
        var found: [String: PhotoBox] = [:]
        for zone in flatZones { found[zone.name] = Tally.closeUp(zone, items: things) }
        return found
    }

    /// Nahaufnahmen für die kleinen Kacheln in „Räume“: die wahre Lage der Zone, damit etwa der ganze Stuhl zu sehen ist.
    var tileCloseUps: [String: PhotoBox] {
        let things = items
        var found: [String: PhotoBox] = [:]
        for zone in zones { found[zone.name] = Tally.closeUp(zone, items: things) }
        return found
    }

    /// Höchstens noch so viele Minuten.
    var minutesLeft: Int { tasks.filter { !$0.isDone }.reduce(0) { $0 + $1.minutesMax } }

    /// Entscheidung zu einem Ding ändern. Noch einmal dieselbe Wahl nimmt sie zurück.
    func decide(_ itemID: String, _ decision: Decision) {
        var all = items
        guard let index = all.firstIndex(where: { $0.id == itemID }) else { return }
        all[index].decision = all[index].decision == decision ? nil : decision
        // Eine neue Entscheidung ist noch nicht ausgeführt.
        all[index].isDone = false
        items = all
        AppRecipe.noteKeep(all[index].name, all[index].decision == .keep && all[index].suggestion != .keep)
    }

    /// Ersetzt ein Ding (Rückgängig).
    func restore(_ item: PlanItem) {
        items = items.map { $0.id == item.id ? item : $0 }
        AppRecipe.noteKeep(item.name, item.decision == .keep && item.suggestion != .keep)
    }

    func toggleDone(itemID: String) {
        items = items.map { var item = $0; if item.id == itemID { item.isDone.toggle() }; return item }
    }

    func toggleDone(taskID: String) {
        guard let task = tasks.first(where: { $0.id == taskID }) else { return }
        setDone(taskID: taskID, !task.isDone)
    }

    /// Wieder offen heißt: Auch der Raum ist wieder offen. Ist alles abgehakt und das Nachher-Foto da, ist er fertig.
    func setDone(taskID: String, _ isDone: Bool) {
        tasks = tasks.map { var task = $0; if task.id == taskID { task.isDone = isDone }; return task }
        if !isDone {
            finishedAt = nil
        } else {
            finishIfReady()
        }
    }

    private func finishIfReady() {
        if isAllDone, afterPhoto != nil, finishedAt == nil { finishedAt = .now }
    }

    /// Eigene Aufgabe dazu. Dieselbe noch einmal macht die vorhandene wieder offen.
    func add(_ task: PlanTask) {
        tasks = Tally.merge(tasks, left: [task])
        finishedAt = nil
    }

    /// Aufgabe streichen. Gestrichen ist nicht getan: Bleibt in der Zone nichts übrig, verschwindet sie nicht aus dem Foto.
    @discardableResult
    func strike(taskID: String) -> StruckTask? {
        guard let index = tasks.firstIndex(where: { $0.id == taskID }) else { return nil }
        let task = tasks[index]
        let before = StruckTask(task: task, index: index, wasZoneStruck: struckZones.contains(task.zone), finishedAt: finishedAt)
        tasks = tasks.filter { $0.id != taskID }
        if !tasks.contains(where: { $0.zone == task.zone }), !struckZones.contains(task.zone) { struckZones.append(task.zone) }
        finishIfReady()
        return before
    }

    /// Gestrichenes zurücknehmen: an den alten Platz, die Zone und „geschafft“ wie davor.
    func putBack(_ struck: StruckTask) {
        var all = tasks
        guard !all.contains(where: { $0.id == struck.task.id }) else { return }
        all.insert(struck.task, at: min(struck.index, all.count))
        tasks = all
        if !struck.wasZoneStruck { struckZones = struckZones.filter { $0 != struck.task.zone } }
        finishedAt = struck.finishedAt
    }

    enum ZoneRename: Equatable { case done, unchanged, taken }

    /// Eine Zone umbenennen, samt ihren Aufgaben und Dingen. `taken`: Eine andere Zone heißt schon so, nichts hat sich geändert.
    func renameZone(_ old: String, to new: String) -> ZoneRename {
        let name = new.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name != old else { return .unchanged }
        guard !zones.contains(where: { $0.name == name }) else { return .taken }
        zones = zones.map { var zone = $0; if zone.name == old { zone.name = name }; return zone }
        tasks = tasks.map { var task = $0; if task.zone == old { task.zone = name }; return task }
        items = items.map { var item = $0; if item.zone == old { item.zone = name }; return item }
        struckZones = struckZones.map { $0 == old ? name : $0 }
        return .done
    }

    /// Den Raum umbenennen; seine Blöcke im Verlauf gehen mit, außer ein anderer Raum trägt denselben alten Namen.
    func rename(_ new: String, sessions: [FocusSession], others: [Space]) {
        let name = new.trimmingCharacters(in: .whitespacesAndNewlines)
        let old = self.name
        guard !name.isEmpty, name != old else { return }
        if !others.contains(where: { $0.persistentModelID != persistentModelID && $0.name == old }) {
            for session in sessions where session.spaceName == old { session.spaceName = name }
        }
        self.name = name
    }

    /// Nachher-Foto übernehmen. Fertig ist der Raum nur, wenn keine Aufgabe mehr offen ist; sonst entscheidet der Mensch.
    /// - Parameter compared: Hat die KI beide Fotos gesehen und denselben Raum erkannt? Nur dann gelten ihre Sätze zur Veränderung.
    func applyAfter(_ plan: DeclutterPlan, photo: Data?, compared: Bool) {
        afterPhoto = photo
        changes = compared ? plan.changes : []
        if !plan.storageTip.isEmpty { storageTip = plan.storageTip }
        tasks = Tally.merge(tasks, left: plan.tasks)
        finishedAt = isAllDone ? .now : nil
    }
}

/// Ein abgeschlossener Ausmist-Block mit Uhr.
@Model
final class FocusSession {
    var date: Date = Date()
    var minutes: Int = 15
    var spaceName: String = ""
    var taskTitle: String = ""

    init(date: Date = .now, minutes: Int, spaceName: String, taskTitle: String) {
        self.date = date
        self.minutes = minutes
        self.spaceName = spaceName
        self.taskTitle = taskTitle
    }
}

/// Eine gestrichene Aufgabe mit allem, was zum Zurücknehmen nötig ist.
struct StruckTask {
    let task: PlanTask
    let index: Int
    let wasZoneStruck: Bool
    let finishedAt: Date?
}

/// Stand einer Zone im Raum: noch nichts abgehakt, ein Teil oder alles.
enum ZoneState: Equatable {
    case open, started, done
}

/// Reine Rechenlogik (getestet).
enum Tally {
    static func zoneState(_ zone: String, tasks: [PlanTask]) -> ZoneState {
        let own = tasks.filter { $0.zone == zone }
        if !own.isEmpty, own.allSatisfy(\.isDone) { return .done }
        return own.contains(where: \.isDone) ? .started : .open
    }

    /// Geschafft ist eine Zone, wenn alle ihre Aufgaben erledigt sind. Sind alle Aufgaben des Raums erledigt, ist alles geschafft.
    /// Zonen aus `struck` (nur gestrichen, nichts getan) bleiben stehen.
    static func goneZones(zones: [Zone], tasks: [PlanTask], struck: [String] = []) -> Set<String> {
        guard !tasks.isEmpty else { return [] }
        if tasks.allSatisfy(\.isDone) {
            let used = Set(tasks.map(\.zone))
            return Set(zones.map(\.name).filter { used.contains($0) || !struck.contains($0) })
        }
        return Set(zones.map(\.name).filter { name in
            let own = tasks.filter { $0.zone == name }
            return !own.isEmpty && own.allSatisfy(\.isDone)
        })
    }

    /// Nahaufnahme einer Zone: Eine schmale Zone ist selbst der Ausschnitt. Ein Streifen über das ganze Foto wird so breit
    /// wie die Dinge, die dort noch liegen, und bleibt so hoch wie die Zone.
    /// `nil`, wenn die Lage fehlt oder die Dinge fast über die ganze Breite verteilt sind.
    static func closeUp(_ zone: Zone, items: [PlanItem]) -> PhotoBox? {
        guard let area = zone.box else { return nil }
        if area.width <= 0.7 { return area }
        let boxes = items.filter { $0.zone == zone.name && !$0.isGone }.compactMap(\.box)
        guard let left = boxes.map(\.left).min(), let right = boxes.map(\.right).max(), right - left <= 0.7 else { return nil }
        return PhotoBox(left: left, top: area.top, width: right - left, height: area.height)
    }

    /// Welchen Teil der Breite der gerade Streifen einer Zone zeigt: Geschaffte Zonen daneben gehören nicht mehr hinein.
    /// `nil` heißt: die ganze Breite.
    static func reach(_ name: String, zones: [Zone], gone: Set<String>) -> (left: Double, width: Double)? {
        guard let zone = zones.first(where: { $0.name == name }), let box = zone.box, let strip = zone.flat.box else { return nil }
        var left = 0.0
        var right = 1.0
        for other in zones where other.name != name && gone.contains(other.name) {
            guard let next = other.box, next.top < strip.bottom, next.bottom > strip.top else { continue }
            if next.left >= box.right - 0.02 {
                right = min(right, next.left)
            } else if next.right <= box.left + 0.02 {
                left = max(left, next.right)
            }
        }
        let width = right - left
        guard width < 1, width >= 0.3 else { return nil }
        return (left, width)
    }

    /// Zwei gleiche Namen in einer Zone bekommen eine Nummer („Karton“, „Karton 2“), sonst ließe sich nur das erste entscheiden.
    static func numbered<T>(_ list: [T], name: WritableKeyPath<T, String>, zone: KeyPath<T, String>) -> [T] {
        var used = Set<String>()
        let taken = Set(list.map { $0[keyPath: name] + "|" + $0[keyPath: zone] })
        return list.map { entry in
            var entry = entry
            let place = "|" + entry[keyPath: zone], base = entry[keyPath: name]
            var number = 2
            while !used.insert(entry[keyPath: name] + place).inserted {
                while taken.contains("\(base) \(number)" + place) { number += 1 }
                entry[keyPath: name] = "\(base) \(number)"
                number += 1
            }
            return entry
        }
    }

    /// Zonen in der Reihenfolge ihrer ersten Aufgabe, danach Zonen ohne Aufgabe.
    static func zoneOrder(zones: [Zone], tasks: [PlanTask]) -> [String] {
        var names: [String] = []
        for name in tasks.map(\.zone) + zones.map(\.name) where !names.contains(name) { names.append(name) }
        return names
    }

    /// Was das Nachher-Foto noch zeigt, kommt in den Plan. Eine schon abgehakte Aufgabe wird wieder offen, statt verloren zu gehen.
    static func merge(_ tasks: [PlanTask], left: [PlanTask]) -> [PlanTask] {
        var out = tasks
        for task in left {
            // Zuerst dieselbe Aufgabe in derselben Zone: „Sortieren“ am Boden macht nicht „Sortieren“ im Regal wieder offen.
            let same = out.firstIndex { $0.id == task.id } ?? out.firstIndex { $0.title == task.title }
            if let index = same { out[index].isDone = false } else { out.append(task) }
        }
        return out
    }

    /// Dinge, die weg sind: entschieden für verkaufen, spenden oder weg und abgehakt.
    static func letGo(_ items: [PlanItem]) -> Int {
        items.filter { ($0.decision ?? .keep) != .keep && $0.isDone }.count
    }

    /// Spanne säubern: 1 bis 60 Minuten, min ≤ max.
    static func cleanRange(_ low: Int, _ high: Int) -> (Int, Int) {
        let a = min(60, max(1, low)), b = min(60, max(1, high))
        return (min(a, b), max(a, b))
    }

    /// Serie, die nicht beschämt: zählt Tage in Folge, eine Lücke von einem Tag bricht sie nicht ("Pausentag").
    static func gentleStreak(_ dates: [Date], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        guard !days.isEmpty else { return 0 }
        var day = calendar.startOfDay(for: now)
        // Heute noch nichts getan zählt nicht als Bruch.
        if !days.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day) ?? day }
        var streak = 0
        var gap = 0
        while true {
            if days.contains(day) {
                streak += 1
                gap = 0
            } else {
                gap += 1
                if gap > 1 { break }
            }
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
            if streak == 0 && gap > 1 { break }
        }
        return streak
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
/// Ein Eintrag, der noch nie gespeichert war, gilt nicht als gelöscht: Seine Felder lassen sich lesen.
extension PersistentModel {
    var isGone: Bool { isDeleted || (modelContext == nil && persistentModelID.storeIdentifier != nil) }
}
