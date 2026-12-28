import Foundation

/// Wann ein Screenshot „sicher vorbei“ heißt und vorgewählt wird (dritter Durchgang, Nachprüfung 22.12.2026, Fehler 4.1).
///
/// Umgekehrter Grundsatz: Die App sucht nicht mehr nach Wörtern, die dagegen sprechen (jede solche Liste hatte Lücken). Sie muss
/// umgekehrt ALLES im Bild verstehen. „Sicher“ ist nur eine Bordkarte mit Flugnummer oder ein Ticket mit Sitzplatz, mit genau einem
/// Tag, der als Flug-, Fahr- oder Veranstaltungstag benannt ist. Danach wird jede bekannte Angabe (Flugnummer, Gate, Platz, Uhrzeit,
/// Ort, Beschriftung) gestrichen. Bleibt ein einziger Buchstabe oder eine Ziffer übrig, ist etwas unverstanden: „zum Prüfen“.
/// Neue Wörter kommen nur in `labels`, wenn sie nichts über Dauer, Gültigkeit, Preis, Umbuchung oder Rückweg sagen können.
enum SureRule {
    // MARK: Bekannte Angaben

    private static let boardingMarkers = ["bordkarte", "boarding pass", "boarding card", "mobile boarding pass", "carte d'embarquement", "tarjeta de embarque",
                                          "carta d'imbarco", "cartão de embarque", "instapkaart", "karta pokładowa"]
    private static let ticketMarkers = ["ticket", "e-ticket", "fahrkarte", "zugticket", "bahnticket", "eintrittskarte", "konzertticket", "kinoticket",
                                        "train ticket", "concert ticket", "cinema ticket", "billet", "billet de train", "billet de concert", "billete",
                                        "billete de tren", "entrada", "biglietto", "biglietto treno", "biglietto del treno", "bilhete", "bilhete de comboio",
                                        "treinticket", "treinkaartje", "bilet", "bilet kolejowy"]
    /// Benennen den Tag als Fahr- oder Veranstaltungstag. „Beginn“ und „ab“ fehlen mit Absicht: Dort fängt etwas an, das länger gilt.
    private static let dayLabels = ["abfahrt", "einlass", "vorstellung", "departure", "departs", "doors", "doors open", "showtime", "départ", "séance",
                                    "ouverture des portes", "salida", "función", "apertura de puertas", "partenza", "spettacolo", "apertura porte",
                                    "partida", "sessão", "abertura de portas", "vertrek", "voorstelling", "deuren open", "odjazd", "seans", "otwarcie drzwi"]
    /// Beschriftungen ohne jede Aussage über Dauer, Gültigkeit oder Preis.
    private static let labels = [
        "flug", "flugnummer", "flugdatum", "flugtag", "abflug", "ankunft", "datum", "uhr", "uhrzeit", "abflugzeit", "boardingzeit", "sitz", "sitzplatz",
        "reihe", "wagen", "gleis", "gruppe", "klasse", "passagier", "fluggast", "am", "um", "zug", "saal", "stadthalle", "konzert", "kino", "theater", "oper",
        "arena", "boarding", "boarding time", "gate", "terminal", "economy", "business", "nonstop",
        "flight", "flight number", "date", "arrival", "arrives", "time", "at", "on", "seat", "row", "coach", "carriage", "platform", "group", "zone",
        "passenger", "name", "class", "train", "concert", "cinema", "theatre", "screen",
        "vol", "arrivée", "heure", "à", "le", "siège", "rang", "voiture", "quai", "groupe", "porte", "passager", "nom", "embarquement", "classe",
        "cinéma", "théâtre", "salle",
        "vuelo", "llegada", "fecha", "hora", "asiento", "fila", "puerta", "embarque", "grupo", "pasajero", "nombre", "tren", "coche", "concierto", "cine",
        "teatro", "sala", "a las", "clase",
        "volo", "arrivo", "data", "ora", "ore", "posto", "imbarco", "gruppo", "passeggero", "nome", "treno", "carrozza", "binario", "concerto",
        "voo", "chegada", "lugar", "assento", "porta", "passageiro", "comboio", "carruagem", "às",
        "vlucht", "aankomst", "tijd", "stoel", "rij", "groep", "naam", "trein", "rijtuig", "spoor", "bioscoop", "zaal", "uur", "om", "klas",
        "lot", "wylot", "przylot", "godzina", "godz", "miejsce", "rząd", "bramka", "grupa", "pasażer", "nazwisko", "pociąg", "wagon", "peron", "koncert",
        "teatr", "klasa",
    ]
    /// Flughäfen und Orte. Nur bekannte Namen zählen; ein unbekannter Ort heißt „zum Prüfen“.
    private static let places = [
        "wien", "vienna", "vienne", "viena", "wiedeń", "graz", "salzburg", "innsbruck", "linz", "klagenfurt", "berlin", "berlino", "berlín", "berlim", "berlijn",
        "hamburg", "münchen", "munich", "monaco di baviera", "frankfurt", "köln", "cologne", "düsseldorf", "stuttgart", "hannover", "bremen", "leipzig",
        "dresden", "nürnberg", "bonn", "zürich", "zurich", "genf", "genève", "geneva", "basel", "bern", "paris", "parigi", "parijs", "paryż", "lyon", "marseille",
        "toulouse", "bordeaux", "nantes", "lille", "strasbourg", "london", "londres", "londra", "londen", "londyn", "manchester", "edinburgh", "glasgow",
        "dublin", "madrid", "madryt", "barcelona", "sevilla", "valencia", "málaga", "bilbao", "palma", "lissabon", "lisbon", "lisboa", "lisbona", "lizbona", "porto",
        "faro", "rom", "rome", "roma", "rzym", "mailand", "milan", "milano", "venedig", "venezia", "neapel", "napoli", "florenz", "firenze", "bologna", "torino",
        "amsterdam", "rotterdam", "eindhoven", "utrecht", "brüssel", "brussels", "bruxelles", "brussel", "warschau", "warsaw", "warszawa", "krakau", "kraków",
        "gdańsk", "wrocław", "poznań", "prag", "prague", "praha", "praga", "budapest", "kopenhagen", "copenhagen", "stockholm", "oslo", "helsinki", "athen",
        "athens", "istanbul", "zagreb", "new york",
    ]
    /// Großgeschriebene Kürzel, die in keiner der 8 Sprachen ein Wort sind.
    private static let airports = "VIE GRZ SZG INN LNZ KLU BER HAM MUC FRA CGN DUS STR HAJ LEJ DRS NUE ZRH GVA BSL CDG ORY LYS MRS TLS BOD NTE LIL SXB LHR LGW STN LTN "
        + "MAN EDI GLA DUB MAD BCN SVQ VLC AGP BIO PMI IBZ LIS OPO FAO FCO CIA MXP LIN BGY VCE NAP FLR BLQ TRN AMS RTM EIN BRU CRL WAW KRK GDN WRO POZ KTW PRG BUD "
        + "CPH ARN OSL HEL ATH SKG IST SAW AYT ZAG SPU DBV JFK EWR LAX SFO ORD MIA BOS YYZ DXB DOH"
    /// Fluglinien. Kürzel, die auch Wörter sind (DE, TO, EN, AS, SU …), fehlen mit Absicht.
    private static let airlines = "LH OS LX SN EW BA AF KL IB VY UX AZ TP LO FR U2 W6 W4 DY SK AY EI TK EK QR EY AA DL UA AC WN B6 BT A3 OU JU LS X3 VF PC XQ HV"
    private static let trains = "ICE IC EC RJ RJX NJ RE RB TGV AVE"

    private static let weekdays: [[String]] = [
        ["sonntag", "sunday", "dimanche", "domingo", "domenica", "zondag", "niedziela"], ["montag", "monday", "lundi", "lunes", "lunedì", "segunda-feira", "maandag", "poniedziałek"],
        ["dienstag", "tuesday", "mardi", "martes", "martedì", "terça-feira", "dinsdag", "wtorek"], ["mittwoch", "wednesday", "mercredi", "miércoles", "mercoledì", "quarta-feira", "woensdag", "środa"],
        ["donnerstag", "thursday", "jeudi", "jueves", "giovedì", "quinta-feira", "donderdag", "czwartek"], ["freitag", "friday", "vendredi", "viernes", "venerdì", "sexta-feira", "vrijdag", "piątek"],
        ["samstag", "saturday", "samedi", "sábado", "sabato", "zaterdag", "sobota"],
    ]

    // MARK: Muster

    private static func compile(_ pattern: String, anyCase: Bool = true) -> NSRegularExpression {
        // Alle Muster stehen fest im Quelltext und werden in den Tests benutzt.
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: pattern, options: anyCase ? [.caseInsensitive] : [])
    }

    private static func words(_ list: [String]) -> String {
        #"(?<![\p{L}\p{N}])(?:"# + list.sorted { $0.count > $1.count }.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|") + #")(?![\p{L}\p{N}])"#
    }

    private static func codes(_ list: String) -> String { "(?:" + list.split(separator: " ").joined(separator: "|") + ")" }

    private static let boarding = compile(words(boardingMarkers))
    private static let ticket = compile(words(ticketMarkers))
    private static let known = compile(words(boardingMarkers + ticketMarkers + dayLabels + labels + places))
    private static let namedDay = compile(words(dayLabels) + #"[\s:·,-]*(?:"# + words(weekdays.flatMap { $0 }) + #"[\s,.:]*)?(?:(?:am|on|le|el|il|op|dnia)\s+)?$"#)
    /// Dahinter geht es weiter: „18.10.2026 – …“ ist ein Zeitraum mit offenem Ende, auch wenn die Texterkennung den Strich in die nächste
    /// Zeile setzt. Eine Uhrzeit darf folgen.
    private static let openEnd = compile(#"^\s*(?:[–—-]|\.\.|…|→|\+)(?!\s*\d{1,2}:\d{2})"#)

    private static let flight = compile(#"(?<![\p{L}\p{N}])"# + codes(airlines) + #"[^\S\n]?(?!20[2-9]\d)\d{1,4}(?![\p{L}\p{N}])"#, anyCase: false)
    private static let train = compile(#"(?<![\p{L}\p{N}.,:/])"# + codes(trains) + #"[^\S\n]?\d{1,5}(?![\p{L}\p{N}])"#, anyCase: false)
    private static let seat = compile(#"(?<![\p{L}\p{N}])(?:sitzplatz|sitz|platz|seat|siège|place|asiento|plaza|posto|lugar|assento|stoel|miejsce)\s*:?\s*\d{1,3}[^\S\n]?[a-k]?(?![\p{L}\p{N}€$£%]|[^\S\n][€$£%]|[.,:/-]\d)"#)
    /// Beschriftung mit Wert, Uhrzeit, Kürzel, Name. Alles davon wird gestrichen.
    private static let values: [NSRegularExpression] = [
        compile(#"(?<![\p{L}\p{N}])(?:gate|porte|puerta|porta|bramka)\s*:?\s*(?:[a-z][^\S\n]?)?\d{1,3}[a-z]?(?![\p{L}\p{N}€$£%]|[^\S\n][€$£%]|[.,:/-]\d)"#),
        compile(#"(?<![\p{L}\p{N}])(?:reihe|row|rang|fila|rij|rząd|gruppe|group|zone|groupe|grupo|gruppo|groep|grupa|terminal)\s*:?\s*(?:\d{1,2}[a-z]?|[a-z])(?![\p{L}\p{N}€$£%]|[^\S\n][€$£%]|[.,:/-]\d)"#),
        compile(#"(?<![\p{L}\p{N}])(?:wagen|coach|carriage|voiture|coche|carrozza|carruagem|rijtuig|wagon|gleis|platform|quai|binario|spoor|peron|saal|screen|salle|sala|zaal)\s*:?\s*\d{1,3}(?![\p{L}\p{N}€$£%]|[^\S\n][€$£%]|[.,:/-]\d)"#),
        compile(#"(?<![\p{L}\p{N}.,:/])[12]\.?[^\S\n]?(?:klasse|class|classe|clase|klas|klasa)(?![\p{L}\p{N}])"#),
        compile(#"(?<![\d.,:/])(?:[01]?\d|2[0-3]):[0-5]\d(?:[^\S\n]?(?:uhr|h|am|pm)(?![\p{L}\p{N}]))?(?![\d:.,/])"#),
        compile(#"(?<![\p{L}\p{N}.,:/])(?:0?\d|1\d|2[0-3])h[0-5]\d(?![\p{L}\p{N}])"#),
        // Ort zu Ort: „von Wien nach Berlin“. Die Verhältniswörter zählen nur vor einem bekannten Ort, nie vor einem Tag.
        compile(#"(?<![\p{L}\p{N}])(?:von|nach|from|to|de|à|a|da|para|van|naar|z|do)\s+(?="# + words(places) + #")"#),
        compile(#"(?<![\p{L}\p{N}])(?i:von|nach|from|to|de|à|a|da|para|van|naar|z|do)\s+(?="# + codes(airports) + #"(?!\p{L}))"#, anyCase: false),
        compile(#"(?<![\p{L}\p{N}])"# + codes(airports) + #"(?![\p{L}\p{N}])"#, anyCase: false),
        // Name wie auf Bordkarten: MUSTER/ANNA MRS
        compile(#"(?<!\p{L})\p{Lu}{2,}/\p{Lu}{2,}(?:[^\S\n](?:MR|MRS|MS))?(?!\p{L})"#, anyCase: false),
        // Strichcode-Nummer
        compile(#"(?<![\p{L}\p{N}.,:/-])\d{10,}(?![\p{L}\p{N}.,:/-])"#),
        // Platz ohne Beschriftung: 14A
        compile(#"(?<![\p{L}\p{N}.,:/])\d{1,2}[A-K](?![\p{L}\p{N}])"#, anyCase: false),
    ]
    /// Ein Strich zwischen Tag und Uhrzeit oder zwischen zwei Uhrzeiten in derselben Zeile ist verstanden.
    private static let dashBeforeTime = compile(#"^[^\S\n]*[–—-](?=[^\S\n]*\d{1,2}:\d{2})"#)
    private static let dashBetweenTimes = compile(#"(?<=:[0-5]\d)(?:[^\S\n]?uhr)?[^\S\n]*[–—-](?=[^\S\n]*\d{1,2}:\d{2})"#)
    /// Was nach dem Streichen nicht übrig bleiben darf: alles außer Leerraum und Satzzeichen ohne Aussage. Auch ein Strich zählt: Er kann
    /// ein falsch gelesener Pfeil oder ein offenes Ende sein (Zufallslauf 28.12.2026). Umgekehrt gefragt, denn eine
    /// Liste verdächtiger Zeichen hätte Lücken („⟺“, „⇵“, „🔄“; Nachprüfung 27.12.2026, F2).
    private static let leftover = compile(#"[^\s.,:;|()/·•'"„“”]"#)

    // MARK: Strecke

    /// Namen und Kürzel desselben Ortes. Was hier fehlt, gilt als eigener Ort: Dann heißt es eher „zum Prüfen“.
    private static let sameTown = [
        "wien vienna vienne viena wiedeń vie", "graz grz", "salzburg szg", "innsbruck inn", "linz lnz", "klagenfurt klu", "berlin berlino berlín berlim berlijn ber",
        "hamburg ham", "münchen munich muc|monaco di baviera", "frankfurt fra", "köln cologne cgn", "düsseldorf dus", "stuttgart str", "hannover haj", "leipzig lej",
        "dresden drs", "nürnberg nue", "zürich zurich zrh", "genf genève geneva gva", "basel bsl", "paris parigi parijs paryż cdg ory", "lyon lys", "marseille mrs",
        "toulouse tls", "bordeaux bod", "nantes nte", "lille lil", "strasbourg sxb", "london londres londra londen londyn lhr lgw stn ltn", "manchester man",
        "edinburgh edi", "glasgow gla", "dublin dub", "madrid madryt mad", "barcelona bcn", "sevilla svq", "valencia vlc", "málaga agp", "bilbao bio", "palma pmi",
        "lissabon lisbon lisboa lisbona lizbona lis", "porto opo", "faro fao", "rom rome roma rzym fco cia", "mailand milan milano mxp lin bgy",
        "venedig venezia vce", "neapel napoli nap", "florenz firenze flr", "bologna blq", "torino trn", "amsterdam ams", "rotterdam rtm", "eindhoven ein",
        "brüssel brussels bruxelles brussel bru crl", "warschau warsaw warszawa waw", "krakau kraków krk", "gdańsk gdn", "wrocław wro", "poznań poz",
        "prag prague praha praga prg", "budapest bud", "kopenhagen copenhagen cph", "stockholm arn", "oslo osl", "helsinki hel", "athen athens ath",
        "istanbul ist saw", "zagreb zag", "new york|jfk|ewr",
    ]
    private static let town: [String: Int] = {
        var result: [String: Int] = [:]
        for (number, names) in sameTown.enumerated() {
            for part in names.split(separator: "|") {
                // Namen aus mehreren Wörtern stehen für sich, der Rest ist durch Leerzeichen getrennt.
                let whole = String(part)
                let list = places.contains(whole) ? [whole] : whole.split(separator: " ").map(String.init)
                for name in list { result[name] = number }
            }
        }
        return result
    }()
    private static let placeName = compile(words(places))
    private static let airportCode = compile(#"(?<![\p{L}\p{N}])"# + codes(airports) + #"(?![\p{L}\p{N}])"#, anyCase: false)
    /// „MUSTER/ANNA “ vor „MRS“: Das ist die Anrede und nicht Marseille. „LYS/CDG MRS“ sind dagegen drei Orte.
    private static let nameBefore = compile(#"(?<!\p{L})(?!"# + codes(airports) + "/" + codes(airports) + #"(?!\p{L}))\p{Lu}{2,}/\p{Lu}{2,}[^\S\n]$"#, anyCase: false)
    /// Was zwischen Start und Ziel stehen darf: Leerraum, ein Strich, ein Pfeil in Leserichtung oder ein eindeutiges Wort. Jedes andere Zeichen
    /// („↔“, „=“, „≥“, „z“) kann Hin und Zurück heißen oder die Richtung umdrehen (F2).
    private static let between = compile(#"^\s*(?:-|–|—|/|→|>|[-–—]>|nach|to|à|a|para|naar|do)?\s*$"#)

    /// Höchstens eine Strecke: Start und Ziel, danach kein Ort mehr. „Wien nach Graz … Graz nach Wien“ und „VIE BER … BER JFK“ sind zwei
    /// Strecken, und die zweite kann noch offen sein (Nachprüfung 27.12.2026, N2). Auch dieselbe Strecke ein zweites Mal ist unklar.
    static func isOneWay(_ text: String) -> Bool { route(text) != nil }

    /// Die Stelle zwischen Start und Ziel; leer, wenn höchstens ein Ort vorkommt. nil = nicht eindeutig eine Strecke.
    private static func route(_ text: String) -> NSRange? {
        let ns = text as NSString
        let whole = NSRange(location: 0, length: ns.length)
        let found = (placeName.matches(in: text, range: whole) + airportCode.matches(in: text, range: whole)).map(\.range)
        var stops: [String] = []
        var link = NSRange(location: 0, length: 0)
        var end = 0
        for range in found.sorted(by: { $0.location < $1.location }) {
            let name = ns.substring(with: range).lowercased()
            if name == "mrs", nameBefore.firstMatch(in: text, range: NSRange(location: 0, length: range.location)) != nil { continue }
            let stop = town[name].map { "\($0)" } ?? name
            // „Wien (VIE)“ ist ein Halt, nicht zwei.
            if stops.last != stop {
                stops.append(stop)
                if stops.count == 2 { link = NSRange(location: end, length: range.location - end) }
            }
            end = range.location + range.length
        }
        guard stops.count == 2 else { return stops.count < 2 ? link : nil }
        // „Wien (VIE) – Berlin (BER)“: Die Klammer um das Kürzel gehört zum Ort.
        let words = ns.substring(with: link).replacingOccurrences(of: "[()]", with: " ", options: .regularExpression)
        return between.firstMatch(in: words, range: NSRange(location: 0, length: link.length)) == nil ? nil : link
    }

    /// Pfeil und Strich zwischen den Orten sind verstanden. An anderer Stelle bleiben sie stehen und gelten als unverstanden.
    private static func blankArrow(in rest: NSMutableString, _ link: NSRange) {
        for arrow in ["→", ">", "-", "–", "—"] { rest.replaceOccurrences(of: arrow, with: " ", options: [], range: link) }
    }

    // MARK: Entscheidung

    static func isSure(kind: ScreenshotKind, text original: String, reading: ExpiryParser.Reading, captured: Date, calendar: Calendar) -> Bool {
        guard kind == .boardingPass || kind == .ticket, !reading.doubt else { return false }
        let text = original.replacingOccurrences(of: "’", with: "'")
        let ns = text as NSString
        // Die Fundstellen gelten für die Kleinschreibung; ändert sie die Länge (İ), passen sie nicht mehr.
        guard ns.length == (text.lowercased() as NSString).length else { return false }
        let whole = NSRange(location: 0, length: ns.length)
        func has(_ re: NSRegularExpression, in s: String) -> Bool { re.firstMatch(in: s, range: NSRange(location: 0, length: (s as NSString).length)) != nil }

        // Genau ein Tag, einmal genannt oder wiederholt, ohne Zweifel an der Schreibweise.
        guard let first = reading.dates.first, reading.dates.allSatisfy({ $0.certain && $0.date == first.date && $0.latest == first.date }) else { return false }
        let taken = calendar.startOfDay(for: captured)
        guard first.date >= taken else { return false }
        for found in reading.dates {
            let end = found.range.location + found.range.length
            if has(openEnd, in: ns.substring(from: end)) { return false }
        }

        guard let link = route(text) else { return false }
        // Höchstens ein Zug: „RJ 653“ und „RJ 760“ sind Hin- und Rückfahrt oder ein Umstieg (F2).
        guard Set(train.matches(in: text, range: whole).map { ns.substring(with: $0.range).filter { !$0.isWhitespace } }).count <= 1 else { return false }

        if has(boarding, in: text) {
            // Bordkarten gibt es erst kurz vor dem Flug, und nur eine Flugnummer: kein Weiterflug an einem anderen Tag.
            guard let limit = calendar.date(byAdding: .day, value: 31, to: taken), first.date <= limit else { return false }
            let flights = Set(flight.matches(in: text, range: whole).map { ns.substring(with: $0.range).filter { !$0.isWhitespace } })
            guard flights.count == 1 else { return false }
        } else {
            guard has(ticket, in: text), has(seat, in: text) else { return false }
            guard reading.dates.contains(where: { has(namedDay, in: ns.substring(to: $0.range.location)) }) else { return false }
        }

        // Jetzt alles Bekannte streichen. Erst die Tage, dann Angaben mit Wert, zuletzt die Beschriftungen.
        let rest = NSMutableString(string: text)
        func blank(_ range: NSRange) { rest.replaceCharacters(in: range, with: String(repeating: " ", count: range.length)) }
        // Der Wochentag zählt nur direkt am Datum und nur, wenn er dazu passt. Ein Wochentag an anderer Stelle kann ein zweiter Termin sein.
        let names = words(weekdays[calendar.component(.weekday, from: first.date) - 1])
        let dayBefore = compile(names + #"[\s,.:]*$"#), dayAfter = compile(#"^[\s,.(]*"# + names)
        for found in reading.dates {
            blank(found.range)
            let end = found.range.location + found.range.length
            let before = ns.substring(to: found.range.location), after = ns.substring(from: end)
            if let m = dashBeforeTime.firstMatch(in: after, range: NSRange(location: 0, length: ns.length - end)) {
                blank(NSRange(location: end + m.range.location, length: m.range.length))
            }
            if let m = dayBefore.firstMatch(in: before, range: NSRange(location: 0, length: found.range.location)) { blank(m.range) }
            if let m = dayAfter.firstMatch(in: after, range: NSRange(location: 0, length: ns.length - end)) {
                blank(NSRange(location: end + m.range.location, length: m.range.length))
            }
        }
        let steps = [dashBetweenTimes, flight, train, seat] + values + [known]
        blankArrow(in: rest, link)
        for step in steps {
            for match in step.matches(in: rest as String, range: whole) { blank(match.range) }
        }
        return leftover.firstMatch(in: rest as String, range: whole) == nil
    }
}
