import Foundation

/// Hinweise, die neben den Zutaten stehen: Bio-Anbau, Fettdruck der Allergene, Herkunft, Mindestgehalt, Netto, Lagerung (Nachprüfung M3).
/// Ein Hinweis ist nur, was ganz aus bekannten Wörtern besteht. Ein einziges fremdes Wort, und die Stelle bleibt offen; Tierisches darin
/// findet die Tabelle vorher.
enum LabelNotes {
    private static func words(_ text: String) -> Set<String> {
        Set(text.split(whereSeparator: \.isWhitespace).map { Lexicon.fold(String($0)) })
    }

    /// Wörter, die einen Hinweis ausmachen, je Sprache.
    private static let notes: Set<String> = words("""
    cereals céréales cereales cereali cereais granen zboża getreide
    kontrolliert kontrolliertem kontrollierter biologisch biologischem biologischer ökologisch ökologischem ökologischer anbau landwirtschaft erzeugung bio-anbau bio-landwirtschaft ökolandbau kba
    bio-zutaten biozutaten bio-zutat allergen allergene allergenen allergenhinweis allergenkennzeichnung zutat zutaten gedruckt gedruckte gedruckten hervorgehoben hervorgehobene hervorgehobenen markiert markierte
    gekennzeichnet gekennzeichnete großbuchstaben siehe herkunft herkunftsland ursprung ursprungsland mindestens mindestgehalt höchstens gehalt kakaogehalt nettofüllmenge füllmenge füllgewicht nettogewicht netto
    abtropfgewicht inhalt hergestellt produziert verpackt abgefüllt geerntet gewachsen angebaut wildsammlung handel zertifiziert zertifizierte zertifizierter fairtrade fair-trade gehandelt gehandelte
    produkt produkte erzeugnis schutzatmosphäre lagern lagerung aufbewahren haltbar gekühlt kühl trocken lichtgeschützt verbrauchen öffnen verpackung rückseite entspricht nachhaltig nachhaltigem nachhaltiger prozent gewichtsprozent gesamtgewicht
    protective certified fair made product products organic organically farming agriculture grown farmed certified certification origin country allergens allergy advice see bold highlighted capitals printed listed minimum maximum least content weight drained
    contents packed bottled produced manufactured product imported refrigerate refrigerated store stored storage keep dry cool sourced sustainably sustainable traded trade alliance rainforest harvested
    issu issus issue issues biologique biologiques bio biologic allergènes allergène caractères indiqués indiqué majuscules voir origine provenance pays minimum maximum poids égoutté net teneur fabriqué fabriqués
    produit produits conditionné emballé conserver certifié certifiés commerce équitable origine conditionné conditionnée sous protectrice culture cultures cueillette sauvage atmosphère protectrice ingrédient ingrédients totalité
    procedente procedentes ecológica ecológico ecológicos ecológicas biológica biológico producción alérgenos alérgeno negrita destacados destacado resaltados resaltado mayúsculas indicados ver véase origen país mínimo máximo
    peso neto escurrido contenido elaborado producido envasado fabricado conservar lugar seco certificado certificados certificada comercio justo cultivo cultivos cultivado atmósfera protectora ingrediente ingredientes
    proveniente provenienti biologica biologico biologici biologiche agricoltura allergeni grassetto evidenziati evidenziato indicati maiuscolo vedi provenienza paese minimo massimo netto sgocciolato contenuto prodotto prodotti
    origine commercio confezionato conservare certificato certificati certificata equo solidale coltivazione coltivato atmosfera protettiva ingredienti
    provenientes agricultura biológicos biológicas alergénios alergénio alergénicos alérgenos negrito realçados destacados maiúsculas origem líquido escorrido conteúdo fabricado produzido embalado acondicionado modo produção
    estão indicados indicado origem não certificadas comércio cultivados atmosfera protetora teor
    gecontroleerde gecontroleerd biologische biologisch teelt landbouw allergenen gedrukt vetgedrukt dikgedrukt vermeld aangegeven hoofdletters zie herkomst land oorsprong minimaal ten minste maximaal nettogewicht uitlekgewicht inhoud geproduceerd vervaardigd
    verpakt bewaren droog koel gecertificeerd gecertificeerde afkomstig ingrediënt ingrediënten wildpluk beschermende atmosfeer duurzaam duurzame
    ekologiczny ekologiczna ekologiczne ekologicznego ekologicznej ekologicznych upraw uprawy uprawa rolnictwa rolnictwo pochodzące pochodzący pochodzi pochodzenia pochodzenie kraj składnik składniki składników alergeny alergenów
    pogrubioną pogrubione pogrubionym pogrubiono wyróżnione wyróżniono czcionką drukiem zaznaczone wielkimi literami patrz minimum maksimum masa zawartość wyprodukowano wyprodukowany opakowano pakowano przechowywać suchym chłodnym miejscu
    w atmosferze ochronnej atmosfera handel sprawiedliwy zaznaczono pogrubionym drukiem pogrubiona certyfikowany certyfikowane certyfikowanych sprawiedliwego handlu
    """)

    /// Länder und Gebiete, auch in der Form nach „aus“, „d'“ oder „z“.
    private static let places: Set<String> = words("""
    eu eu-landwirtschaft nicht-eu nicht-eu-landwirtschaft ue ce non nicht não nie no non-eu non-ue niet-eu spoza unia unii europa europäische europäischen union europe européenne europea europeia europese europejskiej usa uk
    deutschland deutscher österreich schweiz frankreich italien spanien portugal niederlande holland belgien polen griechenland türkei tschechien ungarn rumänien bulgarien dänemark schweden norwegen finnland irland großbritannien
    kanada mexiko brasilien argentinien chile peru ecuador kolumbien indien china vietnam thailand indonesien philippinen ghana elfenbeinküste marokko tunesien ägypten südafrika australien neuseeland ukraine israel iran pakistan
    germany german austria switzerland france french italy italian spain spanish netherlands belgium poland greece greek turkey czechia hungary romania bulgaria denmark sweden norway finland ireland britain british kingdom england
    canada mexico brazil argentina colombia india indonesia philippines ivory coast morocco tunisia egypt africa australia zealand asia america
    allemagne allemand autriche suisse français française italie italienne espagne espagnole pays-bas belgique pologne grèce turquie hongrie roumanie bulgarie danemark suède maroc tunisie égypte inde chine brésil mexique pérou équateur
    colombie argentine chili côte ivoire canada états-unis royaume-uni irlande
    alemania austria suiza francia italia españa países bajos bélgica polonia grecia turquía hungría rumanía marruecos túnez egipto chile perú estados unidos reino unido
    germania svizzera francia spagna paesi bassi belgio polonia grecia turchia ungheria romania marocco egitto cina brasile messico perù stati uniti regno unito
    alemanha áustria suíça frança itália espanha portugal polónia grécia turquia hungria roménia marrocos tunísia egito índia brasil méxico equador
    duitsland oostenrijk zwitserland frankrijk italië spanje nederland nederlandse belgië polen griekenland turkije hongarije roemenië marokko egypte brazilië
    turcja grecja francja hiszpania portugalia holandia belgia węgry rumunia egipt indie chiny brazylia meksyk niemcy niemiec austria austrii szwajcarii francji włoch włochy hiszpanii portugalii holandii belgii polska polski polsce polskie grecji turcji węgier rumunii maroka egiptu indii chin brazylii meksyku peru ekwadoru
    """)

    /// Kleine Wörter, die in Hinweisen stehen. Allein machen sie keinen Hinweis.
    private static let small: Set<String> = words("""
    sind ist wird werden im in ins mit ohne und oder aus auf an am bei dem der die das den des ein einem einer von vom zu zum zur unter nach für über alle allen diese dieser dieses bold sowie einschließlich glutenhaltig glutenhaltige glutenhaltiges
    are is the a an in of from and or with without for by to at our all this these including cereals containing gluten ingredients place conditions atmosphere under farms farm
    sous sont est en de du des d l la le les au aux et ou par pour à sur dans un une ce cette ces dont conditions céréales contenant
    son es está están de del la el los las al en y o por para con sin un una este esta estos agricultura cereales contengan contienen gluten
    sono è in di del della dei delle dal dalla da il lo la i gli le al e o per con un una questo questi cereali contenenti glutine
    são é em de do da dos das no na nos nas o a os as e ou por para com um uma este estes cereais contendo glúten
    zijn is in het de een en of van uit met zonder op onder voor door deze dit alle granen bevatten bevattende
    są jest w we z ze i lub oraz na pod do dla od o tym zboża zawierające gluten
    g kg mg ml cl l e ca min max mind tr mg/kg 100g
    """)

    /// „Fett gedruckt“ hat nichts mit Fett zu tun.
    private static let formatting = try! NSRegularExpression( // swiftlint:disable:this force_try
        pattern: #"(?<![\p{L}])(?:fett\s*-?\s*(?:gedruckt|markiert|hervorgehoben|geschrieben|ausgezeichnet|dargestellt)\p{L}*|(?:in|im)\s+fett(?:druck|schrift)?(?![\p{L}])|fettdruck|fettschrift|(?:en|in)\s+(?:caractères\s+)?gras(?![\p{L}])|(?:in\s+)?(?:het\s+)?vet\s*-?\s*gedrukt\p{L}*|in\s+(?:het\s+)?vet(?![\p{L}])|vet\s+(?:vermeld|aangegeven|gemarkeerd))"#,
        options: [.caseInsensitive])
    /// Kontrollstellen: „DE-ÖKO-006“, „IT-BIO-009“, „FR-BIO-01“.
    private static let codes = try! NSRegularExpression( // swiftlint:disable:this force_try
        pattern: #"(?<![\p{L}])[A-Z]{2}\s?-\s?(?:ÖKO|OEKO|OKO|BIO|ECO|EKO|ORG)\s?-\s?\d+\p{L}*(?:-\p{L}+)?"#, options: [.caseInsensitive])

    /// Ersetzt Angaben zum Schriftbild und Kontrollnummern durch ein Hinweiswort.
    static func neutral(_ text: String) -> String {
        [formatting, codes].reduce(text) { text, pattern in
            pattern.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: " allergene ")
        }
    }

    /// Besteht die Stelle nur aus Hinweiswörtern, Ländern und schlichten Zutaten („Weizen aus Italien“)?
    static func isNote(_ text: String, lexicon: Lexicon) -> Bool {
        let tokens = Lexicon.fold(neutral(text)).split(whereSeparator: { $0 == " " || $0 == "'" }).map(String.init)
        var says = false, sure = false, vague = false
        /// „Fett aus Italien“ bleibt offen: Das Wort beweist nichts, auch nicht neben einem Land.
        func judge(_ word: String) { if lexicon.isPlain(word) { sure = true } else { vague = true } }
        for token in tokens where token.contains(where: \.isLetter) {
            if notes.contains(token) || places.contains(token) { says = true; continue }
            if small.contains(token) { continue }
            if lexicon.isKnownWord(token) { judge(token); continue }
            let parts = token.split(separator: "-").map(String.init)
            guard parts.count > 1, parts.allSatisfy({ notes.contains($0) || places.contains($0) || small.contains($0) || lexicon.isKnownWord($0) }) else { return false }
            for part in parts {
                if notes.contains(part) || places.contains(part) { says = true } else if !small.contains(part) { judge(part) }
            }
        }
        return says && (sure || !vague)
    }
}
