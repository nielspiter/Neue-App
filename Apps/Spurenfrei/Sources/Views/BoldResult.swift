import PhotoCore
import SwiftUI

// Neue Gestaltung (`LookVariant.bold`), Ergebnis: Die Lebensmittel geben die Antwort. Regeln und Maße: `FoodArt.swift`.

/// Die Antwort in Bildern: je Stufe ein Feld über die ganze Breite, enthalten oben, Spur darunter. Kein Rahmen, keine Trennlinie:
/// Die Fläche gehört den Lebensmitteln. Jeder Treffer steht mit Namen da.
struct FoodPlate: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let verdict: Verdict

    private var zones: [PlateZone] { PlateZone.all(verdict) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(PlatePlan.all, id: \.room) { plan in
                content(plan).frame(minWidth: plan.room, idealWidth: plan.room, maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func content(_ plan: PlatePlan) -> some View {
        VStack(spacing: PlatePlan.zoneGap) {
            ForEach(zones) { zone in field(zone, plan: plan) }
        }
    }

    private func field(_ zone: PlateZone, plan: PlatePlan) -> some View {
        let shape = RoundedRectangle(cornerRadius: PlatePlan.corner, style: .continuous)
        return Group {
            if zone.hits.count == 1, let hit = zone.hits.first {
                single(hit, plan: plan)
            } else {
                VStack(spacing: PlatePlan.rowGap) {
                    caption(zone.status)
                    if zone.hits.count == 2 {
                        pair(zone.hits, plan: plan)
                    } else {
                        grid(zone.hits)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, plan.edge)
        .frame(maxWidth: .infinity)
        .background(shape.fill(zone.tone(tracesMatter: verdict.tracesMatter).tint))
    }

    /// Ein einzelner Treffer: großes Bild, Stufe und Name groß daneben. So bleibt auf dem kleinen iPhone auch die Warnung für eine
    /// andere Person im ersten Bild.
    private func single(_ hit: Hit, plan: PlatePlan) -> some View {
        let food: FoodItem = FoodItem.of(hit)
        return HStack(spacing: 16) {
            FoodPicture(image: food.image, size: plan.single, hasBack: false)
            VStack(alignment: .leading, spacing: 2) {
                caption(hit.status)
                Text(food.name)
                    .font(theme.font(.title, weight: .bold))
                    .foregroundStyle(BoldLook.ink)
                    .lineLimit(PlateZone.lines(food.name, most: 3))
                    .minimumScaleFactor(0.5)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(food, hit.status))
    }

    private func pair(_ hits: [Hit], plan: PlatePlan) -> some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(hits) { hit in
                item(hit, picture: plan.picture, font: theme.font(.headline, weight: .bold)).frame(maxWidth: .infinity)
            }
        }
    }

    private func grid(_ hits: [Hit]) -> some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(hits) { hit in
                item(hit, picture: PlatePlan.gridPicture(count: verdict.hits.count), font: theme.font(.subheadline, weight: .semibold))
            }
        }
    }

    /// Drei nebeneinander, bei langen Namen oder größerer Schrift zwei.
    private var columns: [GridItem] {
        let longest: Int = verdict.hits.map { PlateZone.longestWord(HitList.shortName($0)) }.max() ?? 0
        let isWide: Bool = longest > 11 || dynamicTypeSize > .large
        return [GridItem(.adaptive(minimum: isWide ? 128 : 88), spacing: 6, alignment: .top)]
    }

    private func caption(_ status: FindingStatus) -> some View {
        HStack(spacing: 6) {
            Image(systemName: status.symbol)
                .fontWeight(.bold)
                .accessibilityHidden(true)
            Text(CheckReport.statusWord(status, tracesMatter: verdict.tracesMatter))
        }
        .font(theme.font(.headline, weight: .semibold))
        .foregroundStyle(status.ink(tracesMatter: verdict.tracesMatter))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func item(_ hit: Hit, picture: CGFloat, font: Font) -> some View {
        let food: FoodItem = FoodItem.of(hit)
        return VStack(spacing: PlatePlan.nameGap) {
            FoodPicture(image: food.image, size: picture, hasBack: false)
            Text(food.name)
                .font(font)
                .foregroundStyle(BoldLook.ink)
                .lineLimit(PlateZone.lines(food.name, most: 3))
                .minimumScaleFactor(0.6)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(food, hit.status))
    }

    private func spoken(_ food: FoodItem, _ status: FindingStatus) -> String {
        food.name + ", " + CheckReport.statusWord(status, tracesMatter: verdict.tracesMatter)
    }
}

/// „Kein Treffer“: ein neutrales Feld, oben mit Lupe „Gesucht und nicht gefunden“, darunter die gesuchten Lebensmittel: in ihren
/// Farben, damit man sie erkennt, aber klein, jedes auf einer grauen Scheibe mit Lupe. Was im Produkt steckt, liegt dagegen groß und frei auf
/// Rot. Kein Haken, kein Grün, kein Durchstreichen (das sähe aus wie ein „frei von“-Siegel); kein gestrichelter Ring, der bedeutet „Spur“. Das Feld steht erst nach der Warnung, damit sie ohne Rollen ganz zu lesen ist.
struct SearchedFoods: View {
    @Environment(\.theme) private var theme
    let items: [FoodItem]

    static let most = 3

    static func sentence(_ items: [FoodItem]) -> String {
        T("verdict.none.searched", items.map(\.name).joined(separator: ", "))
    }

    /// „Gesucht und nicht gefunden“, derselbe Satz ohne die Namen.
    static var caption: String {
        T("verdict.none.searched", "").trimmingCharacters(in: CharacterSet(charactersIn: ": \u{00A0}\u{202F}"))
    }

    /// Passen alle Namen unter ihre Bilder? Sonst steht der ganze Satz darunter, und kein Name fehlt.
    static func showsNames(_ items: [FoodItem]) -> Bool {
        items.count <= most && items.allSatisfy { PlateZone.longestWord($0.name) <= 13 }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(PlatePlan.all, id: \.room) { plan in
                content(plan).frame(minWidth: plan.room, idealWidth: plan.room, maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(SearchedFoods.sentence(items))
    }

    private func content(_ plan: PlatePlan) -> some View {
        let hasNames: Bool = SearchedFoods.showsNames(items)
        let more: Int = items.count - SearchedFoods.most
        return VStack(spacing: 10) {
            if hasNames { captionLine }
            HStack(alignment: .top, spacing: 4) {
                ForEach(items.prefix(SearchedFoods.most)) { item in
                    food(item, size: more > 0 ? plan.searchedMany : plan.searched, hasName: hasNames)
                }
                if more > 0 {
                    Text(verbatim: "+\(more)")
                        .font(theme.font(.title3, weight: .bold))
                        .foregroundStyle(BoldLook.ink)
                        .fixedSize()
                        .frame(height: plan.searchedMany)
                }
            }
            if !hasNames { longLine }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, plan.edge + 2)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: PlatePlan.corner, style: .continuous).fill(BoldLook.fill))
    }

    private var captionLine: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass").fontWeight(.bold)
            Text(SearchedFoods.caption).multilineTextAlignment(.center)
        }
        .font(theme.font(.headline, weight: .semibold))
        .foregroundStyle(BoldLook.ink)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var longLine: some View {
        Text(SearchedFoods.sentence(items))
            .font(theme.font(.body))
            .foregroundStyle(BoldLook.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 8)
    }

    private func food(_ item: FoodItem, size: CGFloat, hasName: Bool) -> some View {
        VStack(spacing: 4) {
            SearchedPicture(image: item.image, size: size)
            if hasName {
                Text(item.name)
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(BoldLook.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(PlateZone.lines(item.name, most: 2))
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// Ein gesuchtes Lebensmittel: kleines Bild auf grauer Scheibe, unten rechts die Lupe. Rein schmückend, der Name steht darunter.
struct SearchedPicture: View {
    let image: String?
    /// Durchmesser der Scheibe.
    let size: CGFloat

    /// Anteil des Bilds an der Scheibe: Es bleibt mit allen Ecken darin.
    static let share: CGFloat = 0.66
    static func badge(_ size: CGFloat) -> CGFloat { max(22, size * 0.28) }

    var body: some View {
        let badge: CGFloat = SearchedPicture.badge(size)
        return FoodPicture(image: image, size: size * SearchedPicture.share, hasBack: false)
            .frame(width: size, height: size)
            .background(Circle().fill(BoldLook.foodBack))
            .overlay(alignment: .bottomTrailing) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: badge * 0.5, weight: .bold))
                    .foregroundStyle(BoldLook.ground)
                    .frame(width: badge, height: badge)
                    .background(Circle().fill(BoldLook.muted))
                    .overlay(Circle().strokeBorder(BoldLook.fill, lineWidth: 2))
            }
            .accessibilityHidden(true)
    }
}

/// „Unklar“ ohne Treffer: gestrichelter Kreis mit Fragezeichen und dem Wort; was zu tun ist, steht groß darüber.
struct QuestionCircle: View {
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1
    let tone: VerdictTone

    var body: some View {
        ViewThatFits(in: .horizontal) {
            circle(152).frame(minWidth: 345, idealWidth: 345, maxWidth: .infinity)
            circle(116).frame(idealWidth: 200, maxWidth: .infinity)
        }
    }

    private func circle(_ diameter: CGFloat) -> some View {
        let size: CGFloat = diameter * unit
        return VStack(spacing: 4 * unit) {
            Image(systemName: FindingStatus.possible.symbol)
                .font(.system(size: diameter * 0.35 * unit, weight: .bold))
                .accessibilityHidden(true)
            // Ohne gewählte Allergene ist nicht das Etikett unklar, es fehlt die Auswahl.
            if tone != .neutral {
                Text(T("cross.status.unclear")).font(.system(size: 17 * unit, weight: .semibold))
            }
        }
        .foregroundStyle(tone.symbolColor)
        .frame(width: size, height: size)
        .background(Circle().fill(tone == .neutral ? BoldLook.fill : tone.tint))
        .overlay(DashedRing(color: tone.symbolColor))
        .accessibilityElement(children: .combine)
    }
}

/// Gestrichelter Rand ganz innerhalb des Kreises.
private struct DashedRing: View {
    let color: Color

    var body: some View {
        Circle().strokeBorder(color, style: StrokeStyle(lineWidth: 4, dash: [11, 7]))
    }
}

/// Was auf der Ergebnisseite gesagt wird, nach Rang. Zusammen sind es immer alle Schutzsätze im vollen Wortlaut.
struct BoldWords: Equatable {
    /// Der eine große Satz unter dem Urteil.
    var main: String?
    /// Grund darunter, nur bei „unklar“ ohne Treffer.
    var reason: String?
    /// Übrige Hinweise, ruhig in der Leiste.
    var quiet: [String]

    /// Erster Satz und Rest; ohne zweiten Satz bleibt alles vorn.
    static func split(_ text: String) -> (lead: String, rest: String) {
        guard let end = text.range(of: ". ") else { return (text, "") }
        let lead: String = String(text[..<end.lowerBound]) + "."
        return (lead, String(text[end.upperBound...]))
    }
}

/// Die übrigen Schutzsätze über der Produktzeile: ruhig, aber in voller Textfarbe, ohne Rollen und auf jeder Höhe der Seite zu lesen.
struct SafetyFoot: View {
    @Environment(\.theme) private var theme
    let lines: [String]

    var body: some View {
        if !lines.isEmpty {
            Text(lines.joined(separator: " "))
                .font(theme.font(.callout))
                .foregroundStyle(BoldLook.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("result.safety")
        }
    }
}

/// Wichtigster Satz direkt unter dem Urteil, groß und fett; auf schmalen iPhones eine Stufe kleiner, damit er ohne Rollen ganz dasteht.
struct BigWarning: View {
    @Environment(\.theme) private var theme
    let text: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            line(.title2).frame(minWidth: 345, idealWidth: 345, maxWidth: .infinity, alignment: .leading)
            line(.title3).frame(idealWidth: 200, maxWidth: .infinity, alignment: .leading)
        }
    }

    private func line(_ style: Font.TextStyle) -> some View {
        Text(text)
            .font(theme.font(style, weight: .bold))
            .foregroundStyle(BoldLook.ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Eine Person und ihr Urteil zu diesem Produkt, für die Liste bei „Kein Treffer“.
struct PersonLine: Identifiable {
    let id: String
    let isMe: Bool
    let name: String
    let mood: FaceArt.Mood
    let symbol: String
    let text: String
    /// „enthalten: Nüsse · Spur: Sesam“; leer ohne Treffer.
    let detail: String
    let tone: VerdictTone
    /// Die gerade gewählte Person: Ihre Zeile führt nirgendwohin.
    let isChosen: Bool

    /// Findet sich für die gewählte Person nichts, für eine andere aber schon, stehen alle in gleichen Zeilen: zuerst, wer das Produkt
    /// meiden muss, dann „unklar“, zuletzt „Kein Treffer, keine Garantie“. Sonst leer, dann gilt die große Überschrift.
    static func list(_ verdict: Verdict, personName: String?, flagged: [CrossCheck]) -> [PersonLine] {
        guard verdict.level == .nothingFound, !flagged.isEmpty else { return [] }
        let sorted: [CrossCheck] = flagged.filter { $0.tone == .avoid } + flagged.filter { $0.tone != .avoid }
        let others: [PersonLine] = sorted.map { other -> PersonLine in
            PersonLine(id: other.id, isMe: other.isMe, name: other.title, mood: other.mood, symbol: other.symbol, text: other.headline,
                       detail: other.hitNames, tone: other.tone, isChosen: false)
        }
        let chosen = PersonLine(id: "chosen", isMe: personName == nil, name: personName ?? T("person.me"), mood: .ok, symbol: NoHitMark.symbol,
                                text: T("cross.none"), detail: "", tone: .clear, isChosen: true)
        return others + [chosen]
    }

    /// „Kein Treffer“ in Tinte auf Grau: weder grün noch ein Haken.
    var ink: Color {
        switch tone {
        case .avoid: return Palette.redInk
        case .caution: return tone.headline
        case .clear, .neutral: return BoldLook.ink
        }
    }

    var fill: Color {
        switch tone {
        case .avoid, .caution: return tone.tint
        case .clear, .neutral: return BoldLook.fill
        }
    }
}

/// Die Urteile aller betroffenen Personen in gleichen Zeilen: Bild, Name, Zeichen, Urteil. Ein Tipp wechselt zur anderen Person.
struct PersonVerdicts: View {
    @Environment(\.theme) private var theme
    let lines: [PersonLine]
    /// Kleines iPhone: eine Stufe kleiner, damit Urteile, Warnung und Bilder zusammen zu sehen sind.
    let isSmall: Bool
    /// `nil`: nur Anzeige.
    let onSwitch: ((String) -> Void)?

    var body: some View {
        VStack(spacing: 8) {
            ForEach(lines) { line in
                if let onSwitch, !line.isChosen {
                    Button { onSwitch(line.id) } label: { row(line, leads: true) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isButton)
                } else {
                    row(line, leads: false)
                        .accessibilityElement(children: .combine)
                }
            }
        }
        .accessibilityIdentifier("result.people")
    }

    private func row(_ line: PersonLine, leads: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return HStack(spacing: isSmall ? 12 : 14) {
            FaceView(isMe: line.isMe, mood: line.mood, size: isSmall ? 42 : 56)
            words(line)
            Spacer(minLength: 4)
            if leads {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(line.ink)
        .padding(.horizontal, 12)
        .padding(.vertical, isSmall ? 7 : 12)
        .frame(maxWidth: .infinity, minHeight: isSmall ? 56 : 84, alignment: .leading)
        .background(shape.fill(line.fill))
        .contentShape(shape)
    }

    private func words(_ line: PersonLine) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(line.name).font(theme.font(.subheadline, weight: .semibold))
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: line.symbol).fontWeight(.bold).accessibilityHidden(true)
                Text(line.text)
            }
            .font(theme.font(isSmall ? .headline : .title3, weight: .bold))
            if !line.detail.isEmpty {
                Text(line.detail).font(theme.font(.subheadline))
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Dasselbe Produkt passt für eine andere Person nicht: Feld in der Farbe ihrer Stufe, ein Tipp wechselt die Person.
struct OtherPersonCard: View {
    @Environment(\.theme) private var theme
    let other: CrossCheck
    /// `nil`: nur Anzeige.
    let onSwitch: (() -> Void)?

    /// „Für dich: nicht geeignet“ / „Für Mia: nicht geeignet“.
    static func title(_ other: CrossCheck) -> String {
        let who: String = other.isMe ? T("cross.for.me") : T("cross.for", other.title)
        return who + ": " + other.headline
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        Button {
            onSwitch?()
        } label: {
            HStack(spacing: 12) {
                FaceView(isMe: other.isMe, mood: other.mood, size: 32)
                VStack(alignment: .leading, spacing: 1) {
                    Text(OtherPersonCard.title(other)).font(theme.font(.subheadline, weight: .bold))
                    if !other.hitNames.isEmpty {
                        Text(other.hitNames).font(theme.font(.subheadline))
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                if onSwitch != nil {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(other.tone == .avoid ? Palette.redInk : other.tone.headline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(shape.fill(other.tone.tint))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .disabled(onSwitch == nil)
        .accessibilityElement(children: .combine)
    }
}

/// Produktname fest oben unter der Personenwahl, mit dem Vermerk „Beispiel“.
struct ProductLine: View {
    @Environment(\.theme) private var theme
    let name: String
    let isDemo: Bool

    /// Auf dem iPhone SE steht der Name bei Treffern und „unklar“ weiter in der Leiste, sonst passten beide Felder nicht ins Bild.
    static func isOnTop(_ level: VerdictLevel, isSmallPhone: Bool) -> Bool {
        !isSmallPhone || level == .nothingFound
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(ReportRow.title(productName: name))
                .font(theme.font(.title3, weight: .bold))
                .foregroundStyle(BoldLook.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            if isDemo {
                Text(T("result.demo"))
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(Palette.amberInk)
                    .fixedSize()
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Produktzeile über dem Hauptknopf: öffnet Zutatenliste, Fundstellen und alle Hinweise.
struct ReportRow: View {
    @Environment(\.theme) private var theme
    let analysis: AllergenAnalysis
    let verdict: Verdict
    let productName: String
    /// Beispiel-Ergebnis: steht neben dem Namen, immer ganz sichtbar.
    var isDemo = false
    /// Aus, wenn der Name schon fest oben steht.
    var showsName = true
    let action: () -> Void

    static func title(productName: String) -> String {
        productName.isEmpty ? T("result.title") : productName
    }

    /// „Fundstellen ansehen“. Ist die Liste nicht ganz gelesen, steht das davor; die Zahl der Zutaten steht in der zweiten Ebene.
    static func detail(_ analysis: AllergenAnalysis, verdict: Verdict) -> String {
        let what: String
        if analysis.ingredients.isEmpty {
            what = T("result.row.notes")
        } else {
            what = verdict.hits.isEmpty ? T("result.row.list") : T("result.row.places")
        }
        let gap: String = analysis.listReadable == .full ? "" : CheckReport.readDone(analysis)
        return [gap, what].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    if !showsName {
                        EmptyView()
                    } else if isDemo {
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                name
                                demoMark
                            }
                            VStack(alignment: .leading, spacing: 1) {
                                name
                                demoMark
                            }
                        }
                    } else {
                        name
                    }
                    Text(ReportRow.detail(analysis, verdict: verdict))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Palette.petrol)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(BoldLook.muted)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("result.details")
    }

    private var name: some View {
        Text(ReportRow.title(productName: productName))
            .font(theme.font(.body, weight: .semibold))
            .foregroundStyle(BoldLook.ink)
            .lineLimit(2)
    }

    private var demoMark: some View {
        Text(T("result.demo"))
            .font(theme.font(.footnote, weight: .semibold))
            .foregroundStyle(Palette.amberInk)
    }
}

/// Zweite Ebene des Ergebnisses als Blatt.
struct ReportDetails<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @ViewBuilder var content: Content

    var body: some View {
        NavigationStack {
            ScrollView {
                content
                    .padding(.horizontal, AppLayout.edge)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
            }
            .pageGround(true)
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }
}
