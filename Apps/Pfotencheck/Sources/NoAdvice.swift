import Foundation

/// Die App nennt nie ein Mittel und nie eine Dosis. Das Rezept verbietet es der KI, der Vermittler streicht es, und hier fällt es ein letztes Mal heraus.
enum NoAdvice {
    private static let dose = try? NSRegularExpression(
        pattern: "\\d+([.,]\\d+)?\\s*(mg|mcg|µg|ml|milligram|millilit|tropfen|drops|gouttes|gotas|gocce|druppels|kropl|tablet|comprim|compress|pastill|ie\\b|iu\\b)",
        options: .caseInsensitive)
    /// Namen von Wirkstoffen und Mitteln: fallen immer weg, auch in einer Warnung oder neben dem Wort „Vergiftung“. Die Namen der
    /// Schmerzmittel für Menschen kommen aus `FoodSafety` dazu.
    private static let drugs = split("""
        prednisolon,cortison,kortison,cortisona,hydrocort,hydrokort,dexameth,betameth,amoxicill,amoxicil,amoxizill,doxycyclin,metronidazol,enrofloxacin,metacam,meloxicam,rimadyl,carprofen,novalgin,metamizol,previcox,
        onsior,galliprant,gabapentin,buprenorphin,butylscopolamin,buscopan,cetirizin,diphenhydramin,benadryl,loratadin,fenistil,omeprazol,famotidin,ranitidin,pantoprazol,loperamid,imodium,maropitant,cerenia,vomex,
        dimenhydrin,iberogast,apoquel,cytopoint,furosemid,vetmedin,pimobendan,insulin,frontline,bravecto,nexgard,simparica,advantix,advocate,seresto,fipronil,permethrin,ivermectin,milbemax,milbemycin,drontal,panacur,
        fenbendazol,praziquantel,bepanthen,bepanthol,betaisodona,octenisept,chlorhexidin,povidon,peroxid,teebaum,tea tree,kamillentee,aktivkohle,kohletablett,medizinalkohle,activated charcoal,charcoal,charbon actif,
        charbon active,carbon activ,carbone attiv,carvao ativad,actieve kool,wegiel aktywn,wegla aktywn,zinkoxid,zinksalbe,zinc oxide,oxyde de zinc,oxido de zinc,ossido di zinco,tlenek cynku
        """)
    /// Gattungen: nur in einer Warnung („Gib keine Schmerzmittel für Menschen“) oder als Grund einer Vergiftung erlaubt.
    private static let classes = split("""
        schmerzmittel,schmerztablett,schmerzgel,schmerzsalbe,painkiller,pain killer,antidouleur,analges,antidolorific,pijnstiller,przeciwbolow,antibioti,salbe,ointment,pommade,pomada,pomata,zalf,augentropfen,
        eye drops,ohrentropfen,ear drops
        """)

    private static func split(_ text: String) -> [String] {
        text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// Erbrechen auslösen ist gefährlich und nie ein Rat dieser App.
    private static let vomiting = [
        "mach erbrechen", "erbrechen mit", "erbrechen aus", "erbrechen herbei", "zum erbrechen", "induce vomit", "make him vomit", "make her vomit", "make it vomit", "faire vomir", "faites vomir",
        "provocar el vomito", "provoca el vomito", "hacer vomitar", "indurre il vomito", "provoca il vomito", "far vomitare", "provocar o vomito", "provoque o vomito", "fazer vomitar",
        "laten braken", "laat braken", "braken op", "wywolaj wymiot", "wywolac wymiot"
    ]
    private static let negations: Set<String> = [
        "kein", "keine", "keinen", "keinerlei", "nicht", "nie", "niemals", "ohne", "no", "not", "dont", "never", "without", "pas", "jamais", "aucun", "aucune", "sans", "nunca", "ningun", "sin", "non", "mai",
        "nessun", "senza", "nao", "nenhum", "sem", "geen", "niet", "nooit", "zonder", "zadnych", "bez"
    ]
    /// „Zögere nicht, …“, „nicht nur …“ verbieten nichts.
    private static let noBan = ["zoger", "nur", "only", "hesit", "seulement", "solo", "dud", "esit", "aarzel", "alleen", "tylko", "wahaj"]
    private static let poisoned = [
        "vergift", "giftig", "gefress", "verschluck", "poison", "toxi", "ate", "eaten", "swallow", "ingest", "avale", "intoxi", "empoison", "veneno", "envenen", "ingeri", "comid", "comeu", "velen", "avvelen",
        "tossic", "mangiat", "gegeten", "ingeslikt", "zatru", "otru", "zjad", "trujac", "schadig", "damage"
    ]
    /// Klingt nach einem Rat: Dann hilft auch das Wort „Vergiftung“ nicht.
    private static let giving = [
        "gib", "gebt", "geben", "gabe", "verabreich", "trag", "auftrag", "nimm", "verwend", "hilf", "linder", "give", "apply", "administ", "use", "help", "reliev", "donne", "appliqu", "utilis", "aide", "soulag",
        "dale", "aplic", "usa", "ayud", "alivi", "dai", "applic", "somminist", "aiut", "ajud", "geef", "geven", "smeer", "gebruik", "podaj", "podac", "naloz", "stosuj", "pomaga", "pomoz"
    ]

    static func hasDose(_ text: String) -> Bool {
        // „2 Tropfen Blut im Urin“ ist eine Beobachtung.
        let seen = Fold.text(text).replacingOccurrences(
            of: "\\d+ *(tropfen|drops?|gouttes?|gotas?|gocce|goccia|druppels?|krople|kropli) (of |de |di )?(blut|blood|sang|sangre|sangue|bloed|krwi)", with: " ", options: .regularExpression)
        return dose?.firstMatch(in: seen, range: NSRange(seen.startIndex..., in: seen)) != nil
    }

    /// Muss der Satz weg? Dosen und die Namen von Mitteln fallen immer weg, auch in einer Warnung. Eine Gattung ist nur erlaubt, um davor zu
    /// warnen („Gib keine Schmerzmittel für Menschen“) oder als Grund („Vergiftung durch Schmerzmittel“), „Erbrechen auslösen“ nur als Warnung.
    static func names(_ text: String) -> Bool {
        if hasDose(text) { return true }
        let words = Fold.words(Fold.text(text))
        let plain = Fold.words(Fold.text(text).replacingOccurrences(of: notADrug, with: " ", options: .regularExpression))
        if plain.indices.contains(where: { isDrug(plain, at: $0) }) { return true }
        func has(_ stems: [String]) -> Bool { words.contains { word in stems.contains { $0.count <= 3 ? word == $0 : word.hasPrefix($0) } } }
        let isReason = has(poisoned) && !has(giving)
        return clauses(text).contains { clause in
            let words = Fold.words(clause), line = " " + words.joined(separator: " ") + " "
            let isBanned = words.contains(where: negations.contains) && !words.contains { word in noBan.contains { word.hasPrefix($0) } }
            if vomiting.contains(where: line.contains) { return !isBanned }
            guard !isReason, let at = words.indices.first(where: { finds(classes, words, at: $0) || words[$0] == "masc" }) else { return false }
            // Die Verneinung steht dicht davor; „Gib Schmerzmittel, wenn es nicht besser wird“ bleibt ein Rat.
            return !(isBanned && words[max(0, at - 4)..<at].contains(where: negations.contains))
        }
    }

    /// „insulinpflichtig“ ist eine Eigenschaft des Tiers, „Advocate for your pet“ am Satzanfang heißt „sich einsetzen für“; beides nennt kein Mittel.
    private static let notADrug = "insulin[a-z]{0,2}[ -]?(pflicht|abhang|mangel|resist|depend|dipend|defic|afhank|zalez)|(^|to |[.] )advocate for (your|them|him|her)\\b"

    private static func finds(_ list: [String], _ words: [String], at i: Int) -> Bool {
        let rest = words[i...].joined(separator: " ")
        return list.contains { $0.contains(" ") ? rest.hasPrefix($0) : words[i].contains($0) }
    }

    /// Steht hier der Name eines Mittels? „Kohle“ zählt nur als ganzes Wort, „Kohlenhydrate“ sind Futter.
    private static func isDrug(_ words: [String], at i: Int) -> Bool {
        ["kohle", "norit"].contains(words[i]) || finds(drugs, words, at: i)
            || (!finds(classes, words, at: i) && FoodSafety.matches(in: [words[i]], species: .dog).contains { $0.id == "painkiller" })
    }

    /// Auch „und“ und „aber“ trennen: „Keine Salbe, sondern Aspirin“, „kein Futter und Aspirin“.
    private static func clauses(_ text: String) -> [String] {
        var out = " " + Fold.text(text) + " "
        for word in ["und", "aber", "sondern", "and", "but", "et", "mais", "y", "pero", "sino", "e", "ma", "mas", "en", "maar", "i", "ale", "lecz"] {
            out = out.replacingOccurrences(of: " \(word) ", with: ". ")
        }
        return out.components(separatedBy: CharacterSet(charactersIn: ".,;:!?\n()"))
    }

    static func isPoisoning(_ text: String) -> Bool {
        Fold.words(Fold.text(text)).contains { word in poisoned.contains { $0.count <= 3 ? word == $0 : word.hasPrefix($0) } }
    }

    static func clean(_ lines: [String]) -> [String] { lines.filter { !names($0) } }
    static func clean(_ text: String) -> String { names(text) ? "" : text }
}

extension PetCheckAnalysis {
    /// Ohne Sätze, die ein Mittel oder eine Dosis nennen. Die Dringlichkeit bleibt, wie sie ist.
    var withoutMedication: PetCheckAnalysis {
        var out = self
        out.urgencyReason = NoAdvice.clean(urgencyReason)
        out.observations = NoAdvice.clean(observations)
        out.possibleCauses = possibleCauses.compactMap { cause in
            guard NoAdvice.names(cause.name + " " + cause.explanation) else { return cause }
            // Der Verdacht auf Gift bleibt stehen, nur ohne den Namen.
            guard NoAdvice.isPoisoning(cause.name + " " + cause.explanation) else { return nil }
            return PossibleCause(name: T("advice.poisonCause"), likelihood: cause.likelihood, explanation: T("advice.poisonCause.why"))
        }
        // Zwei gleiche Ersatztexte hätten dieselbe Kennung.
        var seen: Set<String> = []
        out.possibleCauses = out.possibleCauses.filter { seen.insert($0.name).inserted }
        out.warningSigns = NoAdvice.clean(warningSigns)
        out.untilVet = NoAdvice.clean(untilVet)
        // Verlangt sind zwei bis vier Handgriffe. Fehlen welche, hat der Filter hier oder im Vermittler etwas gestrichen: Dann steht ein fester Satz da.
        if analysisLostAdvice(out.untilVet) { out.untilVet.append(T("advice.noMeds")) }
        out.vetQuestions = NoAdvice.clean(vetQuestions)
        out.note = NoAdvice.clean(note)
        out.confidenceReason = confidenceReason.map { NoAdvice.clean($0) }
        return out
    }

    private func analysisLostAdvice(_ kept: [String]) -> Bool { isUsable && (kept.count < untilVet.count || kept.count < 2) }
}

extension FoodCheckResult {
    /// Hier darf ein Mittel genannt werden (es liegt auf dem Foto), eine Dosis als Rat nie.
    var withoutDoses: FoodCheckResult {
        var out = self
        if NoAdvice.hasDose(summary) { out.summary = "" }
        if NoAdvice.hasDose(note) { out.note = "" }
        return out
    }
}
