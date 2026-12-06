import Foundation

/// Fußzeile unter den Schaltern „Sperre“ und „Jährliche Erinnerung“ im Profil (Paket HG-0007).
/// Der Satz zur jährlichen Erinnerung steht in jedem Fall genau einmal darin.
enum ProfileFooter {
    /// Die Sätze der Fußzeile, je Fall in fester Reihenfolge: erst der Hinweis zur Sperre, dann die Erinnerung.
    static func sentences(lockAvailable: Bool) -> [String] {
        [lockAvailable ? T("profile.safety.footer") : T("profile.lock.unavailable"),
         T("profile.yearly.footer")]
    }

    static func text(lockAvailable: Bool) -> String {
        sentences(lockAvailable: lockAvailable).joined(separator: " ")
    }
}
