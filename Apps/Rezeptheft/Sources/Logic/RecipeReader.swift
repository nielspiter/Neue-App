import Foundation

/// Ein gelesenes, noch nicht gespeichertes Rezept (Prüfansicht vor dem Speichern).
struct RecipeDraft: Equatable, Sendable {
    var title: String = ""
    var sourceURL: String?
    var sourceName: String?
    var servings: Int = 2
    /// false = die Portionen standen nicht in der Quelle (Prüfansicht bittet um einen Blick darauf).
    var servingsKnown: Bool = true
    var minutes: Int?
    var ingredients: [String] = []
    var steps: [String] = []
    var imageURL: String?
    var imageData: Data?
    /// Woher: web, social, text, photo, screenshot, manual
    var origin: String = "manual"
    /// Beim Prüfen festgelegtes Zeichnungs-Motiv (`DishMotif.rawValue`); leer = noch nicht festgelegt.
    var dishMotif: String = ""
    /// Von wem das Rezept ist („Oma“), frei eingetragen. Leer = nicht angegeben.
    var person: String = ""
    /// Angabe zur Menge, die keine Portionenzahl ist („1 Springform (26 cm)“), für die Rückfrage.
    var yieldText: String?
    /// Zutatenzeilen, die das Foto nur undeutlich hergab.
    var doubtful: Set<String> = []

    var parsedIngredients: [IngredientLine] { ingredients.map(IngredientParser.parse) }
    var uncertainCount: Int { parsedIngredients.filter { !$0.confident && $0.isFood }.count }
    var isUsable: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && (!ingredients.isEmpty || !steps.isEmpty) }
}

/// Liest Rezepte ohne Server: maschinenlesbare Rezeptdaten der Webseite (schema.org „Recipe“ in JSON-LD),
/// sonst Seitentitel und Beschreibung (z. B. Bildunterschrift eines Beitrags) als Text.
enum RecipeReader {

    // MARK: Webseite

    /// Liest ein Rezept aus dem HTML einer Seite. `nil`, wenn nichts Brauchbares gefunden wurde.
    static func parseHTML(_ html: String, url: URL?) -> RecipeDraft? {
        let host = url?.host?.replacingOccurrences(of: "www.", with: "")
        for block in jsonLDBlocks(html) {
            guard let data = block.data(using: .utf8),
                  let parsed = readJSON(data, text: block),
                  let recipe = findRecipe(parsed) else { continue }
            var draft = Self.draft(from: recipe)
            draft.sourceURL = url?.absoluteString
            draft.sourceName = host
            draft.origin = isSocial(host) ? "social" : "web"
            if draft.title.isEmpty { draft.title = metaContent(html, property: "og:title") ?? "" }
            if draft.imageURL == nil { draft.imageURL = metaContent(html, property: "og:image") }
            if draft.isUsable { return draft }
        }
        // Kein Rezept-Block: Beschreibung (Bildunterschrift) als Text lesen.
        guard let text = pageText(html, host: host), text.count > 40 else { return nil }
        let draft = pageDraft(html, text: text, url: url, host: host)
        if draft.isUsable && !draft.ingredients.isEmpty { return draft }
        return nil
    }

    /// Was eine Seite ohne vollständiges Rezept trotzdem hergibt: Titel, Bild und Beschreibung bzw. Bildunterschrift
    /// (als Zutaten/Schritte gelesen; sonst jede Zeile als Schritt). Für „Trotzdem prüfen“.
    static func partialHTML(_ html: String, url: URL?) -> RecipeDraft {
        let host = url?.host?.replacingOccurrences(of: "www.", with: "")
        let text = pageText(html, host: host) ?? ""
        var draft = pageDraft(html, text: text, url: url, host: host)
        if draft.ingredients.isEmpty && draft.steps.isEmpty { draft.steps = textLines(text) }
        return draft
    }

    /// Entwurf aus dem Fließtext einer Seite. Bei Beiträgen (Instagram, TikTok, YouTube) steht der Titel in der Bildunterschrift.
    private static func pageDraft(_ html: String, text: String, url: URL?, host: String?) -> RecipeDraft {
        let social = isSocial(host)
        let pageTitle = metaContent(html, property: "og:title") ?? tagContent(html, tag: "title")
        let useTitle = !social || (host ?? "").contains("youtu")
        let title = useTitle ? pageTitle.map { cleanPageTitle($0) } : nil
        var draft = RecipeDraft()
        if !text.isEmpty { draft = parseText((title.map { $0 + "\n" } ?? "") + text) }
        if let title, !title.isEmpty { draft.title = title }
        draft.sourceURL = url?.absoluteString
        draft.sourceName = host
        draft.imageURL = metaContent(html, property: "og:image")
        draft.origin = social ? "social" : "web"
        return draft
    }

    /// Text einer Seite: bei YouTube und TikTok die vollständige Beschreibung aus den Seitendaten, sonst die Kurzbeschreibung;
    /// bei Instagram ohne den Vorsatz „123 likes, 4 comments - name on …:“.
    static func pageText(_ html: String, host: String?) -> String? {
        let h = host ?? ""
        let meta = metaContent(html, property: "og:description") ?? metaContent(html, name: "description")
        if h.contains("youtu"), let full = jsonString(html, key: "shortDescription"), full.count > (meta?.count ?? 0) { return full }
        if h.contains("tiktok"), let full = jsonString(html, key: "desc"), full.count > (meta?.count ?? 0) { return full }
        guard let text = meta else { return nil }
        return isSocial(host) ? caption(text) : text
    }

    /// „1.234 likes, 5 comments - name on May 1, 2026: "Zitronenpasta …"“ → nur die Bildunterschrift.
    static func caption(_ text: String) -> String {
        guard let open = text.range(of: #":\s*["“„]"#, options: .regularExpression),
              text.distance(from: text.startIndex, to: open.lowerBound) < 160 else { return text }
        var inner = String(text[open.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        if inner.hasSuffix(".") , let last = inner.dropLast().last, "\"”“".contains(last) { inner = String(inner.dropLast()) }
        if let last = inner.last, "\"”“".contains(last) { inner = String(inner.dropLast()) }
        return inner.isEmpty ? text : inner
    }

    /// Textwert aus eingebetteten Seitendaten, z. B. "shortDescription":"…" (mit den üblichen Umschreibungen \n, \").
    static func jsonString(_ html: String, key: String) -> String? {
        guard let start = html.range(of: "\"\(key)\":\"") else { return nil }
        var raw = ""
        var escaped = false
        for ch in html[start.upperBound...].prefix(20_000) {
            if escaped { raw.append(ch); escaped = false; continue }
            if ch == "\\" { raw.append(ch); escaped = true; continue }
            if ch == "\"" {
                guard let data = "\"\(raw)\"".data(using: .utf8),
                      let value = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) as? String else { return nil }
                return value.isEmpty ? nil : value
            }
            raw.append(ch)
        }
        return nil
    }

    /// Liest einen Datenblock; manche Seiten schreiben echte Zeilenumbrüche in die Texte, dann noch einmal ohne Steuerzeichen.
    private static func readJSON(_ data: Data, text: String) -> Any? {
        if let json = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) { return json }
        let plain = String(text.map { ch -> Character in
            guard let first = ch.unicodeScalars.first, first.value < 0x20 else { return ch }
            return " "
        })
        guard let cleaned = plain.data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: cleaned, options: [.fragmentsAllowed])
    }

    /// Nicht leere Zeilen eines Textes (höchstens 40), z. B. als Schritte zum Nachbearbeiten.
    static func textLines(_ text: String) -> [String] {
        let lines = text.replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
            .map { IngredientParser.cleanLine($0) }
            .filter { !$0.isEmpty }
        return Array(lines.prefix(40))
    }

    static let socialHosts = ["instagram.com", "tiktok.com", "youtube.com", "youtu.be", "pinterest.", "facebook.com", "fb.watch", "threads.net"]

    static func isSocial(_ host: String?) -> Bool {
        guard let h = host else { return false }
        return socialHosts.contains { h.contains($0) }
    }

    /// Inhalte aller <script type="application/ld+json">-Blöcke.
    static func jsonLDBlocks(_ html: String) -> [String] {
        var out: [String] = []
        var search = html.startIndex
        while let open = html.range(of: "application/ld+json", options: .caseInsensitive, range: search..<html.endIndex),
              let tagEnd = html.range(of: ">", range: open.upperBound..<html.endIndex),
              let close = html.range(of: "</script>", options: .caseInsensitive, range: tagEnd.upperBound..<html.endIndex) {
            var block = String(html[tagEnd.upperBound..<close.lowerBound])
            for wrapper in ["//<![CDATA[", "<![CDATA[", "//]]>", "]]>", "<!--", "-->"] {
                block = block.replacingOccurrences(of: wrapper, with: "")
            }
            out.append(block.trimmingCharacters(in: .whitespacesAndNewlines))
            search = close.upperBound
        }
        return out
    }

    /// Sucht ein Objekt mit "@type": "Recipe" (auch in Listen, "@graph", "mainEntity").
    static func findRecipe(_ json: Any) -> [String: Any]? {
        if let dict = json as? [String: Any] {
            if isRecipeType(dict["@type"]) { return dict }
            for key in ["@graph", "mainEntity", "mainEntityOfPage", "itemListElement", "item"] {
                if let inner = dict[key], let found = findRecipe(inner) { return found }
            }
        } else if let list = json as? [Any] {
            for item in list { if let found = findRecipe(item) { return found } }
        }
        return nil
    }

    static func isRecipeType(_ value: Any?) -> Bool {
        if let s = value as? String { return s.lowercased().hasSuffix("recipe") }
        if let list = value as? [Any] { return list.contains { isRecipeType($0) } }
        return false
    }

    static func draft(from r: [String: Any]) -> RecipeDraft {
        var d = RecipeDraft()
        d.title = shortTitle(decodeEntities(string(r["name"]) ?? string(r["headline"]) ?? ""))
        d.ingredients = strings(r["recipeIngredient"] ?? r["ingredients"]).map { plainLine($0) }
            .filter { !$0.isEmpty }
        d.steps = instructions(r["recipeInstructions"]).map { plainLine($0) }
            .filter { !$0.isEmpty }
        let yields = strings(r["recipeYield"] ?? r["yield"]) + [string(r["recipeYield"] ?? r["yield"])].compactMap { $0 }
        // „["1", "1 Springform"]“: Steht eine Angabe mit Wörtern da, entscheidet nur sie; die nackte Zahl sagt nicht, was sie zählt.
        let worded = yields.filter { $0.contains(where: \.isLetter) }
        let yield = (worded.isEmpty ? yields : worded).compactMap { servings($0) }.first
        d.servings = yield ?? 2
        d.servingsKnown = yield != nil
        if yield == nil { d.yieldText = (worded.isEmpty ? yields : worded).map { plainLine($0) }.first { !$0.isEmpty } }
        d.minutes = minutes(string(r["totalTime"])) ?? sumMinutes(string(r["prepTime"]), string(r["cookTime"]))
        d.imageURL = image(r["image"])
        return d
    }

    /// Text ohne Auszeichnung in einer Zeile.
    private static func plainLine(_ s: String) -> String {
        let text = stripTags(decodeEntities(s)).replacingOccurrences(of: "\n", with: " ")
        return IngredientParser.cleanLine(text)
    }

    static func string(_ v: Any?) -> String? {
        if let s = v as? String { return s }
        if let n = v as? NSNumber { return n.stringValue }
        if let list = v as? [Any] { return list.compactMap { string($0) }.first }
        if let dict = v as? [String: Any] { return string(dict["text"] ?? dict["name"] ?? dict["@value"]) }
        return nil
    }

    static func strings(_ v: Any?) -> [String] {
        if let s = v as? String { return s.components(separatedBy: "\n") }
        if let list = v as? [Any] { return list.compactMap { string($0) } }
        return []
    }

    /// Schritte aus Text, Liste von Texten, HowToStep oder HowToSection.
    static func instructions(_ v: Any?) -> [String] {
        if let s = v as? String {
            let plain = stripTags(s.replacingOccurrences(of: "<br", with: "\n<br").replacingOccurrences(of: "</p>", with: "\n</p>")
                .replacingOccurrences(of: "</li>", with: "\n</li>"))
            return plain.components(separatedBy: "\n")
        }
        if let list = v as? [Any] {
            return list.flatMap { item -> [String] in
                if let s = item as? String { return [s] }
                if let dict = item as? [String: Any] {
                    if let inner = dict["itemListElement"] { return section(string(dict["name"]), instructions(inner)) }
                    if let t = string(dict["text"] ?? dict["name"]) { return [t] }
                }
                return []
            }
        }
        if let dict = v as? [String: Any] { return instructions(dict["itemListElement"] ?? dict["text"]) }
        return []
    }

    /// Name eines Abschnitts („Für die Soße“) vor seinen ersten Schritt setzen, wenn der Schritt ihn nicht schon nennt.
    private static func section(_ name: String?, _ steps: [String]) -> [String] {
        let title = (name ?? "").trimmingCharacters(in: CharacterSet(charactersIn: ": \n"))
        guard !title.isEmpty, let index = steps.firstIndex(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }),
              !stepHeaders.contains(title.lowercased()), !steps[index].localizedCaseInsensitiveContains(title) else { return steps }
        var out = steps
        out[index] = title + ": " + steps[index].trimmingCharacters(in: .whitespacesAndNewlines)
        return out
    }

    /// Portionenzahl aus „4“, „4 Portionen“, „serves 4-6“. „1 Springform“, „26 cm“ und „100 Plätzchen“ sind keine: nil, die Prüfansicht fragt.
    static func servings(_ v: Any?) -> Int? {
        guard let s = string(v)?.lowercased() else { return nil }
        let words = s.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        guard !words.isEmpty else { return nil }
        if words.allSatisfy({ Int($0) != nil }) {
            guard let n = words.first.flatMap({ Int($0) }), (1...50).contains(n) else { return nil }
            return n
        }
        return servingsHint(s)
    }

    /// ISO-8601-Dauer „PT1H15M“ → 75.
    static func minutes(_ iso: String?) -> Int? {
        guard let raw = iso, !raw.isEmpty else { return nil }
        let s = raw.uppercased()
        guard s.hasPrefix("P") else {
            // Manche Seiten schreiben „30 Minuten“ statt der genormten Form.
            let seconds = StepTimes.find(in: raw).map(\.seconds).reduce(0, +)
            return seconds >= 60 ? seconds / 60 : nil
        }
        var total = 0
        var number = ""
        var inTime = false
        for ch in s.dropFirst() {
            if ch == "T" { inTime = true; continue }
            if ch.isNumber || ch == "." { number.append(ch); continue }
            let n = Double(number) ?? 0
            number = ""
            switch ch {
            case "D": total += Int(n * 1440)
            case "H": total += Int(n * 60)
            case "M": total += inTime ? Int(n) : 0
            case "S": total += 0
            default: break
            }
        }
        return total > 0 ? total : nil
    }

    static func sumMinutes(_ a: String?, _ b: String?) -> Int? {
        let x = minutes(a) ?? 0, y = minutes(b) ?? 0
        return x + y > 0 ? x + y : nil
    }

    static func image(_ v: Any?) -> String? {
        if let s = v as? String { return s }
        if let list = v as? [Any] { return list.compactMap { image($0) }.first }
        if let dict = v as? [String: Any] { return string(dict["url"] ?? dict["contentUrl"]) }
        return nil
    }

    static func metaContent(_ html: String, property: String? = nil, name: String? = nil) -> String? {
        guard let wanted = (property ?? name)?.lowercased() else { return nil }
        var search = html.startIndex
        while let open = html.range(of: "<meta", options: .caseInsensitive, range: search..<html.endIndex) {
            let tag = tagBody(html, from: open.upperBound)
            search = tag.end
            let attributes = tagAttributes(tag.text)
            guard attributes["property"]?.lowercased() == wanted || attributes["name"]?.lowercased() == wanted,
                  let content = attributes["content"] else { continue }
            let value = decodeEntities(content).trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty { return value }
        }
        return nil
    }

    /// Text eines Tags bis zum schließenden „>“ (ein „>“ in Anführungszeichen zählt nicht).
    private static func tagBody(_ html: String, from start: String.Index) -> (text: String, end: String.Index) {
        var quote: Character?
        var idx = start
        while idx < html.endIndex {
            let ch = html[idx]
            if let q = quote {
                if ch == q { quote = nil }
            } else if ch == "\"" || ch == "'" {
                quote = ch
            } else if ch == ">" {
                return (String(html[start..<idx]), html.index(after: idx))
            }
            idx = html.index(after: idx)
        }
        // Kein sauberes Ende (kaputtes Anführungszeichen): beim nächsten Tag weitersuchen.
        return ("", start)
    }

    private static let attributeRegex = try? NSRegularExpression(
        pattern: "([A-Za-z:_-]+)\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s\"'>]+))", options: [])

    private static func tagAttributes(_ tag: String) -> [String: String] {
        guard let regex = attributeRegex, !tag.isEmpty else { return [:] }
        var out: [String: String] = [:]
        for match in regex.matches(in: tag, options: [], range: NSRange(tag.startIndex..., in: tag)) {
            guard let nameRange = Range(match.range(at: 1), in: tag) else { continue }
            for group in 2...4 {
                if let valueRange = Range(match.range(at: group), in: tag) {
                    out[tag[nameRange].lowercased()] = String(tag[valueRange])
                    break
                }
            }
        }
        return out
    }

    static func tagContent(_ html: String, tag: String) -> String? {
        guard let open = html.range(of: "<\(tag)", options: .caseInsensitive),
              let gt = html.range(of: ">", range: open.upperBound..<html.endIndex),
              let close = html.range(of: "</\(tag)>", options: .caseInsensitive, range: gt.upperBound..<html.endIndex) else { return nil }
        let value = decodeEntities(String(html[gt.upperBound..<close.lowerBound])).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    /// Entfernt Tags. Ein einzelnes „<“ („< 5 Minuten“) ist kein Tag und bleibt stehen.
    static func stripTags(_ s: String) -> String {
        guard s.contains("<") else { return s }
        var out = ""
        var idx = s.startIndex
        while idx < s.endIndex {
            let ch = s[idx]
            let next = s.index(after: idx)
            if ch == "<", next < s.endIndex, s[next].isLetter || s[next] == "/" || s[next] == "!",
               let close = s[next...].firstIndex(of: ">") {
                let name = s[next..<close].drop(while: { $0 == "/" }).prefix(while: { $0.isLetter || $0.isNumber }).lowercased()
                if ["br", "p", "li", "ul", "ol", "div", "td", "tr"].contains(name) { out.append(" ") }
                idx = s.index(after: close)
                continue
            }
            out.append(ch)
            idx = next
        }
        return out
    }

    private static let named: [String: String] = [
        "amp": "&", "quot": "\"", "apos": "'", "lt": "<", "gt": ">", "nbsp": " ", "shy": "", "bull": "•", "middot": "·",
        "frac12": "½", "frac14": "¼", "frac34": "¾", "frac13": "⅓", "frac23": "⅔", "deg": "°", "times": "×", "frasl": "/",
        "ndash": "–", "mdash": "—", "hellip": "…", "rsquo": "’", "lsquo": "‘", "rdquo": "”", "ldquo": "“", "bdquo": "„",
        "sbquo": "‚", "laquo": "«", "raquo": "»", "euro": "€",
        "auml": "ä", "ouml": "ö", "uuml": "ü", "Auml": "Ä", "Ouml": "Ö", "Uuml": "Ü", "szlig": "ß",
        "eacute": "é", "egrave": "è", "ecirc": "ê", "euml": "ë", "agrave": "à", "aacute": "á", "acirc": "â", "atilde": "ã",
        "aring": "å", "aelig": "æ", "oelig": "œ", "ccedil": "ç", "ntilde": "ñ", "iacute": "í", "igrave": "ì", "icirc": "î",
        "iuml": "ï", "oacute": "ó", "ograve": "ò", "ocirc": "ô", "otilde": "õ", "uacute": "ú", "ugrave": "ù", "ucirc": "û",
        "Eacute": "É", "Egrave": "È", "Agrave": "À", "Ccedil": "Ç"
    ]

    private static let entityRegex = try? NSRegularExpression(pattern: "&(#[xX]?[0-9a-fA-F]{1,7}|[A-Za-z]{2,8}[0-9]{0,2});", options: [])

    /// Wandelt Umschreibungen wie „&auml;“ um; doppelt umgeschriebene Texte („&amp;frac12;“) brauchen einen zweiten Durchgang.
    static func decodeEntities(_ s: String) -> String {
        let once = decodeOnce(s)
        return once == s ? s : decodeOnce(once)
    }

    private static func decodeOnce(_ s: String) -> String {
        guard s.contains("&"), let regex = entityRegex else { return s }
        var out = ""
        var last = s.startIndex
        for match in regex.matches(in: s, options: [], range: NSRange(s.startIndex..., in: s)) {
            guard let whole = Range(match.range, in: s), let bodyRange = Range(match.range(at: 1), in: s) else { continue }
            let body = String(s[bodyRange])
            var replacement: String?
            if body.hasPrefix("#") {
                let digits = body.dropFirst()
                let code: UInt32?
                if digits.hasPrefix("x") || digits.hasPrefix("X") {
                    code = UInt32(digits.dropFirst(), radix: 16)
                } else {
                    code = UInt32(digits)
                }
                replacement = code.flatMap { Unicode.Scalar($0) }.map { String(Character($0)) }
            } else {
                replacement = named[body]
            }
            guard let text = replacement else { continue }
            out += s[last..<whole.lowerBound]
            out += text
            last = whole.upperBound
        }
        out += s[last...]
        return out
    }

    /// Seitentitel ohne Zusätze wie „ | Seitenname“ oder „ - Rezept“ am Ende (nur für Titel ganzer Webseiten).
    static func cleanPageTitle(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        for sep in [" | ", " – ", " - ", " — "] {
            if let r = t.range(of: sep, options: .backwards), t.distance(from: t.startIndex, to: r.lowerBound) >= 6 {
                t = String(t[..<r.lowerBound])
            }
        }
        return shortTitle(t)
    }

    /// Rezeptname wie geschrieben, nur auf eine brauchbare Länge gekürzt.
    static func shortTitle(_ s: String) -> String {
        let t = IngredientParser.cleanLine(s.replacingOccurrences(of: "\n", with: " "))
        return t.count > 90 ? String(t.prefix(90)).trimmingCharacters(in: .whitespaces) + "…" : t
    }

    // MARK: Text (eingefügt, Bildunterschrift, Texterkennung)

    static let ingredientHeaders = [
        "zutaten", "zutatenliste", "ingredients", "ingrédients", "ingredientes", "ingredienti", "ingrediënten", "składniki",
        "du brauchst", "sie brauchen", "you need", "you will need"
    ]
    static let stepHeaders = [
        "zubereitung", "anleitung", "so geht's", "so gehts", "so geht’s", "so wird's gemacht", "so wird’s gemacht", "schritte",
        "instructions", "method", "directions", "steps", "preparation", "how to make it",
        "préparation", "étapes", "instructions de préparation", "réalisation", "preparación", "elaboración", "instrucciones", "pasos",
        "preparazione", "procedimento", "istruzioni", "bereiding", "bereidingswijze", "werkwijze", "przygotowanie",
        "sposób przygotowania", "wykonanie", "modo de preparo", "modo de preparação", "preparação", "instruções"
    ]

    private enum Section { case none, ingredients, steps }

    /// Überschrift „Zutaten …“ bzw. „Zubereitung …“ und der Text, der in derselben Zeile nach dem Doppelpunkt folgt.
    private static func header(_ line: String) -> (section: Section, rest: String)? {
        let lower = line.lowercased()
        for (section, words) in [(Section.ingredients, ingredientHeaders), (Section.steps, stepHeaders)] {
            for word in words where lower.hasPrefix(word) {
                let after = String(line.dropFirst(word.count))
                let plain = after.trimmingCharacters(in: CharacterSet(charactersIn: ":.! "))
                if plain.isEmpty { return (section, "") }
                if after.trimmingCharacters(in: .whitespaces).hasPrefix(":") { return (section, plain) }
                if after.hasPrefix(" "), line.count < 40 || line.hasSuffix(":") { return (section, "") }
            }
        }
        return nil
    }

    /// Liest Titel, Zutaten und Schritte aus freiem Text. Mit Überschriften („Zutaten“, „Zubereitung“) genau, sonst nach Form.
    /// Nichts geht still verloren: was nicht erkannt wird, steht vor dem ersten Schritt bei den Zutaten, danach bei den Schritten.
    /// `wrapped`: Text aus einem Bild; umbrochene Zeilen eines Schritts werden wieder zusammengefügt.
    /// `doubtful`: Zeilen, die die Texterkennung nur undeutlich gelesen hat.
    static func parseText(_ text: String, wrapped: Bool = false, doubtful: [String] = []) -> RecipeDraft {
        var d = RecipeDraft()
        d.origin = "text"
        d.servingsKnown = false
        var lines = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
            .replacingOccurrences(of: "\u{2028}", with: "\n").components(separatedBy: "\n")
            .map { IngredientParser.cleanLine($0) }
        // Bildunterschriften trennen Zutaten oft mit „•“ in einer Zeile: aufteilen.
        lines = lines.flatMap { line -> [String] in
            let parts = line.components(separatedBy: " • ")
            return parts.count > 2 ? parts.map { IngredientParser.cleanLine($0) } : [line]
        }
        // „… Zutaten: 200 g Mehl … Zubereitung: …“ in einer Zeile: vor jeder Überschrift umbrechen.
        lines = lines.flatMap { splitAtHeaders($0) }
        let startsWithIngredient = firstIsIngredient(lines)
        lines = joinColumns(lines.filter { !$0.isEmpty && !$0.hasPrefix("#") })

        let hasStepHeader = lines.contains { header($0)?.section == .steps }
        var section = Section.none
        var minutesParts = 0
        /// Zwischenüberschrift in der Zubereitung („Für die Soße:“) steht vor dem nächsten Schritt.
        var pendingHead: String?

        func addStep(_ line: String) {
            let step = stripStepNumber(line)
            guard !step.isEmpty else { return }
            if let head = pendingHead {
                d.steps.append(head + " " + step)
                pendingHead = nil
            } else if wrapped, !startsNumbered(line), let last = d.steps.last, let joined = joinWrapped(last, step) {
                d.steps[d.steps.count - 1] = joined
            } else {
                d.steps.append(step)
            }
        }

        for line in lines {
            if section != .steps, let time = timeHint(line) {
                if time.total { d.minutes = time.minutes; minutesParts = -1 }
                else if minutesParts >= 0 { minutesParts += time.minutes; d.minutes = minutesParts }
                continue
            }
            if section != .steps, let n = servingsHint(line.lowercased()), saysServings(line) {
                d.servings = n
                d.servingsKnown = true
                if isOnlyServings(line), header(line) == nil { continue }
            }
            if section != .steps, isYield(line) {
                // „Für 12 Stück“ ist keine Zutat und keine Portionenzahl: bleibt als Überschrift stehen.
                d.yieldText = line
                d.ingredients.append(line.hasSuffix(":") ? line : line + ":")
                continue
            }
            if let head = header(line) {
                section = head.section
                pendingHead = nil
                if !head.rest.isEmpty {
                    if section == .steps { addStep(head.rest) }
                    else if !isOnlyServings(head.rest) { d.ingredients += splitInline(head.rest) }
                }
                continue
            }
            if d.title.isEmpty, section == .none, d.ingredients.isEmpty || d.yieldText != nil, !startsWithIngredient,
               IngredientParser.parse(line).unit == nil {
                d.title = shortTitle(line)
                if line.count <= 90 { continue } // sonst steht im Titel nur der Anfang: ganze Zeile unten behalten
            }
            // „180 °C 60 Min.“ zwischen den Zutaten ist eine Angabe zum Backen: bleibt als Schritt stehen.
            if section != .steps, IngredientParser.isHeatOrTime(line) {
                addStep(line)
                continue
            }
            let isHead = line.count < 40 && (line.hasSuffix(":") || isSubhead(line))
            switch section {
            case .ingredients, .none:
                if startsNumbered(line) {
                    let rest = stripStepNumber(line)
                    if IngredientParser.parse(rest).unit != nil {
                        d.ingredients.append(rest)
                    } else {
                        if section == .ingredients || !d.ingredients.isEmpty { section = .steps }
                        addStep(line)
                    }
                } else if isHead {
                    // „Für den Teig:“ gliedert die Zutaten und bleibt als Überschrift stehen.
                    d.ingredients.append(line.hasSuffix(":") ? line : line + ":")
                } else if isSentence(line, loose: section == .none && !d.ingredients.isEmpty) {
                    if !d.ingredients.isEmpty { section = .steps }
                    addStep(line)
                } else if wrapped, let last = d.ingredients.last, continuesIngredient(last, line) {
                    d.ingredients[d.ingredients.count - 1] = last + " " + line
                } else {
                    d.ingredients.append(line)
                }
            case .steps:
                if isHead { pendingHead = line } else if looksLikeIngredient(line) && !hasStepHeader {
                    d.ingredients.append(line)
                } else {
                    addStep(line)
                }
            }
        }
        if let head = pendingHead { d.steps.append(head) }
        if d.title.isEmpty { d.title = T("draft.untitled") }
        let unclear = doubtful.map { IngredientParser.cleanLine($0) }.filter { !$0.isEmpty }
        d.doubtful = Set(d.ingredients.filter { line in unclear.contains { line.contains($0) } })
        return d
    }

    /// Text ohne Titel: Die erste Zeile ist schon eine Zutat („4 Eier“). „3 Bohnen Eintopf“ mit Leerzeile danach ist ein Titel.
    private static func firstIsIngredient(_ lines: [String]) -> Bool {
        guard let index = lines.firstIndex(where: { !$0.isEmpty }) else { return false }
        let parsed = IngredientParser.parse(lines[index])
        guard parsed.quantity != nil, servingsHint(lines[index].lowercased()) == nil else { return false }
        if parsed.unit != nil || parsed.name.split(separator: " ").count == 1 { return true }
        return index + 1 < lines.count && !lines[index + 1].isEmpty && IngredientParser.parse(lines[index + 1]).quantity != nil
    }

    /// „Für 12 Stück“, „Ergibt ca. 24 Kekse“, „Für 1 Springform (26 cm)“.
    static func isYield(_ line: String) -> Bool {
        let words = line.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        let starts: Set<String> = ["für", "ergibt", "macht", "reicht", "for", "makes", "yield", "yields", "pour", "donne", "para", "rinde", "per", "voor", "dla", "na", "rende"]
        let fillers: Set<String> = ["für", "ca", "etwa", "about", "circa", "environ", "approx", "around", "ongeveer", "około", "unos", "unas", "cerca", "de", "di", "for", "pour", "para", "per", "voor"]
        guard words.count <= 8, let first = words.first, starts.contains(first), !line.hasSuffix(".") else { return false }
        let rest = words.dropFirst().drop(while: { fillers.contains($0) })
        guard let number = rest.first, NumberReader.integer(number) != nil, rest.count > 1, servingsHint(line.lowercased()) == nil,
              !IngredientParser.isHeatOrTime(line), StepTimes.find(in: line).isEmpty else { return false }
        let unit = rest.dropFirst().first.flatMap { MeasureUnit.words[$0] }
        return unit == nil || unit == .piece
    }

    /// Mengenspalte und Zutatenspalte eines Kochbuchs wieder zusammenführen: „250 g“ / „Mehl“ → „250 g Mehl“. Steht die ganze Spalte
    /// untereinander, nur bei gleich vielen Zeilen; sonst bleiben die Mengen allein stehen und werden nachgefragt.
    static func joinColumns(_ lines: [String]) -> [String] {
        func isName(_ line: String) -> Bool {
            !NumberReader.hasNumber(line) && line.split(separator: " ").count <= 4 && !line.hasSuffix(":") && !line.hasSuffix(".") && header(line) == nil
                && line.contains(where: \.isLetter)
        }
        var out: [String] = []
        var index = 0
        var joined = false
        while index < lines.count {
            var amounts = index
            var hasUnit = joined
            while amounts < lines.count, let amount = IngredientParser.amountOnly(lines[amounts]) {
                if amount.unit != nil { hasUnit = true }
                amounts += 1
            }
            let count = amounts - index
            guard count > 0, hasUnit else {
                if count > 0 { out += lines[index..<amounts]; index = amounts } else { out.append(lines[index]); index += 1 }
                joined = false
                continue
            }
            let names = lines[amounts...].prefix(while: isName)
            guard count == 1 ? !names.isEmpty : names.count == count else {
                out += lines[index..<amounts]
                index = amounts
                joined = false
                continue
            }
            for offset in 0..<count { out.append(lines[index + offset] + " " + lines[amounts + offset]) }
            index = amounts + count
            joined = true
        }
        return out
    }

    /// „Für den Teig“, „For the sauce“ ohne Doppelpunkt.
    private static func isSubhead(_ line: String) -> Bool {
        let lower = line.lowercased()
        let starts = ["für den ", "für die ", "für das ", "for the ", "pour la ", "pour le ", "per la ", "per il ", "para la ", "para el ",
                      "para o ", "para a ", "voor de ", "voor het "]
        return starts.contains { lower.hasPrefix($0) } && line.split(separator: " ").count <= 4
            && !line.contains(where: { $0.isNumber || $0 == "." })
    }

    private static let headerBreak: NSRegularExpression? = {
        let words = (ingredientHeaders + stepHeaders).sorted { $0.count > $1.count }
            .map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
        return try? NSRegularExpression(pattern: "\\s+(?=(?:" + words + ")\\s*:)", options: [.caseInsensitive])
    }()

    private static func splitAtHeaders(_ line: String) -> [String] {
        guard line.contains(":"), let regex = headerBreak else { return [line] }
        let whole = NSRange(line.startIndex..., in: line)
        return regex.stringByReplacingMatches(in: line, options: [], range: whole, withTemplate: "\n")
            .components(separatedBy: "\n")
    }

    /// „200 g Mehl, 3 Eier, 1 Prise Salz“ in einer Zeile → drei Zutaten (nur an Kommas, nach denen eine neue Menge beginnt).
    static func splitInline(_ text: String) -> [String] {
        let marked = text.replacingOccurrences(of: #"[,;]\s+(?=[\d½¼¾⅓⅔⅛])(?!\d+(?:[.,]\d+)?\s?%)"#, with: "\n", options: .regularExpression)
        return marked.components(separatedBy: "\n").map { IngredientParser.cleanLine($0) }.filter { !$0.isEmpty }
    }

    /// „1.“, „2)“, „Schritt 3“ am Zeilenanfang.
    static func startsNumbered(_ line: String) -> Bool {
        line.range(of: #"^(?:(?:schritt|step|étape|paso|passo|stap|krok)\s+)?\d{1,2}\s?[.):](?:\s|$)"#,
                   options: [.regularExpression, .caseInsensitive]) != nil
            || line.range(of: #"^(?:schritt|step|étape|paso|passo|stap|krok)\s+\d{1,2}\b"#,
                          options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// Ein ganzer Satz (Schritt) statt einer Zutat. `loose`: ohne Überschriften, nach den Zutaten, reicht schon ein längerer Satz.
    static func isSentence(_ line: String, loose: Bool = false) -> Bool {
        let parsed = IngredientParser.parse(line)
        guard parsed.unit == nil, parsed.quantity == nil else { return line.count > 110 }
        let words = line.split(separator: " ").count
        if let last = line.last, ".!".contains(last), words > 3, line.count > 25 { return true }
        return line.count > 60 || (loose && line.count > 25 && words > 5)
    }

    /// Umbrochene Zeile an den vorigen Schritt hängen; nil, wenn dort schon ein Satz zu Ende ist.
    static func joinWrapped(_ last: String, _ next: String) -> String? {
        guard let end = last.last, !".!?:".contains(end) else { return nil }
        if end == "-", let first = next.first, first.isLowercase { return String(last.dropLast()) + next }
        return last + " " + next
    }

    private static func continuesIngredient(_ last: String, _ line: String) -> Bool {
        guard let first = line.first, IngredientParser.parse(line).quantity == nil else { return false }
        let openBracket = last.filter { $0 == "(" }.count > last.filter { $0 == ")" }.count
        return openBracket || last.hasSuffix(",") || (first.isLowercase && last.count > 18)
    }

    private static let servingWords: Set<String> = [
        "portion", "portionen", "port", "personen", "person", "pers", "leute", "serves", "servings", "serving", "people", "persons", "portions",
        "personnes", "personne", "parts", "raciones", "ración", "porciones", "personas", "comensales", "porzioni", "porzione", "persone",
        "porcje", "porcji", "porcja", "osób", "osoby", "osoba", "porções", "porção", "doses", "pessoas", "porties", "portie"
    ]

    private static let servingFillers: Set<String> = [
        "für", "for", "pour", "para", "per", "voor", "dla", "na", "ergibt", "reicht", "macht", "makes", "yield", "yields", "rende", "rend",
        "ca", "etwa", "about", "circa", "environ", "bis", "to", "à", "a", "das", "rezept", "ist", "recipe", "dosi", "zutaten", "o", "or",
        "oder", "ingredients"
    ]

    /// „für 4 Personen“, „4 Portionen“, „serves 4“, „Zutaten für 4 Personen“ → 4
    static func servingsHint(_ lower: String) -> Int? {
        guard lower.count < 60 else { return nil }
        let words = lower.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        guard words.contains(where: { servingWords.contains($0) }) else { return nil }
        // Die Zahl steht direkt bei der Angabe („4 Portionen“, „4-6 Personen“, „serves 4“), nicht irgendwo im Satz.
        for (i, word) in words.enumerated() where servingWords.contains(word) {
            var j = i - 1
            var found: Int?
            while j >= 0, i - j <= 3, let n = NumberReader.integer(words[j]).flatMap({ words[j].count > 1 || Int(words[j]) != nil ? $0 : nil }) ?? (["bis", "to", "à", "a", "o", "oder", "or"].contains(words[j]) ? -1 : nil) {
                if n > 0 { found = n }
                j -= 1
            }
            if found == nil, i + 1 < words.count { found = NumberReader.integer(words[i + 1]) }
            if let n = found { return n <= 50 ? n : nil }
        }
        return nil
    }

    /// „1 Portion Reis“ ist eine Zutat, „Kuchen für 4 Personen“ eine Angabe zur Menge.
    private static func saysServings(_ line: String) -> Bool {
        if isOnlyServings(line) { return true }
        let words = Set(line.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init))
        return !words.isDisjoint(with: ["für", "for", "pour", "para", "per", "voor", "dla", "serves", "ergibt", "makes"])
    }

    /// Die Zeile sagt nur, für wie viele das Rezept ist (dann ist sie keine Zutat).
    static func isOnlyServings(_ line: String) -> Bool {
        let words = line.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        return words.allSatisfy { NumberReader.integer($0) != nil || servingWords.contains($0) || servingFillers.contains($0) }
    }

    /// „Zubereitungszeit: 30 Minuten“, „Prep time 10 min“, „Gesamt: 1 Std.“ → Minuten.
    static func timeHint(_ line: String) -> (minutes: Int, total: Bool)? {
        guard line.count < 60 else { return nil }
        let times = StepTimes.find(in: line)
        let seconds = times.map(\.seconds).reduce(0, +)
        guard seconds >= 60 else { return nil }
        var rest = line.lowercased()
        for time in times { rest = rest.replacingOccurrences(of: time.text.lowercased(), with: " ") }
        let words = rest.split(whereSeparator: { !$0.isLetter }).map(String.init)
        let marked = words.filter { word in timeMarks.contains { word.contains($0) } }
        // Bleibt mehr als ein unbekanntes Wort übrig, ist es ein Satz und keine Zeitangabe.
        let unknown = words.filter { word in !marked.contains(word) && !timeFillers.contains(word) }
        guard !marked.isEmpty, unknown.count <= 1 else { return nil }
        return (seconds / 60, words.contains { $0.hasPrefix("gesamt") || $0.hasPrefix("total") || $0.hasPrefix("totaal") })
    }

    private static let timeMarks = [
        "zeit", "time", "temps", "tiempo", "tempo", "tijd", "czas", "gesamt", "total", "totaal", "dauer", "duur", "durée", "durata",
        "zubereitung", "vorbereitung", "préparation", "preparación", "preparazione", "preparação", "przygotowan", "bereiding",
        "cuisson", "cocción", "cottura"
    ]
    private static let timeFillers: Set<String> = [
        "ca", "etwa", "about", "circa", "environ", "de", "di", "do", "of", "prep", "cook", "cooking", "und", "and", "plus", "pieczenia",
        "gotowania", "preparo"
    ]

    static func looksLikeIngredient(_ line: String) -> Bool {
        guard line.count <= 80, !line.hasSuffix(".") else { return false }
        let parsed = IngredientParser.parse(line)
        return parsed.unit != nil || (parsed.quantity != nil && line.split(separator: " ").count <= 3)
    }

    static func stripStepNumber(_ line: String) -> String {
        var t = Substring(line)
        // „1.“, „1)“, „Schritt 1:“, „Step 1:“
        for prefix in ["schritt ", "step ", "étape ", "paso ", "passo ", "stap ", "krok "] where t.lowercased().hasPrefix(prefix) {
            t = t.dropFirst(prefix.count)
        }
        let digits = t.prefix(while: { $0.isNumber })
        if !digits.isEmpty, digits.count <= 2 {
            let after = t.dropFirst(digits.count)
            if let f = after.first, ".):".contains(f) { t = after.dropFirst() }
        }
        return t.trimmingCharacters(in: .whitespaces)
    }
}
