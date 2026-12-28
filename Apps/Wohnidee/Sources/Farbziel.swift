import Foundation

/// Was die Farbprobe selbst an einen Schritt geschrieben hat. Fehlt in älteren Räumen und in der Antwort der KI.
struct Farbmenge: Codable, Equatable, Hashable {
    /// Der Merkzettel im Wortlaut, z. B. „Salbei · #9DAA8F · 10 l“: So bleibt erkennbar, was von der App und was vom Nutzer ist.
    var text: String
    /// Mit Menge gehört der Schritt auf die Einkaufsliste, auch solange er noch keinen Preis hat.
    var hasLitres: Bool
    /// Die App hat den ganzen Schritt angelegt, weil der Nutzer es wollte.
    var isAdded = false
}

/// Was vor dem Sichern der Farbprobe zu fragen ist.
enum Farbfrage: Equatable {
    /// Es gibt keinen Schritt zum Streichen: einen anlegen?
    case newStep(amount: String)
    /// Am Schritt steht eigener Text: Menge dort ergänzen?
    case note(own: String, result: String)
}

/// Welcher Schritt Farbton und Menge trägt. Immer höchstens einer, damit nichts doppelt auf der Einkaufsliste steht.
enum Farbziel {
    typealias Change = InteriorProposal.Change

    /// Was die Seite „Farbbedarf“ versprechen darf.
    enum Versprechen: Equatable {
        case list, offer
        case step(String)
    }

    /// Erst der Schritt, an dem die Farbprobe schon steht, sonst der erste offene Schritt zum Streichen der Wand.
    static func index(in changes: [Change], done: Set<Int>, hasLitres: Bool = true) -> Int? {
        if let marked = changes.firstIndex(where: { $0.paint != nil }) { return marked }
        let walls = changes.indices.filter { isWall(changes[$0]) }
        if let open = walls.first(where: { changes[$0].stand(isDone: done.contains($0)) == .offen }) ?? walls.first { return open }
        // Ein bloßer Farbton durfte schon immer an jeden Streich-Schritt; eine Wandmenge gehört nicht an die Zimmerdecke.
        return hasLitres ? nil : changes.firstIndex { $0.kind == "paint" }
    }

    static func question(changes: [Change], done: Set<Int>, before: PaintDraft?, draft: PaintDraft?) -> Farbfrage? {
        guard let draft else { return nil }
        let new = draft.stepNote
        guard let index = index(in: changes, done: done, hasLitres: draft.hasLitres) else {
            return draft.hasLitres ? .newStep(amount: T("unit.litres", (draft.litres ?? 0).short)) : nil
        }
        let note = changes[index].note ?? "", old = changes[index].paint?.text ?? before?.stepNote
        guard !note.isEmpty, note != old, !note.contains(new), changes[index].paint?.text != new else { return nil }
        return .note(own: note, result: merged(note, old: old, new: new))
    }

    static func promise(changes: [Change], done: Set<Int>, before: PaintDraft?, draft: PaintDraft, need: PaintNeed) -> Versprechen {
        var planned = draft
        planned.litres = need.litres
        guard question(changes: changes, done: done, before: before, draft: planned) == nil,
              let index = index(in: changes, done: done) else { return .offer }
        return changes[index].stand(isDone: done.contains(index)) == .offen ? .list : .step(changes[index].title)
    }

    /// Tauscht nur aus, was die App geschrieben hat; der eigene Text bleibt Wort für Wort.
    static func merged(_ note: String, old: String?, new: String) -> String {
        if let old, !old.isEmpty, let range = note.range(of: old) { return note.replacingCharacters(in: range, with: new) }
        return note + ", " + new
    }

    // MARK: Schritte erkennen

    /// Streicht der Schritt eine Wand? Eigene Schritte haben keine Art, nur einen Namen, in jeder der acht Sprachen.
    /// „Wand hinter dem Sofa streichen“ ja, „Regal an der Wand streichen“ nein: Es zählt, was zuerst genannt ist.
    static func isWall(_ change: Change) -> Bool {
        let title = Sicherheit.plain(change.title)
        let words = Sicherheit.words(title)
        guard change.kind == "paint" || (change.kind == "decor" && isPainting(title, words)) else { return false }
        let hasWall = words.contains(where: isWallWord)
        if words.contains(where: { word in ceilings.contains { word.hasPrefix($0) } }), !hasWall { return false }
        for word in words {
            if isObject(word) { return false }
            if isWallWord(word) { return true }
        }
        return true
    }

    private static func isPainting(_ title: String, _ words: [String]) -> Bool {
        guard !hanging.contains(where: { title.contains($0) }) else { return false }
        if (Sicherheit.painting + buying).contains(where: { title.contains($0) }) { return true }
        return words.first.map { ["farbe", "farba", "verf", "tinta"].contains($0) } ?? false
    }

    static func isWallWord(_ word: String) -> Bool {
        walls.contains(word) || word.hasPrefix("fassade") || (word != "leinwand" && (word.hasSuffix("wand") || word.hasSuffix("wande") || word.hasSuffix("muur")))
    }

    private static func isObject(_ word: String) -> Bool {
        objects.contains(word) || (Sicherheit.tall + Sicherheit.low + objectParts).contains { word.contains($0) } || Sicherheit.lowWords.contains(word)
    }

    private static let walls: Set<String> = [
        "wall", "walls", "mur", "murs", "pared", "paredes", "parete", "pareti", "muro", "muri", "muros", "parede", "muren", "wanden",
        "sciana", "sciane", "sciany", "scian", "scianie", "facade", "fachada", "facciata", "gevel", "elewacja", "elewacje"
    ]
    private static let ceilings = ["decke", "zimmerdecke", "ceiling", "plafond", "techo", "soffitt", "teto", "sufit"]
    private static let objects: Set<String> = [
        "tur", "turen", "zimmertur", "door", "doors", "porte", "portes", "puerta", "puertas", "porta", "portas", "deur", "deuren", "drzwi",
        "zaun", "fence", "cloture", "valla", "recinzione", "cerca", "hek", "plot", "treppe", "stairs", "escalier", "escalera", "scale", "trap", "schody",
        "rahmen", "frame", "cadre", "marco", "cornice", "moldura", "lijst", "boden", "floor", "suelo", "pavimento", "vloer", "podloge", "podloga",
        "raam", "ramen", "okno", "okna"
    ]
    private static let objectParts = ["fenster", "window", "fenetre", "ventana", "finestr", "janela", "heizk", "radiator", "radiateur", "radiador", "termosifon",
                                      "kaloryfer", "grzejnik", "gelander", "railing"]
    /// „Hang a painting“ streicht nichts.
    private static let hanging = ["hang", "accroch", "colgar", "append", "appic", "pendur", "powies", "wiesz"]
    private static let buying = ["anstrich", "wandfarbe", "farbe kauf", "farbe besorg", "eimer farbe", "pittura", "muurverf", "comprar tinta", "tinta para", "tinta de parede",
                                 "verf kopen", "kupic farb", "farba do", "farbe do"]
}

extension PaintDraft {
    var hasLitres: Bool { (litres ?? 0) > 0 }
}

extension SavedRoom {
    /// Farbprobe übernehmen. Farbname, Farbcode und Liter landen als Notiz am Schritt zum Streichen und damit auf der Einkaufsliste.
    /// `adds`: Der Nutzer hat die Frage aus `Farbziel.question` bejaht. Ohne Ja wird weder ein Schritt angelegt noch eigener Text angefasst.
    func applyPaint(_ draft: PaintDraft?, preview: Data?, adds: Bool = false) {
        let before = paint
        paint = draft
        previewPhoto = preview
        editedAt = Date()
        let changes = proposal?.changes ?? []
        guard let draft else {
            if let index = Farbziel.index(in: changes, done: done, hasLitres: before?.hasLitres ?? false) { removePaint(at: index, before: before) }
            return
        }
        guard let index = Farbziel.index(in: changes, done: done, hasLitres: draft.hasLitres) else {
            guard adds, draft.hasLitres else { return }
            addStep(InteriorProposal.Change(title: T("paint.step"), kind: "paint", detail: "", diy: true, priceMin: 0, priceMax: 0, minutes: 0,
                                            note: draft.stepNote, paint: Farbmenge(text: draft.stepNote, hasLitres: true, isAdded: true)))
            return
        }
        var step = changes[index]
        let note = step.note ?? "", old = step.paint?.text ?? before?.stepNote
        if note.isEmpty || note == old {
            step.note = draft.stepNote
        } else if adds {
            step.note = Farbziel.merged(note, old: old, new: draft.stepNote)
        } else if !note.contains(draft.stepNote) {
            return
        }
        mark(&step, with: draft)
        replaceStep(at: index, with: step)
    }

    /// Ein neu angelegter eigener Schritt „Wand streichen“ bekommt die schon gesicherte Menge, wenn sie noch nirgends steht.
    func attachPaint(at index: Int) {
        guard let draft = paint, draft.hasLitres, let changes = proposal?.changes, changes.indices.contains(index),
              !changes.contains(where: { $0.paint != nil }), Farbziel.isWall(changes[index]), (changes[index].note ?? "").isEmpty else { return }
        var step = changes[index]
        step.note = draft.stepNote
        mark(&step, with: draft)
        replaceStep(at: index, with: step)
    }

    private func mark(_ step: inout InteriorProposal.Change, with draft: PaintDraft) {
        step.paint = Farbmenge(text: draft.stepNote, hasLitres: draft.hasLitres, isAdded: step.paint?.isAdded ?? false)
        // Eigene Schritte stehen sonst unter „Sonstiges“.
        if step.kind == "decor" { step.kind = "paint" }
    }

    /// Farbprobe ganz weggenommen: Es verschwindet nur, was die App geschrieben hat.
    private func removePaint(at index: Int, before: PaintDraft?) {
        guard var step = self.step(at: index) else { return }
        let isAdded = step.paint?.isAdded ?? false
        if step.note == step.paint?.text ?? before?.stepNote { step.note = nil }
        step.paint = nil
        let isUntouched = step.title == T("paint.step") && step.detail.isEmpty && step.note == nil && step.high == 0 && step.spot == nil
        if isAdded, isUntouched, step.stand(isDone: done.contains(index)) == .offen { removeStep(at: index) } else { replaceStep(at: index, with: step) }
    }
}
