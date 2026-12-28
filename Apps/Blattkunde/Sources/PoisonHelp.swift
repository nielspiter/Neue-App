import Foundation

/// Hilfe bei Verdacht auf Vergiftung, je LAND (nicht je Sprache). Jede Nummer stammt aus dem Such-Auszug
/// einer amtlichen Seite oder der Seite der Giftzentrale (28.12.2026, Fundstelle im Kommentar). Die Seiten selbst waren nicht aufrufbar:
/// vor der Veröffentlichung jede einmal öffnen. Erst dann darf die App ein Prüfdatum zeigen. Wo nichts Belegtes bekannt ist, steht keine Nummer, sondern ein allgemeiner Satz.
struct PoisonHelp: Equatable {
    /// Eine Stelle zum Anrufen. `place` ist ein Eigenname (Bundesländer, Stadt, Dienst); leer = die eine Stelle des Landes.
    struct Line: Equatable, Identifiable {
        var place = ""
        let number: String
        var id: String { place + number }
        /// Nur Ziffern und führendes Plus, für „tel:“.
        var url: URL? { URL(string: "tel:" + number.filter { $0.isNumber || $0 == "+" }) }
    }

    enum People: Equatable {
        /// Eine Giftzentrale, die alle anrufen dürfen.
        case center(Line)
        /// Mehrere Zentralen, nach Gegend.
        case regional([Line])
        /// Die Giftzentrale berät nur Fachleute: Privatleute rufen diesen Dienst an.
        case healthLine(Line)
        /// Die Giftzentrale berät nur Fachleute, eine landesweite Nummer für Privatleute gibt es nicht: Hausarzt oder Bereitschaftsdienst.
        case doctor
        /// Keine belegte Giftzentrale: der Notruf des Landes.
        case emergencyOnly
        /// Unbekanntes Land: allgemeiner Satz ohne Nummer.
        case unknown
    }

    let region: String?
    let people: People
    /// Notruf bei Lebensgefahr; `nil` = Land unbekannt.
    let emergency: Line?
    /// Zusatz zu den Zeiten, wenn die Zentrale nicht rund um die Uhr da ist (Textschlüssel).
    var hoursKey: String?

    /// Land laut iPhone-Einstellung; fehlt es, bleibt es unbekannt.
    static var deviceRegion: String? { Locale.current.region?.identifier }

    /// Länder mit eigenem Eintrag, für die Auswahl.
    static let listed = ["AT", "AU", "BE", "BR", "CA", "CH", "DE", "ES", "FR", "GB", "IE", "IT", "LU", "NL", "NZ", "PL", "PT", "US"]

    /// Übrige EU-Länder: Dort gilt überall der Notruf 112 (Europäische Kommission, digital-strategy.ec.europa.eu/en/policies/112).
    static let otherEU: Set<String> = ["BG", "CY", "CZ", "DK", "EE", "FI", "GR", "HR", "HU", "LT", "LV", "MT", "RO", "SE", "SI", "SK"]

    static func forRegion(_ region: String?) -> PoisonHelp {
        func help(_ people: People, _ emergency: String, hours: String? = nil) -> PoisonHelp {
            PoisonHelp(region: region, people: people, emergency: Line(number: emergency), hoursKey: hours)
        }
        func one(_ number: String) -> People { .center(Line(number: number)) }
        switch region {
        // gesundheit.gv.at: Vergiftungsinformationszentrale, Rettung 144.
        case "AT": return help(one("01 406 43 43"), "144")
        // toxinfo.ch: Notruf 145; Sanität 144.
        case "CH": return help(one("145"), "144")
        // Zentren und Länder: bfr.bund.de „Giftinformationszentren in Deutschland“ und die Seiten der sieben Zentren.
        case "DE": return help(.regional([
            Line(place: "Baden-Württemberg", number: "0761 19240"),
            Line(place: "Bayern", number: "089 19240"),
            Line(place: "Berlin, Brandenburg", number: "030 19240"),
            Line(place: "Bremen, Hamburg, Niedersachsen, Schleswig-Holstein", number: "0551 19240"),
            Line(place: "Hessen, Rheinland-Pfalz, Saarland", number: "06131 19240"),
            Line(place: "Mecklenburg-Vorpommern, Sachsen, Sachsen-Anhalt, Thüringen", number: "0361 730 730"),
            Line(place: "Nordrhein-Westfalen", number: "0228 19240")
        ]), "112")
        // centres-antipoison.net (Verband der Zentren), ameli.fr; SAMU 15: service-public.gouv.fr.
        case "FR": return help(.regional([
            Line(place: "Angers", number: "02 41 48 21 21"),
            Line(place: "Bordeaux", number: "05 56 96 40 80"),
            Line(place: "Lille", number: "0 800 59 59 59"),
            Line(place: "Lyon", number: "04 72 11 69 11"),
            Line(place: "Marseille", number: "04 91 75 25 25"),
            Line(place: "Nancy", number: "03 83 22 50 50"),
            Line(place: "Paris", number: "01 40 05 48 48"),
            Line(place: "Toulouse", number: "05 61 77 74 47")
        ]), "15")
        // mjusticia.gob.es: Servicio de Información Toxicológica.
        case "ES": return help(one("91 562 04 20"), "112")
        // iss.it: „Centri AntiVeleni e intossicazioni da sostanze chimiche“.
        case "IT": return help(.regional([
            Line(place: "Bergamo", number: "800 883 300"),
            Line(place: "Firenze", number: "055 794 7819"),
            Line(place: "Foggia", number: "800 183 459"),
            Line(place: "Milano", number: "02 6610 1029"),
            Line(place: "Napoli", number: "081 545 3333"),
            Line(place: "Pavia", number: "0382 24444"),
            Line(place: "Roma, Bambino Gesù", number: "06 6859 3726"),
            Line(place: "Roma, Gemelli", number: "06 305 4343"),
            Line(place: "Roma, Umberto I", number: "06 4997 8000"),
            Line(place: "Verona", number: "800 011 858")
        ]), "112")
        // gov.pt / INEM: Centro de Informação Antivenenos.
        case "PT": return help(one("800 250 250"), "112")
        // rivm.nl: Das Zentrum (NVIC) berät nur Fachleute.
        case "NL": return help(.doctor, "112")
        // antigifcentrum.be, auch für Luxemburg zuständig (santesecu.public.lu).
        case "BE": return help(one("070 245 245"), "112")
        case "LU": return help(one("8002 5500"), "112")
        // pacjent.gov.pl: bei Verdacht auf Vergiftung 112. Für die Ortszentren fand sich keine aktuelle amtliche Liste.
        case "PL": return help(.emergencyOnly, "112")
        // nhs.uk „Poisoning“, hse.gov.uk: Der Giftdienst (NPIS) berät nur Fachleute, die Bevölkerung ruft 111 an. Nordirland: nidirect.gov.uk.
        case "GB": return help(.healthLine(Line(place: "NHS", number: "111")), "999")
        // poisons.ie: Public Poisons Line, täglich 8 bis 22 Uhr.
        case "IE": return help(one("01 809 2166"), "112", hours: "poison.hours.ie")
        // poisonhelp.hrsa.gov.
        case "US": return help(one("1-800-222-1222"), "911")
        // canada.ca (Health Canada, 3/2023): Québec hat eine eigene Nummer.
        case "CA": return help(.regional([
            Line(place: "Canada", number: "1-844-764-7669"),
            Line(place: "Québec", number: "1-800-463-5060")
        ]), "911")
        // healthdirect.gov.au.
        case "AU": return help(one("13 11 26"), "000")
        // poisons.co.nz.
        case "NZ": return help(one("0800 764 766"), "111")
        // portal.anvisa.gov.br: Disque-Intoxicação, kostenlos, auch für die Bevölkerung; SAMU 192: gov.br/saude.
        case "BR": return help(one("0800 722 6001"), "192")
        case let code? where otherEU.contains(code): return help(.emergencyOnly, "112")
        default: return PoisonHelp(region: nil, people: .unknown, emergency: nil)
        }
    }
}
