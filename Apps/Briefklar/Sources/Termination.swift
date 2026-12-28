import Foundation

/// Kündigung durch Arbeitgeber oder Vermieter: Die Frist dafür steht oft nicht im Brief, sondern im Gesetz.
/// Arbeit. DE: 3 Wochen ab Zugang (§ 4 KSchG). AT: Anfechtung meist in ein bis zwei Wochen (§ 105 ArbVG).
/// CH: Einsprache bis zum Ende der Kündigungsfrist, Klage in 180 Tagen danach (Art. 336b OR).
/// Wohnung. DE: Widerspruch meist bis zwei Monate vor dem Ende (§ 574b BGB). AT: Einwendungen in vier Wochen gegen die
/// gerichtliche Aufkündigung (§ 33 MRG). CH: Anfechtung in 30 Tagen (Art. 273 OR).
/// Bewusst kein gerechnetes Datum: Ob und ab wann die Frist läuft, hängt vom Einzelfall ab.
enum Termination {
    enum Kind: Equatable { case job, home }

    // MARK: Erkennen: ganze Wörter und ihr Zusammenhang, acht Sprachen

    private struct Pattern: @unchecked Sendable {
        let regex: NSRegularExpression?
        init(_ parts: String...) { regex = try? NSRegularExpression(pattern: parts.joined(separator: "|"), options: [.caseInsensitive]) }
        func hits(_ text: String) -> Bool { regex?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil }
        /// Der Text bis zum Ende des ersten Treffers.
        func upToHit(_ text: String) -> String? {
            guard let match = regex?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)), let range = Range(match.range, in: text) else { return nil }
            return String(text[..<range.upperBound])
        }
        func removed(from text: String) -> String {
            regex?.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: " ") ?? text
        }
    }

    /// Klingt wie „kündigen“, ist aber keine Kündigung: Ankündigung, Kündigungsrecht, Kündigungsfrist, Krankschreibung (pl), Abschied (es).
    private static let lookalikes = Pattern(
        #"\p{L}*ankündig\p{L}*|\p{L}*angekündigt\p{L}*|\bkündig(?:t|e|en|te|ten)\b.{0,160}?\ban(?=\s*(?:[,.:;!?]|und\b|$))"#,
        #"\p{L}*kündigungs(?:recht|frist|möglichkeit|klausel|termin)\p{L}*|\b(?:recht|möglichkeit)\s+(?:zur|auf|einer|zu einer)\s+(?:\p{L}+\s+)?kündigung"#,
        #"\bright to (?:terminate|cancel|end)\b|\bnotice period\b|\bdroit (?:de|à la) résili\p{L}*|\bderecho (?:a|de) resci\p{L}*|\bdiritto di (?:disdetta|recesso)"#,
        #"\bdireito (?:de|a) resci\p{L}*|\bopzeg(?:recht|termijn)\p{L}*|\bokres\p{L}* wypowiedzenia|\bpraw\p{L}+ (?:do )?wypowiedz\p{L}*"#,
        #"\bzwolnieni\p{L}+ lekarsk\p{L}+|\bfiesta de despedida\b"#)

    /// Der Leser hat selbst gekündigt, oder die Kündigung ist vom Tisch.
    private static let ownOrGone = Pattern(
        #"\b(?:du hast|sie haben|ihr habt)\b[^,;]{0,80}\bgekündigt\b|\b(?:deine|ihre|eure)[rn]? (?:\p{L}+ )?kündigung\b.{0,80}\b(?:erhalten|bestätig|eingegangen|angenommen|bekommen)"#,
        #"\b(?:danke|dank|bestätig\p{L}*|erhalten|eingang)\b.{0,60}\b(?:deine|ihre|eure)[rn]? (?:\p{L}+ )?kündigung\b|\b(?:ziehen|ziehe|zieht)\b.{0,60}\bkündigung\b.{0,60}\bzurück\b"#,
        #"\bkündigung(?:en)?\b.{0,60}\b(?:zurückgezogen|zurückgenommen|nicht verbunden)\b|\bkeine (?:\p{L}+ )?kündigung(?:en)?\b|\b(?:kündigen|gekündigt)\b(?: \p{L}+)? nicht\b(?! nur)|\bnicht gekündigt\b"#,
        #"\byou (?:have )?(?:gave|given|resigned|terminated|ended|cancell?ed)\b|\byour resignation\b|\byour notice (?:has been|was) received\b|\b(?:received|confirm|accept) your notice\b(?! to)|\bas you requested\b|\bnot (?:a )?(?:notice|termination|dismissal)\b"#,
        #"\bvous avez (?:résilié|démissionné|donné (?:votre )?(?:congé|préavis))|\bvotre (?:démission|lettre de résiliation)\b|\b(?:reçu|confirm\p{L}+) votre résiliation\b|\bcomme demandé\b"#,
        #"\busted ha rescindido|\bhas rescindido|\bsu renuncia\b|\blei ha (?:dato disdetta|disdett\p{L}+)|\bhai (?:dato disdetta|disdett\p{L}+)|\ble sue dimissioni"#,
        #"\b(?:o senhor|a senhora|você) (?:rescindiu|denunciou)|\b(?:u|je|jij) (?:hebt|heeft|heb)\b.{0,60}\b(?:opgezegd|ontslag genomen)|\b(?:uw|je|jouw) (?:ontslagbrief|opzegging)\b.{0,60}\b(?:ontvangen|bevestig\p{L}*)"#,
        #"\bwypowiedział\p{L}* (?:pan|pani)\b|\b(?:pan|pani) wypowiedział|\bwypowiedziałe[śm]\b|\bwypowiedziałaś\b|\b(?:twoje|pana|pani) wypowiedzenie\b.{0,60}\b(?:otrzym|potwierdz|przyję)"#)

    /// Nur angedroht, erlaubt oder unter Bedingung.
    private static let threat = Pattern(
        #"\bdroh\p{L}*|\bandernfalls\b|\bsonst\b|\bwürde\p{L}*|\bvorbehalt\p{L}*|\bbehalten (?:wir )?uns\b|\bfalls\b|\bim wiederholungsfall\b|\bmüssten\b|\brechnen\b"#,
        #"\bthreat\p{L}*|\botherwise\b|\bmay (?:be )?(?:terminat|evict|dismiss|end)|\bwould\b|\bif you (?:do|fail|don)|\bmenac\p{L}*|\bsinon\b|\bpourr\p{L}+"#,
        #"\bminacc\p{L}*|\baltrimenti\b|\bpotrebb\p{L}+|\bamenaz\p{L}*|\bde lo contrario\b|\bpodrí\p{L}+|\bameaç\p{L}*|\bcaso contrário\b|\bpoder(?:á|emos|íamos)\b"#,
        #"\bdreig\p{L}*|\bgro(?:zi|żą|źb)\p{L}*|\bw przeciwnym razie\b"#)
    /// „Wir kündigen, wenn Sie nicht zahlen“: Bedingung, auch hinter der Kündigung.
    private static let condition = Pattern(#"\bfalls\b|\bwenn (?:sie|du) nicht\b|\bif you (?:do not|don|fail)"#)
    /// Weichere Wörter: Sie zählen nur bei einer Nennung, nicht wenn der Absender selbst kündigt.
    private static let maybe = Pattern(
        #"\bkönn\p{L}*|\bkann(?:st)?\b|\bwenn\b|\bbestätig\p{L}*|\bmay\b|\bmight\b|\bcould\b|\bif\b|\bconfirm\p{L}*|\bpeu(?:t|vent|vez)\b|\bsi\b|\bconferm\p{L}*"#,
        #"\bpuò\b|\bpuede\p{L}*|\bpode\p{L}*|(?<!-)\bse\b|\bkunnen\b|\bkan\b|\bals\b|\bbevestig\p{L}*|\bmoże\p{L}*|\bjeśli\b|\bjeżeli\b|\bpotwierdz\p{L}*"#)
    /// „Du kannst dagegen klagen“ macht aus der Kündigung keine bloße Möglichkeit.
    private static let defence = Pattern(#"klag|widerspr|\bwehren\b|anfecht|unwirksam|\bchallenge|\bappeal|\bobject|contest|recours|impugn|recurr|ricors|aanvecht|bezwaar|odwoła|sprzeciw"#)

    /// Der Absender kündigt selbst.
    private static let sends = Pattern(
        #"\b(?:wir|ich|vermieter\p{L}*|arbeitgeber\p{L}*|firma|chef\p{L}*|hausverwaltung)\b.{0,60}\b(?:kündigen|kündige|kündigt)\b|\b(?:kündigen|kündige|kündigt) (?:wir|ich|dir|ihnen|sie|dich|das|den|dein|deinen|ihren|ihr)\b"#,
        #"\b(?:wird|wurde|werden|ist|hat dir|haben dir|haben ihnen|hat ihnen|haben wir)\b.{0,80}\bgekündigt\b|\bsprechen\b.{0,60}\bkündigung aus\b|\berklären\b.{0,60}\bkündigung\b"#)
    /// Kündigung als Wort, ohne dass klar ist, wer sie ausspricht.
    private static let mention = Pattern(
        #"\b(?:\p{L}+)?kündigung(?:en|sschreiben)?\b|\b(?:gekündigt|entlassen|entlassung)\b|\bterminat(?:ed|es|ing|ion)\b|\bdismiss(?:al|ed|ing)\b|\blet you go\b|\bnotice to (?:quit|leave|vacate)\b|\bevict\p{L}*"#,
        #"\blicenci(?:ement|é|ée|er|ons)\b|\brésili\p{L}+|\bdonn\p{L}+ congé\b|\bcongé pour\b|\bexpuls\p{L}+|\bdespid\p{L}+|\bdespedid[oa]s?\b|\bdespedimento\b|\bdespedimos\b|\brescin\p{L}+|\brescis\p{L}+|\bdesahuci\p{L}+"#,
        #"\blicenzia\p{L}*|\bdisdett\p{L}+|\bsfratt\p{L}+|\bontslag\p{L}*|\bontslaan\b|\bopzeg(?:ging|gen|t)?\b|\bopgezegd\b|\bzeg(?:t|gen)\b.{0,70}\bop\b"#,
        #"\bwypowiedz\p{L}+|\bwypowiada\p{L}*|\bzwolnieni\p{L}+|\bzwalniam\p{L}*"#)
    /// Kündigungen, die nicht den Leser treffen: Kabelvertrag, Kollege.
    private static let otherContract = Pattern(#"\b(?:kabel|strom|gas|internet|wartungs|versicherungs|liefer)\p{L}*(?:vertrag|anbieter|anschluss|versorg)\p{L}*|\bkolleg\p{L}*.{0,30}\b(?:gekündigt|entlassen)\b"#)

    private static let ends = #"\bbeend\p{L}*|\bendet\b|\benden\b|zu ende|\baufgelöst|\bauflös|\bends?\b|\bending\b|\bended\b|\bterminat|\brupture|\brompu|\brésili|\bmet(?:s|tons|tent)? fin\b|\bmettre fin\b|\bpren(?:d|dra) fin\b|\bcess|\brisol|\brecess|\bfinisce|\bfinita\b|\brescin|\brescis|\bextin|\btermina|\bfinaliz|\bpone(?:mos|n)? fin\b|\bdenúnci|\bdenunci|\bbeëindig|\beindig|\bontbind|\bontbond|\bzeg(?:t|gen)\b|\brozwiąz|\bzakończ|\bustaj|\bwygas"#
    private static let past = Pattern(#"\bendete\b|\bended\b|\ba pris fin\b|\best terminé\b|\bterminó\b|\bterminato\b|\bterminou\b|\beindigde\b|\bgeëindigd\b|\bzakończył\p{L}*|\bseit\b.{0,40}\bbeendet\b"#)
    /// Abrechnung nach dem Ende: Kaution, Zeugnis, Guthaben.
    private static let settled = Pattern(#"kaution|zeugnis|guthaben|\bzurück\b|deposit\b|refund|dépôt de garantie|fianza|cauzion|caução|waarborg|\bborg\b|kaucj|świadectw"#)
    private static let goesOn = Pattern(#"läuft weiter|bleibt|besteh(?:t|en)\b.{0,40}\bfort|unbefristet|unverändert|\bcontinues?\b|\bunchanged\b"#)
    private static let jobs = #"arbeitsverhältnis|arbeitsvertrag|dienstverhältnis|dienstvertrag|anstellung|beschäftigungsverhältnis|employment|\bjob\b|contrat de travail|rapports? de travail|\bemploi\b|rapporto di lavoro|contratto di lavoro|\bimpiego|contrato laboral|contrato de trabajo|relación laboral|\bempleo|contrato de trabalho|relação de trabalho|\bemprego|arbeidsovereenkomst|arbeidscontract|dienstverband|umow\p{L}+ o pracę|stosunek pracy|stosunku pracy|zatrudnieni"#
    private static let leases = #"mietverhältnis|mietvertrag|tenancy|\blease\b|rental (?:contract|agreement)|\bbail\b|contrat de location|contratto d(?:i |')affitto|locazione|contrato de alquiler|arrendamiento|arrendamento|huurovereenkomst|huurcontract|\bde huur\b|umow\p{L}+ najmu|\bnajem|\bnajmu"#
    private static let homes = #"wohnung\b|\bflat\b|apartment|\bhome\b|\bproperty\b|logement|appartement|appartamento|alloggio|vivienda|\bpiso\b|habitação|\bcasa\b|apartamento|woning|mieszkani|\blokal"#
    private static let leaves = #"\bräum(?:en|ung|e|t)?\b|geräumt|\bausziehen|auszuziehen|verlassen|herausgeben|herauszugeben|move out|vacate|\bleave\b|quitter|\bdevez partir\b|libérer|expuls|lasciare|liberare|sfratt|rilasci|desaloj|abandonar|\bdejar|desahuci|desocup|\bsair\b|deixar|despej|verlaten|ontruim|opuści|opuszcz|opróżn|eksmis|wyprowadz"#
    private static let jobEnds = pair(ends, jobs), leaseEnds = pair(ends, leases), homeLeft = pair(leaves, homes)
    /// Nur ein Nebenraum oder nur für kurze Zeit.
    private static let sideRoom = Pattern(
        #"keller|treppenhaus|hausflur|balkon|dachboden|garage|\bhof\b|garten|cellar|basement|stair|balcony|\bcave\b|escalier|sótano|escalera|trastero|cantina\b|\bscale\b|varanda|escadas|kelder|trappenhuis|piwnic|klatk"#)
    private static let wholeHome = Pattern(#"wohnung (?:und|samt|mit|nebst|sowie)\b|und (?:die |ihre |deine )?wohnung"#)
    private static let shortTime = Pattern(#"für (?:einen|den|wenige|\d+) (?:tag|stunde)|vorübergehend|evakuier|kampfmittel|bombe|for (?:one|a|the) day|temporar|temporair|temporane|tijdelijk|tymczasow"#)

    /// Beide Wörter im selben Satz, nicht weiter als eine Zeile auseinander.
    private static func pair(_ a: String, _ b: String) -> Pattern { Pattern("(?:\(a)).{0,70}(?:\(b))|(?:\(b)).{0,70}(?:\(a))") }

    static func kind(of analysis: LetterAnalysis) -> Kind? {
        let sender = analysis.sender.kind, topic = analysis.help.topic
        let kind: Kind
        if sender == "employer" || (topic == "labour" && ["other", "court"].contains(sender)) {
            kind = .job
        } else if sender == "landlord" || (topic == "tenancy" && ["other", "court"].contains(sender)) {
            kind = .home
        } else {
            return nil
        }
        let parts = [analysis.subject, analysis.inOneSentence, analysis.summary, analysis.deadline.quote] + analysis.keyPoints
        // Satz für Satz; „31. Januar“ und „z. B.“ trennen nicht.
        let sentences = parts.flatMap {
            $0.lowercased().replacingOccurrences(of: #"(?<=\p{L}{3})[.!?;:]\s+|\n"#, with: "\u{1}", options: .regularExpression).components(separatedBy: "\u{1}")
        }.map(lookalikes.removed)
        let isOwn = sentences.contains(where: ownOrGone.hits), isSettled = sentences.contains(where: settled.hits)
        for sentence in sentences where !ownOrGone.hits(sentence) && !otherContract.hits(sentence) {
            // „Wir kündigen fristlos und klagen sonst auf Räumung“: Die Drohung steht erst hinter der Kündigung.
            if let said = sends.upToHit(sentence), !threat.hits(said), !condition.hits(sentence) { return kind }
            if threat.hits(sentence) { continue }
            // Hat der Leser selbst gekündigt, ist jede weitere Nennung seine eigene Kündigung.
            if isOwn || (maybe.hits(sentence) && !defence.hits(sentence)) { continue }
            if mention.hits(sentence) { return kind }
            let isOver = past.hits(sentence) && isSettled
            if (kind == .job ? jobEnds : leaseEnds).hits(sentence), !isOver, !goesOn.hits(sentence) { return kind }
            if kind == .home, homeLeft.hits(sentence), !shortTime.hits(sentence), !sideRoom.hits(sentence) || wholeHome.hits(sentence) { return kind }
        }
        return nil
    }

    static func applies(to analysis: LetterAnalysis) -> Bool { kind(of: analysis) != nil }

    static func title(_ kind: Kind = .job) -> String { kind == .job ? T("termination.title") : T("termination.home.title") }

    static func text(country: String, kind: Kind = .job) -> String {
        switch (kind, country) {
        case (.job, "AT"): return T("termination.AT")
        case (.job, "CH"): return T("termination.CH")
        case (.job, _): return T("termination.DE")
        case (.home, "AT"): return T("termination.home.AT")
        case (.home, "CH"): return T("termination.home.CH")
        case (.home, _): return T("termination.home.DE")
        }
    }
}

