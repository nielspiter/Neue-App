import SwiftUI
import SwiftData
import PhotoCore

/// Start "Prüfen" (Lauf 5, Entwurf „Beleg“): ein großer Satz, für wen geprüft wird und ohne was ("Für mich ohne
/// Erdnüsse, Sesam und Kiwi", die Person ist antippbar), darunter eine weiße Karte mit dunklem Sucher, dem einzigen
/// Hauptknopf "Zutatenliste fotografieren" und dem Guthaben. Darunter eine Liste mit Zeilen ≥ 56 pt (Wahl Punkt 6):
/// Notfall-Karte oben, dann Speisekarte und Gericht erfragen. Zuletzt "Letzter Beleg" als Bon-Abriss mit Markierungen.
/// Jede Art öffnet ihren eigenen Ablauf (die Art geht als Hinweis an die KI).
struct ShieldView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var sentenceSize: CGFloat = 28
    @ScaledMetric(relativeTo: .caption) private var monoSize: CGFloat = ReceiptFont.monoSize
    let onScan: (CheckKind) -> Void
    // Lauf 12 (Aufräumen L11): `onShowShelf` entfernt (seit Lauf 11 ungenutzt).
    let onShowProfile: () -> Void
    var onShowCard: () -> Void = {}

    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    private var profile: AllergyProfile { person.profile }

    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]

    /// Lauf 11 (H5): Teile des Starts von oben nach unten – Personenwahl, Kamera, höchstens ein Nebenelement.
    /// Lauf 15 (O10): darunter wieder „Zuletzt geprüft“ mit höchstens zwei Produkten (vorher 95 px leer).
    enum StartPart: String, CaseIterable { case people, camera, secondary, recent }
    static let startParts: [StartPart] = [.people, .camera, .secondary, .recent]
    /// Lauf 11 (H5): „Produkt erneut prüfen“ nicht auf dem Start, sondern in „Produkte“.
    static let showsRecheckOnStart = false
    /// Lauf 15 (O10): „Zuletzt geprüft“ wieder auf dem Start (zwei Zeilen wie in „Produkte“).
    static let showsLastOnStart = true
    /// Lauf 21 (W8): ein Produkt statt zwei – das zweite stand halb unter der Menüleiste („Hafer-Kekse“ las sich wie
    /// „Hafer-Kokos“). Alle Produkte stehen im Tab „Produkte“.
    static let recentCount = 1

    /// Lauf 15 (O10): die neuesten Produkte (je Produkt eine Zeile wie in „Produkte“), höchstens `recentCount`.
    static func recent(_ checks: [Check]) -> [Check] {
        Array(ShelfGroup.make(checks).prefix(recentCount).map(\.latest))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Lauf 9 (Küchenbeleg, Bild D-1; Mangel F4): Personen als Kapseln mit Gesicht, ein Beleg mit dem
                // einzigen Hauptknopf, darunter höchstens zwei Nebenaktionen (bei schwerer Allergie dazu die
                // Notfall-Karte) und „Zuletzt“ als eine Zeile.
                VStack(alignment: .leading, spacing: ShieldView.startSpacing) {
                    if people.count > 1 {
                        personHeader
                    } else {
                        sentence.padding(.horizontal, AppLayout.edge - ShieldView.paperEdge)
                    }
                    VStack(spacing: 12) {
                        scanCard
                        if !core.purchases.hasAccess {
                            Text(T("home.free", core.gate.freeScansLeft).uppercased())
                                .font(.system(size: monoSize, weight: .medium, design: .monospaced))
                                .tracking(ReceiptFont.monoTracking)
                                .foregroundStyle(Palette.mono)
                                .multilineTextAlignment(.center)
                        }
                    }
                    // Lauf 11 (H5): nur Personenwahl, Kamera und ein Nebenelement (die Kacheln). „Produkt erneut
                    // prüfen“ und „Zuletzt“ stehen jetzt in „Produkte“ (`ShelfView`).
                    rows
                    // Lauf 15 (O10): „Zuletzt geprüft“ mit den zwei neuesten Produkten.
                    let recent = ShieldView.recent(checks)
                    if !recent.isEmpty { recentSection(recent) }
                }
                .padding(.horizontal, ShieldView.paperEdge)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .linenBackground()
            // Kein Leistentitel "Prüfen" (D15): der Satz ist die Überschrift. Der Titel bleibt für den Zurück-Knopf.
            .navigationTitle(T("home.title"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Satz

    /// "Für mich ohne …" als Satz. Mit mehreren Personen öffnet ein Tipp auf den Satz die Auswahl.
    /// Kurze Namen (D8): "Nüsse" statt "Schalenfrüchte (Nüsse)", nur in diesem Satz.
    static func sentence(for person: Person) -> String {
        let names = person.profile.allergens.map(\.shortTitle) + person.profile.customTitles
        let who = person.isMe ? T("home.sentence.me") : person.name
        if names.isEmpty { return T("home.sentence.empty", who) }
        return T("home.sentence", who, names.formatted(.list(type: .and)))
    }

    /// Verhindert Silbentrennung (D8): Zwischen die Buchstaben eines Worts kommt ein unsichtbarer Wortverbinder
    /// (U+2060), so bricht die Zeile nur an Leerzeichen. Zu lange Wörter verkleinert `minimumScaleFactor`.
    static func unhyphenated(_ text: String) -> String {
        var out = ""
        var previous: Character?
        for character in text {
            if let previous, !previous.isWhitespace, !character.isWhitespace {
                out.append("\u{2060}")
            }
            out.append(character)
            previous = character
        }
        return out
    }

    /// Lauf 7 (D42): kurzer Titel "Für mich" / "Für Mia"; die Allergene stehen darunter als Chips, damit der Titel bei
    /// vielen Allergenen nicht über drei Zeilen bricht.
    static func title(for person: Person) -> String {
        person.isMe ? T("home.title.me") : T("home.title.for", person.name)
    }

    /// Lauf 7 (D42): Chips unter dem Titel, kurze Namen wie im bisherigen Satz ("Nüsse" statt "Schalenfrüchte (Nüsse)").
    static func chips(for person: Person) -> [String] {
        person.profile.allergens.map(\.shortTitle) + person.profile.customTitles
    }

    /// Titel 28 pt fett, eine Zeile.
    static let titleLineLimit = 1

    @ViewBuilder
    private var sentence: some View {
        // Lauf 7 (D42): Titel + Chips statt des langen Satzes. Vorlesen weiter als ganzer Satz.
        let text = VStack(alignment: .leading, spacing: 10) {
            Text(ShieldView.title(for: person))
                .font(.system(size: sentenceSize, weight: .bold))
                .foregroundStyle(Palette.ink)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : ShieldView.titleLineLimit)
                .minimumScaleFactor(0.85)
            let chips = ShieldView.chips(for: person)
            if !chips.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                        allergenChip(chip)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ShieldView.sentence(for: person))
        .accessibilityAddTraits(.isHeader)
        if people.count > 1 {
            Menu {
                ForEach(people) { candidate in
                    Button {
                        Haptics.tick()
                        activeID = candidate.id
                    } label: {
                        if candidate.id == person.id {
                            Label(candidate.name, systemImage: "checkmark")
                        } else {
                            Text(candidate.name)
                        }
                    }
                }
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    text.multilineTextAlignment(.leading)
                    Label(T("home.sentence.switch"), systemImage: "chevron.down")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
            .accessibilityHint(T("home.sentence.switch"))
        } else if profile.isEmpty {
            Button(action: onShowProfile) {
                VStack(alignment: .leading, spacing: 6) {
                    text.multilineTextAlignment(.leading)
                    Text(T("home.sentence.choose"))
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
            .buttonStyle(.plain)
        } else {
            text
        }
    }

    /// Lauf 9: Papier 16 pt vom Rand (Entwurf D), Text im Papier 20 pt.
    static let paperEdge: CGFloat = 16
    /// Lauf 9: Kapsel je Person 60 pt hoch, Gesicht 44 pt; gewählt = 2-pt-Rand in Tinte.
    static let personHeight: CGFloat = 60
    static let personFace: CGFloat = 44

    /// Verbesserung 6: Unterzeile der Person mit Stärke, z. B. "Erdnüsse (schwer) +3" oder "Milch".
    /// Lauf 17 (R3, Sicherheit): bei schwerer Allergie „Schwer · 4 Allergene“ – die Stärke gilt für die Person und
    /// alle ihre Allergene. Vorher „Erdnüsse (schwer) +3“: das las sich, als sei nur Erdnuss schwer (der Bericht wertet
    /// Sesam ebenso „Spur · schwer“).
    static func personLine(_ person: Person) -> String {
        let names = chips(for: person)
        guard let first = names.first else { return T("home.sentence.choose") }
        if person.profile.severity.tracesMatter {
            return names.count == 1 ? T("home.person.severe.one") : T("home.person.severe.many", names.count)
        }
        return names.count > 1 ? first + " +\(names.count - 1)" : first
    }

    /// Lauf 9 (Entwurf D, Bild 1): "Für wen prüfen wir?" und je Person eine Kapsel mit Gesicht, Name und Allergenen;
    /// "+" führt ins Profil (dort werden Personen angelegt).
    private var personHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("home.who"))
                .font(.system(size: sentenceSize, weight: .bold))
                .kerning(-0.6)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppLayout.edge - ShieldView.paperEdge)
                .accessibilityAddTraits(.isHeader)
            // Lauf 19 (T11): „+“ fest neben den Personen (nie angeschnitten).
            // Lauf 21 (W7): dieselbe Personenauswahl wie in Bericht, Produkte und Karte (`PersonPicker`: gewählt =
            // Tinte gefüllt) statt eigener Kapseln mit Unterzeile und rotem Punkt hinter „Ich“ (der Punkt hatte keine
            // erkennbare Bedeutung). Die Stärke steht im Profil und im Bericht.
            HStack(spacing: 10) {
                PersonPicker(people: people, activeID: $activeID)
                Button(action: onShowProfile) {
                    Image(systemName: "plus")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Palette.secondaryInk)
                        .frame(width: ShieldView.addButtonSize, height: ShieldView.addButtonSize)
                        .overlay(Circle().strokeBorder(Palette.secondaryInk,
                                                       style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("home.person.add"))
                .fixedSize()
                Spacer(minLength: 0)
            }
        }
    }

    /// Lauf 21 (W7): Start nutzt die gemeinsame Personenauswahl (`PersonPicker`), ohne roten Punkt.
    static let usesSharedPicker = true
    static let showsSeverityDot = false
    /// Lauf 21 (W7): „+“ so hoch wie die Auswahl-Kapsel mit Rand (34 + 2 × 3 pt Innenabstand + Luft), Tippfläche ≥ 44.
    static let addButtonSize: CGFloat = 44

    /// Lauf 20 (U7): Reihenfolge der Versuche: volle Kapseln, kompakte Kapseln, kompakt scrollend.
    enum CapsuleFit: String, CaseIterable { case full, compact, scrolling }
    static let capsuleFitOrder: [CapsuleFit] = [.full, .compact, .scrolling]
    static let compactFace: CGFloat = 32
    static let compactHeight: CGFloat = 48
    static let compactSpacing: CGFloat = 8
    /// Lauf 20 (U7): Der Name in der Kapsel wird nie mit „…“ gekürzt (er bestimmt die Breite der Kapsel).
    static let nameTruncates = false

    /// Lauf 19 (T11): „+“ steht außerhalb der scrollenden Reihe; Ausblendung rechts, wenn die Reihe scrollt.
    static let addButtonPinned = true
    static let personFade: CGFloat = 36
    // Lauf 21 (W7): `capsuleRow` und `personCapsule` entfernt (eigene Kapseln mit Unterzeile und rotem Punkt); der
    // Start nutzt `PersonPicker`. Die Werte oben bleiben nur für die älteren Tests.

    /// Chip eines Allergens: Papier mit feinem Rand, Tinte. Bewusst ohne Rot: Farbe heißt in Spurenfrei nur Urteil.
    private func allergenChip(_ name: String) -> some View {
        Text(name)
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(Palette.paper))
            .overlay(Capsule().strokeBorder(Palette.dots, lineWidth: 1))
    }

    // MARK: Sucher-Karte

    /// Höhe des Suchers (Entwurf B: 208; Lauf 5: 180). Lauf 7 (D42): 130, damit "Letzter Beleg" nicht unter der
    /// Menüleiste verschwindet.
    /// Lauf 16 (Q7): 104 pt (vorher 130), dazu engere Abstände (`startSpacing`, `scanCardSpacing`, `scanCardTop`,
    /// `scanCardBottom`): zusammen rund 58 pt höher, damit die erste Zeile „Zuletzt geprüft“ auf dem iPhone 15/16
    /// auch mit Notfall-Karte ganz über der Menüleiste steht (vorher halb angeschnitten).
    static let viewfinderHeight: CGFloat = 104
    static let startSpacing: CGFloat = 12
    static let scanCardSpacing: CGFloat = 11
    static let scanCardTop: CGFloat = 14
    static let scanCardBottom: CGFloat = 18
    /// Lauf 16 (Q7): Summe der gewonnenen Höhe gegenüber Lauf 15 (getestet ≥ 50 pt).
    static var lauf16HeightSaved: CGFloat {
        (130 - viewfinderHeight) + (16 - startSpacing) * 3 + (14 - scanCardSpacing) * 3 + (18 - scanCardTop) + (22 - scanCardBottom)
    }
    /// Ecke der weißen Karte und des Suchers.
    static let cardCorner: CGFloat = 20

    /// Lauf 9 (Entwurf D, Bild 1): „Neuer Beleg“ als Bon mit Zackenrand unten. Kopfzeile in Mono, gezeichnete
    /// Packung mit Sucher-Ecken, zwei Sätze, der einzige Hauptknopf. Das Guthaben steht darunter auf dem Leinen.
    private var scanCard: some View {
        VStack(spacing: ShieldView.scanCardSpacing) {
            // Lauf 23 (Z7): ohne „FÜR: ICH“ rechts – die Personenwahl direkt darüber sagt es schon.
            HStack {
                Text(T("home.new").uppercased())
                Spacer(minLength: 8)
            }
            .font(.system(size: monoSize, weight: .medium, design: .monospaced))
            .tracking(ReceiptFont.monoTracking)
            .foregroundStyle(Palette.mono)
            Button(action: scanLabel) { viewfinder }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
            VStack(spacing: 2) {
                Text(T("home.scan.lead"))
                    .font(theme.font(.callout, weight: .medium))
                    .foregroundStyle(Palette.ink)
                Text(T("home.scan.promise"))
                    .font(theme.font(.callout))
                    .foregroundStyle(Palette.secondaryInk)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Button(action: scanLabel) { Label(T("home.scan.label"), systemImage: "camera") }
                .buttonStyle(.primary)
        }
        .padding(.horizontal, AppLayout.edge)
        .padding(.top, ShieldView.scanCardTop)
        .padding(.bottom, ShieldView.scanCardBottom)
        .frame(maxWidth: .infinity)
        // Lauf 15 (O10): Zackenkante oben und unten (vorher nur unten, oben gerade – wirkte abgeschnitten).
        .receiptPaper(fill: Palette.paper, top: ShieldView.scanCardTeeth, bottom: true)
    }

    /// Lauf 15 (O10): Zacken auch oben am Bon „Neuer Beleg“.
    static let scanCardTeeth = true

    private func scanLabel() {
        Haptics.tap()
        onScan(.label)
    }

    /// Lauf 6 (D31): heller Sucher (#E9EDF1, dunkel #2A3038) mit Ecken in Petrol und einem schräg liegenden Zettel.
    static let viewfinderFill: Color = Palette.viewfinder
    static let cornerColor: Color = Palette.petrol

    private var viewfinder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: ShieldView.cardCorner - 6, style: .continuous).fill(ShieldView.viewfinderFill)
            ViewfinderCorners(length: 26, radius: 4)
                .stroke(ShieldView.cornerColor, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .padding(16)
            labelSketch
        }
        .frame(height: ShieldView.viewfinderHeight)
        .contentShape(Rectangle())
    }

    /// Breiten der grauen Zeilen auf dem gezeichneten Zettel.
    static let sketchWidths: [CGFloat] = [150, 170, 140, 160, 96]

    /// Lauf 9 (Entwurf D): eine Zeile der gezeichneten Zutatenliste ist rot angestrichen (Treffer).
    static let sketchRedLine = 3

    private var labelSketch: some View {
        // Lauf 16 (Q7): Zeilen 7 pt auseinander, oben/unten 12 pt (vorher 9/16) – passt in den 104-pt-Sucher.
        VStack(alignment: .leading, spacing: 7) {
            ForEach(Array(ShieldView.sketchWidths.enumerated()), id: \.offset) { index, width in
                Capsule()
                    // Der Zettel bleibt auch dunkel hell, darum feste Farben.
                    .fill(index == ShieldView.sketchRedLine ? Color(hex: 0xB3141F) : Color(hex: 0x685B51).opacity(0.5))
                    .frame(width: width * (index == ShieldView.sketchRedLine ? 0.5 : 0.8), height: 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(width: 168, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 2).fill(Color(hex: 0xFFF6E6)))
        .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color(hex: 0x2B2420), lineWidth: 1.5))
        .rotationEffect(.degrees(-4))
    }

    // MARK: Zeilen unter der Karte

    /// Eine Zeile der Startliste (Wahl Punkt 6).
    enum StartRow: String, CaseIterable, Identifiable {
        case card, menu, dish
        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .card: return "person.text.rectangle"
            case .menu: return "menucard"
            case .dish: return "fork.knife"
            }
        }

        var title: String {
            switch self {
            case .card: return T("home.row.card")
            case .menu: return T("home.mode.menu")
            case .dish: return T("home.mode.dish")
            }
        }

        /// Unterzeile; bei schwerer Allergie steht unter der Notfall-Karte "Notfall: Rettungsdienst 112".
        /// Lauf 6 (D31): Speisekarte und Gericht ohne Unterzeile, der Titel sagt genug.
        func detail(severity: Severity) -> String? {
            switch self {
            case .card: return severity == .severe ? T("home.emergency.short") : T("home.row.card.sub")
            case .menu, .dish: return nil
            }
        }
    }

    /// Reihenfolge der Nebenaktionen. Lauf 9 (Mangel F4, Entwurf D): höchstens zwei (Speisekarte, Gericht); die
    /// Notfall-Karte steht im Tab „Karte“ und bei schwerer Allergie zusätzlich vorn (dann mit „Notfall: 112“).
    static let startRows: [StartRow] = [.menu, .dish]

    static func visibleRows(severity: Severity) -> [StartRow] {
        let base: [StartRow] = ShieldView.startRows
        return severity == .severe ? [StartRow.card] + base : base
    }

    /// Lauf 10 (V3): Kachel-Reihen. Bei schwerer Allergie steht die Notfall-Karte allein in einer vollen Zeile über
    /// Speisekarte und Gericht (vorher drei Kacheln nebeneinander, je ≈60 pt Text: „Speisekarte“ und „Notfall-Karte
    /// zeigen“ brachen oder wurden abgeschnitten). Höchstens zwei Kacheln je Reihe.
    static func tileRows(severity: Severity) -> [[StartRow]] {
        let rows = visibleRows(severity: severity)
        guard rows.first == .card else { return [rows] }
        return [[StartRow.card], Array(rows.dropFirst())]
    }
    /// Lauf 10 (V3): höchstens so viele Kacheln nebeneinander.
    static let maxTilesPerRow = 2
    /// Mindesthöhe jeder Zeile (Punkt 6: ≥ 56 pt statt drei 112-pt-Kacheln).
    static let rowMinHeight: CGFloat = 56
    // Lauf 12 (Aufräumen L11): `symbolColumn` entfernt (nur noch von Tests gelesen).

    /// Lauf 9 (Entwurf D): Nebenaktionen als Kacheln nebeneinander (Papier, Ecke 14, 1-pt-Linie), darunter bei
    /// Bedarf „erneut prüfen“ als eine Zeile.
    static let tileCorner: CGFloat = 14

    private var rows: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(ShieldView.tileRows(severity: profile.severity).enumerated()), id: \.offset) { _, line in
                HStack(alignment: .top, spacing: 10) {
                    ForEach(line) { row in
                        Button { open(row) } label: { tile(row) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func tile(_ row: StartRow) -> some View {
        let shape = RoundedRectangle(cornerRadius: ShieldView.tileCorner, style: .continuous)
        return HStack(alignment: .center, spacing: 9) {
            Image(systemName: row.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(theme.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(row.title)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                if row == .card, let detail = row.detail(severity: profile.severity) {
                    Text(detail)
                        .font(theme.font(.caption, weight: .medium))
                        .foregroundStyle(Palette.secondaryInk)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: ShieldView.rowMinHeight, alignment: .leading)
        .background(Palette.paper, in: shape)
        .overlay(shape.strokeBorder(Palette.dots, lineWidth: 1))
        .contentShape(shape)
        .accessibilityElement(children: .combine)
    }

    /// Lauf 15 (O10): „ZULETZT GEPRÜFT“ in Mono, darunter die Zeilen wie in „Produkte“ (antippbar zum Bericht).
    private func recentSection(_ recent: [Check]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Lauf 19 (T4, Sicherheit): „Keine Garantie“ fest bei der Liste – neben der Überschrift, wenn es passt,
            // sonst darunter.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    recentHeading
                    Spacer(minLength: 8)
                    ListGuaranteeNote().fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    recentHeading
                    ListGuaranteeNote()
                }
            }
            .padding(.bottom, 2)
            ForEach(Array(recent.enumerated()), id: \.offset) { index, check in
                if index > 0 { Divider().padding(.leading, CheckRow.dividerInset(thumbSize: ShelfView.thumbSize)) }
                NavigationLink {
                    CheckDetailView(check: check, onScan: { onScan(.label) })
                } label: {
                    // Lauf 23 (Z7): mit Datum wie in „Produkte“ („Geprüft am …“).
                    CheckRow(check: check, profile: profile, thumbSize: ShelfView.thumbSize, showsBadge: true,
                             showsDate: ShieldView.recentShowsDate)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, AppLayout.edge - ShieldView.paperEdge)
        .padding(.top, 8)
    }

    private var recentHeading: some View {
        Text(T("home.recent").uppercased())
            .font(.system(size: monoSize, weight: .medium, design: .monospaced))
            .tracking(ReceiptFont.monoTracking)
            .foregroundStyle(Palette.mono)
            .lineLimit(1)
            .fixedSize()
    }

    /// Lauf 19 (T4): Wo „Keine Garantie“ auf dem Start steht (getestet).
    static let recentShowsGuarantee = true
    /// Lauf 23 (Z7): „Zuletzt geprüft“ mit Datum; der Bon „Neuer Beleg“ ohne „Für: …“.
    static let recentShowsDate = true
    static let scanCardShowsPerson = false

    private func open(_ row: StartRow) {
        Haptics.tap()
        switch row {
        case .card: onShowCard()
        case .menu: onScan(.menu)
        case .dish: onScan(.dish)
        }
    }

    /// Satz unter "erneut prüfen" in Einzahl oder Mehrzahl (D8): "Du hast es …" bei einem Produkt.
    static func recheckDetail(count: Int) -> String {
        count == 1 ? T("home.recheck.sub.one") : T("home.recheck.sub")
    }

    /// Farbe des Hinweises "Erneut prüfen" in einer Produktzeile. Lauf 6 (D32): Grau mit Kreispfeil statt Rot oder
    /// Bernstein, denn Rot heißt in der Liste nur "Produkt mit Treffer".
    static let recheckTint: Color = Palette.secondaryInk
    static let recheckSymbol = "arrow.triangle.2.circlepath"
    static let recheckSymbolSize: CGFloat = 11

    /// Symbol der Zeilen auf dem Start: Tinte, denn Farbe heißt in Spurenfrei nur Urteil (D15).
    static let recheckSymbolColor: Color = Palette.ink

    // Lauf 10 (Aufräumen): `lastReceipt`, `receiptStub` und `stubLine` entfernt. Lauf 11 (H5): auch `lastTile`
    // („Zuletzt“) und `lineRow` („erneut prüfen“) – beides steht jetzt in „Produkte“ (`ShelfView.recheckBanner`).
    // Lauf 12 (Aufräumen L11): auch `stubWords` und `detailLineLimit` (nur noch von Tests gelesen).
}

/// Zeile für eine Prüfung (Prüfrunde 26.12., D4): Packungsfoto 56 pt, Name, Treffer als rotes Wort, bei alten
/// Prüfungen der Hinweis "Erneut prüfen" in derselben Zeile.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: Check
    let profile: AllergyProfile
    /// Größe des Vorschaubilds (Produkte: 44 pt, D11).
    var thumbSize: CGFloat = 56
    /// Wie oft dieses Produkt geprüft wurde (Produkte gruppiert, D11). Ab 2 steht "4× geprüft · zuletzt …" darunter.
    var timesChecked = 1
    /// D27: Unterzeile, wenn es dasselbe Produkt in einer anderen Sorte gibt ("Sorte mit Kiwi").
    var variantNote: String? = nil
    /// Lauf 7 (D52): Urteils-Abzeichen unten rechts am Vorschaubild (Produkte).
    var showsBadge = false
    /// Lauf 12 (Y6): „Erneut prüfen“ von außen (Produktliste: nur Zeilen, die wirklich erinnert werden). nil = nach Alter.
    var due: Bool? = nil
    /// Lauf 13 (Z1): Dieselbe Ware wurde am … in einer anderen Zeile neu geprüft (andere Zutaten). Dann steht
    /// „Ältere Rezeptur – am … neu geprüft“ in Bernstein statt „Sorte mit …“, und ohne Treffer kein ruhiges Urteil.
    /// Lauf 14 (AB4): neutral „Gleicher Name, andere Zutaten – zuletzt am … geprüft“ (es kann auch eine zweite echte
    /// Sorte sein, keine ältere Rezeptur). Kein ruhiges Urteil bleibt.
    var recheckedLater: Date? = nil
    /// Lauf 18 (G8): Steht das Produkt auf der Merkliste der gewählten Person (Produktliste)?
    var isSaved = false
    /// Lauf 22 (Y7): Zusatzzeile mit dem Datum der letzten Prüfung in jeder Zeile (Produktliste).
    var showsDate = false

    /// Lauf 22 (Y7): „Geprüft am 29. Dez. 2026“ bzw. „7× geprüft · zuletzt 29. Dez. 2026“.
    /// Lauf 23 (Z2, Sicherheit): Gerichte und Speisekarten nennen ihre Art vorn („Gericht · Geprüft am …“) – sonst
    /// stand „Pad Thai“ wie eine Packung in der Liste.
    static func metaLine(count: Int, latest: Date, kind: CheckKind = .label) -> String {
        // Lauf 27 (AH3): Datum im selben Format wie der Belegkopf im Bericht (`CheckDate.day`).
        let date = count > 1 ? countLine(count, latest: latest)
            : T("shelf.row.date", CheckDate.day(latest))
        guard let name = kindName(kind) else { return date }
        return name + " · " + date
    }

    /// Lauf 23 (Z2): Name der Art für Gerichte und Speisekarten; Packungen ohne (nil).
    static func kindName(_ kind: CheckKind) -> String? {
        switch kind {
        case .dish: return T("check.unnamed.dish")
        case .menu: return T("check.unnamed.menu")
        case .label, .other: return nil
        }
    }

    /// Lauf 22 (Y7): VoiceOver liest bei fälligen Zeilen dazu „Geprüft vor über drei Monaten“ (der Kreispfeil ist
    /// ausgeblendet).
    static func metaAccessibility(count: Int, latest: Date, due: Bool, kind: CheckKind = .label) -> String {
        let line = metaLine(count: count, latest: latest, kind: kind)
        return due ? line + ", " + T("shelf.row.recheck") : line
    }

    /// Lauf 18 (G8): Steht das Produkt auf der Merkliste („passt für mich“), hat aber mit dem aktuellen Profil einen
    /// Treffer, warnt die Zeile deutlich (der Stern allein wirkte wie „passt“).
    static func warnsSaved(_ verdict: Verdict?, saved: Bool) -> Bool {
        saved && !(verdict?.hits.isEmpty ?? true)
    }

    static let savedWarningSymbol = "star.slash.fill"

    /// Lauf 13 (Z1): Zeichen und Farbe des Hinweises „Ältere Rezeptur“.
    static let olderSymbol = "clock.arrow.circlepath"
    static let olderColor: Color = Palette.amberInk

    /// Lauf 13 (Z1): Ohne Treffer zeigt eine ältere Rezeptur kein Urteil („Kein Treffer“ wäre veraltet und beruhigend);
    /// Treffer bleiben stehen (sie warnen).
    static func hidesVerdict(_ verdict: Verdict, recheckedLater: Date?) -> Bool {
        recheckedLater != nil && verdict.hits.isEmpty
    }

    /// Lauf 13 (Z1): Abzeichen der Zeile; ohne Treffer bei einer älteren Rezeptur die Uhr in Bernstein.
    static func badge(_ verdict: Verdict, recheckedLater: Date?, theme: Theme) -> (symbol: String, color: Color) {
        hidesVerdict(verdict, recheckedLater: recheckedLater) ? (olderSymbol, olderColor) : badge(verdict, theme: theme)
    }

    /// Lauf 21 (W6): keine Vorschau-Kachel mehr. Alle Etiketten hatten dieselbe Kachel (Beleg-Zeichen), Produkte waren
    /// daran nicht zu unterscheiden; Urteil, Zeichen und Farbe stehen schon in den Stufen-Zeilen. Die Zeile beginnt
    /// mit dem Namen.
    static let showsThumbnail = false

    /// Lauf 21 (W6): Einzug der Trennlinie unter einer Zeile – ohne Kachel bündig mit dem Namen.
    static func dividerInset(thumbSize: CGFloat) -> CGFloat {
        showsThumbnail ? thumbSize + 14 : 0
    }

    var body: some View {
        HStack(spacing: 14) {
            if CheckRow.showsThumbnail { thumbnailWithBadge }
            rowText
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.readableSecondary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var thumbnailWithBadge: some View {
            thumbnail
            .frame(width: thumbSize, height: thumbSize)
            .clipShape(RoundedRectangle(cornerRadius: thumbSize * 0.22, style: .continuous))
            // Heller Rand, damit helle Packungsfotos nicht in den Grund laufen.
            .overlay(RoundedRectangle(cornerRadius: thumbSize * 0.22, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
            .overlay(alignment: .bottomTrailing) {
                if showsBadge, let verdict {
                    let badge = CheckRow.badge(verdict, recheckedLater: recheckedLater, theme: theme)
                    // Lauf 12 (L14): kleiner (20 pt, Zeichen 11 pt) mit hellem 2-pt-Ring, liegt nicht mehr wie ein
                    // Knopf auf dem Vorschaubild.
                    Image(systemName: badge.symbol)
                        .font(.system(size: CheckRow.badgeSymbolSize, weight: .bold))
                        .foregroundStyle(badge.color)
                        .frame(width: CheckRow.badgeSize, height: CheckRow.badgeSize)
                        .background(Circle().fill(Palette.paper))
                        .overlay(Circle().strokeBorder(Palette.paper, lineWidth: CheckRow.badgeRing))
                        .overlay(Circle().strokeBorder(Palette.line, lineWidth: 0.5))
                        .offset(x: 4, y: 4)
                        .accessibilityHidden(true)
                }
            }
    }

    private var rowText: some View {
            VStack(alignment: .leading, spacing: 3) {
                Text(check.displayName)
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                if let recheckedLater {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Image(systemName: CheckRow.olderSymbol)
                            .font(.system(size: 12, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(ShelfGroup.olderRecipeNote(recheckedLater))
                            .font(theme.font(.caption, weight: .semibold))
                            .lineLimit(2)
                    }
                    .foregroundStyle(CheckRow.olderColor)
                } else if let variantNote {
                    Text(variantNote)
                        .font(theme.font(.caption))
                        .foregroundStyle(Color.readableSecondary)
                        .lineLimit(1)
                }
                if showsDate {
                    // Lauf 22 (Y7): jede Zeile der Produktliste mit derselben Zusatzzeile unter dem Namen („Geprüft am
                    // 29. Dez. 2026“ bzw. „7× geprüft · zuletzt …“). Fällige Zeilen zeigen dasselbe Datum mit dem
                    // Kreispfeil des Hinweisfelds davor (vorher eigene Zeile „Geprüft vor über drei Monaten“ ganz unten).
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        if isDue {
                            Image(systemName: ShieldView.recheckSymbol)
                                .font(.system(size: ShieldView.recheckSymbolSize, weight: .semibold))
                                .accessibilityHidden(true)
                        }
                        Text(CheckRow.metaLine(count: timesChecked, latest: check.date, kind: check.kind))
                            .font(theme.font(.caption))
                            .lineLimit(1)
                            .accessibilityLabel(CheckRow.metaAccessibility(count: timesChecked, latest: check.date, due: isDue,
                                                                           kind: check.kind))
                    }
                    .foregroundStyle(Color.readableSecondary)
                } else if timesChecked > 1 {
                    Text(CheckRow.countLine(timesChecked, latest: check.date))
                        .font(theme.font(.caption))
                        .foregroundStyle(Color.readableSecondary)
                        .lineLimit(1)
                }
                if let verdict, !CheckRow.hidesVerdict(verdict, recheckedLater: recheckedLater) {
                    // Lauf 7 (D52): Symbol vor der Zeile, damit enthalten, Spuren und möglich auch bei gleichem Rot
                    // unterscheidbar sind.
                    // Lauf 20 (U2, Sicherheit): je Stufe eine eigene Zeile mit eigenem Zeichen und der Farbe ihrer
                    // Schwere (vorher eine Zeile in der Farbe des stärksten Treffers mit nur einem Zeichen davor).
                    // Lauf 11 (H4): „enthalten“ fett, Spur/möglich mittel. Lauf 16 (Q2): nie abgeschnitten.
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(CheckRow.stageLines(verdict, theme: theme).enumerated()), id: \.offset) { _, stage in
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Image(systemName: stage.symbol)
                                    .font(.system(size: CheckRow.stageSymbolSize, weight: .semibold))
                                    .accessibilityHidden(true)
                                Text(stage.text)
                                    .font(theme.font(.subheadline, weight: stage.weight))
                                    .lineLimit(CheckRow.verdictLineLimit)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(stage.color)
                        }
                    }
                }
                if CheckRow.warnsSaved(verdict, saved: isSaved) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Image(systemName: CheckRow.savedWarningSymbol)
                            .font(.system(size: 12, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(T("favorite.nowHit"))
                            .font(theme.font(.caption, weight: .bold))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Palette.hitLine)
                }
                if isDue && !showsDate {
                    HStack(spacing: 4) {
                        Image(systemName: ShieldView.recheckSymbol)
                            .font(.system(size: ShieldView.recheckSymbolSize, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(T("shelf.row.recheck"))
                            .font(theme.font(.caption, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(ShieldView.recheckTint)
                }
            }
    }

    private var verdict: Verdict? {
        check.analysis.map { AllergenCheck.verdict(for: $0, profile: profile) }
    }

    private var isDue: Bool {
        if let due { return due }
        return check.kind == .label && !check.productName.isEmpty && ShelfInsights.daysSince(check.date) >= ShelfInsights.recheckDays
    }

    /// Lauf 12 (L14): Vorschau als Packungsfarbe mit Markenbuchstabe (das verkleinerte Foto war unlesbar). Die Farbe
    /// ist der Mittelwert des Fotos; ohne Foto Leinen mit dem Zeichen der Art.
    /// Lauf 13 (Z3): Die Farbe wird beim Sichern berechnet und gespeichert (`Check.packColorRGB`); vorher wurde
    /// das Foto bei jedem Neuzeichnen jeder Zeile neu geladen und gezeichnet. Ältere Prüfungen rechnen einmal nach.
    /// Lauf 16 (Q8): Vorschau als kleiner Küchenbeleg statt Buchstabe auf Packungsfarbe (wirkte generisch, die
    /// Farbe hatte keine Bedeutung). Papier des Belegs, links ein Rand in der Farbe der Stärke (Rot =
    /// meiden, Ocker = Vorsicht, Schiefer = kein Treffer, nie Grün), oben das Zeichen der Art (Zutatenliste,
    /// Gericht, Speisekarte), darunter zwei gedruckte Zeilen – eine davon in der Stärke-Farbe, wenn es Treffer gibt.
    private var thumbnail: some View {
        let edge = CheckRow.tileEdge(verdict, recheckedLater: recheckedLater)
        let marked = verdict.map { !$0.hits.isEmpty } ?? false
        return ZStack(alignment: .leading) {
            Palette.paper
            VStack(alignment: .leading, spacing: thumbSize * 0.08) {
                Image(systemName: CheckRow.tileSymbol(check.kind))
                    .font(.system(size: thumbSize * CheckRow.tileSymbolScale, weight: .semibold))
                    .foregroundStyle(Palette.secondaryInk)
                    .accessibilityHidden(true)
                Capsule()
                    .fill(marked ? edge : Palette.dots)
                    .frame(width: thumbSize * 0.5, height: CheckRow.tileLineHeight)
                Capsule()
                    .fill(Palette.dots)
                    .frame(width: thumbSize * 0.36, height: CheckRow.tileLineHeight)
            }
            .padding(.leading, CheckRow.tileEdgeWidth + thumbSize * 0.14)
            .padding(.top, thumbSize * 0.06)
            Rectangle()
                .fill(edge)
                .frame(width: CheckRow.tileEdgeWidth)
                .accessibilityHidden(true)
        }
    }

    /// Lauf 16 (Q8): Zeichen der Art in der Kachel.
    static func tileSymbol(_ kind: CheckKind) -> String {
        switch kind {
        case .dish: return "fork.knife"
        case .menu: return "menucard"
        default: return "list.bullet.rectangle.portrait"
        }
    }

    /// Lauf 16 (Q8): Farbe des Kachel-Rands nur nach Stärke: meiden Rot, Vorsicht/unklar Ocker, kein Treffer
    /// Schiefer, ältere Rezeptur ohne Treffer Ocker (wie das Uhr-Abzeichen), ohne Auswertung neutral. Nie Grün.
    static func tileEdge(_ verdict: Verdict?, recheckedLater: Date?) -> Color {
        guard let verdict else { return Palette.dots }
        if hidesVerdict(verdict, recheckedLater: recheckedLater) { return olderColor }
        switch VerdictTone.of(verdict) {
        case .avoid: return Palette.hitLine
        case .caution: return Palette.traceLine
        case .clear: return Palette.blueGrey
        case .neutral: return Palette.dots
        }
    }

    static let tileEdgeWidth: CGFloat = 5
    static let tileSymbolScale: CGFloat = 0.32
    static let tileLineHeight: CGFloat = 3
    /// Lauf 16 (Q8): Die Kachel zeigt keinen Buchstaben und keine Packungsfarbe mehr (getestet).
    static let tileShowsLetter = false
    /// Lauf 16 (Q2): Urteilszeile bis zwei Zeilen („Kein Treffer – keine Garantie“ nie abgeschnitten).
    /// Lauf 19 (T1): bis vier Zeilen – die Zeile nennt jetzt enthalten, Spuren und möglich zusammen.
    static let verdictLineLimit = 4

    /// Lauf 12 (L14): Buchstabe groß im Vorschaubild (Anteil der Kantenlänge).
    static let letterScale: CGFloat = 0.5

    /// Lauf 15 (O3): Name für den Buchstaben der Kachel: bei Etiketten der gelesene Produktname, bei Gerichten und
    /// Speisekarten der angezeigte Name („Pad Thai“ → „P“).
    static func tileName(_ check: Check) -> String {
        check.kind == .label ? check.productName : check.displayName
    }

    /// Lauf 12 (L14): erster Buchstabe der Marke, sonst des Produkts; `nil` ohne beides.
    static func initial(brand: String, name: String) -> String? {
        let source = brand.trimmingCharacters(in: .whitespaces).isEmpty ? name : brand
        guard let first = source.first(where: { $0.isLetter || $0.isNumber }) else { return nil }
        return String(first).uppercased()
    }

    /// Lauf 12 (L14): mittlere Farbe des Fotos (1 × 1 Pixel gezeichnet). Lauf 13 (Z3): Rechnung in `PackColor`.
    static func packColor(_ image: UIImage) -> UIColor? {
        PackColor.average(image)
    }

    /// Lauf 12 (L14): Helligkeit (0 dunkel … 1 hell) für die Schriftfarbe auf der Packungsfarbe.
    static func luminance(_ color: UIColor) -> CGFloat {
        PackColor.luminance(color)
    }

    /// Lauf 12 (L14): Weiß auf dunkler, Tinte auf heller Packungsfarbe; ohne Foto Tinte.
    static func letterColor(on color: UIColor?) -> Color {
        guard let color else { return Palette.ink }
        return luminance(color) < 0.6 ? Color.white : Color(hex: 0x2B2420)
    }

    /// "4× geprüft · zuletzt 26.12.2026". Lauf 27 (AH3): Datum wie im Belegkopf (`CheckDate.day`).
    static func countLine(_ count: Int, latest: Date) -> String {
        T("shelf.row.count", count, CheckDate.day(latest))
    }

    /// Was in der Zeile unter dem Namen steht: Treffer rot, Spuren rot bei schwerer Allergie, sonst bernstein,
    /// sonst das Urteil in seiner Farbe.
    /// Lauf 11 (H4, H14): Farbe wie im Bericht (Rot = meiden, Bernstein = Vorsicht/unklar, Schiefer = kein Treffer;
    /// Spur und möglich bei schwerer Allergie rot – Farbe darf nie beruhigen). „enthalten: …“ steht jetzt davor wie
    /// „Spuren: …“ und „möglich: …“, und die Namen sind dieselben kurzen wie auf Karte und Start („Nüsse“ statt
    /// „Schalenfrüchte (Nüsse)“).
    /// Lauf 19 (T1, Sicherheit): Die Zeile nennt alle Treffer wie der Bericht – „enthalten: Kiwi, Nüsse · Spuren:
    /// Erdnüsse, Sesam“. Vorher stand bei „enthalten“ nichts von den Spuren (Liste 2 Treffer, Bericht 4). Farbe nach
    /// dem stärksten Treffer.
    static func line(_ verdict: Verdict, theme: Theme) -> (text: String, color: Color, marked: Bool) {
        let style = VerdictStyle(verdict, theme: theme)
        if !verdict.contains.isEmpty {
            return (HitList.text(verdict), Palette.redInk, true)
        }
        if !verdict.traces.isEmpty {
            return (HitList.text(verdict), verdict.tracesMatter ? Palette.redInk : Palette.amberInk, true)
        }
        // Lauf 16 (Q2, Sicherheit): „Kein Treffer – keine Garantie“ auch in der Liste (vorher nur „Kein Treffer“).
        if verdict.level == .nothingFound { return (T("shelf.row.none"), Palette.blueGrey, false) }
        if !verdict.possible.isEmpty {
            return (HitList.text(verdict), verdict.tracesMatter ? Palette.redInk : Palette.amberInk, true)
        }
        return (style.title, style.color, false)
    }

    /// Lauf 11 (H14): kurzer Name eines Treffers („Nüsse“), eigene Einträge wie eingetragen.
    static func shortName(_ hit: Hit) -> String {
        HitList.shortName(hit)
    }

    /// Höchstens drei kurze Namen, durch Komma getrennt. Lauf 19 (T1): weitere als sichtbares „+n“.
    static func names(_ hits: [Hit]) -> String {
        HitList.names(hits)
    }

    /// Lauf 11 (H4): Schriftstärke der Urteilszeile: enthalten fett, Spur/möglich mittel, sonst normal.
    static func lineWeight(_ verdict: Verdict) -> Font.Weight {
        if !verdict.contains.isEmpty { return .bold }
        if verdict.level == .nothingFound { return .regular }
        if !verdict.traces.isEmpty || !verdict.possible.isEmpty { return .medium }
        return .regular
    }

    /// Lauf 7 (D52): Symbol vor der Urteilszeile, in derselben Reihenfolge wie `line`: enthalten = Kreuz, Spuren =
    /// Dreieck, möglich = Fragezeichen. "Kein Treffer" ohne Symbol (kein Häkchen, nie Grün).
    static func lineSymbol(_ verdict: Verdict) -> String? {
        if !verdict.contains.isEmpty { return FindingStatus.contains.symbol }
        if !verdict.traces.isEmpty { return FindingStatus.traces.symbol }
        // Lauf 16 (Q2): „Kein Treffer“ mit Info-Zeichen vor dem Wort wie im Bericht (vorher ohne Zeichen).
        if verdict.level == .nothingFound { return NoHitMark.symbol }
        if !verdict.possible.isEmpty { return FindingStatus.possible.symbol }
        // Lauf 20 (U2): „unklar“ ohne Treffer (z. B. Liste nicht lesbar) mit dem Zeichen für möglich/unklar.
        if verdict.level == .unclear { return FindingStatus.possible.symbol }
        return nil
    }

    /// Lauf 20 (U2, Sicherheit): eine Zeile der Produktliste je Stufe.
    struct StageLine: Equatable {
        let symbol: String
        let text: String
        let color: Color
        let weight: Font.Weight
    }

    /// Lauf 20 (U2, Sicherheit): Stufen der Zeile in der Reihenfolge des Berichts – enthalten (Achteck, Rot), Spuren
    /// (gestrichelter Kreis), möglich (Lauf 22, Y1: ebenfalls gestrichelter Kreis, das Wort „möglich“ steht direkt
    /// daneben); Spur und möglich rot bei schwerer Allergie, sonst ocker (Farbe nur nach
    /// Schwere). Ohne Treffer eine Zeile: „Kein Treffer – keine Garantie“ (Info-Zeichen, Schiefer, nie grün) bzw. das
    /// Urteil „unklar“. Die Texte zusammen sind genau `HitList.text` (Trefferzahl Liste = Bericht).
    static func stageLines(_ verdict: Verdict, theme: Theme) -> [StageLine] {
        let soft = verdict.tracesMatter ? Palette.redInk : Palette.amberInk
        let lines: [StageLine] = HitList.groups(verdict).map { group in
            let status = group.hits.first?.status ?? .possible
            return StageLine(symbol: status.symbol, text: T(group.key, HitList.names(group.hits)),
                             color: status == .contains ? Palette.redInk : soft,
                             weight: status == .contains ? .bold : .medium)
        }
        if !lines.isEmpty { return lines }
        if verdict.level == .nothingFound {
            return [StageLine(symbol: NoHitMark.symbol, text: T("shelf.row.none"), color: Palette.blueGrey, weight: .regular)]
        }
        let style = VerdictStyle(verdict, theme: theme)
        return [StageLine(symbol: lineSymbol(verdict) ?? FindingStatus.possible.symbol, text: style.title,
                          color: style.color, weight: .regular)]
    }

    /// Lauf 20 (U2): Zeichen vor jeder Stufe (vorher 12 pt).
    static let stageSymbolSize: CGFloat = 13

    /// Lauf 7 (D52): Urteils-Abzeichen am Vorschaubild. Treffer wie die Zeile; "Kein Treffer" neutral mit Lupe in
    /// Blaugrau (kein Häkchen, nie Grün).
    static func badge(_ verdict: Verdict, theme: Theme) -> (symbol: String, color: Color) {
        let row = CheckRow.line(verdict, theme: theme)
        if let symbol = CheckRow.lineSymbol(verdict) { return (symbol, row.color) }
        // Lauf 15 (O4): neutrales Zeichen statt Lupe, wie im Kopf des Berichts.
        if verdict.level == .nothingFound { return (NoHitMark.symbol, Palette.blueGrey) }
        return (VerdictStyle(verdict, theme: theme).symbol, row.color)
    }

    /// Lauf 11 (H4): Abzeichen 26 pt mit 18-pt-Zeichen (vorher 22 pt mit rund 14 pt, wirkte wie 16 px).
    /// Lauf 12 (L14): 20 pt mit 12-pt-Zeichen und hellem 2-pt-Ring (26 pt lag wie ein Knopf auf dem Bild).
    /// Lauf 15 (O3): Urteil als Zeichen mit 20 pt (vorher 12 pt, ≈ 12 px im Bild kaum lesbar) auf 28-pt-Papierkreis.
    static let badgeSize: CGFloat = 28
    static let badgeSymbolSize: CGFloat = 20
    static let badgeRing: CGFloat = 2
}

/// Lauf 19 (T1, T3, Sicherheit): Treffer einer Prüfung als kurzer Text für Listen und den Querverweis, ohne
/// View-Aufruf (auch für `CrossCheck`). Je Stufe höchstens `maxNames` kurze Namen, weitere als sichtbares „+n“ – nie
/// still gekürzt. Reihenfolge wie im Bericht: enthalten, Spuren, möglich.
enum HitList {
    static let maxNames = 3

    /// Kurzer Name eines Treffers („Nüsse“), eigene Einträge wie eingetragen.
    static func shortName(_ hit: Hit) -> String {
        hit.allergen?.shortTitle ?? hit.title
    }

    /// Wie viele Namen einer Stufe nicht ausgeschrieben sind (stehen als „+n“ da).
    static func hiddenCount(_ hits: [Hit]) -> Int {
        max(0, hits.count - maxNames)
    }

    /// „Kiwi, Nüsse“ bzw. „A, B, C +2“.
    static func names(_ hits: [Hit]) -> String {
        let shown = hits.prefix(maxNames).map { shortName($0) }.joined(separator: ", ")
        let hidden = hiddenCount(hits)
        return hidden > 0 ? shown + " +" + String(hidden) : shown
    }

    /// Stufen mit Treffern, jeweils mit dem Textschlüssel („enthalten: %@“, „Spuren: %@“, „möglich: %@“).
    static func groups(_ verdict: Verdict) -> [(key: String, hits: [Hit])] {
        let all: [(key: String, hits: [Hit])] = [("shelf.row.contains", verdict.contains),
                                                 ("summary.traces", verdict.traces),
                                                 ("summary.possible", verdict.possible)]
        return all.filter { !$0.hits.isEmpty }
    }

    /// „enthalten: Kiwi, Nüsse · Spuren: Erdnüsse, Sesam“; ohne Treffer leer.
    static func text(_ verdict: Verdict) -> String {
        stages(verdict).map(\.text).joined(separator: " · ")
    }

    /// Lauf 22 (Y5): eine Stufe als eigene Zeile („enthalten: Nüsse“, „Spuren: Sesam“) mit dem Zeichen der Stufe und
    /// der Farbe ihrer Schwere – wie in der Produktliste.
    struct Stage: Equatable {
        let status: FindingStatus
        let symbol: String
        let text: String
        let color: Color
    }

    /// Lauf 22 (Y5): Stufen mit Treffern in der Reihenfolge des Berichts. Zusammen genau `text` (Trefferzahl gleich).
    static func stages(_ verdict: Verdict) -> [Stage] {
        groups(verdict).map { group in
            let status = group.hits.first?.status ?? .possible
            return Stage(status: status, symbol: status.symbol, text: T(group.key, names(group.hits)),
                         color: status.ink(tracesMatter: verdict.tracesMatter))
        }
    }

    /// Zahl der Treffer, die der Text nennt (ausgeschriebene Namen plus „+n“). Gleich `verdict.hits.count` (getestet).
    static func listedCount(_ verdict: Verdict) -> Int {
        groups(verdict).reduce(0) { $0 + min($1.hits.count, maxNames) + hiddenCount($1.hits) }
    }
}

/// Lauf 19 (T4, Sicherheit): kleine, feste Zeile „Keine Garantie – Rezepturen ändern sich.“ über Produktlisten (Start
/// „Zuletzt geprüft“ und „Produkte“); die Zeilen „Kein Treffer – keine Garantie“ bleiben zusätzlich.
struct ListGuaranteeNote: View {
    @Environment(\.theme) private var theme

    static var text: String { T("bon.noguarantee") }
    /// Lauf 23 (Z1, Sicherheit): kein Zeichen mehr (vorher dasselbe „i“ wie der Status „Kein Treffer“ darunter).
    static let symbol: String? = nil

    var body: some View {
        Text(ListGuaranteeNote.text)
            .fixedSize(horizontal: false, vertical: true)
        .font(theme.font(.caption, weight: .medium))
        .foregroundStyle(Palette.secondaryInk)
    }
}

/// Lauf 20 (U2, Sicherheit): kurze Legende über Produktlisten: welches Zeichen welche Stufe heißt (enthalten, Spur,
/// möglich/unklar, kein Treffer) und was die Farben heißen (Rot = meiden, Ocker = Vorsicht). Zeichen in Tinte, weil
/// die Farbe in der Zeile von der Person abhängt.
struct StageLegend: View {
    @Environment(\.theme) private var theme

    /// Zeichen und Text je Stufe, in der Reihenfolge der Zeilen.
    static var items: [(symbol: String, key: String)] {
        [(FindingStatus.contains.symbol, "list.legend.contains"),
         (FindingStatus.traces.symbol, "list.legend.traces"),
         (FindingStatus.possible.symbol, "list.legend.unclear"),
         (NoHitMark.symbol, "list.legend.none")]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            FlowLayout(spacing: 10) {
                ForEach(Array(StageLegend.items.enumerated()), id: \.offset) { _, item in
                    HStack(spacing: 4) {
                        Image(systemName: item.symbol)
                            .font(.system(size: CheckRow.stageSymbolSize - 1, weight: .semibold))
                            .accessibilityHidden(true)
                        Text(T(item.key)).lineLimit(1)
                    }
                }
            }
            FlowLayout(spacing: 10) {
                Text(T("bon.legend.color")).lineLimit(1)
                ForEach(Array(ReceiptLegend.dotColors.enumerated()), id: \.offset) { index, color in
                    HStack(spacing: 4) {
                        Circle().fill(color)
                            .frame(width: ReceiptLegend.dotSize, height: ReceiptLegend.dotSize)
                            .accessibilityHidden(true)
                        Text(T(index == 0 ? "bon.legend.avoid" : "bon.legend.caution")).lineLimit(1)
                    }
                }
            }
        }
        .font(theme.font(.caption, weight: .medium))
        .foregroundStyle(Palette.secondaryInk)
        .accessibilityElement(children: .combine)
    }
}

/// Lauf 13 (Z3): Packungsfarbe der Vorschau, außerhalb der Ansicht (läuft auch abseits des Hauptthreads).
/// Gespeichert als 0xRRGGBB in `Check.packColorRGB`; `missing` = kein Foto oder nicht lesbar.
enum PackColor {
    static let missing = -1

    /// Mittlere Farbe des Fotos (1 × 1 Pixel gezeichnet).
    static func average(_ image: UIImage) -> UIColor? {
        guard let cgImage = image.cgImage else { return nil }
        var pixel: [UInt8] = [0, 0, 0, 0]
        let drawn: Bool = pixel.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            return true
        }
        guard drawn else { return nil }
        return UIColor(red: CGFloat(pixel[0]) / 255, green: CGFloat(pixel[1]) / 255, blue: CGFloat(pixel[2]) / 255, alpha: 1)
    }

    /// Helligkeit (0 dunkel … 1 hell).
    static func luminance(_ color: UIColor) -> CGFloat {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return 1 }
        return 0.299 * red + 0.587 * green + 0.114 * blue
    }

    /// Farbe als 0xRRGGBB.
    static func rgb(_ color: UIColor) -> Int {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return missing }
        func byte(_ value: CGFloat) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }
        return (byte(red) << 16) | (byte(green) << 8) | byte(blue)
    }

    /// Gespeicherte Farbe einer Prüfung aus dem Foto (`missing` ohne Foto).
    static func rgb(photoData: Data?) -> Int {
        guard let data = photoData, let image = UIImage(data: data), let color = average(image) else { return missing }
        return rgb(color)
    }

    /// Lauf 15 (O3, Sicherheit): Farbtöne, die als Grün gelesen werden können (Gelbgrün bis Türkis, 50°–195°).
    static let greenHues: ClosedRange<CGFloat> = (50.0 / 360.0)...(195.0 / 360.0)
    /// Lauf 15 (O3): höchste Sättigung der Kachel (vorher die volle Packungsfarbe).
    static let maxSaturation: CGFloat = 0.28
    /// Lauf 15 (O3): Ersatz-Farbton für grüne Packungen: warmes Beige-Braun (35°), wie das Papier des Belegs.
    static let neutralHue: CGFloat = 35.0 / 360.0
    static let neutralSaturation: CGFloat = 0.16
    /// Lauf 15 (O3): Helligkeit der Kachel begrenzt (nicht schwarz, nicht weiß wie der Grund).
    static let minBrightness: CGFloat = 0.42
    static let maxBrightness: CGFloat = 0.88

    /// Lauf 15 (O3, Sicherheit): Kachelfarbe aus der Packungsfarbe: entsättigt (≤ 0,28) und ohne Grünton – ein Grün
    /// wird zum gedämpften Beige-Braun gleicher Helligkeit. Grün darf in Spurenfrei nie neben einem Urteil stehen.
    static func tile(_ color: UIColor) -> UIColor {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        guard color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) else {
            return UIColor(hue: neutralHue, saturation: neutralSaturation, brightness: 0.8, alpha: 1)
        }
        let shownBrightness = min(max(brightness, minBrightness), maxBrightness)
        if greenHues.contains(hue) {
            return UIColor(hue: neutralHue, saturation: min(saturation, neutralSaturation), brightness: shownBrightness, alpha: 1)
        }
        return UIColor(hue: hue, saturation: min(saturation, maxSaturation), brightness: shownBrightness, alpha: 1)
    }

    /// Lauf 15 (O3): Ist eine Farbe grünlich (Grün-Anteil über Rot und Blau)? Für Tests und Prüfungen.
    static func looksGreen(_ color: UIColor) -> Bool {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return false }
        return green > max(red, blue) + 0.004
    }

    /// Gespeicherter Wert zurück als Farbe (`nil` = noch nicht berechnet oder kein Foto).
    static func color(rgb: Int?) -> UIColor? {
        guard let rgb, rgb >= 0, rgb <= 0xFFFFFF else { return nil }
        return UIColor(red: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255,
                       blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
    }
}
