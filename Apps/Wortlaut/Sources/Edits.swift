import Foundation

/// Änderungen von Hand an einer Abschrift. Ein offenes Blatt zeigt eine Kopie vom Öffnen; währenddessen kann im Hintergrund eine Lücke
/// nachgeholt oder die Abschrift neu erstellt worden sein. Deshalb gehört zu jeder Änderung die Kennung des Absatzes, und sie wirkt
/// immer auf den **jetzigen** Stand: nie eine ganze Liste zurückschreiben.
enum Edits {
    /// Neue Namen je Absatz; `nil` nimmt den Namen weg.
    typealias Names = [UUID: String?]

    /// Was sich zwischen zwei Ständen an den Namen geändert hat.
    static func names(from old: [Segment], to new: [Segment]) -> Names {
        let before = names(of: old)
        return names(of: new).filter { id, name in before[id].map { $0 != name } ?? false }
    }

    /// Alle Namen dieses Standes.
    static func names(of segments: [Segment]) -> Names {
        Dictionary(segments.map { ($0.id, $0.speaker) }, uniquingKeysWith: { first, _ in first })
    }

    /// Setzt nur die Namen, nie den Text.
    static func apply(_ names: Names, to segments: [Segment]) -> [Segment] {
        segments.map { segment in
            guard let name = names[segment.id] else { return segment }
            var named = segment
            named.speaker = name
            return named
        }
    }

    /// `nil`: Diesen Absatz gibt es nicht mehr.
    static func correct(_ id: UUID, text: String, in segments: [Segment]) -> [Segment]? {
        guard let index = segments.firstIndex(where: { $0.id == id }) else { return nil }
        var result = segments
        guard result[index].text != text else { return segments }
        result[index].text = text
        result[index].isCorrected = true
        return result
    }

    /// `nil`: Diesen Absatz gibt es nicht mehr.
    static func remove(_ id: UUID, from segments: [Segment]) -> [Segment]? {
        let result = segments.filter { $0.id != id }
        return result.count == segments.count ? nil : result
    }

    /// Setzt einen gelöschten Absatz wieder an seine Stelle. `nil`: Er steht schon da.
    static func restore(_ segment: Segment, in segments: [Segment]) -> [Segment]? {
        guard !segments.contains(where: { $0.id == segment.id }) else { return nil }
        var result = segments
        result.insert(segment, at: segments.firstIndex { $0.start > segment.start } ?? segments.count)
        return result
    }

    /// Hat das Blatt „Text korrigieren“ etwas, das verloren gehen könnte?
    static func hasUnsaved(_ text: String, original: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines) != original.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Der Stand für ein offenes Blatt, wenn sich die Abschrift dahinter geändert hat: Nachgeholte Absätze kommen dazu. `nil`: Die Absätze
    /// des Blatts gibt es nicht mehr, es muss schließen.
    static func refreshed(_ shown: [Segment], with latest: [Segment]) -> [Segment]? {
        Set(shown.map(\.id)).isSubset(of: latest.map(\.id)) ? latest : nil
    }
}

extension Conversation {
    /// Ändert den Text und sichert ihn. Lässt er sich nicht sichern, gilt wieder der Stand davor: Gezeigt wird nie etwas, das nach dem
    /// nächsten Start anders ist.
    func change(save: () throws -> Void, _ edit: (Conversation) -> Bool) -> EditSegmentView.Outcome {
        let before = (data: segmentsData, isHandEdited: isHandEdited, isOutdated: isSummaryOutdated)
        guard edit(self) else { return .outdated }
        do {
            try save()
            return .saved
        } catch {
            segmentsData = before.data
            isHandEdited = before.isHandEdited
            isSummaryOutdated = before.isOutdated
            return .notSaved
        }
    }

    /// Jede dieser Änderungen gibt `false` zurück, wenn es den Absatz nicht mehr gibt; dann muss die Ansicht es sagen.
    func rename(_ names: Edits.Names) -> Bool {
        let current = segments
        let named = Edits.apply(names, to: current)
        if named != current { segments = named }
        return Set(names.keys).isSubset(of: current.map(\.id))
    }

    /// Von Hand Korrigiertes lässt sich nicht neu erzeugen; der Vermerk schützt diese Fassung beim Neuschreiben.
    func correct(_ id: UUID, text: String) -> Bool {
        let current = segments
        guard let changed = Edits.correct(id, text: text, in: current) else { return false }
        guard changed != current else { return true }
        segments = changed
        isHandEdited = true
        return true
    }

    func removeParagraph(_ id: UUID) -> Bool {
        guard let changed = Edits.remove(id, from: segments) else { return false }
        segments = changed
        isHandEdited = true
        return true
    }

    /// „Rückgängig“ nach dem Löschen eines Absatzes.
    func restoreParagraph(_ segment: Segment) -> Bool {
        guard let changed = Edits.restore(segment, in: segments) else { return false }
        segments = changed
        return true
    }

    func toggleMark(_ id: UUID) -> Bool {
        let current = segments
        guard current.contains(where: { $0.id == id }) else { return false }
        let changed = Marks.toggle(id, in: current, times: markTimes)
        markTimes = changed.times
        segments = changed.segments
        return true
    }
}
