import Foundation

/// Kündigung durch Arbeitgeber oder Vermieter: Die Frist dafür steht oft nicht im Brief, sondern im Gesetz.
/// Arbeit. DE: 3 Wochen ab Zugang (§ 4 KSchG). AT: Anfechtung meist in ein bis zwei Wochen (§ 105 ArbVG).
/// CH: Einsprache bis zum Ende der Kündigungsfrist, Klage in 180 Tagen danach (Art. 336b OR).
/// Wohnung. DE: Widerspruch meist bis zwei Monate vor dem Ende (§ 574b BGB). AT: Einwendungen in vier Wochen gegen die
/// gerichtliche Aufkündigung (§ 33 MRG). CH: Anfechtung in 30 Tagen (Art. 273 OR).
/// Bewusst kein gerechnetes Datum: Ob und ab wann die Frist läuft, hängt vom Einzelfall ab.
enum Termination {
    /// `open`: Ob Arbeit oder Wohnung, weiß die App nicht.
    enum Kind: Equatable { case job, home, open }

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
        #"\bwypowiedz\p{L}+|\bwypowiada\p{L}*|\bzwolnieni\p{L}+|\bzwalniam\p{L}*"#,
        // Umschrieben: „trennt sich von dir“, „ontslaat je“, „zwalnia cię“.
        #"\btrenn\p{L}*\b.{0,40}\bvon (?:dir|ihnen)\b|\bvon (?:dir|ihnen)\b.{0,20}\btrennen\b|\bentl(?:ässt|assen|asse) (?:dich|sie)\b|\bpart(?:ing)? ways with you\b"#,
        #"\b(?:you|your)\b.{0,50}\b(?:redundant|laid off)\b|\b(?:laying|letting) you (?:off|go)\b|\bsépar\p{L}+ de vous\b|\bprescind\p{L}+ de (?:sus servicios|usted|ti)\b"#,
        #"\bdispens\p{L}+ os seus serviços|\bontslaat\b|\bafscheid van (?:je|jou|u)\b|\bzw(?:alnia|olnił\p{L}*) (?:cię|pana|panią)\b"#,
        #"\b(?:musst|müssen|sollst|sollen|must|have to)\b.{0,60}\b(?:ausziehen|move out)\b"#)
    /// Gekündigt wird etwas anderes: Tarifvertrag, Hausmeister, Kantine. Nur ohne Anrede des Lesers und ohne Arbeits- oder Mietvertrag.
    private static let otherThing = Pattern(
        #"tarifvertrag|betriebsvereinbarung|rahmenvertrag|hausmeister\p{L}*|hausverwalter|kantin\p{L}*|reinigungs\p{L}*|lieferant\p{L}*|dienstleister|aufzug\p{L}*|wartung\p{L}*|kabel\p{L}*"#,
        #"collective agreement|caretaker|janitor|canteen|supplier|cleaning|\blift\b|elevator|maintenance|convention collective|concierge|cantine|fournisseur|ascenseur|entretien|nettoyage"#,
        #"convenio colectivo|conserje|comedor|proveedor|ascensor|limpieza|mantenimiento|contratto collettivo|portiere|mensa|fornitore|ascensore|pulizi|manutenzione"#,
        #"acordo coletivo|porteiro|cantina|fornecedor|elevador|limpeza|manutenção|\bcao\b|conciërge|kantine|leverancier|schoonmaak|onderhoud|układ\p{L}* zbiorow|dozorc|stołówk|dostawc|wind\p{L} |sprzątani|konserwacj"#)
    private static let reader = Pattern(
        #"\b(?:dir|dich|du|dein\p{L}*|ihnen|ihr\p{L}*|you|your|vous|votre|vos|usted|tu|tuo|tua|lei|suo|sua|você|seu|je|jou|jouw|uw|cię|ci|pan\p{L}{0,3}|twoj\p{L}*|twój)\b"#, jobs, leases)
    /// Was mit der Arbeit zu tun hat und endet, ohne dass sie endet: Urlaub, Schicht.
    private static let breakEnds = Pattern(#"\b(?:urlaub|ferien|schicht|krankschreibung|elternzeit|holiday|vacation|shift|leave|vacances|congés|vacaciones|turno|ferie|férias|vakantie|urlop|zmiana)\b.{0,25}(?:\#(ends))"#)

    /// Kündigungen, die nicht den Leser treffen: Kabelvertrag, Kollege.
    private static let otherContract = Pattern(#"\b(?:kabel|strom|gas|internet|wartungs|versicherungs|liefer)\p{L}*(?:vertrag|anbieter|anschluss|versorg)\p{L}*|\bkolleg\p{L}*.{0,30}\b(?:gekündigt|entlassen)\b"#,
        #"\bnachbar\p{L}*.{0,60}\b(?:zieh\p{L}*|ausziehen|gekündigt)|vertrag (?:für|über) (?:den|die|das|einen|deinen|ihren) (?:stellplatz|parkplatz|garage|tiefgarage)"#)

    /// „Unser Mitarbeiter hat gekündigt“: jemand anderes geht. „Unser Mitarbeiter hat dir gekündigt“ zählt nicht.
    private static let colleague = Pattern(
        #"\b(?:unser|ein|der|die)\p{L}* (?:\p{L}+ )?(?:mitarbeiter|kolleg|angestellte|sachbearbeiter|ansprechpartner|berater)\p{L}*\b.{0,30}\b(?:hat|haben) (?:(?!dir|ihnen|dich|deine|ihre)\p{L}+ )?gekündigt\b"#,
        #"\bour (?:\p{L}+ )?(?:employee|colleague|adviser|staff member)\b.{0,20}\b(?:resigned|quit|left)\b|\bnotre (?:collabora|collègue|employé|conseill)\p{L}*.{0,20}\bdémissionné|\bnuestr[oa] (?:emplead|compañer|colaborador)\p{L}*.{0,20}\b(?:renunciado|dimitido)\b"#,
        #"\bnostr[oa] (?:collabora|collega|dipendente)\p{L}*.{0,20}\bdimess|\bnoss[oa] (?:colaborador|colega|funcionári)\p{L}*.{0,20}\bdemiti|\bonze (?:medewerker|collega)\p{L}*.{0,20}\bontslag genomen\b|\bnas(?:z|za) (?:pracowni|koleg|koleżank)\p{L}*.{0,20}\bwypowiedzenie\b"#)
    /// Weitere Verträge. Sie verhindern nur, dass das bloße Wort „Kündigung“ fragt; eine Meldung der KI fragt trotzdem.
    private static let namedDeal = Pattern(#"wartung|leasing|konto\b|darlehen|bauspar|depot|garage|stellplatz|lizenz|software|\btarif|liefer|versorg|hosting|streaming|\bkurs|\bkita\b|betreuung|pflege|reinigung|dienstleist|bahncard|\baccount\b|\bloan\b|\blicen[cs]e|\bcourse\b|\bcompte\b|abonnement|\bprêt\b|\bassurance|\bcuenta\b|suscripci|\bseguro\b|\bpréstamo|\bconto\b|abbonament|assicura|\bprestito|\bconta\b|assinatura|\brekening\b|\blening|verzekering|\bkont[ao]\b|abonament|ubezpiecz|\bkredyt|\btelefon"#)
    /// Betreff „Kündigung“, „Bestätigung der Kündigung“: sagt nicht, welcher Vertrag.
    private static let bareWord = Pattern(#"^\s*(?:(?:die|ihre|deine|bestätigung(?: der| ihrer| deiner)?) )?(?:\p{L}+)?kündigung(?:sbestätigung|sschreiben)?\s*\p{P}?\s*$"#)

    private static let ends = #"\bbeend\p{L}*|\bendet\b|\benden\b|zu ende|\baufgelöst|\bauflös|\bends?\b|\bending\b|\bended\b|\bterminat|\brupture|\brompu|\brésili|\bmet(?:s|tons|tent)? fin\b|\bmettre fin\b|\bpren(?:d|dra) fin\b|\bcess|\brisol|\brecess|\bfinisce|\bfinita\b|\brescin|\brescis|\bextin|\btermina|\bfinaliz|\bpone(?:mos|n)? fin\b|\bdenúnci|\bdenunci|\bbeëindig|\beindig|\bontbind|\bontbond|\bzeg(?:t|gen)\b|\brozwiąz|\bzakończ|\bustaj|\bwygas"#
    private static let past = Pattern(#"\bendete\b|\bended\b|\ba pris fin\b|\best terminé\b|\bterminó\b|\bterminato\b|\bterminou\b|\beindigde\b|\bgeëindigd\b|\bzakończył\p{L}*|\bseit\b.{0,40}\bbeendet\b"#)
    /// Abrechnung nach dem Ende: Kaution, Zeugnis, Guthaben.
    private static let settled = Pattern(#"kaution|zeugnis|guthaben|\bzurück\b|deposit\b|refund|dépôt de garantie|fianza|cauzion|caução|waarborg|\bborg\b|kaucj|świadectw"#)
    private static let goesOn = Pattern(
        #"läuft weiter|bleibt|besteh(?:t|en)\b.{0,40}\bfort|unbefristet|unverändert|\bcontinues?\b|\bunchanged\b|\bpermanent\b|(?<!nicht )\bverlängert"#,
        #"(?<!not )(?<!not be )(?<!not been )\b(?:extended|renewed)\b|(?<!pas )\b(?:prolongé|renouvelé|reconduit)|(?<!no )(?<!no se )(?<!no será )\b(?:prorroga|renueva|renovad)|(?<!non )(?<!non sarà )(?<!non verrà )\b(?:prorogat|rinnovat)|(?<!niet )\bverlengd|(?<!nie )(?<!nie zostanie )(?<!nie została )\bprzedłuż"#)
    private static let jobs = #"arbeitsverhältnis|arbeitsvertrag|dienstverhältnis|dienstvertrag|anstellung|beschäftigungsverhältnis|employment|\bjob\b|contrat de travail|rapports? de travail|\bemploi\b|rapporto di lavoro|contratto di lavoro|\bimpiego|contrato laboral|contrato de trabajo|relación laboral|\bempleo|contrato de trabalho|relação de trabalho|\bemprego|arbeidsovereenkomst|arbeidscontract|dienstverband|umow\p{L}+ o pracę|stosunek pracy|stosunku pracy|zatrudnieni"#
    private static let leases = #"mietverhältnis|mietvertrag|tenancy|\blease\b|rental (?:contract|agreement)|\bbail\b|contrat de location|contratto d(?:i |')affitto|locazione|contrato de alquiler|arrendamiento|arrendamento|huurovereenkomst|huurcontract|\bde huur\b|umow\p{L}+ najmu|\bnajem|\bnajmu"#
    private static let homes = #"wohnung\b|\bflat\b|apartment|\bhome\b|\bproperty\b|logement|appartement|appartamento|alloggio|vivienda|\bpiso\b|habitação|\bcasa\b|apartamento|woning|mieszkani|\blokal"#
    private static let leaves = #"\bräum(?:en|ung|e|t)?\b|geräumt|\bausziehen|auszuziehen|verlassen|herausgeben|herauszugeben|move out|vacate|\bleave\b|quitter|\bdevez partir\b|libérer|expuls|lasciare|liberare|sfratt|rilasci|desaloj|abandonar|\bdejar|desahuci|desocup|\bsair\b|deixar|despej|verlaten|ontruim|opuści|opuszcz|opróżn|eksmis|wyprowadz"#
    /// Der Brief einer Firma handelt von der Arbeit oder der Wohnung des Lesers.
    private static let jobWords = Pattern(jobs, #"\barbeits(?:platz|tag|stelle|zeit|ende)\p{L}*|\barbeit(?:geber|nehmer)\p{L}*|\b(?:deine|ihre|keine|zur) arbeit\b|\bteil (?:des|unseres) teams\b|\beinsatz bei uns\b|\bmitarbeit|\bstelle\b|\bwork(?:ing|place)?\b|\btravail|\btrabaj|\blavor|\btrabalh|\bwerk(?:dag|nemer|gever)?\b|\bprac(?:a|y|ę|ą|odaw\p{L}*)\b|roboczy|\bemploy"#,
        // Lohn, Gehalt und Dienstplan bekommt nur, wer dort arbeitet, auch wenn die KI den Absender nur „Firma“ nennt.
        #"\blohn|\bgehalt|\bdienstplan|\burlaub.{0,40}genehmigt|\bpayslip|\bsalary|\bwages\b|\bsalaires?\b|bulletin de paie|\bnómina|\bsueldo|busta paga|\bstipendio|\bsalário|recibo de vencimento|\bsalaris|loonstrook|\bwynagrodz"#)
    private static let leaseWords = Pattern(leases, homes, #"\bmiet(?:e|er|erin|räume|wohnung)\b|\bausziehen\b|auszuziehen|\bmove out\b|\bwyprowadz"#)
    /// Verträge, die weder Arbeit noch Wohnung sind.
    private static let otherDeal = Pattern(#"handy|mobilfunk|telefon|strom|\bgas|internet|kabel|fitness|\babo|zeitung|zeitschrift|versicherung|mitglied|kredit|\bmobile|\bphone|subscription|\bgym\b|membership|insurance|\btéléph|\bmóvil|gimnasio|cellulare|palestra|telemóvel|ginásio|telefoon|sportschool|siłowni"#)
    private static let cancels = Pattern(ends, #"kündig|cancel|terminat|résili|\bcancela|\bdisdett|\bopzeg|\bopgezegd|wypowiedz"#)
    private static let jobEnds = pair(ends, jobs), leaseEnds = pair(ends, leases), homeLeft = pair(leaves, homes)
    /// Nur ein Nebenraum oder nur für kurze Zeit.
    private static let sideRoom = Pattern(
        #"keller|treppenhaus|hausflur|balkon|dachboden|garage|\bhof\b|garten|\bgate\b|cellar|basement|stair|balcony|balc[óã]|\bcave\b|escalier|sótano|escalera|trastero|cantina\b|\bscale\b|varanda|escadas|kelder|trappenhuis|piwnic|klatk"#)
    private static let wholeHome = Pattern(#"wohnung (?:und|samt|mit|nebst|sowie)\b|und (?:die |ihre |deine )?wohnung"#)
    private static let shortTime = Pattern(#"für (?:einen|den|wenige|\d+) (?:tag|stunde)|vorübergehend|evakuier|kampfmittel|bombe|for (?:one|a|the) day|temporar|temporair|temporane|tijdelijk|tymczasow"#)

    /// Beide Wörter im selben Satz, nicht weiter als eine Zeile auseinander.
    private static func pair(_ a: String, _ b: String) -> Pattern { Pattern("(?:\(a)).{0,70}(?:\(b))|(?:\(b)).{0,70}(?:\(a))") }

    /// Klingt nach einer Kündigung, sagt es aber nicht: Hier fragt die App. Arbeit.
    private static let askJob = Pattern(
        #"\bletzte\p{L}* arbeitstag|\bkeine arbeit mehr\b|\b(?:arbeitsplatz|stelle|position)\b.{0,30}(?:fällt weg|entfällt|wegfällt|gestrichen|abgebaut)|zusammenarbeit\b.{0,40}\bbeend|\bbeend\p{L}*\b.{0,40}zusammenarbeit"#,
        #"\bnicht mehr (?:kommst|kommen|komme|erschein|beschäftig|gebraucht)|\bfreigestellt\b|\bfreistell|\bläuft\b.{0,60}\baus\b|\bnicht (?:verlänger|übernomm)\p{L}*|\bausscheiden\b|\btrenn(?:en|t) (?:uns|sich)\b|\baufhebungsvertrag"#,
        #"\blast (?:working )?day\b|\bpart ways\b|\bredundan\p{L}+|\blaid off\b|\bnot (?:be |been )?(?:renewed|extended)\b|\bexpires?\b|\bno longer (?:need|require|employ)|\bséparons\b|\bdernier jour\b|\bposte\b.{0,30}\bsupprim|\bpas (?:renouvel|reconduit|prolong)"#,
        #"\búltimo día\b|\bno (?:se )?(?:será )?(?:renov|prorrog|renuev)\p{L}+|\bprescind|\bultimo giorno\b|\bnon (?:sarà |verrà )?(?:rinnov|prorog)\p{L}+|\bdispensar\b|\búltimo dia\b|\bnão (?:será |é )?renov\p{L}+"#,
        #"\blaatste (?:werk)?dag\b|\bniet (?:wordt )?(?:verlengd|verleng)\b|\bostatni\p{L}* d\p{L}+ (?:pracy|roboczy)|\bnie (?:zostanie |będzie )?przedłuż\p{L}+|\bnie zatrudni"#, #"(?:"# + ends + #").{0,60}(?:"# + jobs + #")"#,
        // Aus der Nachprüfung zu Lauf 5.
        #"\bbrauchen wir (?:dich|sie) nicht mehr\b|\b(?:dich|sie|deine|ihre)\b.{0,20}\bnicht mehr brauchen\b|\bnicht mehr zurück\b|\bohne (?:dich|sie) weiter\b|\bkein platz mehr\b|\bnicht mehr teil\b.{0,20}\bteams\b|\beinsatz bei uns\b.{0,20}\bendet\b|\bberufliche zukunft\b|\bletzter (?:tag|dienst)\b.{0,30}\b(?:bei uns|firma)\b"#,
        #"\bauf (?:deine|ihre) mitarbeit\b|\bzusammenarbeit\b.{0,40}\beingestellt|\bbrauchst du nicht mehr zur arbeit|\bno further work\b|\bwithout you\b|\bya no contamos con\b|\bnon avremo più bisogno\b|\bgeen (?:werk|baan) meer\b|\bnie będzie kontynuowan"#,
        // Aus der Messung mit frischen Sätzen.
        #"\bnicht übernehmen\b|\b(?:\p{L}*vertr[aä]g\p{L}*|arbeitsverh\p{L}+)\b.{0,60}\b(?:auf(?:zu)?lös|beenden|enden)|\bnicht mehr (?:zu|bei|für) (?:uns|unser\p{L}*)\b|\bkeine (?:aufgabe|stelle|verwendung) mehr\b|\bbefristet\b|\bverlängerung\b.{0,40}\bnicht\b"#,
        #"\bcease to exist\b|\bleave the company\b|\bplus besoin de\b|\bponer fin\b|\bnão continuar\b|\binterromp\p{L}+ il rapporto|\bstopp\p{L}+ de samenwerking|\bzatrudniać\b|\bcontract\b.{0,40}\b(?:loopt af|loopt\b.{0,40}\baf\b|eindigt)"#)
    /// Dasselbe für die Wohnung.
    private static let askHome = Pattern(
        #"\beigenbedarf|\bausziehen\b|\bauszug\b|\bzieh(?:en|t|e)?\b.{0,60}\baus\b|\bbis\b.{0,40}\braus\b|\b(?:wohnung|mieträume|schlüssel)\b.{0,60}(?:zurückgeben|zurückzugeben|abgeben|abzugeben|übergeben|rückgabe)"#,
        #"\bout of the (?:flat|apartment|house|property)\b|\b(?:flat|apartment|property|house) back\b|\b(?:return|hand (?:over|back|in)) the keys\b|\bmove out\b|\b(?:rendre|restituer|remettre) (?:les clés|le logement|l['’]appartement)|\bdevez partir\b|\bquitter les lieux\b"#,
        #"\bmarcharse\b|\b(?:entregar|devolver) (?:las llaves|la vivienda|el piso)|\b(?:restitui|riconsegna)\p{L}+ (?:l['’]appartamento|le chiavi|l['’]immobile|l['’]alloggio)|\b(?:entregar|devolver) (?:o apartamento|a casa|as chaves)"#,
        #"\buit de woning\b|\bsleutels\b.{0,30}\b(?:inleveren|teruggeven)|\boddać (?:mieszkanie|klucze|lokal)|\bzwrot\p{L}* (?:mieszkania|lokalu)|\bwyprowadz"#,
        #"\b(?:mietvertrag|mietverhältnis)\b.{0,40}\bnicht (?:verlänger|fortgesetz)|\b(?:andere|neue) wohnung suchen|\bwohnung\b.{0,40}\b(?:übergabe|selbst (?:nutzen|brauch|bewohn))|\bübergabe der wohnung\b"#,
        #"\bwohnung\b.{0,40}\b(?:anders genutzt|frei zu machen|leer\b)|\bzieh(?:t|en)\b.{0,30}\b(?:mein|unser|sohn|tochter|eigentümer)\p{L}*.{0,20}\bein\b|\bmietverhältnis\b.{0,20}\bnicht fort|\bneue bleibe\b|\bto be out by\b"#,
        #"\brécupérer le logement\b|\blibérer les lieux\b|\bappartement\b.{0,30}\bleeg\b|\bmieszkanie\b.{0,30}\bpuste\b|\bcasa\b.{0,30}\b(?:vuota|vazia)\b"#,
        #"\bandarsene\b|\brivuole\b|\bcasa de volta\b|\bverla(?:at|ten)\b|\bnot (?:be )?renewed\b|\breprend\b.{0,20}\blogement\b|\bnaprawdę opuścić"#)

    /// Vielleicht eine Kündigung: weder sicher erkannt noch ausgeschlossen, und der Nutzer hat noch nicht geantwortet.
    static func asks(_ analysis: LetterAnalysis) -> Kind? { analysis.toldTermination == nil ? unsure(analysis) : nil }

    /// Wie `asks`, auch nach der Antwort: Die Frage bleibt stehen, damit man sich umentscheiden kann.
    static func unsure(_ analysis: LetterAnalysis) -> Kind? {
        let known = side(analysis)
        if let known, certain(analysis, known) { return nil }
        if isOtherContract(analysis) { return nil }
        // Die KI liest den ganzen Brief und meldet auch Umschreibungen, die keine Wortliste kennt. Ihre Meldung führt immer zur Frage,
        // bei jedem Thema und Absender; ein „nein“ entwarnt nie.
        if isReported(analysis) { return known ?? topicKind(analysis) ?? .open }
        if let known { return sounds(analysis, known) ? known : nil }
        // Thema Arbeit oder Wohnen bei Anwalt, Bank oder Amt: Auch eine klare Kündigung wird hier nur gefragt, nicht behauptet.
        if let kind = topicKind(analysis) { return certain(analysis, kind) || sounds(analysis, kind) ? kind : nil }
        guard isOpenSender(analysis) else { return nil }
        // Firma, Praxis, Verein ohne passendes Thema: nur wenn Arbeit oder Wohnung im Text vorkommt und es nach Kündigung klingt.
        let named = ([(Kind.job, jobWords), (Kind.home, leaseWords)] as [(Kind, Pattern)]).first { kind, words in
            sentences(analysis).contains { words.hits($0) } && (certain(analysis, kind) || sounds(analysis, kind))
        }?.0
        return named ?? (saysTermination(analysis) ? .open : nil)
    }

    /// „Hiermit sprechen wir die fristlose Kündigung aus“, Betreff „Kündigung“: das Wort steht da, und kein anderer Vertrag ist genannt.
    private static func saysTermination(_ analysis: LetterAnalysis) -> Bool {
        let texts = sentences(analysis), isOther = { (text: String) in namedDeal.hits(text) || otherDeal.hits(text) }
        guard !texts.contains(where: ownOrGone.hits) else { return false }
        // „Kündigung“ im Betreff meint den Vertrag, dessen Kündigung der Text nennt. Ein Konto für den Restlohn ist kein solcher Vertrag.
        let isAnswered = texts.contains { cancels.hits($0) && isOther($0) }
        return certain(texts.filter { !isOther($0) && !(isAnswered && bareWord.hits($0)) }, .job)
    }

    /// „Wir bestätigen die Kündigung deines Handyvertrags“: ein anderer Vertrag, und nirgends geht es um Arbeit oder Wohnung.
    /// Die kurzen Fristen gelten dafür nicht, deshalb fragt die App hier nie, auch nicht bei einer Meldung der KI.
    private static func isOtherContract(_ analysis: LetterAnalysis) -> Bool {
        guard isOpenSender(analysis), topicKind(analysis) == nil else { return false }
        let texts = sentences(analysis)
        return texts.contains { otherDeal.hits($0) && cancels.hits($0) } && !texts.contains { jobWords.hits($0) || leaseWords.hits($0) }
            && texts.allSatisfy { !cancels.hits($0) || otherDeal.hits($0) || bareWord.hits($0) }
    }

    /// Klingt nach einer Kündigung, sagt es aber nicht.
    private static func sounds(_ analysis: LetterAnalysis, _ kind: Kind) -> Bool {
        let sentences = sentences(analysis)
        guard !sentences.contains(where: ownOrGone.hits) else { return false }
        let words = kind == .job ? askJob : askHome
        return sentences.contains { sentence in
            guard words.hits(sentence), !threat.hits(sentence), !goesOn.hits(sentence), kind == .home ? !shortTime.hits(sentence) : !breakEnds.hits(sentence) else { return false }
            return !isAboutOthers(sentence) && (kind == .job || !sideRoom.hits(sentence) || wholeHome.hits(sentence))
        }
    }

    private static func isAboutOthers(_ sentence: String) -> Bool { otherContract.hits(sentence) || (otherThing.hits(sentence) && !reader.hits(sentence)) }

    /// Sicher erkannt, oder der Nutzer hat bestätigt, dass ihm gekündigt wird.
    static func kind(of analysis: LetterAnalysis) -> Kind? {
        if let kind = side(analysis), certain(analysis, kind) { return kind }
        guard analysis.toldTermination == true else { return nil }
        return analysis.toldKind ?? side(analysis) ?? topicKind(analysis) ?? .open
    }

    /// Was die Seite anbietet, solange die App nicht selbst sicher ist.
    enum Offer: Equatable {
        /// Klingt danach oder die KI meldet es: die Frage mit der Erklärung, warum die App fragt.
        case question(Kind)
        /// Nichts klingt danach, aber der Absender könnte kündigen: dieselbe Frage mit Grund, kleiner und nur im Brief, nicht in der Liste.
        case notice(Kind)
        /// Sicher etwas anderes, zum Beispiel eine Lohnabrechnung: nur ein Satz zum Antippen.
        case link(Kind)

        var kind: Kind {
            switch self {
            case .question(let kind), .notice(let kind), .link(let kind): return kind
            }
        }
    }

    static func offer(_ analysis: LetterAnalysis) -> Offer? {
        if let kind = side(analysis), certain(analysis, kind) { return nil }
        if let kind = unsure(analysis) { return .question(kind) }
        if analysis.toldTermination == true { return .question(side(analysis) ?? topicKind(analysis) ?? .open) }
        // Firma, Praxis, Verein ohne ein Wort zu Arbeit oder Wohnung: gar keine Frage.
        guard let kind = side(analysis) ?? topicKind(analysis) ?? mentioned(analysis) else { return nil }
        return isHarmless(analysis, kind) ? .link(kind) : .notice(kind)
    }

    private static func mentioned(_ analysis: LetterAnalysis) -> Kind? {
        guard isOpenSender(analysis) else { return nil }
        let texts = sentences(analysis)
        return texts.contains(where: jobWords.hits) ? .job : texts.contains(where: leaseWords.hits) ? .home : nil
    }

    private static func isReported(_ analysis: LetterAnalysis) -> Bool { ["possible", "yes"].contains(analysis.terminationRaw ?? "") }

    /// Firma, „sonstige“ und alles, was die App nicht als feste Stelle kennt.
    private static func isOpenSender(_ analysis: LetterAnalysis) -> Bool { !knownSenders.contains(analysis.sender.kind) }
    private static let knownSenders: Set<String> = ScamCheck.officialKinds.union(["insurer", "bank", "debt_collector", "utility", "school", "landlord", "employer"])

    /// Arbeit oder Wohnung, wenn Absender oder Thema es sicher sagen: Hier darf die App eine Kündigung auch selbst erkennen.
    private static func side(_ analysis: LetterAnalysis) -> Kind? {
        let sender = analysis.sender.kind
        if sender == "employer" { return .job }
        if sender == "landlord" { return .home }
        return isOpenSender(analysis) || sender == "court" ? topicKind(analysis) : nil
    }

    /// Das Thema zählt bei jedem Absender, auch bei Anwalt, Inkasso oder Amt. Dort führt es aber nur zur Frage.
    private static func topicKind(_ analysis: LetterAnalysis) -> Kind? {
        analysis.help.topic == "labour" ? .job : analysis.help.topic == "tenancy" ? .home : nil
    }

    /// Fest erkannte harmlose Briefe. Geprüft wird nur, wenn nichts nach Kündigung klingt und die KI keine meldet.
    private static func isHarmless(_ analysis: LetterAnalysis, _ kind: Kind) -> Bool {
        // Ein harmloses Wort genügt nicht: „Die Abrechnung liegt bei. Es ist die letzte.“ Jeder Satz der Erklärung muss harmlos sein.
        let texts = sentences(analysis), body = texts.filter { $0 != analysis.subject.lowercased() && !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return texts.contains(where: ownOrGone.hits) || (!body.isEmpty && body.allSatisfy(harmless.hits))
    }

    private static let harmless = Pattern(
        // Lohn, Urlaub, Feiern, Bescheinigungen
        #"\b(?:lohn|gehalts|entgelt|verdienst|bezüge)\p{L}*(?:abrechnung|zettel|bescheinigung|erhöhung)\p{L}*|\bpay ?slip|\bpay (?:statement|rise|raise)|\bbulletin de (?:paie|salaire)|\bnómina\b|\bbusta paga|\brecibo de vencimento|\bloonstrook|\bsalarisstrook|\bpasek (?:płac|wypłat)"#,
        #"\burlaub\p{L}*\b.{0,40}\bgenehmigt|\bbetriebs(?:versammlung|feier|ausflug|ferien)|\b(?:sommer|weihnachts|firmen)\p{L}*(?:fest|feier)\b|\bholiday (?:request )?(?:is |has been )?approved|\b(?:christmas|summer) party|\bfête (?:de noël|d[’']été)|\bfiesta de (?:navidad|verano)|\bfesta (?:di natale|aziendale|de natal)|\bkerstfeest|\bimpreza firmowa"#,
        // Miete, Nebenkosten, Arbeiten am Haus
        #"\bmieterhöhung|\bmiete\b.{0,30}\b(?:steigt|erhöh\p{L}*)|\b(?:neben|betriebs|heiz)kosten\p{L}*|\bmodernisierung\p{L}*|\brent increase|\brent (?:will )?(?:go|goes|going) up|\bservice charges?\b|\b(?:hausse|augmentation) d[eu] loyer|\bloyer augmente|\bdécompte des? charges"#,
        #"\bsubida del alquiler|\baumento (?:del affitto|dell['’]affitto|da renda|del canone)|\bspese condominiali|\bhuurverhoging|\bservicekosten|\bpodwyżk\p{L}* czynszu|\brozliczenie (?:mediów|kosztów)"#,
        #"\b(?:handwerker|monteur|schornsteinfeger)\p{L}* (?:kommt|kommen)|\bschornsteinfeger|\bkaution\b.{0,30}\bzurück|\b(?:gehalt|lohn)\b.{0,30}\bsteigt|\bzähler(?:ablesung|wechsel|tausch|stand)\p{L}*|\bablesung\b|\btreppenhausreinigung|\bhausordnung"#,
        // Werbung, Spenden, Einladungen
        #"\bwerbung\b|\bwirbt\b|\bnewsletter\b|\brabatt|\bspende(?:n|nquittung)?\b|\beinladung zu[rm]?\b|\badvertis\p{L}+|\bdiscount\b|\bpublicité\b|\bpublicidad\b|\bpubblicità\b|\breclame\b|\breklama\b|\bdonation\b"#)

    private static func sentences(_ analysis: LetterAnalysis) -> [String] {
        let parts = [analysis.subject, analysis.inOneSentence, analysis.summary, analysis.deadline.quote] + analysis.keyPoints
        // Satz für Satz; „31. Januar“ und „z. B.“ trennen nicht.
        return parts.flatMap {
            $0.lowercased().replacingOccurrences(of: #"(?<=\p{L}{3})[.!?;:]\s+|\n"#, with: "\u{1}", options: .regularExpression).components(separatedBy: "\u{1}")
        }.map(lookalikes.removed).map(colleague.removed)
    }

    private static func certain(_ analysis: LetterAnalysis, _ kind: Kind) -> Bool { certain(sentences(analysis), kind) }
    private static func certain(_ sentences: [String], _ kind: Kind) -> Bool {
        let isOwn = sentences.contains(where: ownOrGone.hits), isSettled = sentences.contains(where: settled.hits)
        for sentence in sentences where !ownOrGone.hits(sentence) && !isAboutOthers(sentence) {
            // „Wir kündigen fristlos und klagen sonst auf Räumung“: Die Drohung steht erst hinter der Kündigung.
            if let said = sends.upToHit(sentence), !threat.hits(said), !condition.hits(sentence) { return true }
            if threat.hits(sentence) { continue }
            // Hat der Leser selbst gekündigt, ist jede weitere Nennung seine eigene Kündigung.
            if isOwn || (maybe.hits(sentence) && !defence.hits(sentence)) { continue }
            if mention.hits(sentence) { return true }
            let isOver = past.hits(sentence) && isSettled
            if (kind == .job ? jobEnds : leaseEnds).hits(sentence), !isOver, !goesOn.hits(sentence), kind == .home || !breakEnds.hits(sentence) { return true }
            if kind == .home, homeLeft.hits(sentence), !shortTime.hits(sentence), !sideRoom.hits(sentence) || wholeHome.hits(sentence) { return true }
        }
        return false
    }

    static func applies(to analysis: LetterAnalysis) -> Bool { kind(of: analysis) != nil }

    static func title(_ kind: Kind = .job) -> String {
        T(kind == .job ? "termination.title" : kind == .home ? "termination.home.title" : "termination.open.title")
    }

    static func question(_ kind: Kind) -> String {
        T(kind == .job ? "termination.ask.job" : kind == .home ? "termination.ask.home" : "termination.ask.open")
    }

    /// „Ist das eine Kündigung? Dann zählen oft nur drei Wochen.“ Der Grund, warum sich das Antworten lohnt, je Land und Art.
    /// Arbeit: DE drei Wochen (§ 4 KSchG), AT ein bis zwei Wochen (§ 105 ArbVG), CH vor dem Ende der Kündigungsfrist (Art. 336b OR).
    /// Wohnung: AT vier Wochen (§ 33 MRG), CH 30 Tage (Art. 273 OR), DE verschieden, deshalb allgemein.
    static func reason(country: String, kind: Kind) -> String {
        let reason: String
        switch (kind, country) {
        case (.job, "AT"): reason = T("termination.reason.weeks12")
        case (.job, "CH"): reason = T("termination.reason.notice")
        case (.home, "AT"): reason = T("termination.reason.weeks4")
        case (.home, "CH"): reason = T("termination.reason.days30")
        case (.home, _): reason = T("termination.reason.short")
        case (.open, "AT"), (.open, "CH"): reason = T("termination.reason.few")
        case (.job, _), (.open, _): reason = T("termination.reason.weeks3")
        }
        return T("termination.ask.title") + " " + reason
    }

    static func text(country: String, kind: Kind = .job) -> String {
        switch (kind, country) {
        case (.open, _): return T("termination.open")
        case (.job, "AT"): return T("termination.AT")
        case (.job, "CH"): return T("termination.CH")
        case (.job, _): return T("termination.DE")
        case (.home, "AT"): return T("termination.home.AT")
        case (.home, "CH"): return T("termination.home.CH")
        case (.home, _): return T("termination.home.DE")
        }
    }
}

