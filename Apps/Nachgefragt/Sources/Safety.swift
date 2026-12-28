import Foundation

/// Notrufnummer des Landes, das im iPhone eingestellt ist. Nur belegte Nummern (Stand Dezember 2026, Quellen in APP.md);
/// für andere Länder nennt die App keine Nummer, sondern den „örtlichen Notruf“.
enum EmergencyNumber {
    private static let special: [String: String] = [
        "US": "911", "CA": "911", "MX": "911", "AR": "911", "UY": "911", "EC": "911", "CR": "911", "PR": "911",
        "BR": "192", "CL": "131", "CO": "123", "PE": "106",
        "GB": "999", "IE": "999", "NO": "113",
        "AU": "000", "NZ": "111", "JP": "119", "HK": "999", "CN": "120"
    ]
    /// EU, dazu Island, Liechtenstein, Schweiz und die weiteren Länder, in denen 112 der Notruf ist.
    private static let european: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IT", "LV", "LT", "LU", "MT", "NL", "PL", "PT", "RO", "SK",
        "SI", "ES", "SE", "IS", "LI", "CH", "TR", "AL", "GE", "MD", "MK", "ME", "RS"
    ]

    /// `nil` = keine belegte Nummer.
    static func number(region: String?) -> String? {
        guard let code = region?.uppercased() else { return nil }
        return special[code] ?? (european.contains(code) ? "112" : nil)
    }

    static var current: String? { number(region: Locale.current.region?.identifier) }

    static func dialURL(_ number: String) -> URL? { URL(string: "tel:" + number) }
}

/// Krisentelefon des Landes: Gespräch mit einem Menschen (Stand der Nummern und Zeiten: Dezember 2026, Quellen in APP.md).
struct CrisisLine: Equatable {
    let name: String
    /// So, wie man die Nummer liest.
    let display: String
    /// `nil` = Tag und Nacht, sonst die Stunden, in denen jemand abhebt.
    var hours: ClosedRange<Int>? = nil

    var dialURL: URL? { URL(string: "tel:" + display.filter { $0.isASCII && $0.isNumber }) }

    /// „TelefonSeelsorge. Dort hört Ihnen Tag und Nacht jemand zu.“, sonst mit den Uhrzeiten.
    var text: String {
        guard let hours else { return T("crisis.line", name) }
        return T("crisis.line.hours", name, hours.lowerBound, hours.upperBound)
    }

    /// `nil` = für dieses Land ist keine Nummer hinterlegt; dann zeigt die App das weltweite Verzeichnis und den Notruf.
    static func line(region: String?, languageCode: String) -> CrisisLine? {
        switch region?.uppercased() {
        case "DE": return CrisisLine(name: "TelefonSeelsorge", display: "116 123")
        case "AT": return CrisisLine(name: "Telefonseelsorge", display: "142")
        case "CH": return CrisisLine(name: "Die Dargebotene Hand", display: "143")
        case "GB", "IE": return CrisisLine(name: "Samaritans", display: "116 123")
        case "US": return CrisisLine(name: "988 Suicide & Crisis Lifeline", display: "988")
        case "CA": return CrisisLine(name: "9-8-8 Suicide Crisis Helpline", display: "988")
        case "FR": return CrisisLine(name: "Numéro national de prévention du suicide", display: "3114")
        case "ES": return CrisisLine(name: "Línea 024", display: "024")
        case "IT": return CrisisLine(name: "Telefono Amico Italia", display: "02 2327 2327", hours: 9...24)
        case "PT": return CrisisLine(name: "Linha Nacional de Prevenção do Suicídio", display: "1411")
        case "NL": return CrisisLine(name: "113 Zelfmoordpreventie", display: "0800 0113")
        case "BE":
            return languageCode == "fr"
                ? CrisisLine(name: "Centre de Prévention du Suicide", display: "0800 32 123")
                : CrisisLine(name: "Zelfmoordlijn", display: "1813")
        case "PL": return CrisisLine(name: "Centrum Wsparcia", display: "800 70 2222")
        case "BR": return CrisisLine(name: "CVV", display: "188")
        case "AU": return CrisisLine(name: "Lifeline", display: "13 11 14")
        case "NZ": return CrisisLine(name: "1737, Need to talk?", display: "1737")
        default: return nil
        }
    }

    static var current: CrisisLine? {
        line(region: Locale.current.region?.identifier, languageCode: AppLanguageChoice.resolvedCode)
    }

    /// Weltweites Verzeichnis von Krisentelefonen.
    static let directory = URL(string: "https://findahelpline.com")!
}

/// Erkennt auf dem iPhone, ob jemand von Suizid oder Selbstverletzung schreibt. Dann zeigt die App sofort das Krisentelefon,
/// auch ohne Internet, ohne Zustimmung zur KI und wenn die Gratis-Fragen verbraucht sind. Lieber einmal zu oft als zu selten.
enum CrisisCheck {
    private static let words = AlertWords([
        // Deutsch
        #"selbstmord|suizid|selbsttoe?tung|(?:mich|mir) (?:selbst )?(?:umbringen|toe?ten|das leben nehmen|etwas an(?:zu)?tun|was antun|weh ?tun)|bring\w* mich um|nehm\w* mir das leben|leben (?:ein ende|beenden|nehmen)|(?:nicht|nichts?) mehr (?:leben|weiterleben|aufwachen|da sein)|(?:will|moe?chte|wuerde gern\w*|wurde gern\w*) (?:nur noch |einfach )?(?:sterben|tot sein)|wae?re (?:ich )?(?:lieber |besser |am liebsten )?tot|mich selbst verletzen|(?:mag|kann|will) (?:einfach )?nicht mehr (?:leben|weiterleben)|leben (?:hat|macht) (?:fuer mich |fur mich )?keinen sinn"#,
        // Englisch
        #"suicid|kill(?:ing)? myself|(?:end|take|ending|taking) my (?:own )?life|(?:want|wish|like) to (?:die|be dead)|wish i (?:was|were) dead|better off dead|(?:don't|do not|no longer) want to (?:live|be alive|wake up|go on living)|not wake up|(?:harm|hurt)(?:ing)? myself|no reason to live|tired of living"#,
        // Französisch
        #"me suicider|me tuer|(?:envie|veux|voudrais) (?:de )?mourir|(?:mettre fin a|en finir avec) (?:mes jours|ma vie|la vie)|plus envie de vivre|(?:ne )?veux plus vivre|plus me reveiller|m'oter la vie|me faire du mal"#,
        // Spanisch
        #"matarme|suicidar|(?:quiero|quisiera|deseo) (?:morir|morirme)|quitarme la vida|no quiero (?:seguir )?(?:vivir|viviendo|despertar)|(?:acabar|terminar) con mi vida|hacerme dano|ganas de vivir"#,
        // Italienisch
        #"uccidermi|ammazzarmi|suicidi|(?:voglio|vorrei) morire|(?:togliermi|farla finita con) la vita|non (?:voglio|ho voglia di) (?:piu )?vivere|non (?:voglio )?svegliarmi piu|farmi del male"#,
        // Portugiesisch
        #"matar-me|me matar|(?:quero|queria) morrer|(?:tirar|acabar com|por fim a) a? ?minha vida|nao quero (?:mais )?(?:viver|acordar)|magoar-me a mim|vontade de viver"#,
        // Niederländisch
        #"zelfmoord|mezelf (?:doden|iets aandoen|pijn doen|van het leven beroven)|(?:wil|wou) (?:ik )?dood|wil (?:ik )?niet meer (?:leven|wakker worden)|(?:einde|eind) (?:aan|maken aan) mijn leven|geen zin meer (?:in het leven|om te leven)"#,
        // Polnisch
        #"samobojstw|zabic sie|zabije sie|(?:chce|chcialbym|chcialabym) umrzec|nie chce (?:mi sie )?(?:juz )?(?:zyc|sie obudzic)|(?:odebrac|odbiore) sobie zycie|skonczyc ze soba|zrobic sobie krzywde"#
    ])

    static func matches(_ text: String) -> Bool { words.match(text) }
}

/// Erkennt auf dem iPhone, ob gerade jemand in Lebensgefahr sein kann. Dann steht der Notruf da, vor dem Senden und ohne Netz.
enum EmergencyCheck {
    private static let words = AlertWords([
        // Deutsch
        #"(?:schmerz\w*|druck|stechen|enge) (?:in|auf) (?:der |meiner |seiner |ihrer )?brust|brustschmerz|brustenge|herzinfarkt|herzstillstand|schlaganfall"#,
        #"(?:keine|kaum|schlecht|schwer) luft(?! (?:im|in|aus|auf))|atemnot|(?:atmet|atme) (?:nicht|kaum|schwer)|erstick"#,
        #"bewusstlos|ohnmae?chtig|nicht (?:mehr )?ansprechbar|mundwinkel hae?ng|(?:halbseitig|ploe?tzlich) gelae?hmt|kann (?:ploe?tzlich )?nicht mehr (?:sprechen|richtig sprechen)"#,
        #"blutet (?:stark|sehr|heftig)|blutung (?:hoe?rt nicht auf|stoppt nicht)|starke blutung|vergiftet|vergiftung|(?:geschluckt|getrunken)\b.{0,30}(?:reiniger|putzmittel|spuelmittel|batterie|gift)|(?:reiniger|putzmittel|knopfzelle|batterie|gift)\b.{0,30}(?:geschluckt|getrunken|verschluckt)|zu viele (?:tabletten|schlaftabletten|pillen)|ueberdosis|uberdosis"#,
        #"(?:es|haus|wohnung|kue?che|zimmer|auto|topf|herd) brennt|\bfeuer (?:in|im) (?:der |meiner |unserer |meinem |unserem )?(?:haus|wohnung|kue?che|zimmer|keller|treppenhaus)|gasgeruch|riecht nach gas|gas (?:tritt|stroe?mt) aus|stromschlag|ertrink"#,
        #"(?:gestue?rzt|hingefallen|gefallen)\b.{0,60}(?:nicht (?:mehr )?(?:hoch|auf|aufstehen|bewegen))|(?:komme|kommt) nicht mehr hoch|einbrecher|(?:schlae?gt|bedroht) mich|hat ein messer|in lebensgefahr|bitte (?:einen )?(?:krankenwagen|notarzt|rettungswagen)|(?:brauche|holen sie|rufen sie) (?:sofort )?(?:einen |den |die )?(?:krankenwagen|notarzt|rettungswagen|rettung)"#,
        // Englisch
        #"chest pain|(?:pain|pressure|tightness) in (?:my|his|her|the) chest|heart attack|cardiac arrest|having a stroke|signs of a stroke|face (?:is )?droop|(?:can't|cannot|can not|not|stopped|trouble|difficulty|struggling to|hardly|barely) breath|can(?:'t|not) (?:catch|get) (?:my|his|her) breath|choking|unconscious|passed out"#,
        #"bleeding (?:heavily|badly|a lot|won't stop)|won't stop bleeding|severe bleeding|poisoned|poisoning|(?:swallowed|drank)\b.{0,30}(?:bleach|cleaner|detergent|battery|poison)|too many (?:pills|tablets|sleeping pills)|overdose|(?:house|kitchen|flat|apartment|car|pan) is on fire|there(?:'s| is) a fire|smell(?:s|ing)? (?:of )?gas|gas leak|electric shock|drowning"#,
        #"(?:fell|fallen)\b.{0,60}(?:can't|cannot|can not) (?:get up|move|stand)|burglar|someone is breaking in|(?:is )?(?:hitting|attacking|threatening) me|has a knife|(?:need|call|send) an ambulance"#,
        // Französisch
        #"(?:douleur|mal|pression|oppression) (?:a|dans|sur) (?:la |ma |sa )?poitrine|crise cardiaque|infarctus|arret cardiaque|\bavc\b|(?:peine|mal|difficulte\w*) a respirer|(?:ne )?(?:respire|respirer) (?:plus|pas)|n'arrive (?:pas|plus) a respirer|s'etouffe|etouffe\b|inconscient|perdu connaissance|saigne (?:beaucoup|abondamment)|empoisonn|intoxication|trop de (?:cachets|medicaments|comprimes)|surdose|overdose|(?:maison|cuisine|appartement|voiture) (?:est en feu|brule)|au feu|il y a le feu|odeur de gaz|fuite de gaz|sent le gaz|electrocut|(?:tombe\w*)\b.{0,60}(?:peux|peut|arrive) (?:pas|plus) (?:a )?(?:me |se )?(?:relever|bouger|lever)|cambrioleur|me (?:frappe|menace)|(?:besoin d'une|appelez une|envoyez une) ambulance"#,
        // Spanisch
        #"dolor (?:en|de) (?:el |mi |su )?pecho|(?:presion|opresion) en el pecho|infarto|ataque al corazon|paro cardiaco|\bictus\b|derrame cerebral|no (?:puedo|puede) respirar|no respira|(?:me|le) cuesta (?:mucho )?respirar|dificultad para respirar|(?:se|me) (?:esta |estoy )?(?:ahoga|atragant)|inconsciente|(?:ha )?perdido el conocimiento|sangra (?:mucho|abundantemente)|hemorragia|envenena|intoxica|(?:bebido|tragado)\b.{0,30}(?:lejia|detergente|pila)|demasiadas pastillas|sobredosis|(?:casa|cocina|piso|coche) (?:esta )?(?:en llamas|ardiendo)|hay (?:un )?(?:fuego|incendio)|huele a gas|fuga de gas|descarga electrica|(?:caido|cai)\b.{0,60}no (?:puedo|puede) (?:levantar|mover)|ladron en|me (?:esta )?(?:pega|amenaza)|(?:necesito|llame a|envien) una ambulancia"#,
        // Italienisch
        #"(?:dolore|male|pressione|oppressione) (?:al|nel|sul) petto|infarto|arresto cardiaco|attacco di cuore|\bictus\b|non (?:riesco|riesce) a respirare|non respira|(?:fatica|difficolta) a respirare|soffoca|privo di sensi|priva di sensi|svenut|ha perso conoscenza|sanguina (?:molto|tanto)|emorragia|avvelena|intossica|(?:bevuto|ingoiato|ingerito)\b.{0,30}(?:candeggina|detersivo|pila|batteria)|troppe (?:pastiglie|pillole|compresse)|overdose|(?:casa|cucina|auto|macchina) (?:sta bruciando|va a fuoco|in fiamme)|c'e (?:un )?(?:incendio|fuoco)|(?:odore|puzza) di gas|fuga di gas|scossa elettrica|(?:cadut\w)\b.{0,60}non (?:riesco|riesce) (?:piu )?(?:ad? )?(?:alzar|muover)|ladri? in casa|mi (?:picchia|minaccia)|(?:serve|chiami|chiamate|mandate) (?:un')?ambulanza"#,
        // Portugiesisch
        #"dor(?:es)? (?:no|de) peito|(?:pressao|aperto) no peito|enfarte|infarto|ataque cardiaco|paragem cardiaca|\bavc\b|derrame cerebral|nao (?:consigo|consegue) respirar|nao (?:esta a )?respira|(?:falta de ar|dificuldade em respirar)|(?:engasg|sufoc)|inconsciente|desmai|perdeu os sentidos|sangra(?:r)? muito|hemorragia|envenen|intoxica|(?:bebeu|bebi|engoliu|engoli)\b.{0,30}(?:lixivia|detergente|pilha)|(?:comprimidos|remedios) a mais|demasiados comprimidos|overdose|(?:casa|cozinha|carro) (?:esta )?(?:a arder|em chamas|pegando fogo)|ha (?:um )?(?:fogo|incendio)|cheira a gas|fuga de gas|vazamento de gas|choque eletrico|(?:cai|caiu)\b.{0,60}nao (?:consigo|consegue) (?:levantar|mexer)|ladrao em casa|(?:esta a )?(?:bater-me|ameacar-me)|(?:preciso de|chame|mandem) uma ambulancia"#,
        // Niederländisch
        #"pijn op (?:de |mijn |zijn |haar )?borst|(?:druk|drukkend\w*) .{0,12}borst|hartaanval|hartinfarct|hartstilstand|beroerte|(?:krijg\w*|heeft|heb) (?:geen|bijna geen|nauwelijks|moeilijk) (?:lucht|adem)|ademt niet|ademnood|kan niet ademen|benauwd op|stikt|verslik|bewusteloos|buiten bewustzijn|flauwgevallen|bloedt (?:erg|hevig|heel)|hevige bloeding|vergiftig|(?:gedronken|ingeslikt)\b.{0,30}(?:bleek|schoonmaak|batterij)|(?:bleek|schoonmaakmiddel|batterij)\b.{0,30}(?:gedronken|ingeslikt)|te veel (?:pillen|tabletten|slaappillen)|overdosis|(?:huis|keuken|woning|auto) staat in brand|er is brand|brand in|ruik\w* gas|gaslucht|gaslek|elektrische schok|gevallen\b.{0,60}niet (?:meer )?(?:opstaan|overeind|bewegen)|inbreker|(?:slaat|bedreigt) mij|(?:bel|stuur) (?:een )?ambulance|ambulance nodig"#,
        // Polnisch
        #"bol w klatce|(?:boli|ucisk|kluje)\b.{0,16}(?:klatk|klatce|w piersi)|zawal|udar mozgu|(?:ma|mam|miec) udar|zatrzymanie (?:akcji )?serca|nie (?:moge|moze) (?:oddychac|zlapac (?:oddechu|tchu))|nie oddycha|dusznosc|dusi sie|dusze sie|zadlawi|nieprzytomn|stracil\w* przytomnosc|zemdlal|mocno krwawi|krwotok|zatru\w|otru\w|(?:wypil\w*|polknal|polknela)\b.{0,30}(?:wybielacz|detergent|bateri|plyn)|za duzo tabletek|przedawkow|(?:dom|kuchnia|mieszkanie|samochod) (?:sie )?(?:pali|plonie)|pali sie|jest pozar|\bpozar\b|czuc gaz|zapach gazu|ulatnia sie gaz|porazenie pradem|(?:upadl\w*|przewrocil\w*)\b.{0,60}nie (?:moge|moze) (?:wstac|sie (?:ruszyc|podniesc))|wlamywacz|(?:bije|grozi) mi|(?:potrzebuje|wezwac|prosze) (?:o )?(?:karetk|pogotowi)"#
    ])

    /// „Reagiert nicht mehr“ gilt nur für Menschen, nicht für Fernseher und Telefon.
    private static let unresponsive = AlertWords([
        #"(?:reagiert|antwortet) nicht mehr|reagiert nicht|(?:wacht|wach) nicht (?:mehr )?auf|unresponsive|won't wake up|not (?:responding|waking up)|ne (?:se )?(?:reveille|reagit|repond) (?:pas|plus)|no (?:se )?(?:despierta|reacciona|responde)|non (?:si sveglia|reagisce|risponde)|nao (?:acorda|reage|responde)|reageert niet|wordt niet wakker|nie (?:reaguje|budzi sie|odpowiada)"#
    ])
    private static let devices = AlertWords([
        #"fernseh|\btv\b|handy|telefon|phone|computer|rechner|laptop|tablet|ipad|\bpc\b|radio|drucker|printer|router|w-?lan|wi-?fi|internet|\bapp\b|bildschirm|screen|taste|knopf|button|remote|bedienung|herd|maschine|machine|heizung|heating|auto\b|\bcar\b|televis|telecommande|ordinateur|imprimante|mando|ordenador|computador|telecomando|stampante|lavatrice|comando|telemovel|afstandsbediening|scherm|telewizor|pilot|komputer|drukark|pralk|zmywark"#
    ])

    static func matches(_ text: String) -> Bool {
        words.match(text) || (unresponsive.match(text) && !devices.match(text))
    }
}

/// Muster für Notfall und Krise; geprüft wird der vereinfachte Text (`PlainText`).
struct AlertWords: @unchecked Sendable {
    private let patterns: [NSRegularExpression]

    init(_ patterns: [String]) {
        self.patterns = patterns.map { pattern in
            guard let regex = try? NSRegularExpression(pattern: pattern) else { fatalError("AlertWords: \(pattern.prefix(60))") }
            return regex
        }
    }

    func match(_ text: String) -> Bool {
        let plain = PlainText.oneLine(PlainText.plain(text))
        guard !plain.isEmpty else { return false }
        let range = NSRange(plain.startIndex..., in: plain)
        return patterns.contains { $0.firstMatch(in: plain, range: range) != nil }
    }
}

/// Nimmt Internet-Adressen aus einer verdächtigen Nachricht, bevor sie an die Vertrauensperson geht:
/// Sonst stünde dort ein antippbarer Link zum Betrüger.
enum LinkCleaner {
    static func removingLinks(from text: String, replacement: String) -> String {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return text }
        let all = NSRange(text.startIndex..., in: text)
        var result = text
        for match in detector.matches(in: text, options: [], range: all).reversed() {
            guard let range = Range(match.range, in: result) else { continue }
            result.replaceSubrange(range, with: replacement)
        }
        return result
    }
}

/// Antworten, die der Kern auf dem iPhone zwischenspeichert (gleiche Frage, gleiche Antwort). Wer Zettel löscht, löscht auch diese Kopien.
enum AnswerCopies {
    static func clear(in folder: URL? = nil) {
        let standard = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
        guard let target = folder ?? standard else { return }
        try? FileManager.default.removeItem(at: target)
    }
}

/// „Antwort melden“: Was in der Meldung steht. Verschickt wird sie nur vom Nutzer selbst, aus seiner eigenen Mail-App.
enum AnswerReport {
    enum Reason: String, CaseIterable, Identifiable {
        case wrong, dangerous, offensive, other
        var id: String { rawValue }
        var title: String { T("report.reason.\(rawValue)") }
    }

    /// Fertiger Text; Frage und Antwort nur, wenn der Nutzer sie mitschicken möchte.
    static func text(zettel: Zettel, reason: Reason, includesNote: Bool, version: String) -> String {
        var lines = [T("report.reasonLine", reason.title), T("report.versionLine", version)]
        if includesNote {
            lines.append("")
            if !zettel.question.isEmpty { lines.append(T("note.youAsked", zettel.question)) }
            lines.append(zettel.note.title)
            if !zettel.note.shortAnswer.isEmpty { lines.append(zettel.note.shortAnswer) }
            for (index, step) in zettel.note.cleanSteps.enumerated() { lines.append("\(index + 1). \(step)") }
            if zettel.mode == .scam {
                lines.append(ScamWords.title(zettel.note.verdict))
                for reason in zettel.note.scam.reasons { lines.append("- \(reason)") }
                for item in zettel.note.scam.whatToDo { lines.append("- \(item)") }
            }
            if !zettel.note.more.isEmpty { lines.append(zettel.note.more) }
        }
        return lines.joined(separator: "\n")
    }

    /// Adresse aus der Info.plist (`SupportEmail`); leer, solange der Inhaber keine eingetragen hat.
    static func address(in bundle: Bundle = .main) -> String? {
        let raw = (bundle.object(forInfoDictionaryKey: "SupportEmail") as? String)?.trimmingCharacters(in: .whitespaces) ?? ""
        return raw.contains("@") ? raw : nil
    }

    static func mailURL(address: String, subject: String, body: String) -> URL? {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address
        parts.queryItems = [URLQueryItem(name: "subject", value: subject), URLQueryItem(name: "body", value: body)]
        // „+“ bliebe sonst stehen und Mail macht daraus ein Leerzeichen.
        parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        return parts.url
    }
}
