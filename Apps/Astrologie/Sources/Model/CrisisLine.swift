import Foundation

/// Krisentelefon des Landes, das im iPhone eingestellt ist: ein Mensch hört zu. Nur belegte Nummern (Stand 28.12.2026, Quellen in APP.md),
/// vor jeder Veröffentlichung prüfen. Die Nummern stehen in der App und sind auch ohne Netz da.
struct CrisisLine: Equatable {
    let name: String
    /// So, wie man die Nummer liest.
    let display: String
    let region: String
    /// `nil` = Tag und Nacht, sonst die Stunden, in denen jemand abhebt.
    var hours: ClosedRange<Int>? = nil

    var dialURL: URL? { URL(string: "tel:" + display.filter { $0.isASCII && $0.isNumber }) }

    /// Wer abhebt, in welchem Land die Nummer gilt und wann: „TelefonSeelsorge, Deutschland. Tag und Nacht.“
    var detail: String {
        let country = AspektaLanguage.locale.localizedString(forRegionCode: region) ?? region
        guard let hours else { return T("help.call.day", name, country) }
        return T("help.call.hours", name, country, hours.lowerBound, hours.upperBound)
    }

    /// `nil` = für dieses Land ist keine Nummer belegt; dann bleibt das weltweite Verzeichnis (`HelpNote.url`).
    static func line(region: String?, languageCode: String) -> CrisisLine? {
        guard let code = region?.uppercased() else { return nil }
        func line(_ name: String, _ display: String, hours: ClosedRange<Int>? = nil) -> CrisisLine {
            CrisisLine(name: name, display: display, region: code, hours: hours)
        }
        switch code {
        case "DE": return line("TelefonSeelsorge", "116 123")
        case "AT": return line("Telefonseelsorge", "142")
        case "CH": return line("Die Dargebotene Hand", "143")
        case "GB", "IE": return line("Samaritans", "116 123")
        case "US": return line("988 Suicide & Crisis Lifeline", "988")
        case "CA": return line("9-8-8 Suicide Crisis Helpline", "988")
        case "FR": return line("Numéro national de prévention du suicide", "3114")
        case "ES": return line("Línea 024", "024")
        case "IT": return line("Telefono Amico Italia", "02 2327 2327", hours: 9...24)
        case "PT": return line("Linha Nacional de Prevenção do Suicídio", "1411")
        case "NL": return line("113 Zelfmoordpreventie", "0800 0113")
        case "BE": return languageCode == "fr" ? line("Centre de Prévention du Suicide", "0800 32 123") : line("Zelfmoordlijn", "1813")
        case "PL": return line("Centrum Wsparcia", "800 70 2222")
        case "BR": return line("CVV", "188")
        case "AU": return line("Lifeline", "13 11 14")
        case "NZ": return line("1737, Need to talk?", "1737")
        default: return nil
        }
    }

    static var current: CrisisLine? {
        line(region: Locale.current.region?.identifier, languageCode: AspektaLanguage.effective)
    }
}
