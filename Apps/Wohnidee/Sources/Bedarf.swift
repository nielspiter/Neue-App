import Foundation

/// Farbbedarf auf der Seite „Farbe testen“: Solange der Nutzer nichts eingestellt hat, ist er nur angenommen und landet nicht auf der Einkaufsliste.
struct Bedarf: Equatable {
    /// Jede eigene Einstellung gilt ab dann als Angabe.
    var need: PaintNeed {
        didSet {
            guard need != oldValue else { return }
            isAssumed = false
        }
    }
    private(set) var isAssumed: Bool
    /// Menge, die schon gesichert war.
    let saved: Double?

    init(draft: PaintDraft?, layout: RoomPlan?) {
        saved = draft?.litres
        if let own = draft?.need {
            need = own
            isAssumed = false
        } else {
            // Im Foto wird meist eine Wand gefärbt: Los geht es mit einer Wand in Raumbreite.
            need = PaintNeed(wallLength: layout?.width ?? 400, height: layout?.height ?? 250)
            isAssumed = true
        }
    }

    /// Die angenommene Wand stimmt genau so: ab jetzt eine eigene Angabe.
    mutating func confirm() { isAssumed = false }
    /// Nur bei einer reinen Annahme. Eine früher gesicherte Menge wird nicht mit einem Tippen gegen eine angenommene getauscht.
    var canConfirm: Bool { isAssumed && saved == nil }

    /// Aus einer älteren Fassung: Menge gesichert, aber ohne die Maße dazu. Sie bleibt, bis der Nutzer neu rechnet.
    var keepsOldAmount: Bool { isAssumed && saved != nil }
    var shownLitres: Double { keepsOldAmount ? saved ?? need.litres : need.litres }
    /// Was gesichert wird; `nil`, solange es nur eine Annahme ist.
    var litresToSave: Double? { isAssumed ? saved : need.litres }
    var needToSave: PaintNeed? { isAssumed ? nil : need }
    /// Neue Rechnung ergibt weniger als gesichert: Das steht dabei, statt still kleiner zu werden.
    var isSmaller: Bool { !isAssumed && (saved ?? 0) > need.litres }
}

extension PaintDraft {
    private var isPainted: Bool { points.contains { !$0.keeps } }

    /// Was beim Sichern der Farbprobe entsteht. `nil` nur, wenn der Nutzer eine gemalte Probe ganz weggenommen hat oder nichts eingestellt wurde.
    /// Ohne angetippte Wand bleiben Farbton und Menge erhalten, etwa nach einem neuen Foto vom Stand.
    static func toSave(_ draft: PaintDraft, start: PaintDraft, before: PaintDraft?, bedarf: Bedarf) -> PaintDraft? {
        var result = draft
        result.litres = bedarf.litresToSave
        result.need = bedarf.needToSave
        if draft.isPainted { return result }
        if before?.isPainted ?? false { return nil }
        result.points = []
        if before == nil, draft.hex == start.hex, bedarf.isAssumed { return nil }
        return result
    }
}
