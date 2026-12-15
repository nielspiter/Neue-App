import Foundation

/// Ein gelesenes, noch nicht gespeichertes Rezept (Prüfansicht vor dem Speichern).
struct RecipeDraft: Equatable, Sendable {
    var title: String = ""
    var sourceURL: String?
    var sourceName: String?
    var servings: Int = 2
    var minutes: Int?
    var ingredients: [String] = []
    var steps: [String] = []
    var imageURL: String?
    var imageData: Data?
    /// Woher: web, social, text, photo, screenshot, manual
    var origin: String = "manual"
    /// Beim Prüfen festgelegtes Zeichnungs-Motiv (`DishMotif.rawValue`); leer = noch nicht festgelegt.
    var dishMotif: String = ""

    var parsedIngredients: [IngredientLine] { ingredients.map(IngredientParser.parse) }
    var uncertainCount: Int { parsedIngredients.filter { !$0.confident }.count }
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
                  let json = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]),
                  let recipe = findRecipe(json) else { continue }
            var draft = Self.draft(from: recipe)
            draft.sourceURL = url?.absoluteString
            draft.sourceName = host
            draft.origin = isSocial(host) ? "social" : "web"
            if draft.title.isEmpty { draft.title = metaContent(html, property: "og:title") ?? "" }
            if draft.imageURL == nil { draft.imageURL = metaContent(html, property: "og:image") }
            if draft.isUsable { return draft }
        }
        // Kein Rezept-Block: Beschreibung (Bildunterschrift) als Text lesen.
        let description = metaContent(html, property: "og:description") ?? metaContent(html, name: "description")
        let title = metaContent(html, property: "og:title") ?? tagContent(html, tag: "title")
        if let text = description, text.count > 40 {
            var draft = parseText((title.map { $0 + "\n" } ?? "") + text)
            draft.sourceURL = url?.absoluteString
            draft.sourceName = host
            draft.imageURL = metaContent(html, property: "og:image")
            draft.origin = isSocial(host) ? "social" : "web"
            if let t = title, !t.isEmpty { draft.title = cleanTitle(t) }
            if draft.isUsable { return draft }
        }
        return nil
    }

    /// Was eine Seite ohne vollständiges Rezept trotzdem hergibt: Titel, Bild und Beschreibung bzw. Bildunterschrift
    /// (als Zutaten/Schritte gelesen; sonst jede Zeile als Schritt). Für „Trotzdem prüfen“.
    static func partialHTML(_ html: String, url: URL?) -> RecipeDraft {
        let host = url?.host?.replacingOccurrences(of: "www.", with: "")
        let title = metaContent(html, property: "og:title") ?? tagContent(html, tag: "title")
        let description = metaContent(html, property: "og:description") ?? metaContent(html, name: "description")
        var draft = RecipeDraft()
        if let text = description, !text.isEmpty {
            draft = parseText((title.map { $0 + "\n" } ?? "") + text)
            if draft.ingredients.isEmpty && draft.steps.isEmpty {
                draft.steps = textLines(text)
            }
        }
        draft.title = title.map { cleanTitle($0) } ?? ""
        draft.sourceURL = url?.absoluteString
        draft.sourceName = host
        draft.imageURL = metaContent(html, property: "og:image")
        draft.origin = isSocial(host) ? "social" : "web"
        return draft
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
            out.append(String(html[tagEnd.upperBound..<close.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines))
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
        d.title = cleanTitle(decodeEntities(string(r["name"]) ?? string(r["headline"]) ?? ""))
        d.ingredients = strings(r["recipeIngredient"] ?? r["ingredients"]).map { decodeEntities(stripTags($0)) }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        d.steps = instructions(r["recipeInstructions"]).map { decodeEntities(stripTags($0)) }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        d.servings = servings(r["recipeYield"] ?? r["yield"]) ?? 2
        d.minutes = minutes(string(r["totalTime"])) ?? sumMinutes(string(r["prepTime"]), string(r["cookTime"]))
        d.imageURL = image(r["image"])
        return d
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
                    if let inner = dict["itemListElement"] { return instructions(inner) }
                    if let t = string(dict["text"] ?? dict["name"]) { return [t] }
                }
                return []
            }
        }
        if let dict = v as? [String: Any] { return instructions(dict["itemListElement"] ?? dict["text"]) }
        return []
    }

    static func servings(_ v: Any?) -> Int? {
        if let n = v as? NSNumber { return max(1, n.intValue) }
        guard let s = string(v) else { return nil }
        let digits = s.split(whereSeparator: { !$0.isNumber }).first.flatMap { Int($0) }
        return digits.map { min(max($0, 1), 50) }
    }

    /// ISO-8601-Dauer „PT1H15M“ → 75.
    static func minutes(_ iso: String?) -> Int? {
        guard let s = iso?.uppercased(), s.hasPrefix("P") else { return nil }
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
        let attr = property != nil ? "property=\"\(property!)\"" : "name=\"\(name!)\""
        guard let r = html.range(of: attr, options: .caseInsensitive) else { return nil }
        // Ganzes <meta …>-Tag um den Treffer suchen, dann content="…" lesen.
        let start = html[..<r.lowerBound].range(of: "<meta", options: [.caseInsensitive, .backwards])?.lowerBound ?? r.lowerBound
        guard let end = html.range(of: ">", range: r.upperBound..<html.endIndex)?.upperBound else { return nil }
        let tag = String(html[start..<end])
        guard let c = tag.range(of: "content=\"") else { return nil }
        let rest = tag[c.upperBound...]
        guard let q = rest.firstIndex(of: "\"") else { return nil }
        let value = decodeEntities(String(rest[..<q])).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    static func tagContent(_ html: String, tag: String) -> String? {
        guard let open = html.range(of: "<\(tag)", options: .caseInsensitive),
              let gt = html.range(of: ">", range: open.upperBound..<html.endIndex),
              let close = html.range(of: "</\(tag)>", options: .caseInsensitive, range: gt.upperBound..<html.endIndex) else { return nil }
        let value = decodeEntities(String(html[gt.upperBound..<close.lowerBound])).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    static func stripTags(_ s: String) -> String {
        var out = ""
        var inTag = false
        for ch in s {
            if ch == "<" { inTag = true; continue }
            if ch == ">" { inTag = false; continue }
            if !inTag { out.append(ch) }
        }
        return out
    }

    static func decodeEntities(_ s: String) -> String {
        guard s.contains("&") else { return s }
        var t = s
        let named = ["&amp;": "&", "&quot;": "\"", "&#39;": "'", "&apos;": "'", "&lt;": "<", "&gt;": ">", "&nbsp;": " ",
                     "&frac12;": "½", "&frac14;": "¼", "&frac34;": "¾", "&deg;": "°", "&ndash;": "–", "&mdash;": "—", "&hellip;": "…",
                     "&auml;": "ä", "&ouml;": "ö", "&uuml;": "ü", "&Auml;": "Ä", "&Ouml;": "Ö", "&Uuml;": "Ü", "&szlig;": "ß",
                     "&eacute;": "é", "&egrave;": "è", "&agrave;": "à", "&ccedil;": "ç", "&ntilde;": "ñ", "&rsquo;": "’", "&lsquo;": "‘",
                     "&rdquo;": "”", "&ldquo;": "“"]
        for (k, v) in named { t = t.replacingOccurrences(of: k, with: v) }
        // Zahlen-Entities &#8217; und &#x2019;
        while let r = t.range(of: "&#") {
            guard let semi = t[r.upperBound...].firstIndex(of: ";"), t.distance(from: r.upperBound, to: semi) <= 7 else { break }
            let body = t[r.upperBound..<semi]
            let code: UInt32? = body.hasPrefix("x") || body.hasPrefix("X") ? UInt32(body.dropFirst(), radix: 16) : UInt32(body)
            let replacement = code.flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? ""
            t.replaceSubrange(r.lowerBound...semi, with: replacement)
        }
        return t
    }

    /// Entfernt Zusätze wie „ | Seitenname“ oder „ - Rezept“ am Titelende.
    static func cleanTitle(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        for sep in [" | ", " – ", " - ", " — "] {
            if let r = t.range(of: sep, options: .backwards), t.distance(from: t.startIndex, to: r.lowerBound) >= 6 {
                t = String(t[..<r.lowerBound])
            }
        }
        if t.count > 90 { t = String(t.prefix(90)).trimmingCharacters(in: .whitespaces) + "…" }
        return t
    }

    // MARK: Text (eingefügt, Bildunterschrift, Texterkennung)

    static let ingredientHeaders = ["zutaten", "ingredients", "ingrédients", "ingredientes", "ingredienti", "ingrediënten", "składniki", "für den teig", "für die soße"]
    static let stepHeaders = ["zubereitung", "anleitung", "so geht's", "so gehts", "instructions", "method", "directions", "steps", "préparation",
                              "preparación", "elaboración", "preparazione", "procedimento", "bereiding", "werkwijze", "przygotowanie", "modo de preparo",
                              "modo de preparação"]

    /// Liest Titel, Zutaten und Schritte aus freiem Text. Mit Überschriften („Zutaten“, „Zubereitung“) genau,
    /// sonst nach Form: kurze Zeilen mit Menge → Zutat, längere Sätze → Schritt.
    static func parseText(_ text: String) -> RecipeDraft {
        var d = RecipeDraft()
        d.origin = "text"
        var lines = text.replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n")
            .map { IngredientParser.cleanLine($0) }
        // Bildunterschriften trennen Zutaten oft mit „•“ oder „-“ in einer Zeile: aufteilen.
        lines = lines.flatMap { line -> [String] in
            let parts = line.components(separatedBy: " • ")
            return parts.count > 2 ? parts.map { IngredientParser.cleanLine($0) } : [line]
        }
        lines = lines.filter { !$0.isEmpty && !$0.hasPrefix("#") }
        guard !lines.isEmpty else { return d }

        enum Section { case none, ingredients, steps }
        var section = Section.none
        var sawHeaders = false
        var titleSet = false
        for line in lines {
            let lower = line.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ":.! "))
            if ingredientHeaders.contains(where: { lower == $0 || lower.hasPrefix($0 + " ") && lower.count < 40 }) {
                section = .ingredients; sawHeaders = true; continue
            }
            if stepHeaders.contains(where: { lower == $0 || lower.hasPrefix($0 + " ") && lower.count < 40 }) {
                section = .steps; sawHeaders = true; continue
            }
            if let servings = servingsHint(lower) {
                d.servings = servings
                if section == .none { continue }
            }
            if !titleSet, section == .none {
                d.title = cleanTitle(line)
                titleSet = true
                continue
            }
            switch section {
            case .ingredients: d.ingredients.append(line)
            case .steps: d.steps.append(stripStepNumber(line))
            case .none:
                if looksLikeIngredient(line) { d.ingredients.append(line) }
                else if line.count > 25 { d.steps.append(stripStepNumber(line)) }
            }
        }
        if !sawHeaders {
            // Ohne Überschriften: Zeilen nach dem ersten Schritt, die wie Zutaten aussehen, bleiben Zutaten.
            d.steps = d.steps.filter { !$0.isEmpty }
        }
        if d.title.isEmpty { d.title = T("draft.untitled") }
        return d
    }

    /// „für 4 Personen“, „4 Portionen“, „serves 4“, „4 servings“ → 4
    static func servingsHint(_ lower: String) -> Int? {
        let markers = ["portion", "personen", "person", "serves", "servings", "serving", "personnes", "raciones", "porzioni", "persone", "personas", "porcje", "porções", "personen"]
        guard markers.contains(where: { lower.contains($0) }), lower.count < 40 else { return nil }
        let n = lower.split(whereSeparator: { !$0.isNumber }).first.flatMap { Int($0) }
        return n.map { min(max($0, 1), 50) }
    }

    static func looksLikeIngredient(_ line: String) -> Bool {
        guard line.count <= 60 else { return false }
        let parsed = IngredientParser.parse(line)
        return parsed.quantity != nil && !line.hasSuffix(".")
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
