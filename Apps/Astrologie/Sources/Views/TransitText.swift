import Foundation

/// Texte rund um Winkel (Planet, Aspekt, Zeichen) an einer Stelle. Zuerst steht immer das Alltagswort, der Fachbegriff danach.
enum TransitText {
    static func body(_ b: Body) -> String { T("body.\(b.rawValue)") }
    static func sign(_ s: Sign) -> String { T(s.key) }

    /// Deutung einer Geburtsstelle: erst das Zeichen, dann das Haus. Ohne Geburtszeit gibt es keine Häuser und deshalb keinen Haussatz.
    static func meaning(_ chart: NatalChart, _ body: Body) -> String {
        let inSign = T("meaning.\(body.rawValue)", signs(chart.signs(of: body)))
        guard let longitude = chart.positions[body]?.longitude, let house = chart.house(of: longitude) else { return inSign }
        return inSign + " " + T("house.\(house)")
    }
    static func sign(of longitude: Double) -> Sign { Sign(longitude: longitude) }

    /// „Der Mond steht günstig zu deinem Geburts-Saturn.“
    static func plain(_ transiting: Body, _ kind: AspectKind, _ natal: Body) -> String {
        T("plain.\(kind)", T("the.\(transiting.rawValue)"), T("yours.\(natal.rawValue)")).firstUpper
    }

    static func plain(_ hit: TransitHit) -> String { plain(hit.transiting, hit.kind, hit.natal) }

    /// „Trigon, 120°“.
    static func term(_ kind: AspectKind) -> String { T("term.fmt", T("aspect.\(kind)").firstUpper, Int(kind.rawValue)) }

    /// Planet, Winkel und Geburtsstelle aus einem Schlüssel wie "moon.square.sun"; nil bei "tone.good" und Unbekanntem.
    static func parts(_ key: String) -> (transiting: Body, kind: AspectKind, natal: Body)? {
        let parts = key.split(separator: ".").map(String.init)
        guard parts.count == 3, let a = Body(rawValue: parts[0]), let n = Body(rawValue: parts[2]),
              let k = AspectKind.allCases.first(where: { "\($0)" == parts[1] }) else { return nil }
        return (a, k, n)
    }

    /// Satz zu einem Tagebuch-Schlüssel.
    static func label(key: String) -> String {
        if key == "tone.good" || key == "tone.hard" { return T("pattern.\(key)") }
        guard let p = parts(key) else { return key }
        return plain(p.transiting, p.kind, p.natal)
    }

    /// „Krebs“ oder, wenn ohne Geburtszeit zwei Zeichen möglich sind, „Krebs oder Löwe“ (ohne Geburtsort auch drei).
    static func signs(_ list: [Sign]) -> String {
        guard list.count > 1, let last = list.last else { return list.map(sign).joined() }
        return T("sign.or", list.dropLast().map(sign).joined(separator: ", "), sign(last))
    }

    /// Wo ein Körper bei der Geburt stand, nur so genau wie bekannt: „14° Krebs“, „Krebs oder Löwe“, wenn das Zeichen ohne Uhrzeit offen ist,
    /// und nil, wenn die Stelle geraten wäre (Mond ohne Geburtszeit).
    static func birthPosition(_ chart: NatalChart, _ body: Body) -> String? {
        guard let p = chart.reliable[body] else { return nil }
        return chart.uncertainSigns[body].map(signs) ?? degree(p.longitude)
    }

    /// Winkel und Rat in Alltagsworten: „Mond günstig zu Saturn“ und „gut für Ausdauer“. Fest nach Winkel und Geburtsstelle, eine Anregung
    /// und keine Vorhersage. Günstig zählt wie bei den Tipps: alles außer Quadrat und Opposition.
    static func bridge(_ hit: TransitHit) -> (angle: String, advice: String) {
        let other: String
        switch hit.natal {
        case .sun, .moon: other = T("bridge.\(hit.natal.rawValue)")
        case hit.transiting: other = T("bridge.born", body(hit.natal))
        default: other = body(hit.natal)
        }
        let tone = hit.kind.isTense ? "tense" : "good"
        return (angle: T("bridge.\(hit.kind)", body(hit.transiting), other), advice: T("advice.\(tone).\(hit.natal.rawValue)"))
    }

    /// Der Grund für den Tagessatz: genau der Winkel, aus dem er kommt, und wofür die Geburtsstelle steht.
    static func because(_ reading: DailyReading) -> String {
        guard let lead = reading.lead else { return T("today.because.none") }
        return plain(lead) + " " + T("stands.\(lead.natal.rawValue)")
    }

    /// Nur die Stellung, ohne „Er steht für …“: Das Thema steht auf der Seite schon davor. „Gleiche Stelle“ wird ausgeschrieben:
    /// „Der Mond steht heute dort, wo bei deiner Geburt Mars stand.“
    static func stageReason(_ hit: TransitHit) -> String {
        guard hit.kind == .conjunction else { return plain(hit) }
        return T("stage.same.why", T("the.\(hit.transiting.rawValue)"), T("the.\(hit.natal.rawValue)")).firstUpper
    }

    /// Die leise Zeile darunter: „Trigon, 120°, genau um 19:11“; ohne Geburtszeit wäre die Minute geraten, dann nur „heute“.
    static func fine(_ hit: TransitHit, timeKnown: Bool) -> String {
        guard let time = hit.exactAt else { return T("fine.days", term(hit.kind)) }
        return timeKnown ? T("fine.exact", term(hit.kind), DateText.time(time)) : T("fine.today", term(hit.kind))
    }

    /// „14° Zwillinge“.
    static func degree(_ longitude: Double) -> String {
        let l = Ephemeris.norm(longitude)
        return "\(Int(l.truncatingRemainder(dividingBy: 30)))°\u{00A0}\(sign(sign(of: l)))"
    }
}
