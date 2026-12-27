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
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: (CheckKind) -> Void
    let onShowShelf: () -> Void
    let onShowProfile: () -> Void
    var onShowCard: () -> Void = {}

    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    private var profile: AllergyProfile { person.profile }

    private var due: [Check] { ShelfInsights.dueForRecheck(checks) }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Lauf 9 (Küchenbeleg, Bild D-1; Mangel F4): Personen als Kapseln mit Gesicht, ein Beleg mit dem
                // einzigen Hauptknopf, darunter höchstens zwei Nebenaktionen (bei schwerer Allergie dazu die
                // Notfall-Karte) und „Zuletzt“ als eine Zeile.
                VStack(alignment: .leading, spacing: 16) {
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
                    rows
                    if let last = checks.first { lastTile(last) }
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
    static func personLine(_ person: Person) -> String {
        let names = chips(for: person)
        guard let first = names.first else { return T("home.sentence.choose") }
        let head = person.profile.severity.tracesMatter ? T("home.person.severe", first) : first
        return names.count > 1 ? head + " +\(names.count - 1)" : head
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
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(people) { candidate in personCapsule(candidate) }
                    Button(action: onShowProfile) {
                        Image(systemName: "plus")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Palette.secondaryInk)
                            .frame(width: 48, height: 48)
                            .overlay(Circle().strokeBorder(Palette.secondaryInk,
                                                           style: StrokeStyle(lineWidth: 2, dash: [4, 3])))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("home.person.add"))
                }
                .padding(2)
            }
        }
    }

    private func personCapsule(_ candidate: Person) -> some View {
        let selected = candidate.id == person.id
        return Button {
            Haptics.tick()
            activeID = candidate.id
        } label: {
            HStack(spacing: 10) {
                FaceView(isMe: candidate.isMe, size: ShieldView.personFace)
                VStack(alignment: .leading, spacing: 1) {
                    Text(candidate.name)
                        .font(theme.font(.body, weight: .bold))
                        .foregroundStyle(Palette.ink)
                    HStack(spacing: 4) {
                        // Verbesserung 6: roter 6-pt-Punkt bei schwerer Allergie (Farbe = Stärke).
                        if candidate.profile.severity.tracesMatter {
                            Circle().fill(Palette.hitLine).frame(width: 6, height: 6).accessibilityHidden(true)
                        }
                        Text(ShieldView.personLine(candidate))
                            .font(theme.font(.footnote, weight: .medium))
                            .foregroundStyle(Palette.secondaryInk)
                    }
                }
                .lineLimit(1)
            }
            .padding(.leading, 8)
            .padding(.trailing, 16)
            .frame(height: ShieldView.personHeight)
            .background(Capsule().fill(Palette.paper))
            .overlay(Capsule().strokeBorder(selected ? Palette.ink : Palette.dots, lineWidth: selected ? 2 : 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(ShieldView.sentence(for: candidate))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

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
    static let viewfinderHeight: CGFloat = 130
    /// Ecke der weißen Karte und des Suchers.
    static let cardCorner: CGFloat = 20

    /// Lauf 9 (Entwurf D, Bild 1): „Neuer Beleg“ als Bon mit Zackenrand unten. Kopfzeile in Mono, gezeichnete
    /// Packung mit Sucher-Ecken, zwei Sätze, der einzige Hauptknopf. Das Guthaben steht darunter auf dem Leinen.
    private var scanCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text(T("home.new").uppercased())
                Spacer(minLength: 8)
                Text(T("home.for", person.isMe ? T("person.me") : person.name).uppercased())
                    .lineLimit(1)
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
        .padding(.top, 18)
        .padding(.bottom, 22)
        .frame(maxWidth: .infinity)
        .receiptPaper(fill: Palette.paper, top: false, bottom: true)
    }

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
        VStack(alignment: .leading, spacing: 9) {
            ForEach(Array(ShieldView.sketchWidths.enumerated()), id: \.offset) { index, width in
                Capsule()
                    // Der Zettel bleibt auch dunkel hell, darum feste Farben.
                    .fill(index == ShieldView.sketchRedLine ? Color(hex: 0xB3141F) : Color(hex: 0x685B51).opacity(0.5))
                    .frame(width: width * (index == ShieldView.sketchRedLine ? 0.5 : 0.8), height: 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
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
    /// Mindesthöhe jeder Zeile (Punkt 6: ≥ 56 pt statt drei 112-pt-Kacheln).
    static let rowMinHeight: CGFloat = 56
    /// Breite der Symbolspalte in der Liste (Lauf 5: Zeilen ohne Packungsfoto, darum 32 statt 56).
    static let symbolColumn: CGFloat = 32

    /// Lauf 9 (Entwurf D): Nebenaktionen als Kacheln nebeneinander (Papier, Ecke 14, 1-pt-Linie), darunter bei
    /// Bedarf „erneut prüfen“ als eine Zeile.
    static let tileCorner: CGFloat = 14

    private var rows: some View {
        let tileShape = RoundedRectangle(cornerRadius: ShieldView.tileCorner, style: .continuous)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                ForEach(ShieldView.visibleRows(severity: profile.severity)) { row in
                    Button { open(row) } label: { tile(row) }
                        .buttonStyle(.plain)
                }
            }
            if !due.isEmpty {
                Button(action: onShowShelf) {
                    lineRow(symbol: "arrow.triangle.2.circlepath",
                            title: due.count == 1 ? T("home.recheck.title.one") : T("home.recheck.title", due.count),
                            detail: ShieldView.recheckDetail(count: due.count))
                }
                .buttonStyle(.plain)
                .background(Palette.paper, in: tileShape)
                .overlay(tileShape.strokeBorder(Palette.dots, lineWidth: 1))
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

    /// Lauf 6 (D31): Unterzeilen höchstens eine Zeile. Lauf 7 (D42): zwei Zeilen, "Du hast es vor über drei Monaten
    /// geprüft …" war abgeschnitten.
    static let detailLineLimit = 2

    private func lineRow(symbol: String, title: String, detail: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(ShieldView.recheckSymbolColor)
                .frame(width: ShieldView.symbolColumn)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.body, weight: .semibold)).foregroundStyle(Palette.ink)
                if let detail {
                    Text(detail).font(theme.font(.footnote)).foregroundStyle(Palette.secondaryInk)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : ShieldView.detailLineLimit)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.readableSecondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(minHeight: ShieldView.rowMinHeight)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Letzter Beleg

    /// Lauf 9 (Entwurf D, Mangel F4): „Zuletzt“ als eine Kachel mit Urteilszeichen, Name und Urteil; führt zum Beleg.
    /// „Alle Produkte“ rechts daneben als Verweis.
    private func lastTile(_ last: Check) -> some View {
        let shape = RoundedRectangle(cornerRadius: ShieldView.tileCorner, style: .continuous)
        let verdict = last.analysis.map { AllergenCheck.verdict(for: $0, profile: profile) }
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("home.last.short").uppercased())
                    .font(.system(size: monoSize, weight: .medium, design: .monospaced))
                    .tracking(ReceiptFont.monoTracking)
                    .foregroundStyle(Palette.mono)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button(T("home.last.all"), action: onShowShelf)
                    .font(theme.font(.footnote, weight: .semibold))
                    .tint(theme.accent)
            }
            .padding(.horizontal, AppLayout.edge - ShieldView.paperEdge)
            NavigationLink { CheckDetailView(check: last) } label: {
                HStack(spacing: 10) {
                    if let verdict, let symbol = VerdictHeader.symbol(for: verdict) {
                        Image(systemName: symbol)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(VerdictTone.of(verdict).symbolColor)
                            .accessibilityHidden(true)
                    } else {
                        Image(systemName: "magnifyingglass")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Palette.blueGrey)
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(last.displayName)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                        if let verdict {
                            let line = CheckRow.line(verdict, theme: theme)
                            Text(last.date.formatted(.relative(presentation: .named)) + " · " + line.text)
                                .font(theme.font(.caption, weight: .medium))
                                .foregroundStyle(Palette.secondaryInk)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.secondaryInk)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: ShieldView.rowMinHeight, alignment: .leading)
                .background(Palette.paper, in: shape)
                .overlay(shape.strokeBorder(Palette.dots, lineWidth: 1))
                .contentShape(shape)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
    }

    /// "Letzter Beleg" als Bon-Abriss: Name, wann, und bis zu drei markierte Stellen aus der Zutatenliste.
    private func lastReceipt(_ last: Check) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("home.last.title"))
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(Palette.secondaryInk)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button(T("home.last.all"), action: onShowShelf)
                    .font(theme.font(.footnote, weight: .semibold))
                    .tint(theme.accent)
            }
            NavigationLink { CheckDetailView(check: last) } label: { receiptStub(last) }
                .buttonStyle(.plain)
        }
    }

    private func receiptStub(_ check: Check) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(check.displayName)
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(check.date.formatted(.relative(presentation: .named)))
                    .font(.system(size: monoSize, design: .monospaced))
                    .foregroundStyle(Palette.mono)
                    .lineLimit(1)
            }
            stubLine(check)
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .receiptPaper()
        .accessibilityElement(children: .combine)
    }

    /// Bis zu drei markierte Wörter mit Auslassungen dazwischen; ohne Markierung die Urteilszeile wie in Listen.
    @ViewBuilder
    private func stubLine(_ check: Check) -> some View {
        let words = ShieldView.stubWords(check, profile: profile)
        if words.isEmpty {
            if let analysis = check.analysis {
                let line = CheckRow.line(AllergenCheck.verdict(for: analysis, profile: profile), theme: theme)
                Text(line.text)
                    .font(theme.font(.subheadline, weight: line.marked ? .semibold : .regular))
                    .foregroundStyle(line.color)
                    .lineLimit(1)
            }
        } else {
            WordFlow(lineSpacing: 4) {
                ForEach(words) { word in
                    HStack(spacing: 0) {
                        Text(verbatim: "… ")
                            .font(.system(size: monoSize + 2, design: .monospaced))
                            .foregroundStyle(Palette.mono)
                        if let status = word.status {
                            let tone = status.tone(tracesMatter: profile.severity.tracesMatter)
                            Text(word.text)
                                .font(.subheadline.weight(tone.weight))
                                .foregroundStyle(tone.onFill)
                                .padding(.horizontal, 3)
                                .padding(.vertical, 1)
                                .background(MarkFill(tone: tone))
                        }
                        Text(verbatim: " ")
                    }
                }
                Text(verbatim: "…")
                    .font(.system(size: monoSize + 2, design: .monospaced))
                    .foregroundStyle(Palette.mono)
            }
        }
    }

    /// Markierte Wörter für den Bon-Abriss (höchstens drei, jedes Wort nur einmal).
    static func stubWords(_ check: Check, profile: AllergyProfile) -> [MarkedWord] {
        guard let analysis = check.analysis, check.kind == .label else { return [] }
        let marking = LabelMarking.make(analysis, profile: profile, translated: true)
        var seen = Set<String>()
        var out: [MarkedWord] = []
        for word in marking.ingredients + marking.traces where word.status != nil {
            let key = word.text.lowercased()
            if seen.contains(key) { continue }
            seen.insert(key)
            out.append(word)
            if out.count == 3 { break }
        }
        return out
    }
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

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack { Palette.surface; Image(systemName: symbol).foregroundStyle(Color.readableSecondary) }
                }
            }
            .frame(width: thumbSize, height: thumbSize)
            .clipShape(RoundedRectangle(cornerRadius: thumbSize * 0.22, style: .continuous))
            // Heller Rand, damit helle Packungsfotos nicht in den Grund laufen.
            .overlay(RoundedRectangle(cornerRadius: thumbSize * 0.22, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
            .overlay(alignment: .bottomTrailing) {
                if showsBadge, let verdict {
                    let badge = CheckRow.badge(verdict, theme: theme)
                    Image(systemName: badge.symbol)
                        .font(.system(size: CheckRow.badgeSize * 0.62, weight: .bold))
                        .foregroundStyle(badge.color)
                        .frame(width: CheckRow.badgeSize, height: CheckRow.badgeSize)
                        .background(Circle().fill(Palette.paper))
                        .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1))
                        .offset(x: 5, y: 5)
                        .accessibilityHidden(true)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(check.displayName)
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                if let variantNote {
                    Text(variantNote)
                        .font(theme.font(.caption))
                        .foregroundStyle(Color.readableSecondary)
                        .lineLimit(1)
                }
                if timesChecked > 1 {
                    Text(CheckRow.countLine(timesChecked, latest: check.date))
                        .font(theme.font(.caption))
                        .foregroundStyle(Color.readableSecondary)
                        .lineLimit(1)
                }
                if let verdict {
                    let line = CheckRow.line(verdict, theme: theme)
                    // Lauf 7 (D52): Symbol vor der Zeile, damit enthalten, Spuren und möglich auch bei gleichem Rot
                    // unterscheidbar sind (Kreuz, Dreieck, Fragezeichen).
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        if let symbol = CheckRow.lineSymbol(verdict) {
                            Image(systemName: symbol)
                                .font(.system(size: 12, weight: .semibold))
                                .accessibilityHidden(true)
                        }
                        Text(line.text)
                            .font(theme.font(.subheadline, weight: line.marked ? .semibold : .regular))
                            .lineLimit(1)
                    }
                    .foregroundStyle(line.color)
                }
                if isDue {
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
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.readableSecondary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var verdict: Verdict? {
        check.analysis.map { AllergenCheck.verdict(for: $0, profile: profile) }
    }

    private var isDue: Bool {
        check.kind == .label && !check.productName.isEmpty && ShelfInsights.daysSince(check.date) >= ShelfInsights.recheckDays
    }

    private var symbol: String {
        switch check.kind {
        case .dish: return "fork.knife"
        case .menu: return "menucard"
        default: return "list.bullet.rectangle.portrait"
        }
    }

    /// "4× geprüft · zuletzt 26. Dez. 2026".
    static func countLine(_ count: Int, latest: Date) -> String {
        T("shelf.row.count", count, latest.formatted(date: .abbreviated, time: .omitted))
    }

    /// Was in der Zeile unter dem Namen steht: Treffer rot, Spuren rot bei schwerer Allergie, sonst bernstein,
    /// sonst das Urteil in seiner Farbe.
    static func line(_ verdict: Verdict, theme: Theme) -> (text: String, color: Color, marked: Bool) {
        if !verdict.contains.isEmpty {
            return (verdict.contains.prefix(3).map(\.title).joined(separator: ", "), Palette.redInk, true)
        }
        if !verdict.traces.isEmpty {
            let names = verdict.traces.prefix(3).map(\.title).joined(separator: ", ")
            return (T("summary.traces", names), verdict.tracesMatter ? Palette.redInk : Palette.amberInk, true)
        }
        let style = VerdictStyle(verdict, theme: theme)
        if verdict.level == .nothingFound { return (T("verdict.none.short"), Palette.blueGrey, false) }
        if !verdict.possible.isEmpty {
            return (T("summary.possible", verdict.possible.prefix(3).map(\.title).joined(separator: ", ")),
                    verdict.tracesMatter ? Palette.redInk : Palette.amberInk, true)
        }
        return (style.title, style.color, false)
    }

    /// Lauf 7 (D52): Symbol vor der Urteilszeile, in derselben Reihenfolge wie `line`: enthalten = Kreuz, Spuren =
    /// Dreieck, möglich = Fragezeichen. "Kein Treffer" ohne Symbol (kein Häkchen, nie Grün).
    static func lineSymbol(_ verdict: Verdict) -> String? {
        if !verdict.contains.isEmpty { return FindingStatus.contains.symbol }
        if !verdict.traces.isEmpty { return FindingStatus.traces.symbol }
        if verdict.level == .nothingFound { return nil }
        if !verdict.possible.isEmpty { return FindingStatus.possible.symbol }
        return nil
    }

    /// Lauf 7 (D52): Urteils-Abzeichen am Vorschaubild. Treffer wie die Zeile; "Kein Treffer" neutral mit Lupe in
    /// Blaugrau (kein Häkchen, nie Grün).
    static func badge(_ verdict: Verdict, theme: Theme) -> (symbol: String, color: Color) {
        let row = CheckRow.line(verdict, theme: theme)
        if let symbol = CheckRow.lineSymbol(verdict) { return (symbol, row.color) }
        if verdict.level == .nothingFound { return ("magnifyingglass", Palette.blueGrey) }
        return (VerdictStyle(verdict, theme: theme).symbol, row.color)
    }

    static let badgeSize: CGFloat = 22
}
