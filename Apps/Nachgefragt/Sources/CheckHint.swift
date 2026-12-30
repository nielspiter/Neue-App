import Foundation

/// „Bitte nachprüfen“ auch dann, wenn die KI kein Thema meldet: Wörter zu Gesundheit, Geld, Recht und Aktuellem, je Sprache,
/// auf dem iPhone. Der Hinweis kommt nur dazu; ein Thema der KI, Notfall und Krise bleiben unverändert.
/// Ein Stern am Ende heißt „Wortanfang“, sonst muss das ganze Wort passen. Alles klein und ohne Akzente.
enum CheckHint {
    static func topic(for question: String, language: String) -> CarefulTopic? {
        guard let lists = words[language] else { return nil }
        let folded = question.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let tokens = folded.split { !$0.isLetter }.map(String.init)
        let order: [CarefulTopic] = [.health, .money, .law, .current]
        for (index, topic) in order.enumerated() {
            let keys = lists[index].split(separator: " ").map(String.init)
            if tokens.contains(where: { token in keys.contains { matches(token, $0) } }) { return topic }
        }
        return nil
    }

    private static func matches(_ token: String, _ key: String) -> Bool {
        key.hasSuffix("*") ? token.hasPrefix(String(key.dropLast())) : token == key
    }

    /// Je Sprache: Gesundheit, Geld, Recht, Aktuelles.
    private static let words: [String: [String]] = [
        "de": [
            "arzt* arztin medikament* tablette* schmerz* blutdruck blutzucker krank* impf* apotheke diagnose herz fieber",
            "rente* steuer steuern steuererklarung zins* aktie* kredit* versicherung* geldanlage erbschaftssteuer",
            "anwalt* mietvertrag kundig* testament erbe erben erbschaft klage mahnung* vollmacht",
            "aktuell* derzeit zurzeit neueste* offnungszeit* wetter fahrplan wahlergebnis* spritpreis*"
        ],
        "en": [
            "doctor* medicine* medication pills pain blood ill illness vaccin* pharmacy diagnos* heart fever",
            "pension* tax taxes interest shares stocks loan* insurance invest*",
            "lawyer* solicitor lease tenancy testament inheritance lawsuit court contract*",
            "current currently latest weather timetable election*"
        ],
        "fr": [
            "medecin* medicament* douleur* tension malad* vaccin* pharmacie diagnostic* coeur fievre",
            "retraite impot* interet* actions credit* assurance* placement* banque",
            "avocat* bail testament heritage proces tribunal contrat* resiliation",
            "actuel* actuellement meteo horaire* election*"
        ],
        "es": [
            "medico* medicamento* medicina* pastilla* dolor* presion enferm* vacuna* farmacia diagnostico* corazon fiebre",
            "pension* jubilacion impuesto* interes acciones prestamo* hipoteca seguros invertir inversion*",
            "abogado* alquiler testamento herencia demanda juicio contrato*",
            "actual actualmente actualidad horario* eleccion*"
        ],
        "it": [
            "medico medici medicina medicine farmac* pillol* dolore* pressione malatt* vaccin* diagnosi cuore febbre",
            "pensione* tasse imposta imposte interess* azioni prestito mutuo assicurazion* investi*",
            "avvocato affitto testamento eredita tribunale contratto* disdetta",
            "attual* meteo orario orari elezion*"
        ],
        "pt": [
            "medico* medicamento* remedio* comprimido* dor dores tensao doenca* vacina* farmacia diagnostico* coracao febre",
            "reforma pensao imposto* juros acoes emprestimo* seguros investi*",
            "advogado* arrendamento testamento heranca processo tribunal contrato*",
            "atual atualmente atualidade meteorologia horario* eleicoes eleicao"
        ],
        "nl": [
            "arts dokter huisarts medicijn* pil pillen pijn bloeddruk ziek* vaccin* apotheek diagnose hart koorts",
            "pensioen* belasting* rente aandelen lening* hypotheek verzekering* beleggen",
            "advocaat huurcontract testament erfenis rechtszaak rechtbank contract* opzeg*",
            "actueel actuele momenteel nieuwste weerbericht dienstregeling verkiezing*"
        ],
        "pl": [
            "lekarz* lek leki lekow tabletk* bol boli cisnienie chorob* szczepi* apteka aptece diagnoz* serce goraczka",
            "emerytur* podatek podatki podatku odsetki akcje kredyt* pozyczk* ubezpiecz* inwest*",
            "adwokat* prawnik* najem testament spadek spadku pozew sad umowa umowy wypowiedzenie",
            "aktualn* obecnie najnowsz* pogoda rozklad wybory"
        ]
    ]
}

extension HelperNote {
    /// Meldet die KI kein Thema, die Frage gehört aber zu Gesundheit, Geld, Recht oder Aktuellem: Hinweis mit passender Stelle.
    func markingCheckTopic(for question: String, language: String = AppLanguageChoice.resolvedCode) -> HelperNote {
        guard topic == .none, let found = CheckHint.topic(for: question, language: language) else { return self }
        var copy = self
        copy.carefulTopic = found.rawValue
        if copy.askWhom.isEmpty { copy.askWhom = T("careful.whom.\(found.rawValue)") }
        return copy
    }
}
