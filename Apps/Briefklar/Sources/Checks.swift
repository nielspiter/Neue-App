import Foundation

/// Prüfungen auf dem Gerät, unabhängig von der KI.
enum IBANCheck {
    /// Feste Länge je Land (nur die Länder, deren Konten in Briefen aus DE, AT und CH üblich sind).
    private static let lengths = ["DE": 22, "AT": 20, "CH": 21, "LI": 21, "LU": 20, "NL": 18, "BE": 16, "FR": 27, "IT": 27, "ES": 24, "PL": 28]

    /// „IBAN: DE89 …“ ohne den Vorsatz, damit auch so gelesene Nummern geprüft werden.
    static func plain(_ raw: String) -> String {
        let text = raw.uppercased().filter { !$0.isWhitespace }
        return text.replacingOccurrences(of: #"^(?:IBAN(?:-?NR\.?)?|KONTO(?:NUMMER)?)[:.\-]*(?=[A-Z]{2}\d{2})"#, with: "", options: .regularExpression)
    }

    /// Prüfziffer nach ISO 13616 (Modulo 97). Leerzeichen werden ignoriert.
    static func isValid(_ raw: String) -> Bool {
        let iban = plain(raw)
        guard iban.count >= 15, iban.count <= 34, iban.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }),
              iban.prefix(2).allSatisfy(\.isLetter) else { return false }
        if let length = lengths[String(iban.prefix(2))], iban.count != length { return false }
        let rearranged = iban.dropFirst(4) + iban.prefix(4)
        var remainder = 0
        for character in rearranged {
            let digits: String
            if let value = character.wholeNumberValue {
                digits = String(value)
            } else if let ascii = character.asciiValue {
                digits = String(Int(ascii) - 55)
            } else {
                return false
            }
            for digit in digits {
                remainder = (remainder * 10 + Int(String(digit))!) % 97
            }
        }
        return remainder == 1
    }

    /// Sieht der Wert wie eine IBAN aus (zwei Buchstaben, zwei Ziffern, Rest)?
    static func looksLikeIBAN(_ raw: String) -> Bool {
        let iban = plain(raw)
        guard iban.count >= 15 else { return false }
        let chars = Array(iban)
        return chars[0].isLetter && chars[1].isLetter && chars[2].isNumber && chars[3].isNumber
    }

    static func country(_ raw: String) -> String {
        String(plain(raw).prefix(2))
    }
}

/// Fester Suchausdruck ohne Groß und Klein, einmal übersetzt: Start und Liste fragen für jeden Brief danach.
struct TextRule: @unchecked Sendable {
    private let regex: NSRegularExpression?
    init(_ pattern: String) { regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) }
    var isValid: Bool { regex != nil }
    func hits(_ text: String) -> Bool { !text.isEmpty && regex?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil }
    func removed(from text: String) -> String { replaced(in: text, by: " ") }
    func dropped(from text: String) -> String { replaced(in: text, by: "") }
    private func replaced(in text: String, by template: String) -> String {
        regex?.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: template) ?? text
    }
}

/// Warnzeichen für gefälschte Briefe: die der KI plus eigene Regeln auf dem Gerät.
enum ScamCheck {
    /// Absender, die immer auf ein Konto im eigenen Land überweisen lassen.
    static let officialKinds: Set<String> = ["tax_office", "job_center", "employment_agency", "pension",
                                             "health_insurance", "court", "police", "authority"]

    static func signs(for analysis: LetterAnalysis, country: String = Letters.country) -> [String] {
        var signs: [String] = []
        for reference in analysis.references where IBANCheck.looksLikeIBAN(reference.value) {
            if !IBANCheck.isValid(reference.value) {
                signs.append(T("scam.ibanInvalid", reference.value))
            } else if officialKinds.contains(analysis.sender.kind), IBANCheck.country(reference.value) != country {
                signs.append(T("scam.ibanForeign", IBANCheck.country(reference.value)))
            }
        }
        return signs + aiSigns(analysis) + (LinkTask.asksToSignIn(analysis) ? [T("scam.officialLogin")] : [])
            + (isPrizeDebt(analysis, country: country) ? [T("scam.prize")] : [])
    }

    static func aiSigns(_ analysis: LetterAnalysis) -> [String] {
        (analysis.scamSignsRaw ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { sign in
            // Die schwarzen Balken hat die App oder der Nutzer gezogen: Sie sind nie ein Zeichen. Nennt der Satz eine Masche, bleibt er.
            !sign.isEmpty && (!Covered.isAboutBars(sign) || theme(sign) != nil)
        }
    }

    // MARK: Verdacht

    /// „Stimmt, der Brief ist echt“ (in `LetterCase.checkedValues`).
    static let clearedKey = "scam:ok"

    /// Hinweise zum Vergleichen: eine Kontonummer mit falscher Prüfziffer ist meist nur falsch gelesen, nie ein Betrugszeichen.
    static func hints(for analysis: LetterAnalysis, country: String = Letters.country, checked: Set<String> = []) -> [String] {
        analysis.references.enumerated().filter { index, reference in
            IBANCheck.looksLikeIBAN(reference.value) && !IBANCheck.isValid(reference.value)
                && !checked.contains(ReplyTemplates.key(index, reference))
        }.map { T("scam.ibanInvalid", $0.element.value) } + foreignAccounts(analysis, country: country)
            + linkHint(analysis, country: country, checked: checked)
            + (checked.contains(clearedKey) ? [] : aiSigns(analysis).filter { isPlainSummons($0, in: analysis) })
    }

    /// Link oder Code, und sonst fällt nichts dazu auf: nur der ruhige Rat. Beim Zahlen ans Amt: Empfänger auf der selbst geöffneten Seite prüfen.
    private static func linkHint(_ analysis: LetterAnalysis, country: String, checked: Set<String>) -> [String] {
        let pays = LinkTask.paysByLink(analysis), leads = LinkTask.isOfficial(analysis) && !(pays && analysis.allDeadlines.contains { $0.kind == "pay" })
        guard pays || leads, !evidence(for: analysis, country: country, checked: checked).contains(link) else { return [] }
        return (leads ? [T("scam.officialLink")] : []) + (pays ? [T("scam.officialPay")] : [])
    }

    /// Firma oder Inkasso mit Konto im Ausland: oft in Ordnung, deshalb nur ein ruhiger Hinweis. Bei Behörden ist es ein Zeichen (`signs`).
    private static func foreignAccounts(_ analysis: LetterAnalysis, country: String) -> [String] {
        guard !officialKinds.contains(analysis.sender.kind) else { return [] }
        let codes = analysis.references.map(\.value).filter { IBANCheck.looksLikeIBAN($0) && IBANCheck.isValid($0) }.map { IBANCheck.country($0) }
        return Set(codes).filter { $0 != country }.sorted().map { T("scam.ibanAbroad", $0) }
    }

    /// Geld für ein angebliches Gewinnspiel auf ein Konto im Ausland: bekannte Masche, auch wenn die KI nichts meldet.
    private static func isPrizeDebt(_ analysis: LetterAnalysis, country: String) -> Bool {
        analysis.allDeadlines.contains { $0.kind == "pay" } && !foreignAccounts(analysis, country: country).isEmpty
            && [analysis.subject, analysis.inOneSentence].contains(where: prize.hits)
    }
    private static let prize = TextRule(#"gewinnspiel|lotterie|\blotto\b|lottery|sweepstake|prize draw|loterie|jeu[- ]concours|\bsorteo|lotería|concorso a premi|lotteria|\bsorteio|lotaria|loterij|prijsvraag|\bloteri"#)

    /// Alle echten Zeichen zum Anzeigen, ohne die Hinweise zur Prüfziffer.
    static func warnings(for analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> [String] {
        guard !checked.contains(clearedKey) else { return [] }
        let hints = Set(hints(for: analysis, country: country))
        return signs(for: analysis, country: country).filter { !hints.contains($0) && !isOfficialForm($0, in: analysis) && !isPlainSummons($0, in: analysis) }
    }

    private static let account = "account"
    private static let link = "link"
    /// Was dasselbe meint, zählt nur einmal: Zwei Sätze über das Konto sind ein Zeichen, nicht zwei.
    private static let themes: [(name: String, rule: TextRule)] = [
        ("voucher", TextRule(#"gutschein|voucher|gift ?card|cadeau|tarjetas? (?:de )?regalo|\bbuon[oi] (?:regalo|acquisto)|cart(?:ão|ões) (?:de )?(?:presente|oferta)|vale-?oferta|podarunk|krypto|crypto|cripto|bitcoin"#)),
        // Kein echter Absender fragt danach, auch nicht am Telefon.
        ("secret", TextRule(#"\bpin\b|\bpins\b|\bpin-|\btans?\b|passw[oö]rt|kennwort|password|passcode|zugangsdaten|mot de passe|code secret|contraseña|clave (?:de acceso|personal|secreta|pin)|\bparola d'ordine|palavra-passe|\bsenha\b|wachtwoord|pincode|\bhas(?:ło|ła|łem|eł)\b|kartendaten|kartennummer|kreditkarte\p{L}*|card (?:number|details|data)|credit card|carte bancaire|numéro de carte|tarjeta|carta di credito|cartão|kaartgegevens|creditcard|(?:dan\p{L}+|numer\p{L}*) kart|\bkart\p{L} (?:kredytow|płatnicz|bankow)\p{L}*|\bcvv\b|\bcvc\b"#)),
        ("callback", TextRule(#"rückruf|zurückruf|zurückzuruf|\bcall(?:ing)? back\b|\bcallback\b|\bcall (?:a|this|the) (?:mobile|premium)|premium[- ]rate|rappeler|\bdevolver la llamada|\bllamar a|richiamare|ligar de volta|terugbellen|oddzwoni"#)),
        ("summons", TextRule(#"vorladung|\bsummons\b|convocation|\bcitación|convocazione|\bintimação|convocatória|dagvaarding|\bwezwani"#)),
        // „Der Link führt nicht zur echten Seite“, auch ohne das Wort Link: zählt wie ein Link und warnt immer.
        (link, LinkTask.fakePage),
        // Vor dem Konto: „Kontodaten über einen QR-Code bestätigen“ ist die Masche, nicht eine Frage des Kontos. „links“ (Richtung) zählt nicht.
        (link, LinkTask.words),
        (link, LinkTask.shortAddress),
        // Bankkarte abgeben: Bote, Umschlag, Foto. „Kreditkarte“ steht schon oben.
        ("secret", TextRule(#"\b(?:bank|ec-?|giro|debit)-?kart|\b(?:bank|debit) card|\bkarte\b.{0,30}(?:abhol|abgeholt|\bholt\b|übergeb|übergib|zurückgeb|einschick|zerschn|umschlag)|\b(?:bote|kurier|courier|coursier|mensajero|corriere|mensageiro|koerier)\p{L}*\b.{0,40}(?:kart|\bcard|carte|tarjeta|carta|cartão|kaart)|\bcollect\p{L}*\b.{0,20}\bcard\b|(?:\bkarte|\bcard|\bcarte|tarjeta|\bcarta|cartão|kaart|\bkart)\p{L}*\b.{0,30}\b(?:bote|kurier|courier|coursier|mensajero|corriere|mensageiro|koerier)|\b(?:bild|foto)\p{L}*\b.{0,20}\bkarte\b|\b(?:sped|consegn|restitu)\p{L}+ (?:\p{L}+ )?carta\b|\bod(?:es|eś)\p{L}*\b.{0,20}\bkart|\bkart\p{L}*\b.{0,20}\bod(?:es|eś)|\b(?:send|return|hand over|mail)\b.{0,20}\bcard\b|\b(?:r?envoy|rendre|remettre)\p{L}*\b.{0,15}\bcarte\b|\b(?:devolver|enviar|entregar|mandar)\b.{0,15}\b(?:tarjeta|cartão)\b|\bkaart\b.{0,20}\b(?:op|terug)sturen\b"#)),
        // „Sieht gefälscht aus“, „droht mit Verhaftung“: Das ist nie bloß ein Hinweis.
        ("fake", TextRule(#"\bunecht|\bnicht echt\b|\bnot (?:real|genuine)\b|\bpas (?:authentique|vrai)|gefälscht|fälschung|\bfake|\bforged|contrefai|falsificad|falsificat|\bnep(?:brief)?\b|sfałszowan|\bvalse?\b|\bfals[oa]s?\b|\bfaux\b|\bfausses?\b|fałszyw"#)),
        ("arrest", TextRule(#"verhaft|festnahme|festgenommen|\bhaft(?:befehl\p{L}*)?\b|mandat d.arr[eê]t|gefängnis|\bprison\b|\bjail|\bcárcel|\bcarcere|\bcadeia|gevangenis|więzieni|\barrest|\bdetención|\bprisão|\baresz"#)),
        (account, TextRule(#"iban|konto|bankverb|\baccount|compte|cuenta|\bconto\b|\bconta\b|rekening|\bkonta\b"#)),
        ("pressure", TextRule(#"\b24\b|stunde|hours?\b|heures?\b|\bore\b|\bhoras?\b|\buur\b|godzin|zeitdruck|sofort|immediat|inmediat|immédiat|unverzüglich|droh|threat|menac|amenaz|minacci|ameaç|dreig|groź|pfänd|verhaft|arrest"#))
    ]

    /// Diese Maschen genügen allein: Kein echter Absender lässt per Gutschein oder Krypto zahlen oder fragt nach PIN, Passwort oder Kartendaten,
    /// und Daten über einen Link sind die bekannteste Falle. Rückruf zählt, wenn die KI ihn als Warnzeichen meldet.
    /// Ruhig bleiben nur zwei Sätze, die nichts weiter sagen: die bloße Vorladung und die Sperrung der Karte. Jedes unbekannte Wort warnt.
    private static let decisive: Set<String> = ["voucher", "secret", "callback", "summons", "fake", "arrest", link]
    /// Maschen, bei denen auch ein angeblicher Termin nicht als Aufforderung dasteht. Der Tag selbst bleibt genannt.
    private static let hidesAppointments: Set<String> = ["secret", "callback", "summons", "fake", "arrest"]

    /// Amt oder Krankenkasse mit Link oder QR-Code zum Formular, zum Fragebogen oder zum Hochladen: häufig echt. Dann steht nur der ruhige Rat,
    /// die Seite selbst zu öffnen. Alles andere warnt: anmelden, Daten bestätigen, Ausweis, „läuft ab“, Erstattung, Geld, falsche Seite.
    /// Den Absender hat die KI gelesen, er allein entwarnt nicht.
    private static func isOfficialForm(_ sign: String, in analysis: LetterAnalysis) -> Bool {
        guard LinkTask.openKinds.contains(analysis.sender.kind), theme(sign) == link, !analysis.allDeadlines.contains(where: { $0.kind == "pay" }) else { return false }
        let texts = [sign] + analysis.allDeadlines.flatMap { [$0.action, $0.quote] }
        guard texts.allSatisfy({ !LinkTask.isAboutMoney($0) }), (texts + LinkTask.context(analysis)).allSatisfy({ !LinkTask.isAlarming($0) }) else { return false }
        return aiSigns(analysis).allSatisfy { theme($0) == link && LinkTask.isHarmless($0, from: analysis.sender.kind) } && !analysis.references.contains { IBANCheck.looksLikeIBAN($0.value) }
    }

    /// „Der Brief ist eine Vorladung“, sonst nichts: Das ist kein Warnzeichen. Es steht nur als ruhiger Hinweis da.
    private static func isPlainSummons(_ sign: String, in analysis: LetterAnalysis) -> Bool {
        says(only: summonsWords, sign) && !analysis.allDeadlines.contains { $0.kind == "pay" } && aiSigns(analysis).allSatisfy { says(only: summonsWords, $0) }
            && LinkTask.context(analysis).allSatisfy { theme($0) != "secret" && !LinkTask.isNamed($0) && !pretends.hits($0) }
    }
    /// Europol lädt niemanden vor, und keine Polizei verlangt dabei Geld oder Bankdaten.
    private static let pretends = TextRule(#"europol|interpol|verhaft|\barrest|\baresz|gefälscht|per e-?mail|by e-?mail|zahlen\b|(?:bank|konto)daten"#)

    /// Nur die Sperrung ist genannt, und auch der Brief verlangt die Karte nicht.
    private static func isOnlyCardBlock(_ sign: String, in analysis: LetterAnalysis) -> Bool {
        says(only: cardBlockWords, sign) && cardBlock.hits(sign) && !LinkTask.context(analysis).contains { cardDemand.hits($0) }
    }
    private static let cardBlock = TextRule("sperr|block|bloc|bloqu|blok")
    private static let cardDemand = TextRule(#"(?:kart[aeęy]|\bcard|\bcarte|tarjeta|\bcarta di|cartão|kaart)\p{L}*\b.{0,40}(?:schick|send|übergeb|foto|abhol|abzuhol|nummer|daten|envoy|enviar|inviar|opstur|odesła|number|details)|(?:schick|send|übergib|übergeb|foto|envoy|enviar|inviar|opstur|odesła|number).{0,40}(?:kart[aeęy]|\bcard|\bcarte|tarjeta|\bcarta di|cartão|kaart)"#)

    /// Der Satz enthält kein Wort außerhalb der Liste. Was die App nicht kennt, gilt nie als harmlos.
    private static func says(only known: Set<String>, _ sign: String) -> Bool {
        sign.lowercased().split { !$0.isLetter }.allSatisfy { known.contains(String($0)) }
    }
    private static let summonsWords = Set("""
        der die das dies dieser dieses brief schreiben es ist eine einer handelt sich um vorladung vorladungen polizei gericht gerichts gerichtliche polizeiliche als zeuge zeugin von vom \
        this the letter it is a an summons police court witness as from le la les courrier lettre c est une convocation police de du tribunal comme témoin \
        carta es una citación policía judicial del como testigo lettera è convocazione della polizia come testimone al é uma convocatória intimação da do polícia \
        dit deze een dagvaarding van politie rechtbank to jest wezwanie list policji sądu na
        """.split { !$0.isLetter }.map(String.init))
    private static let cardBlockWords = Set("""
        der die das brief schreiben bank droht mit einer deiner ihrer deine ihre sperrung sperre gesperrt sperren wird werden zu kreditkarte bankkarte karte \
        the letter threatens to block blocking blocked your credit card will be is with le la courrier lettre menace de bloquer blocage votre carte bancaire du \
        carta amenaza con bloquear bloqueo tu su tarjeta lettera minaccia di bloccare il blocco della tua sua credito a ameaça bloquear o bloqueio do seu cartão \
        de brief dreigt met het blokkeren blokkade van je creditcard grozi zablokowaniem blokadą karty kredytowej list
        """.split { !$0.isLetter }.map(String.init))

    private static func theme(_ sign: String) -> String? {
        themes.first { $0.rule.hits(sign) }?.name
    }

    /// Unabhängige Zeichen. Eins allein kann ein Lesefehler sein.
    static func evidence(for analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> Set<String> {
        guard !checked.contains(clearedKey) else { return [] }
        var found = Set<String>()
        let ibans = analysis.references.map(\.value).filter(IBANCheck.looksLikeIBAN)
        if officialKinds.contains(analysis.sender.kind), ibans.contains(where: { IBANCheck.isValid($0) && IBANCheck.country($0) != country }) { found.insert(account) }
        let misread = ibans.contains { !IBANCheck.isValid($0) }
        if LinkTask.asksToSignIn(analysis) { found.insert(link) }
        if isPrizeDebt(analysis, country: country) { found.insert("prize") }
        for sign in aiSigns(analysis) where !isOfficialForm(sign, in: analysis) && !isPlainSummons(sign, in: analysis) {
            var theme = theme(sign)
            // Nur die Sperrung der Karte: ein Zeichen, aber keins, das allein genügt.
            if theme == "secret", isOnlyCardBlock(sign, in: analysis) { theme = "card only" }
            // Haft droht ein Gericht auch wirklich an.
            if theme == "arrest", analysis.sender.kind == "court" { theme = "pressure" }
            // Meldet die KI etwas zum Konto und ist die Nummer falsch gelesen, liegt es wohl daran.
            if theme == account, misread { continue }
            found.insert(theme ?? sign.lowercased())
            // Eine falsche Seite oder Kurz-Adresse wiegt schwerer als ein bloßer Link: Dann steht auch ein Termin nicht als Aufforderung da.
            if LinkTask.fakePage.hits(sign) || LinkTask.shortAddress.hits(sign) { found.insert("fake page") }
        }
        return found
    }

    /// Verdacht ab zwei unabhängigen Zeichen oder einer bekannten Masche (Link, QR-Code, Gutschein, Krypto, PIN, Rückruf, Vorladung mit Forderung). Er ordnet ein, verdrängt aber nie Frist, Gericht, Kündigung, Schritte oder Entwurf.
    static func isSuspicious(_ analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> Bool {
        let found = evidence(for: analysis, country: country, checked: checked)
        return found.count >= 2 || !found.isDisjoint(with: decisive)
    }

    /// Soll zu dieser Art Frist „erst prüfen“ stehen statt der Forderung? Zum Zahlen genügt dafür ein einziges Zeichen.
    /// Ein Rechtsmittel bleibt immer genannt: Es verlangt nichts, es schützt.
    static func hidesDemand(_ kind: String, in analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> Bool {
        let found = evidence(for: analysis, country: country, checked: checked)
        let count = found.count
        guard count > 0, kind != "objection" else { return false }
        let isDunning = ["bill", "reminder", "warning"].contains(analysis.letterType) || analysis.sender.kind == "debt_collector"
        return count >= 2 || kind == "pay" || (kind != "appear" && !found.isDisjoint(with: decisive)) || !found.isDisjoint(with: hidesAppointments) || (isDunning && !analysis.amounts.isEmpty && kind != "appear")
    }
}

/// Links und QR-Codes im Brief. Die App nennt sie nie als Aufgabe: Den Absender behauptet auch ein Fälscher, und beim echten Amt führt die
/// selbst geöffnete Seite zum selben Ziel.
enum LinkTask {
    /// „links“ (Richtung) zählt nicht.
    static let words = TextRule(#"\blink\b|\p{L}{4,}link\b|\bcode (?:führt|leads|mène|lleva|porta|leva|leidt)\b|\bkod prowadzi|\b(?:click|the|on|via|these) links\b|\bqr\b|qr-?code|https?:|enlace|(?<!sans |aucun )\blien\b|collegamento|\błącz|\bodnośnik"#)
    /// „Der Link führt nicht zur echten Seite“, „Die Adresse der Webseite ist gefälscht“.
    static let fakePage = TextRule(#"(?:\bnicht\b|\bkein\p{L}*|\bnot\b|n[’']t\b|\bno\b|\bpas\b|\bnon\b|\bnão\b|\bniet\b|\bgeen\b|\bnie\b).{0,40}(?:echt|offiziell|richtig|amtlich|genuine|\breal\b|official|officiel|vrai|véritable|oficial|verdader|auténtic|ufficial|autentic|legítim|verdadeir|officiële|oficjaln|prawdziw)\p{L}*.{0,30}(?:seite|website|webpage|\bsite\b|\bpage\b|domain|domäne|internetadresse|página|pagina|sito|stron|portal)"#
        + #"|(?:gefälscht|falsch|fremd|nachgemacht|\bfake|bogus|faux|fausse|\bfals[oa]|\bvalse|nagemaakt|fałszyw|obc[aeą])\p{L}*.{0,20}(?:webseite|internetseite|website|\bsite\b|domain|internetadresse|página web|sito|stron)|\bfremden? seite"#
        + #"|(?:webseite|internetseite|internetadresse|website|página web|sito|site internet|stron\p{L}*).{0,40}(?:gefälscht|falsch|nicht (?:echt|offiziell)|\bfake|not (?:real|genuine|official)|\bfals[oa]|faux|\bvals|fałszyw)"#)

    /// Aufgaben am Code, auch ohne das Wort „QR“: „Code scannen“, „Hier klicken“.
    private static let acts = TextRule(#"(?:kamera|camera|caméra|cámara|câmara)\b.{0,20}\b(?:code|código|codice)\b|\bcode\b.{0,20}scan|\bcode\b.{0,20}(?:abfotograf|fotograf|\bnutzen\b|benutz|verwenden)|scan\p{L}*\b.{0,20}\bcode|\bklick|\bclick\b|\bcliqu|\bhaz clic|\bfai clic|\bcliccar|\bclicar|\bklik|zeskanuj|scanner le code|escane|scansiona|digitaliz\p{L}* o código"#)
    /// Der Weg über Link oder Code: „über den Code“, „per QR-Code“, in acht Sprachen.
    private static let route = TextRule(#"\s*\b(?:über|per|mit|via|durch)\s+(?:(?:den|einen|dem|einem|diesen|diesem)\s+)?(?:\p{L}+(?:en|em)\s+)?(?:qr[- ]?)?(?:code|(?:\p{L}+-?)?link)\b"#
        + #"|\s*\b(?:via|per|mit|über) qr\b|\s*\b(?:via|through|using|with|by)\s+(?:(?:the|a|this)\s+)?(?:qr[- ]?)?(?:code|link)\b|\s*\b(?:avec|via|par|grâce au?)\s+(?:(?:le|un|ce)\s+)?(?:code(?: qr)?|lien)\b"#
        + #"|\s*(?:\b(?:con|por|mediante)\s+(?:(?:el|un|este)\s+)?|\ba través del?\s+(?:un\s+)?)(?:código(?: qr)?|enlace)\b|\s*\b(?:con|tramite|attraverso|via)\s+(?:(?:il|un|questo)\s+)?(?:codice(?: qr)?|link|collegamento)\b"#
        + #"|\s*\b(?:com|por|pel[oa]|através d[eoa]|via)\s+(?:(?:um|uma|o|a)\s+)?(?:código(?: qr)?|link|ligação)\b|\s*\b(?:via|met|door)\s+(?:(?:de|een|deze)\s+)?(?:qr[- ]?)?(?:code|link)\b"#
        // „über die Seite im Code“, „mit Smartphone und Code“
        + #"|\s*\b(?:über|auf|mit|via|on|with|avec|sur|con|su|com|em|met|op|na)\s+(?:\p{L}{1,5}\s+)?(?:\p{L}*(?:seite|smartphone|handy|telefon)|website|page|phone|téléphone|página|móvil|teléfono|pagina|telefono|telemóvel|telefone|telefoon|stronie)\s+(?:im|aus dem|hinter dem|vom|und|in|and|et|dans|en|y|nel|e|no|w|z)\s+(?:\p{L}{1,4}\s+)?(?:qr[- ]?)?(?:code|código|codice|kodzie|kodu)\b"#
        + #"|\s*\btelefonem i kodem\b|\s*\baparatem (?:\p{L}+ )?na kod\b"#
        // „mit der Handykamera auf den Code“
        + #"|\s*\b(?:mit|with|avec|con|com|met)\s+(?:\p{L}+['’ ]+){0,3}?\p{L}*(?:kamera|camera|caméra|cámara|câmara|appareil photo)\b(?:\s+\p{L}+){0,3}?\s+(?:auf|on|at|sur|sobre|en|sul|su|no|op)\s+(?:\p{L}{1,4}\s+)?(?:qr[- ]?)?(?:code|código|codice)\b"#
        + #"|\s*\b(?:przez|poprzez|za pomocą)\s+(?:kodu?(?: qr)?|linku?)\b|\s*\b(?:kodem(?: qr)?|linkiem)\b"#)
    static let shortAddress = TextRule(#"\bbit\.ly|tinyurl|kurz-?(?:adresse|link|url)|endet auf \.\p{L}+|\b[\p{L}\d-]{2,}\.(?:top|xyz|click|shop|icu|online|site|buzz|cyou)\b"#)
    /// „Seite aufrufen“, „www.“, eine Webadresse. „Letzte Seite ausfüllen“ zählt nicht.
    private static let pages = TextRule(#"\bwww\.|\b[\p{L}\d-]{2,}\.(?:top|xyz|click|icu|buzz|cyou)\b|\bbit\.ly|(?:web|internet)adresse|seite im brief"#
        + #"|(?:seite|website|homepage|portal)\b.{0,25}\b(?:aufruf|aufzuruf|öffn|zu öffnen|besuch|anklick|gehen)|\b(?:öffne|öffnen|besuche|besuchen)\b.{0,25}(?:seite|website|homepage|portal)\b"#
        + #"|\b(?:open|visit|go to)\b.{0,20}\b(?:web ?site|web ?page|page|site)\b|\b(?:ouvr|visit|consult|aller)\p{L}*.{0,20}\b(?:page|site)\b|\b(?:abr|visit|entr|ir a)\p{L}*.{0,20}\b(?:página|sitio|web)\b"#
        + #"|\b(?:apr|visit)\p{L}*.{0,20}\b(?:pagina|sito)\b|\b(?:abr|visit|aced)\p{L}*.{0,20}\b(?:página|site)\b|\b(?:open|bezoek|ga naar)\p{L}*.{0,20}\b(?:pagina|website|site)\b|(?:pagina|website|site) (?:openen|bezoeken)|\b(?:otw|odwied|wej)\p{L}*.{0,20}\bstron"#)
    private static let domain = #"\b(?:[\p{L}\d-]{2,}\.)+(?:de|at|ch|com|net|org|info|eu|gov|fr|es|it|pt|nl|pl|shop|online|site|app|io|biz|cc|ru|li|lu|uk|store|website|live|support)\b(?:/\S*)?"#
    /// Das Wort vor der Adresse entscheidet: „auf, unter, über, via shop.de“ führt auf eine Seite, „an, von, mit shop.de“ ist ein Name.
    /// Das Tätigkeitswort zählt nicht: Hochladen, beantragen, begleichen – die Liste würde nie vollständig.
    private static let site = #"\p{L}*(?:seite|portal|website|webpage|site|page|página|pagina|sito|stronie|stronę|internetadresse|webadresse|\bweb|sitio(?: web)?)"#
    private static let addressed = TextRule(#"\b(?:auf|unter|über|via|at|on|through|under|using|sur|par|en|por|mediante|vía|a través del?|su|sul|sulla|tramite|attraverso|em|no|na|pelo|pela|através d[eoa]|op|onder|przez|poprzez|pod)\s+(?:(?:\p{L}{1,7}\s+){0,2}"# + site + #"\s+)?[„“"«(]?"# + domain
        + #"|\b"# + site + #"[\s:]+"# + domain + #"|:\s*"# + domain + #"|^\s*(?:https?://)?"# + domain + #"\s*[:–-]\s"#)
    /// „bei“ ist bei einer Firma ein Name („bei Otto.de bestellt“), bei Amt, Polizei, Gericht, Kasse und Bank ein Weg.
    private static let addressedAtOffice = TextRule(#"\b(?:bei|chez|presso|bij|we?|u)\s+"# + domain)
    private static let host = TextRule(domain)
    /// Eine Erklärung verlangt etwas: Daten, Ausweis, Karte, Konto, Erstattung, Geld, bestätigen, registrieren.
    private static let demands = TextRule(#"daten|angaben|ausweis|identi[td]|\bid\b|karte|konto|iban|\bpin\b|\btan\b|passw|erstatt|geld|gewinn|bestätig|registrier|anmeld|zahl|überweis"#
        + #"|\bdata\b|details|\bcard|account|refund|money|confirm|register|\bpay|données|\bcarte|\bcompte|rembours|argent|inscri|enregistr|\bdatos|tarjeta|cuenta|reembols|devolución|dinero|regístr|registr|\bpag"#
        + #"|\bdati\b|\bcarta\b|\bconto\b|rimbors|denaro|soldi|conferma|\bdados|cidadão|cartão|\bconta\b|devolução|dinheiro|regist|gegevens|kaart|rekening|terugga|terugbetal|bevestig|betal"#
        + #"|\bdan(?:e|ych)\b|dowód|\bkart|\bzwrot|pieni|potwierd|płac"#)
    /// Bloße Auskunft: „Mehr dazu steht auf …“. Sie bleibt stehen, außer der Satz verlangt daneben ausdrücklich etwas.
    private static let informs = TextRule(#"veröffentlich|informier|bekannt ?gegeben|bekanntgegeben|published|publié|pubblicat|publicad|gepubliceerd|opublikowan|\b(?:steht|stehen|findest|findet|finden|gibt es|infos?|informationen|erfährst|nachlesen)\b|\bmore (?:on|information)|\b(?:you will find|available|listed|can be found)\b|\btrouv|disponib|indiqué|\bencontrar|\bestán?\b|más información|\btrov|informazioni|\b(?:è|sono) su\b|\bencontra|\bestão\b|disponíve|\b(?:staat|staan|vind|vinden|informatie)\b|\bznajd|\bjest\b|dostępn|podane"#)
    private static let insists = TextRule(#"\b(?:sollst|sollen|musst|müssen|muss|bitte|must|should|please|devez|doit|veuillez|debes?|devi|deve|moet|masz|trzeba|należy|proszę)\b|registrier|\bregister|inscri|regístr|registr|registe-|zarejestr"#)
    /// „Deine Zahlung bei Otto.de wurde abgelehnt“ berichtet nur.
    private static let reports = TextRule(#"\b(?:wurden?|worden|hast|hat|haben|ist|sind|war|avez|a été|ont été|hai|ha|è stat[oa]|hebt|heeft|is|werd|został\p{L}*|masz)\b"#)
    private static let offers = TextRule(#"\b(?:bekommst|erhältst|liegt|è (?:partit|arrivat|spedit|consegnat)[oa]|kannst|können|kann|can|may|pouvez|peut|puedes?|puoi|può|pode|podes|kunt|kan|możesz|można)\b"#)
    /// Geheimes per E-Mail schicken: nie als Aufgabe, auch wenn die Adresse sonst nur ein Name ist.
    private static let secrets = TextRule(#"\bpins?\b|\btans?\b|passw|kennwort|zugangsdat|\bcv[vc]\b|mot de passe|code secret|contraseña|palavra-passe|\bsenha\b|wachtwoord|\bhasł|kreditkarten|karten(?:nummer|daten)|card (?:number|details)|numéro de (?:la )?carte|número de (?:la )?tarjeta|numero (?:della )?carta|número do cartão|kaart(?:nummer|gegevens)|numer karty"#)
    /// Dazu die Tätigkeitswörter, die auch ohne Verhältniswort auf eine Seite führen: „shop.de aufrufen“.
    private static let payWord = #"\p{L}*(?:zahl|überweis|begleich|entricht|betal)\p{L}*|\bpay\b|\bpa(?:yer|yez|gar|gue|ga|gare)\b|\bzapła\p{L}+"#
    private static let addressTasks: [TextRule] = [
        TextRule(domain + #".{0,60}\b(?:auf(?:zu)?rufen|(?:zu )?öffnen|(?:zu )?besuchen|ein(?:zu)?geben|an(?:zu)?melden|openen|bezoeken|inloggen|aanmelden|invoeren)\b"#),
        TextRule(#"\b(?:öffnen?|öffnest|besuchen?|besuchst|openen?|bezoeken?)\b.{0,30}"# + domain + #"|\b(?:ruf|rufe|rufen)\b.{0,30}"# + domain + #".{0,30}\bauf\b|\b(?:gib|gebe|geben)\b.{0,60}"# + domain + #".{0,60}\bein\b|\bmeld\p{L}*\b.{0,40}"# + domain + #".{0,40}\ban\b|\b(?:geh|gehe|gehen)\b.{0,20}\b(?:auf|zu)\s+"# + domain + #"|\b(?:auf|zu)\s+"# + domain + #".{0,20}\bgehen\b"#),
        TextRule(#"\b(?:open|visit|go to|enter|log ?in(?: \p{L}+)?|sign in(?: \p{L}+)?|ouvr(?:ir|ez)|visite[rz]|consulte[rz]|alle[rz] sur|connecte[rz](?:-vous)?|saisi(?:r|ssez)|abr(?:ir|e|a)|visitar?|entrar?|introduc\p{L}+|introduz\p{L}+|iniciar se(?:sión|ssão)|ir a|apr(?:ire|i)|visitare|acced\p{L}+|inseri\p{L}+|andare su|aceder?|ga naar|otw\p{L}+|odwied\p{L}+|zalog\p{L}+|wpis\p{L}+|wejść|wejdź)\b.{0,30}"# + domain),
        TextRule(#"\b(?:unter|auf|at|on|via|sur|en|su|em|op|na)\s+"# + domain + #".{0,60}(?:"# + payWord + #")|(?:"# + payWord + #").{0,60}\b(?:unter|auf|at|on|via|sur|en|su|em|op|na)\s+"# + domain)
    ]
    /// Eine E-Mail-Adresse ist kein Link. Verdächtige Endungen bleiben stehen und zählen.
    private static let mail = TextRule(#"[\p{L}\d._%+-]+@(?:[\p{L}\d-]+\.)+(?!(?:top|xyz|click|icu|buzz|cyou)\b)\p{L}{2,}\b"#)
    /// Reines Zahlen. Sobald Daten verlangt sind, wird nichts gekürzt.
    private static let pays = TextRule(#"zahl(?!ungsdaten)|überweis|\bpay|\bpag(?:a|o|u)|betal|płac|\bpai[ea]|\bversement"#)
    private static let wantsData = TextRule(#"daten|angaben|bankverb|konto|iban|eingeb|\bpin\b|kart[aeę]|\bcard|\bdata\b|details|données|\bdatos|\bdati\b|\bdados|gegevens|\bdan(?:e|ych)\b"#)

    /// Amt, Krankenkasse, Versicherung und Versorger: Deren Seite findet man selbst.
    static let openKinds = ScamCheck.officialKinds.union(["insurer", "utility"])
    /// Bezahlen per Code ist üblich (GiroCode, QR-Rechnung).
    private static let money = TextRule(#"iban|konto|bank|account|compte|cuenta|\bconto\b|\bconta\b|rekening|zahl|pay|payer|pagar|pagare|betal|płac|geld|money|karte|card|überweis"#)
    /// Klingt nach Geld, ist aber keins: „Kontoauszüge schicken“, „Foto für die Gesundheitskarte“.
    private static let notMoney = TextRule(#"kontoausz\p{L}*|bank statements?|relevés? (?:de compte|bancaires?)|extractos? (?:bancarios?|de cuenta)|estratt[oi] conto|extratos? (?:bancários?|da conta)|(?:rekening|bank)afschrift\p{L}*|wyciąg\p{L}* (?:z konta|bankow\p{L}*)|(?:gesundheits|versicherten|versicherungs|aufenthalts)karte|\banzahl\b|steuerzahler\p{L}*|(?:wohn|kinder|eltern|kranken|arbeitslosen|pflege|bürger)geld\p{L}*"#)
    /// Nur das bleibt ruhig: Formular, Fragebogen, Unterlagen hochladen.
    private static let harmless = TextRule(#"formular|fragebogen|hochlad|hochgeladen|hochzuladen|upload|\bforms?\b|questionnaire|formulaire|télévers|cuestionario|\bsubir\b|modulo|questionario|\bcaricar|formulário|questionário|carregar|formulier|vragenlijst|ankiet|kwestionariusz|przesła|przesył"#)

    private static let data = #"daten|angaben|identität|\bdata\b|details|identity|données|identité|\bdatos|identidad|\bdati\b|identità|\bdados|identidade|gegevens|identiteit|\bdan(?:e|ych)\b|tożsamo\p{L}*"#
    private static let confirm = #"bestätig|verifizier|aktualisier|erneuer|abgleich|verif|confirm|update|vérifi|actualis|mettre à jour|actualiz|conferma|aggiorn|atualiz|bevestig|bijwerk|potwierd|zweryfik|weryfik|zaktualiz"#
    /// Alles, was an einem Link vom Amt warnt.
    private static let alarms: [TextRule] = [
        // Anmelden
        TextRule(#"\ban(?:zu)?melden\b|\banmeldung\b|\bmeld\p{L}* (?:dich|sie sich)\b.{0,60}\ban\b|einlogg|einzulogg|\blog(?:ging)? ?in\b|\blogin|\bsign in\b|registrier|\bregister\b|zugangsdat|zugangscode|(?:se|vous|te) connecter|connectez-vous|identifi(?:er|ez)-|iniciar sesión|\bacceder\b|\baccedere\b|effettuare l'accesso|iniciar sessão|\binlogg|\bin te loggen|zalogow|zaloguj|logowani|elster-konto"#),
        // Daten bestätigen
        TextRule("(?:\(data))\\b.{0,40}(?:\(confirm))|(?:\(confirm))\\p{L}*\\b.{0,40}(?:\(data))"),
        TextRule(#"nur nach bestätigung"#),
        TextRule(#"\b(?:gib|geben|eingeben|einzugeben)\b.{0,30}\b(?:\p{L}*daten|angaben)\b|daten.{0,15}\b(?:eingeben|einzugeben|ein)\b"#),
        shortAddress,
        // Ausweis
        TextRule(#"(?<!behinderten)ausweis(?!lich)|reisepass|id[- ]austria|\be-?id\b|(?:deine|eine|ihre|die) id\b|\byour id\b|identity card|passport|passeport|pièce d[’']identité|carte d[’']identité|pasaporte|\bdni\b|passaporto|carta d[’']identità|documento d[’']identità|documento de identi|cartão de cidadão|paspoort|identiteitsbewijs|\bdowod\p{L}* osobist|\bdowód osobist|paszport"#),
        // Läuft ab, verlängern, gesperrt. Eine Frist läuft auch beim echten Amt ab.
        TextRule(#"(?<!frist )\bläuft\b(?!.{0,25}\bfrist).{0,40}\bab\b|abgelaufen|(?<!frist)verlänger|gesperrt|\bsperr|expire(?:s|d)? (?:soon|today)|\b(?:id|access|account|card)\b.{0,30}\bexpir|\brenew|suspend|renouvel|caduca|vencid|renovar|\bscadut|sta per scadere|rinnov|\bbloc|bloqu|verloopt|verleng|geblokk|wygasa|przedłuż|zablok"#),
        // Erstattung
        TextRule(#"erstattung|rückzahlung|refund|rembours|reembols|devolución|rimbors|teruggaaf|teruggave|terugbetal|\bzwrot"#),
        // Post zum Abholen: „Dein Bescheid liegt bereit, hier öffnen“
        TextRule(#"(?:dokument|bescheid|nachricht|postfach|\bdocument|\bmessage)\p{L}*\b.{0,30}(?:abruf|abzuruf|öffnen|geöffnet|herunterlad|herunterzuladen|download|\bopen\b|consulter|ouvrir)"#)
    ]

    static func isAboutMoney(_ text: String) -> Bool {
        money.hits(notMoney.removed(from: text))
    }

    /// K28: Was echte Stellen online anbieten. Nur diese festen Sätze, je Absender; alles andere zu einem Link warnt.
    static func isHarmless(_ text: String, from kind: String) -> Bool {
        kind == "utility" ? meter.hits(text) : kind == "insurer" ? customerPage.hits(text) : harmless.hits(text) || service.hits(text)
    }
    private static let meter = TextRule(#"zählerst[aä]nd|meter reading"#)
    private static let customerPage = TextRule(#"\bzum kundenportal\b"#)
    private static let service = TextRule(#"\bzur terminbuchung\b|führerschein.{0,40}umgetauscht|\bzur seite der (?:deutschen )?rentenversicherung\b"#)
    static func isAlarming(_ text: String) -> Bool { fakePage.hits(text) || alarms.contains { $0.hits(text) } }

    /// Nur für den Test: Ein Tippfehler in einem Ausdruck machte ihn sonst still wirkungslos.
    static var rules: [TextRule] { [words, fakePage, acts, route, shortAddress, pages, mail, oddEnding, pays, wantsData, money, notMoney, harmless, meter, customerPage, service,
        addressed, addressedAtOffice, host, demands, informs, insists, reports, offers, secrets] + addressTasks + alarms }

    /// Wo der Text steht: Handlung und Schritt sind Aufgaben, alles andere erklärt.
    enum Place { case task, text }

    /// Der Text verlangt oder nennt einen Link, einen Code, einen Klick oder den Weg auf eine Seite.
    static func isNamed(_ text: String, as place: Place = .text, from sender: String = "") -> Bool {
        if isLinked(text) { return true }
        return sentences(text).contains { sentence in
            if mail.hits(sentence), secrets.hits(mail.removed(from: sentence)) { return true }
            let sentence = mail.removed(from: sentence)
            return pages.hits(sentence) || addressTasks.contains { $0.hits(sentence) } || leadsToPage(sentence, as: place, from: sender)
        }
    }
    private static func leadsToPage(_ sentence: String, as place: Place, from sender: String) -> Bool {
        let isOffice = ScamCheck.officialKinds.contains(sender) || sender == "bank"
        let isDirect = addressed.hits(sentence), isAtOffice = isOffice && addressedAtOffice.hits(sentence)
        guard isDirect || isAtOffice else { return false }
        if place == .task { return true }
        let words = host.removed(from: sentence)
        if demands.hits(words), !informs.hits(words) || insists.hits(words), isDirect || !reports.hits(words) { return true }
        // „Vertrag über shop.de verlängern“ fordert auf, „steht auf“, „hast du auf“ und „kannst du auf“ geben Auskunft.
        return isDirect && !informs.hits(words) && !reports.hits(words) && !offers.hits(words)
    }
    /// Zahlen auf einer Seite. „zahlung24.eu“ im Namen der Seite zählt nicht.
    private static func paysOnPage(_ text: String) -> Bool { pays.hits(host.removed(from: text)) }
    private static func asksForPage(_ text: String, from sender: String) -> Bool {
        sentences(mail.removed(from: text)).contains { leadsToPage($0, as: .text, from: sender) }
    }
    /// Handlungen und Schritt-Titel mit einer Seite: Dieselbe Adresse steht dann auch in der Erklärung nicht mehr.
    private static func taskHosts(_ analysis: LetterAnalysis) -> [String] {
        (analysis.allDeadlines.map(\.action) + analysis.steps.map(\.title)).filter { isNamed($0, as: .task, from: analysis.sender.kind) }.flatMap { text -> [String] in
            text.split { $0.isWhitespace || "„“\"«»(),;".contains($0) }.map { $0.trimmingCharacters(in: CharacterSet(charactersIn: ".:!?")).lowercased() }.filter { !$0.contains("@") && host.hits($0) }
        }
    }
    /// Im Betreff zählen nur Link, Code, Klick und eine verdächtige Endung: „Ihre Bestellung bei zalando.de“ bleibt stehen, „www.amt.top“ nie.
    static func isNamedInSubject(_ text: String) -> Bool { isLinked(text) || oddEnding.hits(text) }
    private static let oddEnding = TextRule(#"\b[\p{L}\d-]{2,}\.(?:top|xyz|click|icu|buzz|cyou)\b|\bbit\.ly"#)
    /// Nur Link, Code oder Klick. Eine Webadresse in der Erklärung ist beim Amt üblich und zählt erst als Aufgabe.
    static func isLinked(_ text: String) -> Bool {
        let text = mail.removed(from: text)
        return words.hits(text) || acts.hits(text) || route.hits(text)
    }

    /// Was der Brief will, in den Worten der KI.
    static func context(_ analysis: LetterAnalysis) -> [String] {
        [analysis.subject, analysis.inOneSentence, analysis.summary] + analysis.allDeadlines.flatMap { [$0.action, $0.description] }
    }

    /// Der Brief führt über einen Link oder Code irgendwohin. Bezahlen per Code zählt nicht.
    static func isUsed(in analysis: LetterAnalysis) -> Bool {
        if (analysis.scamSignsRaw ?? []).contains(where: { words.hits($0) || shortAddress.hits($0) }) { return true }
        let open = analysis.allDeadlines.filter { $0.kind != "pay" }
        let tasks = open.map(\.action) + analysis.steps.map(\.title)
        if isNamedInSubject(analysis.subject), !isAboutMoney(analysis.subject) { return true }
        let told = [analysis.inOneSentence] + open.map(\.description) + analysis.steps.map(\.detail), texts = told + open.map(\.quote)
        // Der Wortlaut des Briefs nennt die Seite des Amts oft nebenbei. Es zählen nur die Sätze der KI, die etwas verlangen.
        if told.contains(where: { asksForPage($0, from: analysis.sender.kind) && !paysOnPage($0) }) { return true }
        // „Konto auf … entsperren“ ist keine Zahlung.
        return tasks.contains { task in
            isNamed(task, as: .task, from: analysis.sender.kind) && (!isAboutMoney(task) || (host.hits(mail.removed(from: task)) && !paysOnPage(task)))
        } || texts.contains { isLinked($0) && !isAboutMoney($0) }
    }

    /// Zahlung ans Amt, und irgendwo im Brief steht ein Link oder Code, auch wenn die KI nichts gemeldet hat.
    static func paysByLink(_ analysis: LetterAnalysis) -> Bool {
        guard ScamCheck.officialKinds.contains(analysis.sender.kind) else { return false }
        let texts = context(analysis) + analysis.allDeadlines.map(\.quote) + analysis.steps.flatMap { [$0.title, $0.detail] } + (analysis.scamSignsRaw ?? [])
        guard analysis.allDeadlines.contains(where: { $0.kind == "pay" }) || texts.contains(where: { isLinked($0) && pays.hits($0) }) else { return false }
        return texts.contains(where: isLinked) || (analysis.allDeadlines.map(\.action) + analysis.steps.map(\.title)).contains { isNamed($0, as: .task, from: analysis.sender.kind) }
    }

    /// Link oder Code in einem Brief vom Amt: Dann heißt es überall „Seite selbst öffnen, nicht über den Code“.
    static func isOfficial(_ analysis: LetterAnalysis) -> Bool { openKinds.contains(analysis.sender.kind) && isUsed(in: analysis) }

    /// Ein Amt verlangt laut Text Anmeldung, Ausweis oder Daten über einen Link, auch wenn die KI dazu kein Zeichen gemeldet hat.
    static func asksToSignIn(_ analysis: LetterAnalysis) -> Bool {
        guard ScamCheck.officialKinds.contains(analysis.sender.kind), !ScamCheck.aiSigns(analysis).contains(where: { words.hits($0) }) else { return false }
        return (isNamedInSubject(analysis.subject) && isAlarming(analysis.subject))
            || analysis.allDeadlines.contains { isNamed($0.action, as: .task, from: analysis.sender.kind) && isAlarming($0.action) }
            || ([analysis.inOneSentence] + analysis.allDeadlines.map(\.description)).contains { isNamed($0, from: analysis.sender.kind) && isAlarming($0) }
    }

    /// Die Handlung ohne Link: beim Amt „Seite selbst öffnen“, sonst `nil` für den allgemeinen Text zur Art der Frist.
    /// Zahlung, Termin und Rechtsmittel behalten ihren Namen.
    static func action(_ deadline: LetterAnalysis.Deadline, in analysis: LetterAnalysis) -> String? {
        ["pay", "appear", "objection"].contains(deadline.kind) || !isOfficial(analysis) ? nil : T("action.openYourself")
    }

    /// Der Wortlaut der Handlung ohne den Weg über Link oder Code: „35 € über den Code zahlen“ wird „35 € zahlen“.
    /// Leer heißt: allgemeiner Text zur Art der Frist.
    static func wording(_ deadline: LetterAnalysis.Deadline, in analysis: LetterAnalysis) -> String {
        let action = deadline.action.trimmingCharacters(in: .whitespacesAndNewlines)
        // „Termin online bestätigen“ ist die Aufgabe am Link, nicht der Termin.
        if deadline.kind == "appear", confirming.hits(action), isOfficial(analysis) { return "" }
        let sender = analysis.sender.kind
        guard isNamed(action, as: .task, from: sender) else { return action }
        let short = without(action)
        if ["pay", "objection"].contains(deadline.kind), !isNamed(short, as: .task, from: sender), !wantsData.hits(short) { return short }
        // „Use the QR code to pay 35 €“: Der Satz lässt sich nicht kürzen, der Betrag bleibt.
        guard deadline.kind == "pay", !wantsData.hits(host.removed(from: action)), let range = action.range(of: sum, options: .regularExpression) else { return "" }
        return T("demo.pay", String(action[range]))
    }
    private static let sum = #"\d[\d.,]*\s?(?:€|EUR\b|CHF\b)|(?:€|CHF)\s?\d[\d.,]*\d"#
    private static let confirming = TextRule(confirm)
    private static func without(_ text: String) -> String { route.dropped(from: text).trimmingCharacters(in: .whitespaces) }

    /// Kein Satz der KI nennt den Link als Aufgabe, bei keinem Absender. Zahlen bleibt Zahlen, die übrigen Sätze bleiben stehen.
    static func safe(_ text: String, in analysis: LetterAnalysis) -> String {
        safe(text, as: .text, instead: Headline.sentence(T("action.openYourself")), in: analysis)
    }

    private static func safe(_ text: String, as place: Place, instead: String, in analysis: LetterAnalysis) -> String {
        let hosts = host.hits(text) ? taskHosts(analysis) : [], sender = analysis.sender.kind
        func isNamed(_ sentence: String) -> Bool {
            LinkTask.isNamed(sentence, as: place, from: sender)
                || (hosts.contains { sentence.lowercased().contains($0) } && leadsToPage(mail.removed(from: sentence), as: .task, from: sender))
        }
        guard isNamed(text) else { return text }
        var result: [String] = []
        for sentence in sentences(text) {
            let short = without(sentence)
            let kept = !isNamed(sentence) ? sentence : pays.hits(sentence) && !wantsData.hits(sentence) && !isNamed(short) ? short.sentenceStart : instead
            if kept != instead || !result.contains(instead) { result.append(kept) }
        }
        return result.joined(separator: " ")
    }

    /// An Satzzeichen vor einem Leerzeichen, damit Webadressen ganz bleiben.
    private static func sentences(_ text: String) -> [String] {
        text.replacingOccurrences(of: #"(?<=\p{L}{2}[.!?]|€[.!?])\s+(?=\p{Lu})"#, with: "\u{1}", options: .regularExpression).components(separatedBy: "\u{1}")
    }

    static func safe(_ step: LetterAnalysis.Step, in analysis: LetterAnalysis) -> LetterAnalysis.Step {
        .init(title: safe(step.title, as: .task, instead: T("action.openYourself"), in: analysis),
              detail: safe(step.detail, as: .text, instead: T("scam.openYourself"), in: analysis))
    }
}
