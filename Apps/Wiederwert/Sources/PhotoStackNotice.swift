import Foundation

extension PhotoStack {
    /// WW-0170 (Bewertung 23:38 Nr. 10, Nr. 37): Satz „Fotos von Artikel N nicht lesbar“ nur, solange dieser Artikel
    /// in der Liste steht; die Nummer ist seine aktuelle Stelle.
    static func unreadableNotice(_ id: UUID?, in entries: [Entry]) -> String? {
        guard let id, let index = entries.firstIndex(where: { $0.id == id }) else { return nil }
        return T("photoStack.unreadable", index + 1)
    }
}
