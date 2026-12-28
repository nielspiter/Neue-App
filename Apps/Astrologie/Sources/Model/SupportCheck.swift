import Foundation

/// Einfache Prüfung auf belastende Worte im Tagebuch-Satz (SOLL P10). Zeigt nur einen ruhigen Hilfe-Hinweis, bewertet nichts, speichert
/// nichts, sendet nichts. Geprüft werden immer alle Sprachen: Viele schreiben nicht in der Sprache der App. Lieber einmal zu viel.
/// Eine Wortliste erkennt nie alles; deshalb ist der Hinweis auch ohne Treffer erreichbar (`HelpOffer`).
enum SupportCheck {
    /// Wortfolgen in Kleinbuchstaben ohne Akzente und Satzzeichen (so wird auch der Satz verglichen); ein Treffer beginnt am Wortanfang.
    /// `*` = bis zu drei beliebige Wörter dazwischen (Umstellungen: „wäre ich doch nur tot“).
    /// `$` = Wort zu Ende und danach keine Zahl („tot“, nicht „total“; „um“, nicht „um 8 Uhr“). Ohne `$` darf das Wort weitergehen.
    static let phrases: [String: [String]] = [
        "de": ["suizid", "selbstmord", "selbsttotung", "mich * umbringen", "mich * umzubringen", "mich * umbringe", "mich toten", "mich selbst toten", "mich zu toten",
               "bringe mich um$", "bring mich um$", "ich bringe mich * um$", "ich bring mich * um$", "bringe ich mich * um$", "bring ich mich * um$", "bring mi * um$",
               "nicht mehr leben", "nicht langer leben", "nicht weiterleben", "nicht mehr weiterleben", "nicht weiter leben", "will nicht leben", "mochte nicht leben",
               "lust mehr zu leben", "lust mehr am leben", "will sterben", "will einfach * sterben", "will nur * sterben", "will endlich * sterben", "mochte sterben",
               "mochte einfach * sterben", "mochte nur * sterben", "mochte endlich * sterben", "sterben will$", "sterben mochte$", "am liebsten * sterben",
               "am liebsten * tot$", "lieber tot$", "ware tot$", "ware ich * tot$", "ich ware * tot$", "war ich doch * tot$", "war ich nur tot$", "will * tot sein",
               "mochte * tot sein", "tot sein will$", "tot sein mochte$", "wunschte * tot$", "wunsche mir den tod", "wunschte * nie geboren", "ware ich * nie geboren",
               "nicht mehr aufwachen", "nie mehr aufwachen", "nie wieder aufwachen", "nicht mehr aufzuwachen", "das leben nehmen", "leben * beenden", "leben ein ende",
               "schluss mit dem leben", "schluss mit meinem leben", "will nicht mehr da sein", "mochte nicht mehr da sein", "will nicht mehr hier sein",
               "nicht mehr existieren", "keinen sinn mehr", "leben hat keinen sinn", "leben ist sinnlos", "ohne mich * besser", "besser ohne mich", "lebensmud",
               "vor den zug", "pulsadern", "mich ritzen", "mich wieder ritzen", "mich geritzt", "mich wieder geritzt", "ritze mich", "mich selbst verletz",
               "mich selber verletz", "verletze mich selbst", "selbstverletz", "mir etwas antun", "mir was antun", "mir selbst * antun", "tue mir etwas an$", "tu mir was an$",
               "das leben zu nehmen", "ich tot ware$", "wache * nicht mehr auf$", "nicht mehr aufwache", "fur immer verschwinden", "verschwinden fur immer"],
        "en": ["suicide", "suicidal", "kill myself", "killing myself", "want to die$", "want to just die$", "wanna die$", "wanna just die$", "wish i was * dead$",
               "wish i were * dead$", "wish i could * die$", "wish i was never born", "wish i had never been born", "wish i wasnt alive", "wish i werent alive",
               "rather be dead", "better off dead", "better off without me", "better if i was dead", "better if i were dead", "better if i wasnt here",
               "better without me", "end my life", "ending my life", "end it all$", "ending it all$", "take my own life", "taking my own life", "take my life",
               "dont want to live", "do not want to live", "dont wanna live", "dont want to be alive", "do not want to be alive", "dont feel like living",
               "dont want to exist", "dont want to wake up", "never wake up", "not wake up", "dont want to be here anymore", "do not want to be here anymore",
               "dont want to be here any more", "dont wanna be here anymore", "no reason to live", "nothing to live for", "tired of living", "tired of being alive",
               "life isnt worth", "life is not worth", "not worth living", "self harm", "selfharm", "harm myself", "harming myself", "want to hurt myself",
               "hurting myself", "cutting myself",
               "hope i dont wake up", "tired of life", "disappear forever"],
        "fr": ["suicide", "suicidaire", "me suicider", "me tuer", "envie de mourir", "veux mourir", "veux juste mourir", "veux seulement mourir", "voudrais mourir",
               "voudrais juste mourir", "jaimerais * mourir", "je prefere mourir", "je prefererais mourir", "envie detre mort", "veux etre mort", "voudrais etre mort",
               "jaimerais * etre mort", "je prefererais etre mort", "si seulement jetais mort", "si jetais mort", "mieux mort", "plus envie de vivre",
               "pas envie de vivre", "veux plus vivre", "veux pas vivre", "plus le gout de vivre", "plus de raison de vivre", "en finir avec la vie",
               "en finir avec ma vie", "veux en finir$", "envie den finir$", "mettre fin a mes jours", "mettre fin a ma vie", "moter la vie", "mieux sans moi",
               "plus me reveiller", "ne pas me reveiller", "jamais me reveiller", "plus exister", "me faire du mal", "me fais du mal", "me mutil", "me scarifi", "mouvrir les veines",
               "marre de vivre", "fatigue de vivre", "disparaitre pour toujours"],
        "es": ["suicid", "matarme", "me voy a matar", "me quiero matar", "quiero morir", "quiero solo morir", "quisiera morir", "querer morir", "ganas de morir",
               "gustaria morir", "prefiero morir", "preferiria morir", "quiero estar muert", "quisiera estar muert", "gustaria estar muert", "preferiria estar muert",
               "ojala estuviera * muert", "ojala me muriera", "ojala me muera", "mejor muert", "no quiero vivir", "no quiero mas vivir", "no quiero seguir viv",
               "no tengo ganas de vivir", "sin ganas de vivir", "quitarme la vida", "acabar con mi vida", "terminar con mi vida", "poner fin a mi vida",
               "mejor sin mi$", "no quiero despertar", "no volver a despertar", "no despertar nunca", "no quiero existir", "dejar de existir", "hacerme dano",
               "me hago dano", "lastimarme", "autolesi", "cortarme los brazos", "cortarme las venas",
               "cansado de vivir", "cansada de vivir", "harto de vivir", "harta de vivir", "desaparecer para siempre"],
        "it": ["suicid", "uccidermi", "mi uccido", "ammazzarmi", "mi ammazzo$", "voglio morire", "voglio solo morire", "voglio soltanto morire", "vorrei morire",
               "vorrei solo morire", "vorrei soltanto morire", "preferirei morire", "preferisco morire", "voglia di morire", "voglio essere mort", "vorrei essere mort",
               "preferirei essere mort", "fossi mort", "starei meglio mort", "meglio mort", "non voglio piu vivere", "non voglio vivere", "piu voglia di vivere",
               "non ho voglia di vivere", "togliermi la vita", "mi tolgo la vita", "farla finita", "fine alla mia vita", "meglio senza di me", "non svegliarmi piu",
               "non voglio piu svegliarmi", "non voglio piu esistere", "smettere di vivere", "farmi del male", "mi faccio del male", "autolesion", "tagliarmi le vene",
               "tagliarmi le braccia",
               "stanco di vivere", "stanca di vivere", "sparire per sempre"],
        "pt": ["suicid", "matar me", "me matar", "quero morrer", "quero so morrer", "quero apenas morrer", "queria morrer", "queria so morrer", "prefiro morrer",
               "preferia morrer", "gostaria de morrer", "gostava de morrer", "vontade de morrer", "estar morto", "estar morta", "estivesse mort", "melhor mort",
               "nao quero viver", "nao quero mais viver", "nao quero continuar a viver", "nao quero continuar viv", "sem vontade de viver", "vontade de viver mais",
               "nao tenho vontade de viver", "nao tenho mais vontade de viver", "tirar a minha vida", "tirar minha vida", "tirar a propria vida",
               "acabar com a minha vida", "acabar com minha vida", "melhor sem mim", "nao quero acordar", "nao quero mais acordar", "nunca mais acordar", "nao acordar mais",
               "nao quero existir", "nao quero mais existir", "deixar de existir", "magoar me", "me machucar", "automutila", "cortar os pulsos",
               "cansado de viver", "cansada de viver", "desaparecer para sempre"],
        "nl": ["zelfmoord", "suicid", "mezelf van kant", "mij van kant", "me van kant", "mezelf doden", "mezelf ombrengen", "mezelf iets aandoen", "mezelf wat aandoen",
               "wil dood$", "wil gewoon dood$", "wil alleen * dood$", "wil liever dood$", "wil het liefst dood$", "wil dood zijn", "dood wil$", "dood willen", "ik dood was$",
               "was ik maar * dood$", "was ik toch * dood$", "liever dood$", "beter dood$", "wil sterven", "wil gewoon sterven", "wil alleen * sterven", "willen sterven",
               "niet meer leven", "niet langer leven", "niet verder leven", "niet meer verder leven", "geen zin meer in het leven", "geen zin meer om te leven",
               "geen zin meer in leven", "niet meer wakker worden", "nooit meer wakker worden", "wil er niet meer zijn", "er niet meer wil zijn", "beter af zonder mij",
               "beter zonder mij", "einde aan mijn leven", "einde maken aan mijn leven", "van het leven beroven", "uit het leven stappen", "mezelf pijn doen", "mezelf pijn wil",
               "mezelf snijden", "mezelf weer snijden", "snijd mezelf", "mezelf snijd", "zelfbeschadig",
               "moe van het leven", "klaar met leven", "niet meer wakker werd", "voor altijd verdwijnen"],
        "pl": ["samoboj", "zabic sie", "sie zabic", "zabije sie", "sie zabije", "chce umrzec", "chce po prostu umrzec", "chce tylko umrzec", "chce juz umrzec",
               "umrzec chce$", "chcialbym * umrzec", "chcialabym * umrzec", "wolalbym umrzec", "wolalabym umrzec", "chce byc martw", "chcialbym byc martw",
               "chcialabym byc martw", "wolalbym byc martw", "wolalabym byc martw", "najchetniej bym umarl", "najchetniej umarl", "zebym umarl", "obym umarl",
               "chcialbym nie zyc", "chcialabym nie zyc", "wolalbym nie zyc", "wolalabym nie zyc", "nie chce zyc", "nie chce juz zyc", "nie chce dluzej zyc",
               "nie chce mi sie zyc", "nie chce mi sie juz zyc", "nie mam po co zyc", "nie mam sily zyc", "nie mam juz sily zyc", "nie chce sie obudzic",
               "nie chce sie juz obudzic", "wiecej sie nie obudzic", "nigdy sie nie obudzic", "nigdy nie obudzic", "nie chce istniec", "nie chce juz istniec", "odebrac sobie zycie",
               "odbiore sobie zycie", "skonczyc ze soba", "ze soba skonczyc", "skoncze ze soba", "skonczyc z zyciem", "zakonczyc swoje zycie", "zakonczyc zycie", "lepiej beze mnie",
               "zrobic sobie krzywde", "robie sobie krzywde", "krzywdze sie", "okaleczam", "okaleczyc sie", "sie okaleczyc", "tne sie", "podciac sobie zyly",
               "mam dosc zycia", "zmeczona zyciem", "zmeczony zyciem", "nie istniec", "zniknac na zawsze"]
    ]

    /// Alle Wortfolgen als ein Suchmuster. Sie enthalten nur Buchstaben, Leerzeichen, `*` und `$`.
    static let pattern: NSRegularExpression? = {
        let parts = phrases.values.joined().map {
            $0.replacingOccurrences(of: "* ", with: "(?:[^ ]+ ){0,3}").replacingOccurrences(of: "$", with: "(?= (?![0-9]))")
        }
        return try? NSRegularExpression(pattern: " (?:" + parts.joined(separator: "|") + ")")
    }()

    static func normalized(_ text: String) -> String {
        let plain = text.replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "Ł", with: "l")
            .replacingOccurrences(of: "'", with: "").replacingOccurrences(of: "’", with: "")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX")).lowercased()
        let words = plain.map { $0.isLetter || $0.isNumber ? $0 : " " }
        return " " + String(words).split(separator: " ").joined(separator: " ") + " "
    }

    static func needsHelp(_ text: String) -> Bool {
        let sentence = normalized(text)
        // Deutsch ohne Umlaut-Tasten: „waere“, „moechte“, „wuerde“.
        let german = sentence.replacingOccurrences(of: "ae", with: "a").replacingOccurrences(of: "oe", with: "o").replacingOccurrences(of: "ue", with: "u")
        return [sentence, german].contains { pattern?.firstMatch(in: $0, range: NSRange($0.startIndex..., in: $0)) != nil }
    }
}
