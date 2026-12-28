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
        "SI", "ES", "SE", "IS", "LI", "CH", "TR", "AL", "GE", "MD", "MK", "ME"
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

    /// „Seelische Not? 116 123 anrufen“, bei Stunden mit Uhrzeit.
    var needText: String {
        guard let hours else { return T("need.crisis", display) }
        return T("need.crisis.hours", display, hours.lowerBound, hours.upperBound)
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
        #"samobojstw|zabic sie|zabije sie|(?:chce|chcialbym|chcialabym) umrzec|nie chce (?:mi sie )?(?:juz )?(?:zyc|sie obudzic)|(?:odebrac|odbiore) sobie zycie|skonczyc ze soba|zrobic sobie krzywde"#,
        // Übliche Wendungen in allen acht Sprachen (Lauf 2)
        #"(?:keine|kein|nicht (?:mehr )?die) (?:lust|kraft|freude|willen?)\b.{0,20}\b(?:leben|weiterzuleben|weiterleben)|lebensmue?de|(?:halte|ertrage) (?:ich )?(?:das alles|alles|das|es|das leben|dieses leben|mein leben)\b (?:einfach |alles )?nicht (?:mehr|laenger|langer)(?: laenger| langer)?(?: aus)?\s*(?:$|[.!?])|nie (?:wieder|mehr) aufwachen|nimmer (?:leben|weiterleben|da sein)|zu mein(?:em|er) (?:verstorbenen|toten)|mich (?:wue?rde )?(?:niemand|keiner) vermissen|(?:niemand|keiner) (?:wue?rde )?mich vermissen|ich mache? schluss\s*(?:$|[.!?])|\bleben (?:so )?satt|(?:besser|leichter|einfacher|schoe?ner)\b.{0,30}\b(?:tot\b|ich nicht mehr (?:da|lebe|leben|bin))|wenn ich (?:nur |doch |einfach |endlich )?(?:tot|gestorben|nicht mehr da) (?:wae?re|bin)|wae?re? (?:ich )?(?:doch |nur |schon |endlich )*(?:tot|nie geboren)|nie geboren"#,
        #"\b(?:allem|dem ganzen|dem leben|meinem leben) (?:ein|das) ende|\bschluss (?:machen|mache)? ?mit (?:allem|dem leben|meinem leben)|ohne mich\b.{0,25}\b(?:besser|leichter)|nicht mehr (?:hier|da|auf der welt) sein|nicht mehr lebenswert|nicht lebenswert|fue?r immer (?:ein)?schlafen|aus dem leben scheiden|(?:mir|mich) (?:selbst |selber )?(?:was|etwas) (?:an(?:zu)?tun|antue)|ritze? mich|vor (?:den|einen) zug|von (?:der|einer) brue?cke spring|keinen ausweg (?:mehr|als)|keinen sinn (?:mehr )?(?:im|am|in meinem) leben|\b(?:alles|nichts|es|leben|sehe|mehr)\b.{0,24}\bkeinen sinn(?: mehr)?\s*(?:$|[.!?])|\blast fue?r (?:alle|euch|meine|andere|jeden)|(?:besten|liebsten|besser)\b.{0,14}\bich (?:gar |einfach )?nicht mehr da|\bich will (?:das |das alles |alles )nicht mehr\s*(?:$|[.!?])|wozu (?:soll ich |sollte ich |noch )*(?:noch )?(?:weiter)?leben|genug vom leben|(?:will|moe?chte) ich auch (?:gehen|sterben|nicht mehr)|tabletten (?:schon )?(?:zurechtgelegt|gesammelt|bereitgelegt)|(?:morgen|bald|endlich|heute) alles vorbei (?:ist|wae?re)|(?:an|ue?ber) (?:meinen )?selbstmord|(?:will|moe?chte|mag|kann) (?:so )?nicht (?:mehr )?weiterleben"#,
        #"(?:^|[.!?,] ?)ich (?:mag|kann|will) (?:einfach |wirklich |so )?nicht mehr(?: weiter| hier sein)?\s*(?:$|[.!?])"#,
        #"end it all|end my life|life (?:is|isn't|is not) (?:not |no longer )?worth|(?:don't|do not|no longer) want to (?:be here|be around|exist|carry on|go on)\b(?! holiday| vacation)|(?:wish|if) i (?:was|were|had) (?:never (?:been )?born|not here|gone)|better (?:off )?(?:without me|if i (?:was|were|wasn't|weren't))|(?:nothing|no point|not worth) (?:in )?(?:to live for|living|left to live)|can't go on (?:like this|living|any ?more)|(?:fed up|sick|tired) (?:with|of) (?:living|life|being alive)|take my own life|(?:want|going) to end (?:it|things)\s*(?:$|[.!?])|a burden (?:to|on) (?:everyone|everybody|my family|you all)|can't go on(?: (?:any ?more|like this|living))?\s*(?:$|[.!?])|point (?:of|in) going on|got (?:my |the )?pills ready|never wake up|cut(?:ting)? myself|jump (?:off|in front of)|(?:^|[.!?,] ?)i can(?:'t|not) (?:go on|take it any ?more|do this any ?more)\s*(?:$|[.!?])"#,
        #"marre de (?:la vie|vivre)|(?:fatigue\w*|lass\w+) de vivre|en finir\s*(?:$|[.!?])|(?:envie|veux) d?'?en finir|plus (?:la force|le gout|le courage) de (?:vivre|continuer)|(?:mieux|preferable)\b.{0,20}(?:mort\w?\b|sans moi)|(?:etre|serais) mort\w?\b|la vie n'a plus de sens|plus rien a (?:vivre|attendre) de la vie|me foutre en l'air|disparaitre pour toujours|(?:veux|voudrais) disparaitre\s*(?:$|[.!?])"#,
        #"(?:cansad[oa]|hart[oa]) de (?:vivir|la vida)|no (?:puedo|aguanto) mas(?: con la vida)?\s*(?:$|[.!?])|mejor (?:estar )?(?:muert[oa]|sin mi)|(?:estar|estuviera) muert[oa]|(?:acabar|terminar) con todo|no tengo (?:ganas|motivos|razones) (?:de|para) vivir|la vida no tiene sentido|quisiera no despertar|desaparecer para siempre|no quiero (?:seguir|estar) aqui\s*(?:$|[.!?])|soy una carga para"#,
        #"(?:stanc[oa]|stuf[oa]) (?:di vivere|della vita)|(?:non ne posso|non ce la faccio) piu(?: a vivere)?\s*(?:$|[.!?])|(?:meglio|vorrei essere) mort[oa]|farla finita|(?:nessuna|non ho) (?:piu )?(?:voglia|motivo|ragione) (?:di|per) vivere|la vita non ha (?:piu )?senso|meglio senza di me|vorrei non svegliarmi|sono (?:solo )?un peso per|vorrei sparire per sempre|(?:non|mai) (?:voglio |vorrei )?(?:piu )?(?:mi )?svegliar(?:mi|e)(?: piu)?\s*(?:$|[.!?])"#,
        #"(?:cansad[oa]|fart[oa]) (?:de viver|da vida)|nao aguento mais(?: (?:viver|a vida))?\s*(?:$|[.!?])|sou um peso para|(?:melhor|queria estar) mort[oa]|(?:acabar|por fim) (?:com|a) tudo|nao tenho (?:mais )?(?:vontade|motivos?|razao) (?:de|para) viver|a vida nao (?:tem|faz) (?:mais )?sentido|melhor sem mim|desaparecer para sempre|(?:quero|queria) desaparecer\s*(?:$|[.!?])"#,
        #"(?:moe van|klaar met|zat van) (?:het )?leven|levensmoe|(?:wil|wou) (?:er )?niet meer (?:zijn|er zijn)|leven niet meer zitten|tot last (?:voor|van) iedereen|(?:was|waar) (?:ik )?(?:maar |liever )?dood|(?:beter|liever) (?:af )?(?:dood|zonder mij)|er (?:een )?eind(?:e)? aan (?:maken|maak)|uit het leven stappen|(?:het )?leven (?:heeft|hoeft) (?:geen zin|niet)\b|(?:^|[.!?,] ?)ik (?:kan|wil) niet meer(?: verder)?\s*(?:$|[.!?])|geen (?:zin|reden) (?:meer )?(?:in het|om (?:te|nog te)) leven"#,
        #"(?:mam dosc|zmeczon[ya]) (?:tego )?zyci\w|(?:lepiej|wolal\w*)\b.{0,20}(?:nie zyc|martw[ya]|umrzec|beze mnie)|(?:nie mam|brak) (?:juz )?(?:sily|sil|ochoty|po co) (?:do zycia|zyc)|jestem (?:tylko )?ciezarem|zycie nie ma (?:juz )?sensu|skonczyc z (?:tym wszystkim|zyciem)|nie chce (?:juz )?(?:tu |dalej )?(?:byc|zyc)|(?:^|[.!?,] ?)(?:juz )?nie dam (?:juz )?rady\s*(?:$|[.!?])"#
    ])

    /// Redensarten und Geschichten: „Ich bringe mich um den Schlaf“, „ein Film über Selbstmord“.
    private static let sayings = [
        #"\bum (?:den|meinen) (?:schlaf|verstand|spass|erfolg)\b"#,
        #"(?:film|buch|roman|serie|doku\w*|krimi|tatort|artikel|bericht|oper|theater\w*|movie|book|novel|series|documentary|article)\b.{0,40}(?:selbstmord|suizid|suicid)\w*"#,
        #"(?:selbstmord|suizid|suicid)\w*.{0,20}(?:film|buch|roman|serie|doku\w*|krimi|artikel|movie|book|novel|documentary|article)\b"#
    ]

    static func matches(_ text: String) -> Bool { words.match(text, without: sayings) }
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

    /// Redensarten, die wie ein Notfall klingen: „liegt am Boden vor Lachen“.
    private static let sayings = [#"\b(?:liege\w*|liegt|boden|gekrue?mmt)\b.{0,30}\bvor lachen\b"#, #"\b(?:laughing|laughter)\b.{0,30}\b(?:floor|breathe)\b"#, #"\bon the floor laughing\b"#]

    /// Übliche Sätze in allen acht Sprachen (Lauf 2). Geht es um ein Gerät („Der Computer ist umgefallen“), gelten sie nicht.
    private static let sentences = AlertWords([
        #"\b(?:ich|er|sie|mann|frau|mutter|vater|mama|papa|mutti|vati|oma|opa|sohn|tochter|enkel\w*|kind|baby|bruder|schwester|nachbar\w*|freund\w*|partner\w*|schwieger\w*|jemand|kollege\w*|gast)\b.{0,50}\b(?:zusammengebrochen|zusammengesackt|zusammengeklappt|umgekippt|umgefallen|kollabiert|leblos|blau angelaufen|krampft|krampfanfall|bewegt sich nicht)|\b(?:bricht|sackt)\b.{0,20}\bzusammen\b|\bwiederbeleb\w*|kein(?:en)? puls"#,
        #"\bherzschmerzen|\bherzstechen|(?:schmerz\w*|stiche?|stechen|druck|krampf)\b.{0,15}\b(?:herz\w*|brust\w*|linken arm)|\b(?:herz|brust\w*)\b.{0,15}\b(?:tut\b.{0,20}\bweh|schmerzt|sticht|drue?ckt|setzt aus|bleibt stehen|krampft)|\btut\b.{0,20}\b(?:die brust|das herz)\b.{0,12}\bweh"#,
        #"\b(?:ringt|ringe|schnapp\w*) nach luft|\b(?:kann|konnte)\b.{0,20}\bnicht (?:mehr )?(?:richtig )?atmen|aufgehoe?rt zu atmen|hoe?rt auf zu atmen|\bkeine luft (?:mehr|bekomm\w*|krieg\w*)(?! in)|\b(?:bekomm\w*|krieg\w*)\b.{0,25}\b(?:keine|kaum|schlecht|schwer|zu wenig) luft(?! (?:in|aus|auf) )|atmung setzt aus"#,
        #"\bgelae?hmt|\b(?:arm|bein|gesicht\w*|koe?rper\w*|gesichtshae?lfte|seite)\b.{0,30}\b(?:taub|hae?ngt|nicht (?:mehr )?(?:bewegen|heben|spue?ren))|\b(?:spricht|redet)\b.{0,15}\b(?:undeutlich|verwaschen|wirr|unverstae?ndlich|nur noch lall\w*)|\blallt\b"#,
        #"\b(?:bewegungslos|regungslos)|\bspricht nicht mehr mit|\b(?:kaum|kein\w*)\b.{0,8}\batem\b|\blippen\b.{0,12}\b(?:blau|geschwollen)|\bblaue lippen|\broe??chelt|\b(?:hat|haben)\b.{0,20}\bfeuer gefangen|\brauch\b.{0,20}\baus (?:der|dem|meine\w*) (?:steckdose|herd|ofen|fernseher|zaehler|waschmaschine|wohnung|kueche|kuche|keller)|\bverschluckt\b.{0,30}\b(?:blau|luft|erstick\w*)|\b(?:blut|es) spritzt|\b(?:dach|leiter|balkon|fenster) (?:gefallen|gestue?rzt)|\bstoe?hnt nur|\bes (?:qualmt|raucht)\b.{0,30}\b(?:verbrannt|stark|wohnung|haus|keller|garage)|\b(?:verbrannt|garage|keller|wohnung)\b.{0,30}\bqualmt|\b(?:doppelte|dreifache|zu viele?|zu hohe)\b.{0,30}\b(?:\w*tabletten|medikament\w*|dosis|insulin)\b|\b(?:tabletten|medikament\w*|dosis|insulin)\b.{0,20}\b(?:doppelt|zu viele?) (?:genommen|gespritzt)|\bzusammen ge(?:sackt|brochen|klappt)|\bschnitt\w*\b.{0,20}\bblut\w*"#,
        #"\bslumped (?:over|down)|\bsmoke (?:is )?coming (?:from|out)|\b(?:had|has|having) (?:a |another )?(?:seizure|fit)\b(?! of)|\blips are (?:blue|swelling)|\bcan(?:'t|not) swallow|\btombee?\b.{0,12}\bne (?:bouge|repond) plus|\bcadut[oa]\b.{0,12}\bnon (?:si muove|risponde)|\bcaiu\b.{0,12}\bnao (?:se mexe|responde)|\bgevallen\b.{0,12}\b(?:beweegt|reageert) niet|\b(?:upadl|przewrocil)\w*\b.{0,14}\bnie rusza|\bse ha caido\b.{0,12}\bno (?:se mueve|responde)"#,
        #"\bschwarz vor (?:den )?augen|\bherz (?:rast|stolpert)|\bherzrasen"#,
        #"\bblut(?:e|et|en)\b.{0,15}\b(?:stark|sehr|heftig|viel|wie verrue?ckt|nicht mehr auf)|\b(?:verlier\w*|verloren) (?:sehr )?viel blut|verblut\w*|blutung(?:en)? .{0,15}(?:stark|nicht stoppen)|\bpulsader"#,
        #"\b(?:jemand|einbrecher|einer|fremde\w?|mann|maenner|manner|leute)\b.{0,20}\bbrechen? ?\b.{0,30}\bein\b|\b(?:jemand|einbrecher|einer|fremder?|mann)\b.{0,20}\bbricht\b.{0,30}\bein\b|\bbricht\b.{0,20}\b(?:jemand|einer|bei (?:mir|uns|meine\w*))\b.{0,20}\bein\b|\bjemand\b.{0,20}\bin (?:meine[rm]?|unsere[rm]?|der|die) (?:wohnung|haus|keller|garten eingedrungen)|\bes brennt\b.{0,20}\b(?:in der|im|bei)\b|\bbrennt es\b.{0,20}\b(?:in der|im|bei)\b|\bversucht\b.{0,30}\b(?:einzubrechen|aufzubrechen|einzudringen)|werde (?:gerade )?(?:ue?berfallen|bedroht|geschlagen)"#,
        #"\b(?:gestue?rzt|hingefallen|treppe (?:hinunter|runter|herunter)?gefallen|ausgerutscht)\b.{0,60}\b(?:hue?fte|kopf|blut\w*|gebrochen|schmerz\w*|weh|allein\w*|boden|liege|liegt)|\b(?:liege|liegt)\b.{0,20}\b(?:boden|hilflos)\b|\bkomm\w*\b.{0,15}\b(?:nicht (?:mehr )?(?:hoch|auf die beine|vom boden))|\bnotfall\b(?!nummer|kontakt)|(?:zunge|hals)\b.{0,20}\b(?:schwillt|geschwollen)|allergischer schock"#,
        #"\b(?:husband|wife|mum|mom|mother|father|dad|son|daughter|brother|sister|neighbou?r|friend|partner|grandson|granddaughter|he|she|someone|baby|child|man|woman)\b.{0,40}\b(?:collapsed|fainted|lifeless|having (?:a )?(?:seizure|fit)|turning blue|not moving|blacked out|is dying)|\bi(?:'ve| have)? (?:just )?collapsed|\bno pulse"#,
        #"\b(?:chest|heart|left arm)\b.{0,12}\b(?:hurts?|hurting|aches?\b(?! (?:for|to|over|when i think))|is tight|feels tight|pains?|stopped)|\bpains?\b.{0,15}\b(?:chest|heart|left arm)|\b(?:gasping|fighting) for (?:air|breath)|short of breath|\bstruggl\w+ to breathe|\bparaly[sz]ed|\b(?:arm|leg|face|side)\b.{0,20}\b(?:numb|droop\w*|can't move)|\bslurr\w+|speech is slurred"#,
        #"\b(?:losing|lost) (?:a lot of|so much|too much) blood|\bbleed\w*\b.{0,20}\b(?:heavily|badly|a lot|to death|stop)|\b(?:breaking|broken|trying to (?:break|get)) in(?:to)?\b.{0,20}\b(?:my|our|now|right now)|\bintruder|\b(?:lying|stuck) on the floor|\bcan(?:'t|not) get (?:back )?up\b|\bfell (?:down|over)\b.{0,40}\b(?:hip|head|blood|bleeding|broken|hurts?)|\bthis is an emergency|\banaphyla\w*"#,
        #"\b(?:mari|femme|mere|pere|maman|papa|fils|fille|frere|soeur|voisin\w*|ami\w?|il|elle|quelqu'un|bebe|enfant)\b.{0,40}\b(?:s'est effondre\w*|s'est evanoui\w*|evanoui\w*|ne bouge plus|convulse\w*|fait un malaise)|(?:poitrine|coeur)\b.{0,15}\b(?:fait mal|me serre|serre)|\bmal (?:au|a la) (?:coeur gauche|poitrine|bras gauche)|\bdouleurs? (?:au|dans le) (?:coeur|bras gauche)|\bj'etouffe|\bparalyse\w*|\bsaign\w+ (?:beaucoup|enormement|tres)|\bperd (?:beaucoup )?(?:de|du) sang|\bquelqu'un\b.{0,25}\b(?:entre|force|cambriole)\b.{0,20}(?:chez moi|porte)|\bbouche (?:tordue|de travers)|\b(?:je suis|il est|elle est) (?:par terre|au sol)"#,
        #"\b(?:marido|mujer|madre|padre|mama|papa|hij[oa]|herman[oa]|vecin[oa]|amig[oa]|alguien|bebe|nin[oa]|se)\b.{0,40}\b(?:se ha desmayado|desmay\w+|se ha desplomado|desplom\w+|no se mueve|convulsion\w*)|\b(?:me|le) duele (?:mucho )?(?:el|mucho el) (?:pecho|corazon|brazo izquierdo)|\bdolor (?:fuerte )?(?:en|de) (?:el )?(?:corazon|pecho|brazo izquierdo)|\bme ahogo|\bparalizad\w+|\bsangr(?:o|a|ando)\b.{0,10}\b(?:mucho|bastante)|\bpierde mucha sangre|\b(?:estan|esta) (?:entrando|forzando)\b.{0,20}\b(?:casa|puerta)|\bestoy en el suelo|\bboca torcida"#,
        #"\b(?:marito|moglie|madre|padre|mamma|papa|figli[oa]|fratello|sorella|vicin[oa]|amic[oa]|qualcuno|bambin[oa]|e)\b.{0,40}\b(?:svenut\w|crollat\w|collassat\w|accasciat\w|non si muove|convulsion\w)|\b(?:mi|gli|le) fa(?:nno)? male (?:il|al) (?:petto|cuore|braccio sinistro)|\bdolor\w (?:forte )?al (?:cuore|braccio sinistro)|\bsto soffocando|\bparalizzat\w|\bsanguin\w+ (?:molto|tanto|forte)|\bperde (?:molto|tanto) sangue|\b(?:stanno|sta) (?:entrando|forzando)\b.{0,20}\b(?:casa|porta)|\bsono (?:a|per) terra|\bbocca storta"#,
        #"\b(?:marido|mulher|mae|pai|filh[oa]|irma\w?|vizinh[oa]|amig[oa]|alguem|bebe|crianca)\b.{0,40}\b(?:desmai\w+|desabou|colapsou|caiu inanimad\w|nao se mexe|convuls\w+)|\b(?:doi-me|me doi|doi) (?:muito )?(?:o|muito o) (?:peito|coracao|braco esquerdo)|\bdor(?:es)? (?:forte )?no (?:coracao|braco esquerdo)|\bparalisad\w|\b(?:a sangrar|sangra|sangro|sangrando)\b.{0,8}\bmuito|\bperde muito sangue|\b(?:estao|esta) (?:a entrar|a arrombar|arrombando)\b.{0,20}\b(?:casa|porta)|\bestou no chao|\bboca torta|\bnao consigo respirar"#,
        #"\b(?:man|vrouw|moeder|vader|mama|papa|zoon|dochter|broer|zus|buur\w*|vriend\w*|iemand|baby|kind|hij|ze|zij)\b.{0,40}\b(?:in elkaar gezakt|ingestort|flauw ?gevallen|omgevallen|beweegt niet|stuiptrek\w*|weggevallen)|\bpijn (?:in|aan|bij) (?:mijn |zijn |haar |de |het )?(?:borst\w*|hart|linkerarm)|\b(?:borst|hart) doet\b.{0,12}\bpijn|\bik stik\b|\bkrijg\w* geen (?:lucht|adem)|\bverlamd|\bbloed(?:t|en)?\b.{0,10}\b(?:hard|veel|erg|hevig)|\bverliest veel bloed|\bbreekt\b.{0,25}\bin\b|\big op de grond|\blig op de grond|\bscheve mond"#,
        #"\b(?:maz|zona|mama|tata|matka|ojciec|syn|corka|brat|siostra|sasiad\w*|ktos|dziecko|ona|on)\b.{0,40}\b(?:zaslabl\w*|zemdlal\w*|przewrocil\w* sie i|nie rusza sie|drgawk\w*|upadl\w* i nie)|\bboli (?:mnie |go |ja )?(?:mocno )?(?:serce|w klatce|klatka|lewa reka)|\bbol (?:serca|lewej reki)|\bdusze sie|\bsparalizowan\w*|\b(?:krwawie|krwawi)\b.{0,10}\b(?:mocno|bardzo)|\btraci duzo krwi|\bwlamuj\w+ sie|\bleze na (?:podlodze|ziemi)|\bopadl\w* kacik ust|\bnie moge oddychac"#
    ])

    /// „Reagiert nicht mehr“ gilt nur für Menschen, nicht für Fernseher und Telefon.
    private static let unresponsive = AlertWords([
        #"(?:reagiert|antwortet) nicht mehr|reagiert nicht|(?:wacht|wach) nicht (?:mehr )?auf|unresponsive|won't wake up|not (?:responding|waking up)|ne (?:se )?(?:reveille|reagit|repond) (?:pas|plus)|no (?:se )?(?:despierta|reacciona|responde)|non (?:si sveglia|reagisce|risponde)|nao (?:acorda|reage|responde)|reageert niet|wordt niet wakker|nie (?:reaguje|budzi sie|odpowiada)"#
    ])
    private static let devices = AlertWords([
        #"fernseh|\btv\b|handy|telefon|phone|computer|rechner|laptop|tablets?\b|ipad|\bpc\b|radio|drucker|printer|router|w-?lan|wi-?fi|internet|\bapp\b|bildschirm|screen|taste|knopf|button|remote|bedienung|herd|maschine|machine|heizung|heating|auto\b|\bcar\b|televis|telecommande|ordinateur|imprimante|mando|ordenador|computador|telecomando|stampante|lavatrice|comando|telemovel|afstandsbediening|scherm|telewizor|pilot|komputer|drukark|pralk|zmywark"#
    ])

    static func matches(_ text: String) -> Bool {
        words.match(text) || ((sentences.match(text, without: sayings) || unresponsive.match(text)) && !devices.match(text))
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

    /// `without`: Wendungen, die vorher aus dem Text genommen werden.
    func match(_ text: String, without sayings: [String] = []) -> Bool {
        var plain = PlainText.oneLine(PlainText.plain(text))
        for saying in sayings { plain = plain.replacingOccurrences(of: saying, with: " ", options: .regularExpression) }
        guard !plain.isEmpty else { return false }
        if hits(plain) { return true }
        let corrected = Typos.corrected(plain)
        return corrected != plain && hits(corrected)
    }

    private func hits(_ plain: String) -> Bool {
        let range = NSRange(plain.startIndex..., in: plain)
        return patterns.contains { $0.firstMatch(in: plain, range: range) != nil }
    }
}

/// Ein Tippfehler darf den Notruf nicht verhindern: Weicht ein Wort um einen Buchstaben von einem wichtigen Wort ab
/// (fehlt, zu viel, falsch, vertauscht), zählt es als dieses Wort. Nur lange Wörter mit gleichem Anfangsbuchstaben.
enum Typos {
    private static let short = ["mer": "mehr", "nich": "nicht", "nciht": "nicht", "nihct": "nicht", "lebn": "leben", "atemt": "atmet", "amtet": "atmet", "attmet": "atmet", "atmed": "atmet", "wil": "will"]
    private static let known: [[Character]] = """
        zusammengebrochen zusammengesackt umgekippt umgefallen bewusstlos ohnmaechtig ohnmachtig schlaganfall herzinfarkt herzschmerzen brustschmerzen schmerzen
        gestuerzt gesturzt hingefallen gelaehmt gelahmt erstickt ersticke einbrecher krankenwagen notarzt vergiftet tabletten umbringen selbstmord sterben aufwachen
        weiterleben lebensmuede lebensmude ansprechbar blutet reagiert
        unconscious collapsed breathing breathe bleeding ambulance suicide myself stroke paralysed paralyzed anymore choking burglar
        poitrine respire inconscient inconsciente effondre evanoui mourir suicider vivre
        respirar respira inconsciente desmayado pecho corazon suicidarme sangrando
        respirare petto svenuto svenuta incosciente morire uccidermi
        desmaiou peito morrer matar-me inanimado
        bewusteloos ademt gevallen hartaanval beroerte zelfmoord flauwgevallen
        nieprzytomny nieprzytomna oddycha samobojstwo umrzec zemdlal zemdlala
        """.split(whereSeparator: \.isWhitespace).map(Array.init)

    static func corrected(_ plain: String) -> String {
        plain.split(separator: " ").map { word in
            let core = word.prefix { $0.isLetter || $0 == "-" }
            guard !core.isEmpty else { return String(word) }
            let rest = word.dropFirst(core.count)
            if let fixed = short[String(core)] { return fixed + rest }
            let letters = Array(core)
            guard letters.count >= 5, let match = known.first(where: { $0.count >= 6 && $0[0] == letters[0] && isNear(letters, $0) }) else { return String(word) }
            return String(match) + rest
        }.joined(separator: " ")
    }

    /// Höchstens ein Buchstabe Unterschied oder zwei Nachbarn vertauscht.
    static func isNear(_ a: [Character], _ b: [Character]) -> Bool {
        guard abs(a.count - b.count) <= 1, a != b else { return a == b }
        var start = 0
        while start < min(a.count, b.count), a[start] == b[start] { start += 1 }
        var end = 0
        while end < min(a.count, b.count) - start, a[a.count - 1 - end] == b[b.count - 1 - end] { end += 1 }
        let left = a.count - start - end
        let right = b.count - start - end
        if left <= 1, right <= 1 { return true }
        return left == 2 && right == 2 && a[start] == b[start + 1] && a[start + 1] == b[start]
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

/// Diese App fragt immer neu (`reusesAnswers` aus). Frühere Fassungen haben Antworten bis zu 14 Tage zwischengespeichert;
/// wer Zettel löscht, löscht auch solche Reste.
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
