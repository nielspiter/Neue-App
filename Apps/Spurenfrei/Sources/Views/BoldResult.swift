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

/// „Kein Treffer“: ein neutrales Feld, oben mit Lupe „Gesucht“, darunter je gesuchtem Lebensmittel eine Zeile mit kleinem, blassem
/// Bild und dem Wort „nicht gefunden“. Groß und farbig liegt nur da, was im Produkt steckt. Kein Haken, kein Grün, kein Durchstreichen
/// (das sähe aus wie ein „frei von“-Siegel); kein gestrichelter Ring, der bedeutet „Spur“. Das Feld steht erst nach der Warnung, damit
/// sie ohne Rollen ganz zu lesen ist.
struct SearchedFoods: View {
    @Environment(\.theme) private var theme
    let items: [FoodItem]

    static let most = 3

    static func sentence(_ items: [FoodItem]) -> String {
        T("verdict.none.searched", items.map(\.name).joined(separator: ", "))
    }

    /// Je Lebensmittel eine Zeile? Sonst steht der ganze Satz da, und kein Name fehlt.
    static func showsRows(_ items: [FoodItem]) -> Bool {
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
        let hasRows: Bool = SearchedFoods.showsRows(items)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: "magnifyingglass").fontWeight(.semibold)
                Text(hasRows ? T("verdict.none.looked") : SearchedFoods.sentence(items))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(theme.font(hasRows ? .subheadline : .body, weight: hasRows ? .semibold : .regular))
            .foregroundStyle(BoldLook.ink)
            if hasRows {
                ForEach(items) { item in row(item, plan: plan) }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, plan.edge)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: PlatePlan.corner, style: .continuous).fill(BoldLook.fill))
    }

    private func row(_ item: FoodItem, plan: PlatePlan) -> some View {
        HStack(spacing: 12) {
            FoodPicture(image: item.image, size: plan.searched, hasBack: false)
                .saturation(0)
                .opacity(0.5)
            Text(item.name).foregroundStyle(BoldLook.ink).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(T("verdict.none.item")).foregroundStyle(BoldLook.muted).lineLimit(1).fixedSize()
        }
        .font(theme.font(.body))
        .frame(minHeight: plan.searchedRow)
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

/// Produktname direkt unter dem Urteil, mit dem Vermerk „Beispiel“.
struct ProductLine: View {
    @Environment(\.theme) private var theme
    let name: String
    let isDemo: Bool

    /// Auf dem iPhone SE steht der Name weiter in der Leiste.
    @MainActor static var isInHead: Bool { !BoldLook.isSmallPhone }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(ReportRow.title(productName: name))
                .font(theme.font(.body, weight: .semibold))
                .foregroundStyle(BoldLook.muted)
                .lineLimit(1)
            if isDemo {
                Text(T("result.demo"))
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(Palette.amberInk)
                    .fixedSize()
            }
        }
        .accessibilityElement(children: .combine)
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
    /// Aus, wenn der Name schon unter dem Urteil steht.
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
