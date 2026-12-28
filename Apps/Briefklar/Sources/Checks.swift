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
    func removed(from text: String) -> String {
        regex?.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: " ") ?? text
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
            + (showsLinkHint(analysis, country: country, checked: checked) ? [T("scam.officialLink")] : [])
            + (checked.contains(clearedKey) ? [] : aiSigns(analysis).filter { isPlainSummons($0, in: analysis) })
    }

    /// Link oder Code vom Amt, und sonst fällt nichts dazu auf: nur der ruhige Rat, die Seite selbst zu öffnen.
    private static func showsLinkHint(_ analysis: LetterAnalysis, country: String, checked: Set<String>) -> Bool {
        LinkTask.isOfficial(analysis) && !evidence(for: analysis, country: country, checked: checked).contains(link)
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
        ("secret", TextRule(#"\bpin\b|\bpins\b|\bpin-|\btans?\b|passw[oö]rt|kennwort|password|passcode|zugangsdaten|mot de passe|code secret|contraseña|clave (?:de acceso|personal|secreta|pin)|\bparola d'ordine|palavra-passe|\bsenha\b|wachtwoord|pincode|\bhas(?:ło|ła|łem|eł)\b|kartendaten|kartennummer|kreditkarte\p{L}*|card (?:number|details|data)|credit card|carte bancaire|numéro de carte|tarjeta|carta di credito|cartão|kaartgegevens|creditcard|(?:dan\p{L}+|numer\p{L}*) kart|\bcvv\b|\bcvc\b"#)),
        ("callback", TextRule(#"rückruf|zurückruf|zurückzuruf|\bcall(?:ing)? back\b|\bcallback\b|\bcall (?:a|this|the) (?:mobile|premium)|premium[- ]rate|rappeler|\bdevolver la llamada|\bllamar a|richiamare|ligar de volta|terugbellen|oddzwoni"#)),
        ("summons", TextRule(#"vorladung|\bsummons\b|convocation|\bcitación|convocazione|\bintimação|convocatória|dagvaarding|\bwezwani"#)),
        // „Der Link führt nicht zur echten Seite“, auch ohne das Wort Link: zählt wie ein Link und warnt immer.
        (link, LinkTask.fakePage),
        // Vor dem Konto: „Kontodaten über einen QR-Code bestätigen“ ist die Masche, nicht eine Frage des Kontos. „links“ (Richtung) zählt nicht.
        (link, LinkTask.words),
        (account, TextRule(#"iban|konto|bankverb|\baccount|compte|cuenta|\bconto\b|\bconta\b|rekening|\bkonta\b"#)),
        ("pressure", TextRule(#"\b24\b|stunde|hours?\b|heures?\b|\bore\b|\bhoras?\b|\buur\b|godzin|zeitdruck|sofort|immediat|inmediat|immédiat|unverzüglich|droh|threat|menac|amenaz|minacci|ameaç|dreig|groź|pfänd|verhaft|arrest"#))
    ]

    /// Diese Maschen genügen allein: Kein echter Absender lässt per Gutschein oder Krypto zahlen oder fragt nach PIN, Passwort oder Kartendaten,
    /// und Daten über einen Link sind die bekannteste Falle. Rückruf zählt, wenn die KI ihn als Warnzeichen meldet.
    /// Eine Vorladung oder eine Karte zählt nur dann allein, wenn der Satz auch Daten, Geld oder einen Anruf nennt (`asksForSomething`).
    private static let decisive: Set<String> = ["voucher", "secret", "callback", "summons", link]
    /// Maschen, bei denen auch ein angeblicher Termin nicht als Aufforderung dasteht. Der Tag selbst bleibt genannt.
    private static let hidesAppointments: Set<String> = ["secret", "callback", "summons"]

    /// Amt oder Krankenkasse mit Link oder QR-Code zum Formular, zum Fragebogen oder zum Hochladen: häufig echt. Dann steht nur der ruhige Rat,
    /// die Seite selbst zu öffnen. Alles andere warnt: anmelden, Daten bestätigen, Ausweis, „läuft ab“, Erstattung, Geld, falsche Seite.
    /// Den Absender hat die KI gelesen, er allein entwarnt nicht.
    private static func isOfficialForm(_ sign: String, in analysis: LetterAnalysis) -> Bool {
        guard officialKinds.contains(analysis.sender.kind), theme(sign) == link, !analysis.allDeadlines.contains(where: { $0.kind == "pay" }) else { return false }
        let texts = [sign] + analysis.allDeadlines.flatMap { [$0.action, $0.quote] }
        guard texts.allSatisfy({ !LinkTask.isAboutMoney($0) }), (texts + LinkTask.context(analysis)).allSatisfy({ !LinkTask.isAlarming($0) }) else { return false }
        return aiSigns(analysis).allSatisfy { theme($0) == link && LinkTask.isHarmless($0) } && !analysis.references.contains { IBANCheck.looksLikeIBAN($0.value) }
    }

    /// „Der Brief ist eine Vorladung“, sonst nichts: Das ist kein Warnzeichen. Es steht nur als ruhiger Hinweis da.
    private static func isPlainSummons(_ sign: String, in analysis: LetterAnalysis) -> Bool {
        theme(sign) == "summons" && !asksForSomething(sign) && !analysis.allDeadlines.contains { $0.kind == "pay" }
            && aiSigns(analysis).allSatisfy { theme($0) == "summons" && !asksForSomething($0) }
            && ([analysis.inOneSentence] + analysis.allDeadlines.map(\.action)).allSatisfy { theme($0) != "secret" && !LinkTask.isNamed($0) }
    }

    /// Daten, Geld, Anruf oder ein ungewöhnlicher Weg.
    private static func asksForSomething(_ sign: String) -> Bool { demand.hits(sign) }
    private static let demand = TextRule(
        #"daten|angab|\bfrag(?:t|en)\b|\basks?\b|demande|\bpide|\bchiede|\bpede|vraagt|\bprosi|\bpin\b|passw|kennwort|nummer|\bnr\b|konto|iban|zahl|bezahl|geld|euro|€|chf|franken|gebühr|\bruf|anruf|telefon|link|\bqr|mail|\bsms\b|whatsapp|"#
            + #"\bdata\b|details|number|account|\bpay|money|\bfee|\bcall|phone|données|numéro|compte|payer|paiement|argent|appel|téléph|\bdatos|número|cuenta|pag[aou]|dinero|llam|"#
            + #"\bdati\b|numero|\bconto\b|soldi|chiam|\bdados|\bconta\b|dinheiro|ligar|gegevens|rekening|betal|\bgeld|\bbel(?:len|t)?\b|\bdan(?:e|ych)\b|konta|płac|pieni|dzwon"#)

    /// Nur die Karte ist genannt („Sperrung der Kreditkarte“), keine Kartendaten.
    private static func isOnlyCard(_ sign: String) -> Bool {
        let rest = card.removed(from: sign)
        return rest != sign && theme(rest) != "secret" && !asksForSomething(rest) && !cardData.hits(sign)
    }
    private static let cardData = TextRule(#"kreditkarten(?:daten|nummer)"#)
    private static let card = TextRule(#"kreditkarte\p{L}*|credit ?card|carte bancaire|tarjeta|carta di credito|cartão|creditcard"#)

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
            // Vorladung oder Karte ohne Forderung nach Daten, Geld oder Anruf: ein Zeichen, aber keins, das allein genügt.
            if theme == "summons", !asksForSomething(sign) { theme = "summons only" }
            if theme == "secret", isOnlyCard(sign) { theme = "card only" }
            // Meldet die KI etwas zum Konto und ist die Nummer falsch gelesen, liegt es wohl daran.
            if theme == account, misread { continue }
            found.insert(theme ?? sign.lowercased())
            // Eine falsche Seite wiegt schwerer als ein bloßer Link: Dann steht auch ein Termin nicht als Aufforderung da.
            if LinkTask.fakePage.hits(sign) { found.insert("fake page") }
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
    static let words = TextRule(#"\blink\b|\b(?:click|the|on|via|these) links\b|\bqr\b|qr-?code|https?:|enlace|(?<!sans |aucun )\blien\b|collegamento|\błącz|\bodnośnik"#)
    /// „Der Link führt nicht zur echten Seite“, „Die Adresse der Webseite ist gefälscht“.
    static let fakePage = TextRule(#"(?:\bnicht\b|\bkein\p{L}*|\bnot\b|n[’']t\b|\bno\b|\bpas\b|\bnon\b|\bnão\b|\bniet\b|\bgeen\b|\bnie\b).{0,40}(?:echt|offiziell|richtig|amtlich|genuine|\breal\b|official|officiel|vrai|véritable|oficial|verdader|auténtic|ufficial|autentic|legítim|verdadeir|officiële|oficjaln|prawdziw)\p{L}*.{0,30}(?:seite|website|webpage|\bsite\b|\bpage\b|domain|domäne|internetadresse|página|pagina|sito|stron|portal)"#
        + #"|(?:gefälscht|falsch|fremd|nachgemacht|\bfake|bogus|faux|fausse|\bfals[oa]|\bvalse|nagemaakt|fałszyw|obc[aeą])\p{L}*.{0,20}(?:webseite|internetseite|website|\bsite\b|domain|internetadresse|página web|sito|stron)|\bfremden? seite"#
        + #"|(?:webseite|internetseite|internetadresse|website|página web|sito|site internet|stron\p{L}*).{0,40}(?:gefälscht|falsch|nicht (?:echt|offiziell)|\bfake|not (?:real|genuine|official)|\bfals[oa]|faux|\bvals|fałszyw)"#)

    /// Aufgaben am Code, auch ohne das Wort „QR“: „Code scannen“, „Hier klicken“.
    private static let acts = TextRule(#"\bcode\b.{0,20}scan|scan\p{L}*\b.{0,20}\bcode|\bklick|\bclick\b|\bcliqu|\bhaz clic|\bfai clic|\bcliccar|\bclicar|\bklik|zeskanuj|scanner le code|escane|scansiona|digitaliz\p{L}* o código"#)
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

    static func isHarmless(_ text: String) -> Bool { harmless.hits(text) }
    static func isAlarming(_ text: String) -> Bool { fakePage.hits(text) || alarms.contains { $0.hits(text) } }

    /// Nur für den Test: Ein Tippfehler in einem Ausdruck machte ihn sonst still wirkungslos.
    static var rules: [TextRule] { [words, fakePage, acts, money, notMoney, harmless] + alarms }

    /// Der Text verlangt oder nennt einen Link, einen Code oder einen Klick.
    static func isNamed(_ text: String) -> Bool { words.hits(text) || acts.hits(text) }

    /// Was der Brief will, in den Worten der KI.
    static func context(_ analysis: LetterAnalysis) -> [String] {
        [analysis.subject, analysis.inOneSentence, analysis.summary] + analysis.allDeadlines.flatMap { [$0.action, $0.description] }
    }

    /// Der Brief führt über einen Link oder Code irgendwohin. Bezahlen per Code zählt nicht.
    static func isUsed(in analysis: LetterAnalysis) -> Bool {
        if (analysis.scamSignsRaw ?? []).contains(where: { words.hits($0) }) { return true }
        let texts = [analysis.subject, analysis.inOneSentence] + analysis.allDeadlines.filter { $0.kind != "pay" }.flatMap { [$0.action, $0.description, $0.quote] }
            + analysis.steps.flatMap { [$0.title, $0.detail] }
        return texts.contains { isNamed($0) && !isAboutMoney($0) }
    }

    /// Link oder Code in einem Brief vom Amt: Dann heißt es überall „Seite selbst öffnen, nicht über den Code“.
    static func isOfficial(_ analysis: LetterAnalysis) -> Bool { ScamCheck.officialKinds.contains(analysis.sender.kind) && isUsed(in: analysis) }

    /// Ein Amt verlangt laut Text Anmeldung, Ausweis oder Daten über einen Link, auch wenn die KI dazu kein Zeichen gemeldet hat.
    static func asksToSignIn(_ analysis: LetterAnalysis) -> Bool {
        guard ScamCheck.officialKinds.contains(analysis.sender.kind), !ScamCheck.aiSigns(analysis).contains(where: { words.hits($0) }) else { return false }
        return ([analysis.subject, analysis.inOneSentence] + analysis.allDeadlines.flatMap { [$0.action, $0.description] }).contains { isNamed($0) && isAlarming($0) }
    }

    /// Die Handlung ohne Link: beim Amt „Seite selbst öffnen“, sonst `nil` für den allgemeinen Text zur Art der Frist.
    /// Zahlung, Termin und Rechtsmittel behalten ihren Namen.
    static func action(_ deadline: LetterAnalysis.Deadline, in analysis: LetterAnalysis) -> String? {
        ["pay", "appear", "objection"].contains(deadline.kind) || !isOfficial(analysis) ? nil : T("action.openYourself")
    }

    /// Ein Satz der KI, der den Link als Aufgabe nennt, wird beim Amt ersetzt, sonst bleibt er.
    static func safe(_ text: String, in analysis: LetterAnalysis) -> String {
        isNamed(text) && isOfficial(analysis) ? Headline.sentence(T("action.openYourself")) : text
    }

    static func safe(_ step: LetterAnalysis.Step, in analysis: LetterAnalysis) -> LetterAnalysis.Step {
        guard isNamed(step.title) || isNamed(step.detail), isOfficial(analysis) else { return step }
        return .init(title: isNamed(step.title) ? T("action.openYourself") : step.title, detail: isNamed(step.detail) ? T("scam.openYourself") : step.detail)
    }
}
