import SwiftData

extension ModelContext {
    /// Sichert und sagt, ob es geklappt hat. Wenn nicht, steht alles wieder wie davor: Nichts sieht gesichert aus, das es nicht ist.
    /// `write` gibt es nur für Tests.
    func sichern(_ write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            return false
        }
    }
}
