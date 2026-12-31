import PhotoCore
import SwiftUI

// Neue Gestaltung (`LookVariant.bold`), Ergebnis: Der Teller gibt die Antwort. Regeln und Maße: `FoodArt.swift`.

/// Teller mit den Treffern, nach Stufen geteilt: enthalten oben, Spur darunter. Rund, solange alles lesbar hineinpasst, sonst
/// dieselbe Fläche als Tafel. Jeder Treffer steht mit Namen da.
struct FoodPlate: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let verdict: Verdict

    private var tone: VerdictTone { VerdictTone.of(verdict) }
    private var zones: [PlateZone] { PlateZone.all(verdict) }

    var body: some View {
        // Größere Schrift bekommt die Tafel, damit die Namen mitwachsen.
        if dynamicTypeSize <= .large && PlateZone.isRound(zones) {
            ViewThatFits(in: .horizontal) {
                ForEach(PlatePlan.fitting(zones), id: \.diameter) { plan in round(plan) }
                panel
            }
            .frame(maxWidth: .infinity)
        } else {
            panel.padding(.vertical, 8)
        }
    }

    // MARK: Rund

    private func round(_ plan: PlatePlan) -> some View {
        Group {
            if zones.count == 2 {
                halves(zones[0], zones[1], plan: plan)
            } else if let zone = zones.first {
                single(zone, plan: plan)
            }
        }
        .frame(width: plan.diameter, height: plan.diameter)
        .background(Circle().fill(tone.tint))
        .overlay(Circle().strokeBorder(tone.headline, lineWidth: PlatePlan.border))
        .padding(.vertical, plan.air)
        // Der große Kreis kommt erst ab dieser Breite; auf dem kleinen iPhone bliebe sonst sein unterer Teil unter der Leiste.
        .frame(minWidth: plan.room, idealWidth: plan.room, maxWidth: .infinity)
    }

    /// Die Stufe steht immer über ihren Lebensmitteln; die untere sitzt in der Trennlinie, wo der Kreis am breitesten ist.
    private func halves(_ top: PlateZone, _ bottom: PlateZone, plan: PlatePlan) -> some View {
        let side: CGFloat = plan.diameter / 2 - plan.edge
        return VStack(spacing: 0) {
            VStack(spacing: PlatePlan.rowGap) {
                caption(top.status, size: plan.captionSize)
                foods(top.hits, picture: plan.picture, plan: plan)
            }
            .frame(height: side, alignment: .bottom)
            HStack(spacing: 10) {
                divider
                caption(bottom.status, size: plan.captionSize).fixedSize()
                divider
            }
            .frame(height: plan.edge * 2)
            foods(bottom.hits, picture: plan.picture, plan: plan)
                .frame(height: side, alignment: .top)
        }
        .frame(width: plan.diameter)
    }

    private var divider: some View {
        Rectangle()
            .fill(tone.headline.opacity(0.35))
            .frame(height: 2)
            .accessibilityHidden(true)
    }

    private func single(_ zone: PlateZone, plan: PlatePlan) -> some View {
        let rows: [[Hit]] = zone.rows
        let picture: CGFloat = plan.singlePicture(rows: rows.count)
        return VStack(spacing: PlatePlan.rowGap) {
            caption(zone.status, size: plan.captionSize)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                foods(row, picture: picture, plan: plan)
            }
        }
    }

    private func foods(_ hits: [Hit], picture: CGFloat, plan: PlatePlan) -> some View {
        HStack(alignment: .top, spacing: plan.gap) {
            ForEach(hits) { hit in
                item(hit, picture: picture, font: .system(size: plan.nameSize, weight: .semibold), lines: 2)
                    .frame(width: plan.itemWidth)
            }
        }
    }

    private func caption(_ status: FindingStatus, size: CGFloat) -> some View {
        captionLabel(status).font(.system(size: size, weight: .semibold))
    }

    // MARK: Tafel

    private var panel: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        return VStack(spacing: 14) {
            ForEach(Array(zones.enumerated()), id: \.element.id) { index, zone in
                if index > 0 { divider }
                VStack(spacing: 10) {
                    captionLabel(zone.status).font(theme.font(.headline, weight: .semibold))
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(zone.hits) { hit in
                            item(hit, picture: 60, font: theme.font(.subheadline, weight: .semibold), lines: 3)
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(shape.fill(tone.tint))
        .overlay(shape.strokeBorder(tone.headline, lineWidth: PlatePlan.border))
    }

    /// Drei nebeneinander, bei langen Namen oder größerer Schrift zwei.
    private var columns: [GridItem] {
        let longest: Int = verdict.hits.map { PlateZone.longestWord(HitList.shortName($0)) }.max() ?? 0
        let isWide: Bool = longest > 11 || dynamicTypeSize > .large
        return [GridItem(.adaptive(minimum: isWide ? 128 : 88), spacing: 6, alignment: .top)]
    }

    // MARK: Teile

    private func captionLabel(_ status: FindingStatus) -> some View {
        HStack(spacing: 6) {
            Image(systemName: status.symbol)
                .fontWeight(.bold)
                .accessibilityHidden(true)
            Text(CheckReport.statusWord(status, tracesMatter: verdict.tracesMatter))
        }
        .foregroundStyle(status.ink(tracesMatter: verdict.tracesMatter))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func item(_ hit: Hit, picture: CGFloat, font: Font, lines: Int) -> some View {
        let food: FoodItem = FoodItem.of(hit)
        let word: String = CheckReport.statusWord(hit.status, tracesMatter: verdict.tracesMatter)
        return VStack(spacing: PlatePlan.nameGap) {
            FoodPicture(image: food.image, size: picture, hasBack: false)
            Text(food.name)
                .font(font)
                .foregroundStyle(BoldLook.ink)
                .lineLimit(PlateZone.lines(food.name, most: lines))
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(food.name + ", " + word)
    }
}

/// „Kein Treffer“: kleiner gestrichelter Kreis, darin blass, wonach gesucht wurde. Kein Haken, kein Grün;
/// er steht erst nach der Warnung, damit sie ohne Rollen ganz zu lesen ist.
struct SearchedCircle: View {
    @Environment(\.theme) private var theme
    /// Wächst mit der Schrift, damit das Wort im Kreis lesbar bleibt.
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1
    let items: [FoodItem]

    static let diameter: CGFloat = 196
    static let most = 3

    /// Namen stehen im Kreis, wenn es höchstens drei kurze sind; sonst alle als Satz darunter.
    static func namesInside(_ items: [FoodItem]) -> Bool {
        guard items.count <= most else { return false }
        return items.allSatisfy { $0.name.count <= (items.count == 1 ? 16 : 9) }
    }

    static func sentence(_ items: [FoodItem]) -> String {
        T("verdict.none.searched", items.map(\.name).joined(separator: ", "))
    }

    var body: some View {
        let isInside: Bool = SearchedCircle.namesInside(items)
        VStack(spacing: 10) {
            circle(isInside)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(SearchedCircle.sentence(items))
                .accessibilityHidden(!isInside)
            if !isInside {
                Text(SearchedCircle.sentence(items))
                    .font(theme.font(.body))
                    .foregroundStyle(BoldLook.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }

    private func circle(_ isInside: Bool) -> some View {
        let shown: [FoodItem] = Array(items.prefix(SearchedCircle.most))
        let more: Int = items.count - shown.count
        let picture: CGFloat = shown.count == 1 ? 64 : (shown.count == 2 ? 54 : 40)
        let width: CGFloat = shown.count == 1 ? 140 : (shown.count == 2 ? 74 : 55)
        return VStack(spacing: 8 * unit) {
            HStack(alignment: .top, spacing: 3 * unit) {
                ForEach(shown) { item in
                    VStack(spacing: 2) {
                        FoodPicture(image: item.image, size: picture * unit, hasBack: false)
                            .saturation(0.55)
                            .opacity(0.55)
                        if isInside {
                            Text(item.name)
                                .font(.system(size: 13 * unit, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }
                    .frame(width: width * unit)
                }
            }
            if more > 0 {
                Text(verbatim: "+\(more)").font(.system(size: 14 * unit, weight: .semibold))
            }
            Text(T("verdict.none.mark"))
                .font(.system(size: 13 * unit, weight: .medium))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(width: 128 * unit)
        }
        .foregroundStyle(BoldLook.muted)
        .frame(width: SearchedCircle.diameter * unit, height: SearchedCircle.diameter * unit)
        .background(Circle().fill(BoldLook.fill))
        .overlay(DashedRing(color: Palette.blueGrey))
    }
}

/// „Unklar“ ohne Treffer: gestrichelter Kreis mit Fragezeichen und dem Wort; was zu tun ist, steht groß darüber.
struct QuestionCircle: View {
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1
    let tone: VerdictTone

    var body: some View {
        let size: CGFloat = 132 * unit
        VStack(spacing: 4 * unit) {
            Image(systemName: FindingStatus.possible.symbol)
                .font(.system(size: 46 * unit, weight: .bold))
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
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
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

/// Produktzeile über dem Hauptknopf: öffnet Zutatenliste, Fundstellen und alle Hinweise.
struct ReportRow: View {
    @Environment(\.theme) private var theme
    let analysis: AllergenAnalysis
    let verdict: Verdict
    let productName: String
    let action: () -> Void

    static func title(productName: String) -> String {
        productName.isEmpty ? T("result.title") : productName
    }

    /// „10 Zutaten gelesen · Fundstellen ansehen“. Nur teilweise gelesen steht auch hier.
    static func detail(_ analysis: AllergenAnalysis, verdict: Verdict) -> String {
        let what: String
        if analysis.ingredients.isEmpty {
            what = T("result.row.notes")
        } else {
            what = verdict.hits.isEmpty ? T("result.row.list") : T("result.row.places")
        }
        return [CheckReport.readDone(analysis), what].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(ReportRow.title(productName: productName))
                        .font(theme.font(.body, weight: .semibold))
                        .foregroundStyle(BoldLook.ink)
                        .lineLimit(2)
                    Text(ReportRow.detail(analysis, verdict: verdict))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(BoldLook.muted)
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
