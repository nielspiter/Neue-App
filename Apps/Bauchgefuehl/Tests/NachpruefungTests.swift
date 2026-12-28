import XCTest
@testable import Bauchgefuehl

/// Nachprüfung vom 28.12.2026: je Fund (T1 bis T4, K1 bis K8) mindestens ein Test, der ohne die Korrektur scheitert.
@MainActor
final class NachpruefungTests: XCTestCase {
    private func item(_ name: String, _ status: String = "ok", risk: String = "none", question: String = "", yes: String = "ok", no: String = "ok") -> FoodItem {
        FoodItem(name: name, status: status, risk: risk, reason: "Passt gut.", saferOption: "", question: question, ifYes: yes, ifNo: no)
    }

    private func analysis(_ items: [FoodItem], dish: String = "Teller", kind: String = "dish", confidence: String = "medium", label: String = "",
                          verdict: String = "ok") -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: kind, photoQuality: "good", dishName: dish, verdict: verdict, verdictReason: "Passt gut.",
                          confidence: confidence, labelText: label, items: items, caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    /// Alle Fragen so beantwortet, dass es am günstigsten ausgeht.
    private func best(_ analysis: FoodCheckAnalysis) -> SafetyRules.Answers {
        var out: SafetyRules.Answers = [:]
        for question in SafetyRules.effectiveItems(analysis).flatMap({ SafetyRules.questions($0) }) { out[question.key] = question.yes <= question.no }
        return out
    }

    private func text(_ code: String, _ key: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
        let value = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(value, key, "\(code): \(key) fehlt")
        return value
    }

    // MARK: T1, K2 „Passt“ nur aus der geprüften Tabelle

    func testStickyRindCheeseNeverFitsEvenWhenPasteurised() {
        for name in ["Harzer Käse", "Harzer Roller", "Handkäse", "Mainzer Käse", "Limburger", "Romadur", "Esrom", "Munster", "Münsterkäse", "Tilsiter", "Taleggio", "Époisses",
                     "Reblochon", "Limburgse kaas", "ser limburski"] {
            let plate = analysis([item(name, "caution", risk: "listeria", question: "Aus pasteurisierter Milch?", no: "avoid")], verdict: "caution")
            XCTAssertEqual(SafetyRules.finalVerdict(plate, answers: [name: true]), .avoid, name)
        }
        XCTAssertTrue(Lexicon.search("Harzer").contains { $0.id == "rindcheese" })
        XCTAssertTrue(Lexicon.search("Limburger").contains { $0.id == "rindcheese" })
    }

    func testRiskyFoodIsNeverGreenInAnyLanguage() {
        let red = ["Kalbsleber", "Hühnerleber", "Leberknödel", "chicken liver", "foie de veau", "hígado", "fegato", "fígado", "kalfslever", "wątróbka",
                   "Rohmilch", "unpasteurised milk", "lait cru", "leche cruda", "latte crudo", "leite cru", "rauwe melk", "surowe mleko",
                   "roher Lachs", "raw salmon", "saumon cru", "salmón crudo", "salmone crudo", "salmão cru", "rauwe zalm", "surowy łosoś",
                   "rohes Rindfleisch", "raw beef", "viande crue", "carne cruda", "carne crua", "rauw vlees", "surowe mięso",
                   "rohes Ei", "raw egg", "œuf cru", "huevo crudo", "uovo crudo", "ovo cru", "rauw ei", "surowe jajko",
                   "Räucherschinken", "Rumkugeln", "Weinbrandpralinen"]
        for name in red { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name) }
        let open = ["Sushi", "Lachs-Nigiri", "Mettwurst", "Landjäger", "Speck", "Sprossen", "bean sprouts", "graines germées", "brotes", "germogli", "rebentos", "kiemgroente", "kiełki",
                    "Lachs", "Hackfleisch", "Ei", "salmon", "saumon", "salmón", "salmone", "salmão", "zalm", "łosoś", "beef", "bœuf", "ternera", "manzo", "rundvlees", "wołowina",
                    "Mettwurst", "saucisson", "salchichón", "salame", "chouriço", "metworst", "kabanos"]
        for name in open {
            XCTAssertGreaterThanOrEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            XCTAssertNotNil(SafetyRules.decidingQuestion(item(name)), "\(name): Die Tabelle stellt die entscheidende Frage")
        }
    }

    func testUnknownFoodIsNotSureWhateverIsAnswered() throws {
        for name in ["Zorbelfrucht", "Fleischpastete Hausart", "Nudeln mit Soße", "Wasserkefir", "Kombucha", "geheimnisvolle Paste", "Buddha", "Pão de deus",
                     "Reis mit Zorbel", "Suppe", "roher Teig", "Muskatnuss", "Petersilie Tee", "thé au persil", "Fenchel Tee"] {
            let plate = analysis([item(name, "caution", question: "Alles gut?")], verdict: "caution")
            XCTAssertNotEqual(SafetyRules.finalVerdict(plate, answers: best(plate)), .ok, name)
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
        }
        let plate = analysis([item("Zorbelfrucht"), item("Reis")])
        XCTAssertEqual(ResultHeadline.key(plate, verdict: .caution), "act.ask")
        XCTAssertFalse(SafetyRules.reason(plate, verdict: .caution).contains("Passt gut"), "der mildere Satz der KI")
        XCTAssertTrue(SafetyRules.reason(plate, verdict: .caution).contains("Zorbelfrucht"))
        XCTAssertNil(SafetyRules.fromTable(item("Zorbelfrucht")))
        XCTAssertTrue(ShareSummary.text(plate, verdict: .caution).contains(T("ask.title")))
        for code in AppLanguage.supported {
            for key in ["act.ask", "ask.title", "ask.risk", "ask.reason"] { _ = try text(code, key) }
            for key in ["ask.item", "ask.label"] { XCTAssertTrue(try text(code, key).contains("%@"), "\(code) \(key)") }
        }
    }

    func testUnknownWordInTheDishNameIsNotGreen() {
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Reis"), item("Tomaten")], dish: "Reis mit Zorbel")), .caution)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Reis"), item("Tomaten")], dish: "Reispfanne mit Tomaten")), .ok)
    }

    /// Gegenprobe: Alltägliches aus der Tabelle bleibt in allen Sprachen „Passt“, mit Quelle.
    func testEverydayFoodStillFits() {
        for name in ["Apfel", "gekochte Kartoffeln", "Nudeln mit Tomatensoße", "Haferflocken", "Naturjoghurt", "Kirschtomaten", "Olivenöl", "Vollkornbrot mit Butter", "Gemüsesuppe", "Brokkoli gedünstet",
                     "steamed broccoli", "wholegrain bread", "brown rice", "peanut butter", "pommes de terre", "riz blanc", "yaourt nature", "arroz blanco", "manzana", "lentejas",
                     "riso", "zucchine grigliate", "pane integrale", "arroz branco", "maçã", "feijão", "volkorenbrood", "gekookte aardappelen", "appel", "jabłko", "ryż", "ziemniaki gotowane"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, "\(name): \(KnownFoods.unknownWords(name))")
            XCTAssertNotNil(SafetyRules.fromTable(item(name)), name)
        }
    }

    func testEveryWordBelongsToAFittingEntryAndNoneIsARisk() {
        for (id, list) in KnownFoods.words {
            XCTAssertEqual(Lexicon.entries.first { $0.id == id }?.verdict, .ok, id)
            for word in list.components(separatedBy: CharacterSet(charactersIn: ",\n")).map({ $0.trimmingCharacters(in: .whitespaces) }) where !word.isEmpty {
                XCTAssertTrue(KnownFoods.isListed(word), "\(id): \(word)")
                XCTAssertFalse(Remedies.isRemedy(word), "\(id): \(word)")
                XCTAssertFalse(Lexicon.hits(word).contains { $0.verdict != .ok }, "\(id): \(word) → \(Lexicon.hits(word).map(\.id))")
            }
        }
    }

    func testRawAndUnclearWordsAreNeverHarmless() {
        for word in ["roh", "roher", "raw", "cru", "crudo", "crua", "rauw", "surowy", "geräuchert", "smoked", "mariniert", "hausgemacht"] {
            XCTAssertFalse(KnownFoods.unknownWords(word).isEmpty, word)
        }
        // Seit U5 (28.12.2026) nicht mehr unbekannt, sondern mit der entscheidenden Frage; ohne Antwort weiter nie „Passt“.
        for word in ["Käse", "cheese", "fromage", "queso", "formaggio", "queijo", "kaas", "ser"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(word)), .caution, word)
            XCTAssertEqual(SafetyRules.decidingQuestion(item(word))?.entryID, "cheese", word)
            XCTAssertEqual(SafetyRules.itemVerdict(item(word), answers: [word: false]), .avoid, word)
        }
    }

    // MARK: T4 Medikamente, Nahrungsergänzung, Kräuter, Kosmetik

    private let remedies = ["Ibuprofen", "Ibuprofen 400", "Aspirin", "Paracetamol", "Doliprane", "paracétamol", "Retinol", "Lebertran", "cod liver oil", "Johanniskraut", "Johanniskraut-Tee",
                            "St John's wort", "St John’s wort", "millepertuis", "hierba de san juan", "iperico", "sint-janskruid", "dziurawiec", "Mönchspfeffer", "Himbeerblätter",
                            "Himbeerblättertee", "Ginseng", "Magnesiumtabletten", "Vitamin D Kapseln", "Vitamin A", "Folsäure 800", "omega-3", "Zimt-Kapseln", "Grüntee-Kapseln", "gélules de cannelle", "comprimés",
                            "cápsulas", "compresse", "comprimidos", "tabletki", "Shampoo", "Sonnencreme", "Lippenstift", "sunscreen", "crème solaire", "Hustensaft", "Nahrungsergänzungsmittel",
                            "suplement diety", "integratore alimentare"]

    func testRemediesAreNeverRated() {
        for name in remedies {
            XCTAssertTrue(Remedies.isRemedy(name), name)
            // Als Gericht, als Zutat und als Etikett, auch wenn die KI „ok“ meldet: kein Urteil und keine verbrauchte Gratis-Prüfung.
            for check in [analysis([item(name)], dish: name), analysis([item("Reis"), item(name)]),
                          analysis([item("Reis")], dish: name, kind: "label", confidence: "high", label: "Zutaten: Reis")] {
                XCTAssertTrue(check.isRemedy, name)
                XCTAssertFalse(check.isUsable, name)
                XCTAssertEqual(SafetyRules.finalVerdict(check, answers: best(check)), .unclear, name)
            }
        }
        XCTAssertTrue(analysis([item("Reis")], kind: "packaged", confidence: "high", label: "Nahrungsergänzungsmittel. Zutaten: Reis").isRemedy)
    }

    func testFoodIsNotMistakenForARemedy() {
        for name in ["Kaffeekapseln", "Nespresso capsules", "tablette de chocolat", "Sahnecreme", "Buttercreme", "Zimt", "Pfefferminztee", "Vitaminsaft Orange", "Kräuterquark", "Eisbergsalat", "Milch"] {
            XCTAssertFalse(Remedies.isRemedy(name), name)
        }
        XCTAssertFalse(analysis([item("Margarine")], kind: "label", confidence: "high", label: "Zutaten: Rapsöl, Wasser, Vitamin A, Vitamin D").isRemedy)
    }

    func testSearchNeverSuggestsAPhotoOfARemedy() throws {
        for query in ["ibup", "Ibuprofen", "paracet", "Johannisk", "Shampoo", "Retinol"] { XCTAssertTrue(Remedies.isRemedy(typing: query), query) }
        for query in ["", "Ei", "Reis", "Harzer", "Brokkoli", "Kaffee", "Milch"] { XCTAssertFalse(Remedies.isRemedy(typing: query), query) }
        for code in AppLanguage.supported {
            for key in ["remedy.title", "remedy.body", "remedy.centre", "lexicon.none"] { _ = try text(code, key) }
        }
        XCTAssertFalse(try text("de", "lexicon.none").contains("prüft Trinota jede Zutat"))
    }

    func testAdviceCentreOnlyWhereASourceExists() {
        XCTAssertEqual(AdviceCentre.of(region: "de")?.name, "Embryotox (Charité Berlin)")
        for region in ["DE", "GB", "NL", "FR", "US"] { XCTAssertEqual(AdviceCentre.of(region: region)?.url?.scheme, "https", region) }
        for region in ["PL", "IT", "XX", ""] { XCTAssertNil(AdviceCentre.of(region: region), region) }
    }

    // MARK: K3 Packung

    func testPackageWithoutAReadListNeverFits() {
        let bar = [item("Müsliriegel")]
        for label in ["", " ", "Zutaten: Haferflocken…", "Zutaten: Haferflocken..."] {
            for confidence in ["medium", "high"] {
                for kind in ["packaged", "label"] {
                    XCTAssertEqual(SafetyRules.finalVerdict(analysis(bar, kind: kind, confidence: confidence, label: label)), .caution, "\(kind) \(confidence) „\(label)“")
                }
            }
        }
        XCTAssertEqual(SafetyRules.finalVerdict(analysis(bar, kind: "packaged", confidence: "medium", label: "Zutaten: Haferflocken, Honig")), .caution)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis(bar, dish: "Knusperix", kind: "packaged", confidence: "high",
                                                          label: "Zutaten: Haferflocken 45 %, Honig, Sonnenblumenöl. Kann Spuren von Fisch enthalten.")), .ok)
    }

    func testTheLabelItselfIsChecked() {
        let read = analysis([item("Haferflocken")], kind: "label", confidence: "high", label: "Zutaten: Haferflocken, Zorbelextrakt")
        XCTAssertEqual(SafetyRules.finalVerdict(read), .caution)
        XCTAssertEqual(ResultHeadline.key(read, verdict: .caution), "act.ask")
        XCTAssertTrue(SafetyRules.reason(read, verdict: .caution).contains("zorbelextrakt"))
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Haferflocken")], kind: "label", confidence: "high", label: "Zutaten: Haferflocken, Rum")), .avoid)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Milch")], kind: "label", confidence: "high", label: "Zutaten: Rohmilch, Salz")), .avoid)
    }

    // MARK: Zufall

    /// Nie „Passt“ bei etwas Unbekanntem, Unsicherem oder ohne gelesene Zutaten, gleich was KI und Antworten sagen.
    func testRandomNeverGreenWhenUnknownUnsureOrUnread() {
        var seed: UInt64 = 20_261_228
        func next(_ bound: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(bound))
        }
        func pick<Element>(_ list: [Element]) -> Element { list[next(list.count)] }
        let good = ["Reis", "Apfel", "Brokkoli", "pain", "arroz", "riso", "ryż", "appel", "Butter", "Zucker", "milk", "Olivenöl"]
        let open = Lexicon.entries.filter { $0.verdict != .ok }.compactMap(\.keywords.first)
        // Kunstwörter aus Silben, die in keiner der acht Sprachen vorkommen.
        func invented() -> String { (0..<3).map { _ in pick(["zorb", "quax", "vlip", "drumm", "xyll", "krunz", "plov", "wubb"]) }.joined() }
        let states = ["ok", "caution", "avoid"]
        var greens = 0
        for round in 0..<4_000 {
            var names = (0...next(3)).map { _ in pick(good) }
            let hasUnknown = next(3) == 0
            if hasUnknown { names.insert(next(2) == 0 ? invented() : "\(pick(good)) mit \(invented())", at: next(names.count + 1)) }
            let hasRemedy = next(6) == 0
            if hasRemedy { names.append(pick(remedies)) }
            if next(4) == 0 { names.append(pick(open)) }
            // Meist meldet die KI „ok“: Das ist der gefährliche Fall.
            let items = names.map { item($0, next(3) == 0 ? pick(states) : "ok", question: next(3) == 0 ? "Alles gut?" : "", yes: pick(states), no: pick(states)) }
            let kind = pick(["dish", "drink", "packaged", "label", "menu"])
            let confidence = pick(["high", "medium", "low"])
            let isRead = next(2) == 0
            let check = analysis(items, dish: pick(["Teller", "Reis", "Frühstück"]), kind: kind, confidence: confidence,
                                 label: isRead ? "Zutaten: Reis, Salz" : pick(["", "Zutaten: Reis…"]), verdict: next(4) == 0 ? "caution" : "ok")
            var answers = best(check)
            for key in answers.keys.sorted() where next(3) == 0 { answers[key] = next(2) == 0 }
            let verdict = SafetyRules.finalVerdict(check, answers: answers)
            if verdict == .ok { greens += 1 }
            let isPackage = kind == "packaged" || kind == "label"
            // Vitamin A oder Folsäure sind auf einer Packung Zutat (Margarine, Mehl), kein Mittel: siehe `Remedies.isRemedy(ingredient:)`.
            let isRemedy = hasRemedy && (!isPackage || names.contains { Remedies.isRemedy(ingredient: $0) })
            if hasUnknown || isRemedy || confidence == "low" || (isPackage && (confidence != "high" || !isRead)) {
                XCTAssertNotEqual(verdict, .ok, "Runde \(round): \(names) \(kind) \(confidence)")
            }
        }
        XCTAssertGreaterThan(greens, 100, "Der Test muss auch Grün sehen, sonst prüft er nichts")
    }

    // MARK: T2 Ohne Adresse des Dienstes

    func testNoExampleAsOwnResultWithoutAService() throws {
        XCTAssertNil(BauchgefuehlApp.demoResult(isScreenshot: false), "Ohne Beispiel meldet der Kern einen Fehler und zählt nichts")
        XCTAssertNotNil(BauchgefuehlApp.demoResult(isScreenshot: true))
        XCTAssertTrue(AppRecipe.ownCoreKeys.contains("error.notConfigured"))
        XCTAssertEqual(AppRecipe.coreTexts["error.notConfigured"], T("core.error.notConfigured"))
        for code in AppLanguage.supported { _ = try text(code, "core.error.notConfigured") }
    }

    // MARK: T3 Sperrbildschirm

    func testLockScreenIsNeutralByDefault() throws {
        let name = "bauch.nachpruefung.tests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        XCTAssertFalse(ReminderText.isDetailed(defaults), "ab Werk aus")
        for kind in Appointment.kinds {
            XCTAssertEqual(ReminderText.title(T("appt.\(kind)"), detailed: false), T("rem.neutral.title"), kind)
            XCTAssertEqual(ReminderText.title(T("appt.\(kind)"), detailed: true), T("appt.\(kind)"), kind)
        }
        XCTAssertEqual(ReminderText.supplement(detailed: false), T("rem.neutral"))
        XCTAssertEqual(ReminderText.supplement(detailed: true), T("rem.supplement"))
        XCTAssertTrue(DataEraser.keys.contains(ReminderText.detailsKey))
        XCTAssertEqual(try text("de", "rem.neutral"), "Erinnerung für heute")
        for code in AppLanguage.supported {
            let shown = try ["rem.neutral.title", "rem.neutral", "appt.reminder.body", "appt.reminder.today"].map { try text(code, $0).lowercased() }.joined(separator: " ")
            for kind in Appointment.kinds { XCTAssertFalse(shown.contains(try text(code, "appt.\(kind)").lowercased()), "\(code) \(kind)") }
            for word in ["fol", "iod", "jod", "yod", "baby", "schwanger", "pregnan", "grossesse", "embaraz", "gravid", "zwanger", "ciąż"] {
                XCTAssertFalse(shown.contains(word), "\(code): \(word)")
            }
        }
    }

    // MARK: Kleineres

    func testPrivacyManifestNamesFileTimestamps() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let stamp = types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(stamp?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    /// Wo die Sommerzeit um Mitternacht beginnt, hat der Tag keine 0 Uhr; die Woche darf trotzdem nicht springen.
    func testDaysAreRightOnTheDayTheClocksChange() throws {
        for zone in ["Africa/Cairo", "America/Santiago", "America/Asuncion", "America/Havana", "Asia/Beirut", "Atlantic/Azores", "Europe/Berlin", "America/New_York"] {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
            let due = try XCTUnwrap(CalendarDay.date("2028-01-15", calendar: calendar))
            var last: Int?
            for offset in 0..<400 {
                let first = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12)))
                let now = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: first))
                let left = Pregnancy.daysUntilDue(due, now: now, calendar: calendar)
                if let last { XCTAssertEqual(left, last - 1, "\(zone) \(CalendarDay.string(now, calendar: calendar))") }
                last = left
            }
        }
    }

    func testStorageTextsMentionTheBackup() throws {
        let word = ["de": "sicherung", "en": "backup", "fr": "sauvegarde", "es": "copia de seguridad", "it": "backup", "pt": "cópia de segurança", "nl": "reservekopie", "pl": "kopii zapasowej"]
        for code in AppLanguage.supported {
            for key in ["profile.due.footer", "bump.footer"] { XCTAssertTrue(try text(code, key).lowercased().contains(try XCTUnwrap(word[code])), "\(code) \(key)") }
            // K7: ruhiger Satz zum laufenden Abo auf der ersten Seite nach dem Ende.
            _ = try text(code, "closing.sub")
        }
        XCTAssertTrue(ClosingView.showsSubscription(isPremium: true))
        XCTAssertFalse(ClosingView.showsSubscription(isPremium: false))
    }

    func testMoreEmergencyNumbers() {
        XCTAssertEqual(Warning.emergencyNumber(region: "TR"), "112")
        XCTAssertEqual(Warning.emergencyNumber(region: "RS"), "194")
        XCTAssertEqual(Warning.emergencyNumber(region: "MK"), "194")
        XCTAssertEqual(Warning.emergencyNumber(region: "BA"), "124")
        XCTAssertEqual(Warning.emergencyNumber(region: "JP"), "119")
        XCTAssertNil(Warning.emergencyNumber(region: "XX"), "ohne Quelle keine Nummer")
    }
}
