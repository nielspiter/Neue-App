import SwiftUI
import PhotoCore

extension Growth {
    /// Um wie viel die Fläche gewachsen ist, soweit sich zwei Fotos vergleichen lassen. Dieselbe Reihenfolge wie `compare`.
    static func ratio(_ before: Sample, _ now: Sample) -> Double? {
        if before.measured, now.measured, before.areaCm2 > 0 { return now.areaCm2 / before.areaCm2 }
        if let old = before.outline, let new = now.outline, old.isComparable(to: new), old.share > 0 { return new.share / old.share }
        guard before.rated, now.rated, before.measured == now.measured, before.areaCm2 > 0 else { return nil }
        return now.areaCm2 / before.areaCm2
    }

    /// Deutlich größer: Der Fleck wirkt größer als auf zwei früheren Fotos, oder er ist doppelt so breit und doppelt so hoch.
    static func isMarked(_ samples: [Sample]) -> Bool {
        guard let now = samples.last else { return false }
        let smaller: [Sample] = samples.dropLast().filter { compare($0, now).trend == .growing }
        if smaller.count >= 2 { return true }
        return smaller.contains { (ratio($0, now) ?? 0) >= 4 }
    }
}

extension Spot {
    /// Ernstfall auf „Prüfen“: Fachleute stehen aus, und es eilt oder der Fleck ist deutlich größer geworden.
    func isSerious(_ decision: RemovalDecision?) -> Bool {
        guard !isResolved, let decision, decision.awaitsProfessional else { return false }
        if decision.urgency == .actNow { return true }
        return trend == .growing && Growth.isMarked(timeline.map(\.sample))
    }
}

/// Sätze des neuen Starts.
enum WandStartText {
    /// Was die Fotos zeigen, in einem Satz: „Im Wohnzimmer wirkt der Fleck größer.“ Eilt es, geht das vor.
    /// Gleich groß oder kleiner ist keine Entwarnung und heißt auch nicht so.
    static func headline(_ spot: Spot, level: Urgency?) -> String {
        let room: String = spot.room.inRoom
        let crack: Bool = spot.kind == .crack
        let trend: Growth.Trend = spot.trend
        if level == .actNow { return T("home.hero.now", room) }
        if trend == .growing { return T(crack ? "home.hero.growing.crack" : "home.hero.growing", room) }
        if spot.showsReturn || trend == .returned { return T("home.hero.returned", room) }
        switch trend {
        case .stable: return T(crack ? "home.hero.same.crack" : "home.hero.same", room)
        case .shrinking: return T(crack ? "home.hero.smaller.crack" : "home.hero.smaller", room)
        case .gone: return T("home.hero.gone", room)
        case .unclear: return T("home.hero.unclear", room)
        case .unknown, .notComparable, .growing, .returned:
            return T(spot.checks.count < 2 ? "home.hero.single" : "home.hero.nocompare", room)
        }
    }

    /// „aus Fotos, nicht gemessen“, sobald der Satz einen Vergleich nennt, der nicht auf eigenen Messungen beruht.
    static func source(_ comparison: Growth.Comparison?) -> String? {
        guard let comparison else { return nil }
        switch comparison.trend {
        case .unknown, .notComparable: return nil
        case .growing, .stable, .shrinking, .gone, .returned, .unclear: break
        }
        switch comparison.basis {
        case .outlines, .estimate: return T("home.fromPhotos")
        case .measured, .none: return nil
        }
    }

    /// Welche Stelle und wann ihr nächstes Kontrollfoto dran ist, in einer Zeile.
    static func next(_ spot: Spot) -> String {
        if spot.isCheckDue { return T("home.due.line", spot.name) }
        if let date = spot.nextCheckAt { return T("home.next.line", spot.name, date.dayAndMonth) }
        return spot.name
    }
}

/// Foto und Blöcke von „Prüfen“ untereinander. Das Foto bekommt allen Platz, den die wichtigen Blöcke lassen. Beim Öffnen steht über den
/// Knöpfen jeder Block ganz da oder gar nicht: Was nicht passt, beginnt unter der Kante.
struct WandStartColumn: Layout {
    enum Role {
        /// Darf unter der Kante beginnen.
        case rest
        /// Soll beim Öffnen zu sehen sein, solange das Foto groß genug bleibt.
        case core
        /// Schutzhinweis: Für ihn wird das Foto deutlich niedriger, und er rutscht nie unter die Kante.
        case warning
    }

    struct RoleKey: LayoutValueKey {
        static let defaultValue: Role = .rest
    }

    struct Plan: Equatable {
        var photo: CGFloat
        /// Obere Kanten der Blöcke unter dem Foto.
        var tops: [CGFloat]
        var total: CGFloat
    }

    /// So hoch ist die weiche Kante über den Knöpfen; dort endet kein Block.
    static let edge: CGFloat = 16
    /// Um so viel weicht das Foto höchstens für einen weiteren Block.
    static let give: CGFloat = 40
    static let least: CGFloat = 210
    static let leastForWarning: CGFloat = 150

    /// Von oben bis über die Knöpfe.
    let page: CGFloat
    /// Größte Höhe des Fotos (`mostPhoto`).
    let most: CGFloat
    /// Luft unter dem letzten Block.
    var bottom: CGFloat = 24

    /// Hochkant füllt das Foto die Seite; ein queres Foto bliebe dort nur ein Streifen.
    static func mostPhoto(_ image: CGSize?) -> CGFloat {
        guard let image, image.width > 0 else { return 300 }
        return image.height > image.width ? 560 : 400
    }

    static func plan(heights: [CGFloat], roles: [Role], page: CGFloat, most: CGFloat, bottom: CGFloat = 0) -> Plan {
        let fold: CGFloat = page - edge
        let warning: Int? = roles.lastIndex(of: .warning)
        let must: Int = warning.map { $0 + 1 } ?? min(1, heights.count)
        var shown: Int = roles.firstIndex(of: .rest) ?? heights.count
        func room(_ count: Int) -> CGFloat { fold - heights.prefix(count).reduce(0, +) }
        while shown > must, room(shown) < least { shown -= 1 }
        var photo: CGFloat = min(max(room(max(shown, must)), warning == nil ? least : leastForWarning), most)

        if let cut = firstCut(photo: photo, heights: heights, fold: fold) {
            let over: CGFloat = cut.top + heights[cut.index] - fold
            if over <= give, photo - over >= least { photo -= over }
        }
        // Was jetzt noch nicht passt, beginnt unter der Kante; den freien Platz bekommt das Foto.
        var pushed: Int?
        if let cut = firstCut(photo: photo, heights: heights, fold: fold), cut.top < page, roles[cut.index] != .warning,
           heights[cut.index] <= page {
            pushed = cut.index
            photo += max(0, min(fold - cut.top, most - photo))
        }
        var tops: [CGFloat] = []
        var y: CGFloat = photo
        for (index, height) in heights.enumerated() {
            if index == pushed { y = max(y, page) }
            tops.append(y)
            y += height
        }
        return Plan(photo: photo, tops: tops, total: y + bottom)
    }

    /// Der erste Block, der über die Kante reicht.
    private static func firstCut(photo: CGFloat, heights: [CGFloat], fold: CGFloat) -> (index: Int, top: CGFloat)? {
        var y: CGFloat = photo
        for (index, height) in heights.enumerated() {
            if y + height > fold + 0.5 { return (index, y) }
            y += height
        }
        return nil
    }

    private func plan(_ subviews: Subviews, width: CGFloat) -> Plan {
        let blocks = subviews.dropFirst()
        let room = ProposedViewSize(width: max(0, width - 2 * Style.gutter), height: nil)
        let heights: [CGFloat] = blocks.map { $0.sizeThatFits(room).height }
        let roles: [Role] = blocks.map { $0[RoleKey.self] }
        return Self.plan(heights: heights, roles: roles, page: page, most: most, bottom: bottom)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: plan(subviews, width: width).total)
    }

    /// Das erste Kind ist das Foto, von Rand zu Rand; alles andere steht mit dem Seitenrand darunter.
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let picture = subviews.first else { return }
        let plan: Plan = self.plan(subviews, width: bounds.width)
        picture.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: plan.photo))
        let room = ProposedViewSize(width: max(0, bounds.width - 2 * Style.gutter), height: nil)
        for (block, top) in zip(subviews.dropFirst(), plan.tops) {
            block.place(at: CGPoint(x: bounds.minX + Style.gutter, y: bounds.minY + top), anchor: .topLeading, proposal: room)
        }
    }
}

/// Neue Gestaltung von „Prüfen“ (`LookVariant.bold`): ein Foto bis unter die Uhr mit zwei datierten Kringeln, darunter drei Stufen:
/// groß der Satz dazu, in einer Fläche Dringlichkeit und Schutzhinweis, klein und grau Quelle und Kontrollfoto. Dann ein Knopf.
/// In den größten Schriften steht der Rat vor dem Foto.
struct WandStart<Footer: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let spot: Spot
    let others: [Spot]
    let onOpen: (Spot) -> Void
    let onRecheck: (Spot) -> Void
    let onLetter: (Spot) -> Void
    /// Hinweis zu Erinnerungen, Mediathek und Datenschutz wie bisher.
    @ViewBuilder let footer: () -> Footer
    /// Wirkliche Höhe des Fotos (`WandStartColumn`), für den Schleier unter der Uhr.
    @State private var photoHeight: CGFloat?

    /// „Fachfirma holen“ heißt zur Miete: die Vermietung anschreiben. Steht das an (dieselbe Regel wie auf der Seite der Stelle), ist die
    /// Mängelanzeige der Knopf und nicht das Kontrollfoto, auch wenn der Fleck nicht wächst.
    private var letterFirst: Bool {
        spot.facts(isTenant: AppRecipe.isTenant, sensitive: AppRecipe.isSensitive, householdKnown: AppRecipe.householdKnown,
                          airingActive: false).letterIsNext
    }

    var body: some View {
        let decision: RemovalDecision? = AppRecipe.decision(for: spot)
        let letter: Bool = letterFirst
        Group {
            if typeSize.isAccessibilitySize { large(decision, letter: letter) } else { page(decision, letter: letter) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { button(letter: letter) }
        .wandBackground()
    }

    private func page(_ decision: RemovalDecision?, letter: Bool) -> some View {
        let image: UIImage? = spot.latest?.photo.flatMap(UIImage.init(data:))
        return GeometryReader { geo in
            let top: CGFloat = geo.safeAreaInsets.top
            let height: CGFloat = geo.size.height + top
            // iPhone SE (537 pt), nicht iPhone mini (657 pt).
            let small: Bool = height < 600
            ScrollView {
                // Jeder Teil ist ein eigener Block; ein Abstand um alle zusammen käme sonst unter jeden einzelnen.
                WandStartColumn(page: height, most: WandStartColumn.mostPhoto(image?.size)) {
                    picture(image, top: top)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .overlay(alignment: .bottom) { Hairline() }
                        .background {
                            GeometryReader { photo in
                                Color.clear.onChange(of: photo.size.height, initial: true) { _, new in photoHeight = new }
                            }
                        }
                    headline(decision, small: small)
                        .padding(.top, small ? 10 : 16)
                        .layoutValue(key: WandStartColumn.RoleKey.self, value: .core)
                    if let decision {
                        if showsStep(decision) {
                            step(decision)
                                .padding(.bottom, small ? 0 : 4)
                                .layoutValue(key: WandStartColumn.RoleKey.self, value: decision.step.isWarning ? .warning : .core)
                        } else {
                            urgency(decision)
                                .layoutValue(key: WandStartColumn.RoleKey.self, value: .core)
                        }
                    }
                    nextPhoto(letter: letter)
                        .layoutValue(key: WandStartColumn.RoleKey.self, value: .core)
                    otherSpots
                    footer()
                }
                .overlay(alignment: .top) { ClockShield(height: top, photo: photoHeight ?? height / 2) }
            }
            // Zeigt kurz, dass unter dem Knopf noch etwas kommt (weitere Stellen, Mediathek).
            .scrollIndicatorsFlash(onAppear: true)
            .softBottomEdge(WandStartColumn.edge)
            .ignoresSafeArea(edges: .top)
        }
    }

    /// Größte Schriften: erst Satz und Schutzhinweis, dann das Foto. Nebentexte wachsen nur so weit, dass kein Wort zerbricht.
    private func large(_ decision: RemovalDecision?, letter: Bool) -> some View {
        let image: UIImage? = spot.latest?.photo.flatMap(UIImage.init(data:))
        let warns: Bool = decision?.step.isWarning ?? false
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                title(decision, small: true).padding(.top, 10).padding(.bottom, 10)
                if let decision {
                    if warns { NextStepBox(decision: decision).padding(.bottom, 6) }
                    urgency(decision).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                picture(image, top: 0)
                    .frame(height: 220)
                    .padding(.horizontal, -Style.gutter)
                    .padding(.vertical, 10)
                if let decision, !warns, showsStep(decision) { NextStepBox(decision: decision).padding(.vertical, 6) }
                Group {
                    nextPhoto(letter: letter)
                    otherSpots
                    footer()
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 24)
        }
        .softBottomEdge()
        .statusBarShield()
    }

    // MARK: Blöcke

    private func picture(_ image: UIImage?, top: CGFloat) -> some View {
        let rings: [DatedRing] = RingPick.rings(spot.timeline, base: spot.strictest?.base, isSame: spot.trend == .stable)
        return Button { onOpen(spot) } label: {
            if let image {
                RingPicture(image: image, rings: rings, top: top)
            } else {
                WallPicture(image: nil, kind: spot.kind)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("a11y.wall", spot.title))
        .accessibilityValue(rings.flatMap(\.days).joined(separator: ", "))
        .accessibilityHint(T("a11y.openSpot"))
    }

    private func title(_ decision: RemovalDecision?, small: Bool) -> some View {
        PageTitle(text: WandStartText.headline(spot, level: decision?.urgency), style: small ? .title : .largeTitle)
    }

    /// Der Satz und direkt darunter klein, worauf er beruht.
    private func headline(_ decision: RemovalDecision?, small: Bool) -> some View {
        let boxed: Bool = decision.map { showsStep($0) } ?? false
        let source: String? = boxed ? WandStartText.source(spot.strictest?.comparison) : nil
        return VStack(alignment: .leading, spacing: 4) {
            title(decision, small: small)
            if let source { note(Self.capitalized(source)) }
        }
        .padding(.bottom, boxed ? 12 : 0)
    }

    /// Dringlichkeit und Rat in einer Fläche: eine Aussage. Führt zur Stelle.
    private func step(_ decision: RemovalDecision) -> some View {
        Button { onOpen(spot) } label: { NextStepBox(decision: decision, lead: lead(decision)).multilineTextAlignment(.leading) }
            .buttonStyle(.plain)
            .accessibilityHint(T("a11y.openSpot"))
    }

    /// „Bald handeln“, im Ernstfall mit Frist. Drängt schon die Überschrift, steht hier auch, dass der Fleck größer wirkt.
    private func lead(_ decision: RemovalDecision) -> [NextStepBox.Lead] {
        let level: Urgency = decision.urgency
        let isPressing: Bool = spot.isSerious(decision) || level == .actNow && spot.trend == .growing
        var lines = [NextStepBox.Lead(text: isPressing ? level.line : level.title, tint: level.tint)]
        if level == .actNow, spot.trend == .growing { lines.append(NextStepBox.Lead(text: spot.trendLine, tint: Style.warn)) }
        return lines
    }

    /// Dritte Stufe: klein und grau.
    private func note(_ text: String) -> some View {
        Text(text).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
    }

    /// Der Hinweis zum Selbst-Entfernen verweist auf die Anleitung und steht deshalb nur auf der Seite der Stelle.
    private func showsStep(_ decision: RemovalDecision) -> Bool { decision.step != .selfRemoval }

    /// Dringlichkeit ohne Fläche: wenn kein Rat darunter steht, und in den größten Schriften nach dem Rat.
    /// „Bald handeln · aus Fotos, nicht gemessen“; im Ernstfall mit Frist und zweizeilig. Führt zur Stelle.
    private func urgency(_ decision: RemovalDecision) -> some View {
        let level: Urgency = decision.urgency
        let serious: Bool = spot.isSerious(decision)
        let source: String? = WandStartText.source(spot.strictest?.comparison)
        // Drängt schon die Überschrift, steht hier, dass der Fleck größer wirkt (auch das „nicht gemessen“).
        let grows: String? = level == .actNow && spot.trend == .growing ? spot.trendLine : nil
        return Button { onOpen(spot) } label: {
            Group {
                if let grows {
                    VStack(alignment: .leading, spacing: 2) {
                        strong(level.line, level.tint)
                        strong(grows, Style.warn)
                    }
                } else if serious {
                    VStack(alignment: .leading, spacing: 0) {
                        strong(level.line, level.tint)
                        if let source { quiet(Self.capitalized(source)) }
                    }
                } else {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 0) {
                            strong(level.title, level.tint)
                            if let source { quiet(" · " + source) }
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            strong(level.title, level.tint)
                            if let source { quiet(Self.capitalized(source)) }
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            // Dicht unter der Überschrift, Luft erst vor dem Schutzhinweis: Beides zusammen ist eine Aussage.
            .padding(.top, 3)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("a11y.openSpot"))
    }

    private func strong(_ text: String, _ tint: Color) -> some View {
        Text(text).font(Style.heading(17)).foregroundStyle(tint).fixedSize(horizontal: false, vertical: true)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(Style.text(17)).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
    }

    private static func capitalized(_ text: String) -> String { text.prefix(1).uppercased() + String(text.dropFirst()) }

    /// Fußzeile: welche Stelle und wann das nächste Kontrollfoto. Steht unten die Mängelanzeige, macht man das Foto von hier aus.
    @ViewBuilder private func nextPhoto(letter: Bool) -> some View {
        let next: String = WandStartText.next(spot)
        if letter {
            Button { onRecheck(spot) } label: {
                HStack(spacing: 10) {
                    Image(systemName: "camera").font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink).accessibilityHidden(true)
                    nextLine(next)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute).accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("a11y.recheck", spot.title))
        } else {
            nextLine(next)
        }
    }

    private func nextLine(_ next: String) -> some View {
        note(next)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private var otherSpots: some View {
        ForEach(others) { other in
            Button { onOpen(other) } label: { SpotRow(spot: other, last: other.id == others.last?.id) }
                .buttonStyle(.plain)
                // Die Linie gehört zur ersten Zeile, damit sie nie allein über den Knöpfen steht.
                .overlay(alignment: .top) { if other.id == others.first?.id { Hairline() } }
        }
    }

    /// Der eine Knopf der Seite, immer zu sehen. In den größten Schriften die kurzen Wörter, damit keines zerbricht.
    private func button(letter: Bool) -> some View {
        let short: Bool = typeSize.isAccessibilitySize
        return Group {
            if letter {
                Button(T(short ? "spot.letter" : "home.letter.button")) { onLetter(spot) }
            } else {
                Button { onRecheck(spot) } label: { Label(T(short ? "spots.recheck" : "home.due.button"), systemImage: "camera") }
                    .accessibilityLabel(T("a11y.recheck", spot.title))
            }
        }
        .buttonStyle(.chalkPrimary)
        .padding(.horizontal, Style.gutter)
        .padding(.top, 8).padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(Style.paper)
    }
}

/// Damit die Uhr lesbar bleibt: über dem Foto ein zarter Schleier, sobald der Text darunter läuft, der Grund der Seite.
private struct ClockShield: View {
    let height: CGFloat
    let photo: CGFloat

    var body: some View {
        // Zwei getrennte Effekte: Verschachtelt läse der innere schon die verschobene Lage.
        ZStack(alignment: .top) {
            EdgeFade(solidEdge: .top).opacity(0.6)
                .visualEffect { content, geometry in
                    content.offset(y: max(0, -geometry.frame(in: .global).minY))
                }
            Style.paper
                .visualEffect { [height, photo] content, geometry in
                    let gone: CGFloat = max(0, -geometry.frame(in: .global).minY)
                    let start: CGFloat = photo - 2 * height
                    let share: CGFloat = min(1, max(0, (gone - start) / max(1, height)))
                    return content.offset(y: gone).opacity(Double(share))
                }
        }
        .frame(height: height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
