import Foundation

/// GP-0132 (Inventar Nr. 91, 97, 101, 103–106): zusätzliche Zeilen im Profil der Stufe 2, damit die Gruppen
/// „Ziele und Tracking“ und „Support und Rechtliches“ vollständig sind. Keine neue Rechnung: jede Zeile öffnet eine
/// vorhandene Seite (Gewichtsverlauf, Ringfarben), die Mail-App (nur mit hinterlegter Adresse) oder den
/// Zusammenfassungsbericht (`SummaryReport`). Nur neue Oberfläche und Stufe 2 (`SurfaceStyle.isStage2(defaults:)`).
enum Z2ProfileExtras {
    enum Extra: String, CaseIterable, Identifiable, Hashable {
        case weightHistory, rings, featureRequest, supportMail, report

        var id: String { rawValue }

        var titleKey: String {
            switch self {
            case .rings: return "ns.rings.row"
            default: return "gp132.row." + rawValue
            }
        }

        var purposeKey: String { titleKey + ".d" }

        var symbol: String {
            switch self {
            case .weightHistory: return "scalemass"
            case .rings: return "circle.dotted"
            case .featureRequest: return "lightbulb"
            case .supportMail: return "envelope"
            case .report: return "doc.richtext"
            }
        }

        /// Öffnet die Mail-App (Pfeil nach außen) statt einer Seite in der App.
        var opensMail: Bool { self == .featureRequest || self == .supportMail }
    }

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie der Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Zusatzzeilen einer Gruppe, in fester Reihenfolge.
    /// - Gewichtsverlauf nur, wo Gewichtszahlen gezeigt werden (nicht im Schutzfall, nicht zahlenarm: `.progressTrend`).
    /// - „Funktion vorschlagen“ und „Support per E-Mail“ nur mit hinterlegter Adresse (`HelpCenter.supportEmail`);
    ///   heute ist keine eingetragen, die Zeilen bleiben also weg. Keine Adresse raten oder erfinden.
    static func extras(in group: NewProfileRows.Group, gate: GateState, address: String? = HelpCenter.supportEmail,
                       defaults: UserDefaults = .standard) -> [Extra] {
        guard isOn(defaults: defaults) else { return [] }
        switch group {
        case .goals:
            var out: [Extra] = []
            if ProtectionGate.showsNumbers(.progressTrend, gate) { out.append(.weightHistory) }
            if NewProfileRingsLink.isShown(defaults: defaults) { out.append(.rings) }
            return out
        case .help:
            var out: [Extra] = []
            if FeatureSuggestion.isValid(address ?? "") { out += [.featureRequest, .supportMail] }
            out.append(.report)
            return out
        case .me, .data:
            return []
        }
    }
}

/// GP-0132 (Nr. 105): Support-Anfrage als Mail-Entwurf. Öffnet nur die Mail-App mit Betreff und einer Zeile mit
/// App- und iOS-Version; gesendet wird nichts, keine Datei, keine Einträge. Ohne gültige Adresse `nil`.
enum SupportMail {
    static func subject(appName: String = AppName.display, version: String = HelpCenter.appVersion) -> String {
        T("gp132.mail.subject", appName, version)
    }

    /// Leerzeilen zum Schreiben, darunter die Trennzeile und die Versionen.
    static func body(appName: String = AppName.display, version: String = HelpCenter.appVersion,
                     system: String = SupportMail.systemVersion) -> String {
        "\n\n\n" + T("gp132.mail.body", appName, version, system)
    }

    static var systemVersion: String {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return "\(v.majorVersion).\(v.minorVersion)"
    }

    static func mailURL(address: String? = HelpCenter.supportEmail, appName: String = AppName.display,
                        version: String = HelpCenter.appVersion, system: String = SupportMail.systemVersion) -> URL? {
        guard let address, FeatureSuggestion.isValid(address) else { return nil }
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address.trimmingCharacters(in: .whitespacesAndNewlines)
        parts.queryItems = [URLQueryItem(name: "subject", value: subject(appName: appName, version: version)),
                            URLQueryItem(name: "body", value: body(appName: appName, version: version, system: system))]
        return parts.url
    }
}

/// GP-0132 (Nr. 94): Schalter „Übertrag übriger Kalorien“ in Profil › Ich › Einstellungen. Dieselbe Regel und derselbe
/// Schlüssel wie im alten Wochenbudget (`Rollover`, `RolloverSettings.enabledKey`), keine zweite Logik.
enum Z2RolloverSetting {
    /// Obergrenze je Tag: die eine Konstante aus `Rollover` (200 kcal).
    static var cap: Double { Rollover.cap }

    /// Sichtbar nur in Stufe 2, mit Plan und nie im Schutzfall (dort gibt es keinen Übertrag, auch keinen Schalter).
    static func isShown(plan: GainPlan?, gate: GateState, defaults: UserDefaults = .standard) -> Bool {
        guard Z2ProfileExtras.isOn(defaults: defaults), let plan, !gate.protection else { return false }
        return !Protection(plan: plan).isActive
    }

    /// Schaltbar nur, wo `Rollover` überhaupt einen Übertrag erlaubt (nicht beim Abnehmen).
    static func isEnabled(plan: GainPlan?) -> Bool { Rollover.allowed(plan: plan) }
}
