import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): die Bausteine der Wache, der erste Preis ohne Plus und eine Shop-Seite ohne
// lesbaren Preis.

/// Der erste Preis ohne Plus: Unter dem Bild steht, wie es weitergeht.
enum ErsterPreis {
    /// Nur, solange alles daran stimmt: eine Wache, die die App selbst prüft, mit Preis und Wunschpreis, der noch nicht erreicht ist.
    static func gilt(_ watches: [Watch], plus: Bool) -> Bool {
        guard !plus, watches.count == 1, let w = watches.first, Pruefstand.prueftSelbst(w), w.current != nil, w.targetPrice != nil else { return false }
        if case .left = PriceRules.status(w) { return true }
        return false
    }
}

/// Der Satz ganz oben: was bis zum Wunschpreis der ersten Wache fehlt, dass er da ist oder was dazwischensteht.
struct Kopfsatz: View {
    let watch: Watch

    static func text(_ w: Watch) -> String {
        if let frage = w.ohnePreis { return frage }
        switch PriceRules.status(w) {
        // Bei den Balken steht der Preis groß darunter.
        case .reached: return Preisbild.hier == .linie ? T("hit.titlePrice", w.priceText) : T("hit.title")
        case .left(let gap): return T("list.head.left", gap.money(w.currency))
        case .soldOut: return T("status.soldOut")
        case .currency(let code): return T("status.currency", code)
        case .hint(let code): return Pruefstand.stoerung(w)?.grund ?? PriceRules.errorText(code)
        case .none: return T("target.none")
        }
    }

    /// Steht der Grund schon hier, wiederholt ihn die Zeile mit dem Ausweg nicht.
    static func nenntGrund(_ w: Watch) -> Bool {
        if case .hint = PriceRules.status(w) { return true }
        return false
    }

    var body: some View {
        let text: String = Self.text(watch)
        Text(text).schrift(Screen.width < 390 ? .titel : .kopf, .semibold).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(text.replacingOccurrences(of: "\n", with: " "))
            .accessibilityAddTraits(.isHeader)
    }
}

/// Von wann der letzte Preis ist. „heute“ steht nur da, wenn er heute gelesen oder eingetragen wurde.
enum Preisstand {
    static func tag(_ w: Watch) -> Date? {
        guard let letzte = w.sortedMarks.last else { return nil }
        // Bleibt der Preis gleich, kommt keine neue Messung dazu: Dann zählt, wann der Shop ihn zuletzt bestätigt hat.
        guard let link = w.currentLink, let gelesen = link.readAt, let preis = link.price, w.sameCurrency(link),
              abs(preis - letzte.price) < 0.005 else { return letzte.date }
        return max(letzte.date, gelesen)
    }

    static func istHeute(_ w: Watch, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let tag = tag(w) else { return false }
        return calendar.isDate(tag, inSameDayAs: now)
    }

    static func wort(_ w: Watch, now: Date) -> String {
        if istHeute(w, now: now) { return T("stair.today") }
        return tag(w).map { beschriftung($0, now: now) } ?? ""
    }

    /// Tag einer Stufe; älter als elf Monate mit Jahr.
    static func beschriftung(_ date: Date, now: Date) -> String {
        now.timeIntervalSince(date) > 330 * 86_400 ? date.tagMitJahr : date.tag
    }
}

/// Ein Name, dessen längstes Wort immer ganz in eine Zeile passt: lieber etwas kleiner als mitten im Wort getrennt.
struct GanzerName: View {
    let name: String
    let platz: CGFloat
    var pfeil = false
    var stil: Stil = .text
    var mass = Mass()
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Breite des längsten Worts mit 6 % Luft.
    static func wort(_ name: String, _ size: CGFloat) -> CGFloat {
        let breiten: [CGFloat] = name.split(whereSeparator: \.isWhitespace).map { Typo.width(String($0), size, .semibold) }
        return (breiten.max() ?? 0) * 1.06
    }

    static func groesse(_ name: String, voll: CGFloat, platz: CGFloat) -> CGFloat {
        let breit: CGFloat = wort(name, voll)
        return breit > platz ? max(voll * 0.6, voll * platz / breit) : voll
    }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let zeichen: CGFloat = pfeil ? 28 : 0
        let size: CGFloat = Self.groesse(name, voll: mass.size(stil), platz: platz - zeichen)
        let kurz: String = big ? name : Kuerzer.passend(name, breite: platz, size: size)
        satz(kurz, big: big)
            .font(.custom(Typo.face(.semibold), fixedSize: size)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .lineLimit(big ? nil : 2).fixedSize(horizontal: false, vertical: true)
    }

    private func satz(_ text: String, big: Bool) -> Text {
        guard pfeil else { return Text(text) }
        let bild: Text = Text(big ? Pfeil.gross : Pfeil.klein).foregroundStyle(Palette.placeholder)
        // Geschützter Zwischenraum: Der Pfeil steht nie allein in einer Zeile.
        return Text(text) + Text(verbatim: "\u{00A0}") + bild
    }
}

/// Unter dem gelben Boden: „Preis mit Versand. Zuletzt geprüft: 8:10“ und rechts höchstens eine Handlung. Prüft die App nur beim Öffnen,
/// steht das dabei.
struct BodenZeile: View {
    let watch: Watch
    let plus: Bool
    /// Beim ersten Preis ohne Plus steht hier „Jetzt prüfen“; was Plus ändert, sagen die Schritte darunter.
    let erster: Bool
    /// Der Wunschpreis ist da: Dann zählt nur, was der Preis enthält und von wann er ist.
    var trifft = false
    let pruefe: () -> Void
    var mass = Mass()
    @Environment(\.jetzt) private var now

    static func text(_ stand: Pruefstand, mitVersand: Bool) -> String {
        let satz: String = [stand.wann, stand.zuletzt.map(zusammen)].compactMap { $0 }.joined(separator: ", ")
        guard mitVersand else { return satz }
        return T("stair.withShipping") + " · " + satz.prefix(1).lowercased() + String(satz.dropFirst())
    }

    /// „Preis mit Versand. Zuletzt geprüft: 8:10“ Ging die letzte Prüfung schief oder läuft sie noch, gilt der übliche Satz.
    static func kurz(_ w: Watch, _ stand: Pruefstand, now: Date) -> String {
        guard stand.zuletzt != nil, Pruefstand.gescheitert([w]) == nil, let um = Pruefstand.gelesen(w) else {
            return text(stand, mitVersand: mitVersand(w))
        }
        let geprueft: String = T("hit.checked", um.stempel(now).replacingOccurrences(of: " ", with: "\u{00A0}"))
        return mitVersand(w) ? T("hit.withShipping") + " " + geprueft : geprueft
    }

    /// „zuletzt 8:10“ bricht nie vor der Uhrzeit um; lange Sätze schon.
    static func zusammen(_ text: String) -> String {
        text.count <= 24 ? text.replacingOccurrences(of: " ", with: "\u{00A0}") : text
    }

    static func mitVersand(_ w: Watch) -> Bool { w.shippingText != nil }

    var body: some View {
        let laeuft: Bool = Laufend.shared.laeuft([watch])
        let hintergrund: Bool = Pruefstand.hintergrundErlaubt
        let stand = Pruefstand.zeile([watch], plus: plus, hintergrund: hintergrund, laeuft: laeuft, now: now)
        // Dass auch im Hintergrund geprüft wird, ist mit Plus der Normalfall und steht auf der Seite der Wache.
        let text: String = trifft || (plus && hintergrund) ? Self.kurz(watch, stand, now: now) : Self.text(stand, mitVersand: Self.mitVersand(watch))
        // Etwas kleiner, wenn der Satz nur so in eine Zeile passt oder auf schmalen iPhones eine Handlung daneben steht.
        let passt: Bool = Typo.width(text, mass.size(.neben), .regular) * 1.04 <= Screen.width - 40
        let allein: Bool = !erster && !stand.bietetPlus
        FlexRow {
            Text(text).schrift(passt && (allein || Screen.width >= 400) ? .neben : .klein).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            FlexGap()
            if erster {
                if !laeuft { Handlung(title: T("detail.check"), action: pruefe).fixedSize().accessibilityIdentifier("checkNow") }
            } else if stand.bietetPlus {
                Handlung(title: T("ich.plus")) { Kasse.shared.offen = true }.fixedSize().accessibilityIdentifier("seePlus")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Eine weitere Wache als ruhige Zeile: links Name und heutiger Preis, rechts, was noch fehlt, und darunter als kleine Treppe, wie nah der Preis an der
/// gelben Linie ist. Den Wunschpreis nennen die Seite der Wache und VoiceOver.
struct Wachzeile: View {
    let watch: Watch
    let now: Date
    var mass = Mass()
    @Environment(\.dynamicTypeSize) private var typeSize

    struct Inhalt: Equatable {
        var rechts: String?
        var unten: String
        /// Etwas stimmt nicht.
        var warnt = false
        /// Der Wunschpreis ist da.
        var da = false
        var zusatz: String? = nil
    }

    static func inhalt(_ w: Watch, now: Date) -> Inhalt {
        if let frage = w.ohnePreis { return Inhalt(rechts: nil, unten: frage, zusatz: hinweis(w)) }
        let preis: String = w.priceText
        var out: Inhalt
        switch PriceRules.status(w) {
        case .left(let gap):
            let schluessel: String = Preisstand.istHeute(w, now: now) ? T("row.today") : T("row.last")
            out = Inhalt(rechts: T("row.left", gap.money(w.currency)), unten: String(format: schluessel, preis))
        case .reached:
            out = Inhalt(rechts: preis, unten: T("status.reached"), da: true)
        case .soldOut:
            out = Inhalt(rechts: preis, unten: mitZiel(T("status.soldOut"), w), warnt: true)
        case .currency(let code):
            out = Inhalt(rechts: preis, unten: T("status.currency", code), warnt: true)
        case .hint(let code):
            // Den Grund sagt sonst die Zeile mit dem Ausweg.
            let selbst: Bool = Pruefstand.stoerung(w) == nil
            let ziel: String = w.zielText ?? T("target.none")
            out = Inhalt(rechts: preis, unten: selbst ? PriceRules.errorText(code) : ziel, warnt: selbst)
        case .none:
            out = Inhalt(rechts: preis, unten: T("target.none"))
        }
        out.zusatz = hinweis(w)
        return out
    }

    private static func mitZiel(_ text: String, _ w: Watch) -> String {
        [text, w.zielText].compactMap { $0 }.joined(separator: ", ")
    }

    /// Versand und fehlendes Netz.
    private static func hinweis(_ w: Watch) -> String? {
        let netz: String? = Pruefstand.stoerung(w) == nil ? StatusText.note(w) : nil
        let teile: [String] = [w.shippingText, netz].compactMap { $0 }
        return teile.isEmpty ? nil : teile.joined(separator: " · ")
    }

    var body: some View {
        let inhalt: Inhalt = Self.inhalt(watch, now: now)
        let ganz: CGFloat = Screen.width - 40
        let nah: Bool = Naehe.zeigt(watch)
        let zahl: CGFloat = inhalt.rechts.map { Typo.width($0, mass.size(.text), .semibold) * 1.06 } ?? 0
        let betrag: CGFloat = inhalt.rechts == nil ? 0 : max(zahl, nah ? Naehe.breite : 0) + 12
        let neben: CGFloat = ganz - betrag - 25
        // Passt ein Wort des Namens nicht neben den Betrag, steht der darunter.
        let eng: Bool = typeSize.isAccessibilitySize || GanzerName.wort(watch.name, mass.size(.text)) > neben
        Group {
            if eng {
                VStack(alignment: .leading, spacing: 2) {
                    GanzerName(name: watch.name, platz: ganz, pfeil: true)
                    if let rechts = inhalt.rechts { wert(rechts, inhalt) }
                    unten(inhalt)
                    if nah { Naehe(watch: watch, now: now).padding(.top, 4) }
                }
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        GanzerName(name: watch.name, platz: neben)
                        unten(inhalt)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let rechts = inhalt.rechts {
                        VStack(alignment: .trailing, spacing: 2) {
                            wert(rechts, inhalt)
                            if nah { Naehe(watch: watch, now: now) }
                        }
                    }
                    Zeichen(art: .weiter, size: 13, dick: 2.6).foregroundStyle(Palette.placeholder)
                }
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: Screen.isSmall ? 58 : 60, alignment: .leading)
    }

    private func wert(_ text: String, _ inhalt: Inhalt) -> some View {
        Text(text).schrift(.text, .semibold).foregroundStyle(inhalt.da ? Palette.accent : Palette.ink).lineLimit(1).fixedSize()
    }

    private func unten(_ inhalt: Inhalt) -> some View {
        let farbe: Color = inhalt.warnt ? Palette.up : inhalt.da ? Palette.accent : Palette.ink
        return VStack(alignment: .leading, spacing: 2) {
            Text(inhalt.unten).foregroundStyle(farbe)
            if let zusatz = inhalt.zusatz { Text(zusatz).foregroundStyle(Palette.muted) }
        }
        .schrift(.neben)
        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Wie nah eine weitere Wache ihrem Wunschpreis ist: ihre echten Preise als kleine Treppe über der gelben Linie, im selben Maßstab wie `ScaleStairs`.
/// So ist über alle Zeilen zu vergleichen, welcher Preis am nächsten liegt.
struct Naehe: View {
    let watch: Watch
    let now: Date

    static let breite: CGFloat = 92
    static let hoehe: CGFloat = 20
    private static let linie: CGFloat = 3
    private static let punkt: CGFloat = 3

    /// Nur mit Preis und Wunschpreis in derselben Währung.
    static func zeigt(_ w: Watch) -> Bool {
        guard w.current != nil, w.targetPrice != nil, w.ohnePreis == nil else { return false }
        if case .currency = PriceRules.status(w) { return false }
        return true
    }

    /// Eckpunkte von links bis zum heutigen Punkt. Der Punkt liegt genau dann auf der gelben Linie, wenn der Wunschpreis erreicht ist.
    static func ecken(_ steps: [StairGeometry.Step], ziel: Double, now: Date) -> [CGPoint] {
        let hit: Bool = (steps.last?.price ?? .infinity) <= ziel + 0.004
        let roh: [CGPoint] = ScaleStairs.corners(steps, target: ziel, now: now, end: breite - punkt, hit: hit)
        let unten: CGFloat = hoehe - linie - punkt
        // `ScaleStairs` rechnet mit der Linie bei 30 und 28 darüber.
        var out: [CGPoint] = roh.map { (p: CGPoint) -> CGPoint in CGPoint(x: p.x, y: unten - (30 - p.y) * (unten - punkt) / 28) }
        if hit, out.popLast() != nil { out.append(CGPoint(x: breite - punkt, y: hoehe - linie)) }
        return out
    }

    var body: some View {
        let ziel: Double = watch.targetPrice ?? 0
        let ecken: [CGPoint] = Self.ecken(watch.steps, ziel: ziel, now: now)
        let farbe: Color = Pruefstand.stoerung(watch) == nil ? Palette.accent : Palette.ghost
        ZStack(alignment: .topLeading) {
            Rectangle().fill(Palette.mark).frame(width: Self.breite, height: Self.linie).offset(y: Self.hoehe - Self.linie)
            Path { $0.addLines(ecken) }
                .stroke(farbe, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            if let ende = ecken.last {
                Circle().fill(farbe).frame(width: 2 * Self.punkt, height: 2 * Self.punkt)
                    .offset(x: ende.x - Self.punkt, y: ende.y - Self.punkt)
            }
        }
        .frame(width: Self.breite, height: Self.hoehe, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

/// Unter dem Bild des ersten Preises: drei kurze Schritte, dann, was Plus daran ändert.
struct ErsteSchritte: View {
    let watch: Watch
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("first.next")).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 14 : 12) {
                Schritt(1, T("first.step1"))
                if let ziel = watch.targetPrice { Schritt(2, T("first.step2", ziel.money(watch.currency))) }
                Schritt(3, T("first.step3"))
            }
            .padding(.top, 10).padding(.bottom, 14)
            GaugeRule()
            FlexRow {
                Text(T("first.plus")).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Handlung(title: T("ich.plus")) { Kasse.shared.offen = true }
                    .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
                    .accessibilityIdentifier("seePlus")
            }
            .padding(.vertical, 12)
        }
    }
}

/// Ein nummerierter Schritt: Ziffer im Kreis, daneben ein kurzer Satz.
struct Schritt: View {
    let nummer: Int
    let text: String
    var mass = Mass()

    init(_ nummer: Int, _ text: String) {
        self.nummer = nummer
        self.text = text
    }

    var body: some View {
        let kreis: CGFloat = max(24, mass.line(.klein) + 6)
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(nummer)").schrift(.klein, .semibold).foregroundStyle(Palette.accent)
                .frame(width: kreis)
                .background { Circle().strokeBorder(Palette.accent, lineWidth: 1.5).frame(width: kreis, height: kreis) }
            Text(text).schrift(.text).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(nummer). \(text)")
    }
}

/// Die Shop-Seite nennt keinen lesbaren Preis: im Shop nachsehen und hier eintragen, sonst nichts. Danach folgt das gewohnte Formular.
struct OhnePreisForm: View {
    @Binding var f: Eingabe
    @Binding var tippt: Bool
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter fertig: Der Preis wurde hier schon bestätigt. Wer ihn danach löscht, bleibt im Formular.
    static func gilt(_ f: Eingabe, way: AddWatchView.Way, tippt: Bool, fertig: Bool) -> Bool {
        guard way == .link, !fertig, f.hasDraft, f.varianten.isEmpty, ["blocked", "noPrice"].contains(f.befund) else { return false }
        guard !f.andereSeite(), f.adresse != nil else { return false }
        return tippt || !f.hatPreis
    }

    /// Ein anderer Link beginnt von vorn; „Neues Foto“ bleibt in Reichweite.
    static func neu(nach f: Eingabe) -> Eingabe {
        var neu = Eingabe()
        neu.hadPhoto = f.hadPhoto
        return neu
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Beim Tippen gehört der Platz über der Tastatur dem Feld.
            if !tippt, !big, !Screen.isSmall {
                PriceTag(text: "?", inhalt: .preis, ecke: f.shop.isEmpty ? nil : f.shop)
                    .scaleEffect(0.9).frame(width: 270, height: 171)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 4)
            }
            Titel(T("noPrice.title"))
            if !tippt { erklaerung }
            Schritt(2, T("noPrice.enter")).padding(.top, 16)
            PreisFeld(titel: T("add.price"), text: $f.price, currency: $f.currency, tippt: $tippt)
                .onChange(of: f.price) { _, _ in f.preisGetippt() }
        }
    }

    private var erklaerung: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("add.unchecked") + " " + T("noPrice.kept")).schrift(.neben).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6).padding(.bottom, 14)
            GaugeRule()
            FlexRow {
                Schritt(1, T("noPrice.look"))
                FlexGap()
                if let url = PriceRules.normalizedURL(f.link) {
                    Handlung(title: T("noPrice.open")) { openURL(url) }
                        .fixedSize(horizontal: !big, vertical: true)
                        .accessibilityIdentifier("openPage")
                }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 56)
            GaugeRule()
        }
    }
}
