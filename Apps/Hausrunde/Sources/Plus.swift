import PhotoCore

extension CoreServices {
    /// Vergleich mit der Bestzeit und Bilanz sind frei: mit Plus, oder mit den Beispieldaten der Bildschirmfotos.
    var comparesBest: Bool { purchases.hasAccess || DemoData.unlocked }
}

extension Purchases.RestoreOutcome {
    /// Was nach „Käufe wiederherstellen“ dasteht. Ohne Verbindung ist offen, ob es einen Kauf gibt: Dann heißt es nicht „Kein Kauf gefunden“.
    var note: String? {
        switch self {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return T("me.restore.offline")
        case .cancelled: return nil
        }
    }
}
