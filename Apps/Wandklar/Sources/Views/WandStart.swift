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
    /// Das Urteil in einem Satz: „Im Wohnzimmer bald handeln.“, im Ernstfall mit Frist. Nur wenn es nicht drängt und der Fleck trotzdem
    /// größer wirkt, oder wenn noch kein Foto ausgewertet ist, steht dort der Vergleich.
    static func headline(_ spot: Spot, level: Urgency?, serious: Bool = false) -> String {
        let room: String = spot.room.inRoom
        guard let level, leadsWithVerdict(spot, level: level) else { return comparison(spot) }
        switch level {
        case .observe: return T("home.verdict.observe", room)
        case .actSoon: return T(serious ? "home.verdict.days" : "home.verdict.soon", room)
        case .actNow: return T("home.verdict.now", room)
        }
    }

    private static func leadsWithVerdict(_ spot: Spot, level: Urgency?) -> Bool {
        guard let level else { return false }
        return level > .observe || spot.trend != .growing
    }

    /// „Im Wohnzimmer wirkt der Fleck größer.“ Gleich groß oder kleiner ist keine Entwarnung und heißt auch nicht so.
    private static func comparison(_ spot: Spot) -> String {
        let room: String = spot.room.inRoom
        let crack: Bool = spot.kind == .crack
        let trend: Growth.Trend = spot.trend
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

    /// Was die Fotos zeigen, in einer Zeile. `doubt` („(aus Fotos geschätzt)“) steht leiser dahinter.
    struct Evidence: Equatable {
        let text: String
        var doubt: String?
    }

    /// „Wirkt größer als am 25. Dez.“, bei einem Foto, was das nächste bringt. `nil`, wenn die Überschrift schon dasselbe sagt.
    static func evidence(_ spot: Spot, level: Urgency?) -> Evidence? {
        let verdict: Bool = leadsWithVerdict(spot, level: level)
        guard let judged = spot.strictest else {
            return verdict ? Evidence(text: T(spot.kind == .crack ? "home.single.next.crack" : "home.single.next")) : nil
        }
        let trend: Growth.Trend = judged.comparison.trend
        if spot.showsReturn, trend != .growing { return verdict ? Evidence(text: T("spots.trend.returned")) : nil }
        let day: String = judged.base.date.shortDay + (judged.base.isDateConfirmed ? "" : " ?")
        let sentence: String = judged.comparison.sentence(day)
        let doubt: String? = judged.comparison.basis == .measured ? nil : T("home.notMeasured")
        switch trend {
        case .unknown, .notComparable, .returned: return verdict ? Evidence(text: sentence) : nil
        // „nicht zu sehen“ ist kein Größenvergleich.
        case .gone: return Evidence(text: sentence)
        case .growing: return Evidence(text: T("spots.trend.growing", day), doubt: doubt)
        case .stable, .shrinking, .unclear: return Evidence(text: sentence, doubt: doubt)
        }
    }

    /// Die Anweisungen der Seite in ihrer Reihenfolge, solange Fachleute ausstehen: zuerst der Weg zu ihnen (zur Miete über die Vermietung, wie
    /// der Knopf; bei offenem Wasserschaden erst anrufen), dann der Raum. Leer, wenn zur Miete schon gemeldet ist oder niemand kommen muss.
    static func steps(_ decision: RemovalDecision, isTenant: Bool, letter: Bool) -> [String] {
        guard decision.awaitsProfessional, letter || !isTenant else { return [] }
        let first: String
        if !isTenant {
            first = T("result.today.owner")
        } else {
            first = T(decision.hasOpenWaterDamage ? "result.today.water.tenant" : "home.step.tenant")
        }
        return namesPeople(decision) ? [first, T("result.next.sensitive")] : [first]
    }

    /// Begründung im Kasten. Der Satz zum Raum steht dort nicht, wenn er schon ein Schritt ist; sonst fehlt nichts.
    static func reason(_ decision: RemovalDecision, steps: [String]) -> String {
        let body: String = decision.text.body
        let room: String = T("result.next.sensitive")
        guard steps.contains(room), body.hasPrefix(room) else { return body }
        return String(body.dropFirst(room.count)).trimmingCharacters(in: .whitespaces)
    }

    private static func namesPeople(_ decision: RemovalDecision) -> Bool { decision.text.body.hasPrefix(T("result.next.sensitive")) }

    /// Zweite Zeile unter „Das Kontrollfoto ist fällig.“: von wann das letzte ist.
    static func lastPhoto(_ spot: Spot, named: Bool) -> String {
        guard let latest = spot.latest else { return spot.name }
        return (named ? spot.name + " · " : "") + T("home.photo.last", ComparePhoto.day(latest))
    }

    /// Von wann das gezeigte Foto ist und wann das nächste dran ist, in einer Zeile. Der Name der Stelle steht nur davor, wenn es im
    /// selben Raum noch eine offene gibt.
    static func photos(_ spot: Spot, named: Bool) -> String {
        let prefix: String = named ? spot.name + " · " : ""
        guard let latest = spot.latest else { return spot.name }
        let isToday: Bool = Calendar.current.isDateInToday(latest.date)
        let last: String = isToday ? ComparePhoto.day(latest).lowercased() : ComparePhoto.day(latest)
        if spot.isCheckDue { return prefix + T("home.photo.due", last) }
        if let date = spot.nextCheckAt { return prefix + T("home.photo.next", last, date.shortDay) }
        return prefix + T("home.photo.last", last)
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
    static let least: CGFloat = 240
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

/// Neue Gestaltung von „Prüfen“ (`LookVariant.bold`): ein Foto bis unter die Uhr, beim Vergleich mit dem Tag an jedem Kringel, darunter groß
/// das Urteil, eine Zeile, was die Fotos zeigen, in einer Fläche der Schutzhinweis mit den Schritten in ihrer Reihenfolge, das Kontrollfoto. Dann ein Knopf.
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
                    if let decision, showsStep(decision) {
                        step(decision, letter: letter)
                            .padding(.bottom, small ? 0 : 4)
                            .layoutValue(key: WandStartColumn.RoleKey.self, value: decision.step.isWarning ? .warning : .core)
                    }
                    nextPhoto(decision, letter: letter)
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
                if let decision, warns { stepBox(decision, letter: letter).padding(.bottom, 10) }
                evidence(decision).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                picture(image, top: 0)
                    .frame(height: 220)
                    .padding(.horizontal, -Style.gutter)
                    .padding(.vertical, 10)
                if let decision, !warns, showsStep(decision) { stepBox(decision, letter: letter).padding(.vertical, 6) }
                Group {
                    nextPhoto(decision, letter: letter)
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

    private var rings: [DatedRing] {
        RingPick.rings(spot.timeline, base: spot.strictest?.base, isSame: spot.trend == .stable)
    }

    private func picture(_ image: UIImage?, top: CGFloat) -> some View {
        let rings: [DatedRing] = self.rings
        return Button { onOpen(spot) } label: {
            if let image {
                RingPicture(image: image, rings: rings, top: top)
            } else {
                WallPicture(image: nil, kind: spot.kind)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("a11y.wall", spot.title))
        .accessibilityValue(rings.map(\.day).joined(separator: ", "))
        .accessibilityHint(T("a11y.openSpot"))
    }

    private func title(_ decision: RemovalDecision?, small: Bool) -> some View {
        let serious: Bool = spot.isSerious(decision)
        // Der Satz mit Frist ist länger: So bleibt er zweizeilig, und das Foto behält seinen Platz.
        let long: Bool = serious && decision?.urgency == .actSoon
        return PageTitle(text: WandStartText.headline(spot, level: decision?.urgency, serious: serious),
                         style: small || long ? .title : .largeTitle)
    }

    /// Das Urteil und direkt darunter, was die Fotos zeigen.
    private func headline(_ decision: RemovalDecision?, small: Bool) -> some View {
        VStack(alignment: .leading, spacing: small ? 4 : 6) {
            title(decision, small: small)
            evidence(decision)
        }
        .padding(.bottom, small ? 12 : 14)
    }

    /// „Wirkt größer als am 25. Dez.“ und dahinter „(aus Fotos geschätzt)“. Die Tage stehen an den Kringeln auf dem Foto.
    /// Gibt es darunter keinen Rat, führt die Zeile mit Pfeil zur Stelle; dort steht die Anleitung.
    @ViewBuilder private func evidence(_ decision: RemovalDecision?) -> some View {
        if let evidence = WandStartText.evidence(spot, level: decision?.urgency) {
            let line = EvidenceLine(evidence: evidence, warns: spot.trend == .growing)
            if let decision, !showsStep(decision) {
                Button { onOpen(spot) } label: {
                    HStack(spacing: 10) {
                        line.frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute).accessibilityHidden(true)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("a11y.openSpot"))
            } else {
                line.accessibilityElement(children: .combine)
            }
        }
    }

    /// Der Rat in einer Fläche. Führt zur Stelle.
    private func step(_ decision: RemovalDecision, letter: Bool) -> some View {
        Button { onOpen(spot) } label: { stepBox(decision, letter: letter).multilineTextAlignment(.leading) }
            .buttonStyle(.plain)
            .accessibilityHint(T("a11y.openSpot"))
    }

    private func steps(_ decision: RemovalDecision?, letter: Bool) -> [String] {
        decision.map { WandStartText.steps($0, isTenant: AppRecipe.isTenant, letter: letter) } ?? []
    }

    @ViewBuilder private func stepBox(_ decision: RemovalDecision, letter: Bool) -> some View {
        let steps: [String] = self.steps(decision, letter: letter)
        if steps.isEmpty { NextStepBox(decision: decision) } else { OrderedStepBox(decision: decision, steps: steps) }
    }

    /// Der Hinweis zum Selbst-Entfernen verweist auf die Anleitung und steht deshalb nur auf der Seite der Stelle.
    private func showsStep(_ decision: RemovalDecision) -> Bool { decision.step != .selfRemoval }

    /// Von wann das Foto ist und wann das nächste dran ist. Fällig ist es ein umrandeter zweiter Knopf (mit der nächsten Nummer nach den Schritten
    /// im Kasten), sonst eine ruhige Zeile mit Haken. Ist das Foto schon der Hauptknopf, steht hier nur der Satz.
    @ViewBuilder private func nextPhoto(_ decision: RemovalDecision?, letter: Bool) -> some View {
        let named: Bool = others.contains { $0.room == spot.room }
        let next: String = WandStartText.photos(spot, named: named)
        if letter {
            Button { onRecheck(spot) } label: {
                if spot.isCheckDue {
                    dueCard(WandStartText.lastPhoto(spot, named: named), number: steps(decision, letter: letter).count + 1)
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle").font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute).accessibilityHidden(true)
                        nextLine(next)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute).accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(next)
            .accessibilityHint(T("a11y.recheck", spot.title))
        } else {
            nextLine(next, isDue: spot.isCheckDue)
        }
    }

    private func dueCard(_ detail: String, number: Int) -> some View {
        HStack(spacing: 10) {
            if number > 1, !typeSize.isAccessibilitySize { StepNumber(number) }
            VStack(alignment: .leading, spacing: 1) {
                Text(T("spot.next.due")).font(Style.heading(17)).foregroundStyle(Style.warn)
                Text(detail).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "camera.fill").font(.system(.body, weight: .semibold)).foregroundStyle(Style.warn).accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(minHeight: 56)
        .background {
            RoundedRectangle(cornerRadius: Style.corner, style: .continuous).fill(Style.paper)
                .overlay(RoundedRectangle(cornerRadius: Style.corner, style: .continuous).strokeBorder(Style.warn, lineWidth: 1.5))
        }
        .contentShape(Rectangle())
        .padding(.vertical, 6)
    }

    private func nextLine(_ next: String, isDue: Bool = false) -> some View {
        Text(next).font(Style.text(15, relativeTo: .subheadline, bold: isDue)).foregroundStyle(isDue ? Style.warn : Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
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

    /// Der eine Knopf der Seite, immer zu sehen. Zur Miete nennt er, an wen man sich für die Fachfirma wendet.
    /// In den größten Schriften die kurzen Wörter, damit keines zerbricht.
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

/// Der Schutzhinweis mit den nächsten Schritten in ihrer Reihenfolge. Überschrift und Begründung sind dieselben wie in `NextStepBox`.
private struct OrderedStepBox: View {
    let decision: RemovalDecision
    let steps: [String]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let reason: String = WandStartText.reason(decision, steps: steps)
        let isLarge: Bool = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 6) {
            Text(decision.text.title).font(Style.heading(17)).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !reason.isEmpty { Text(reason).font(Style.text(17)).fixedSize(horizontal: false, vertical: true) }
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 10) {
                    // In den größten Schriften gehört die Breite dem Wort: Die Nummer steht im Text.
                    if !isLarge { StepNumber(index + 1) }
                    Text(verbatim: isLarge ? "\(index + 1). \(step)" : step).font(Style.text(17))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(index + 1). \(step)")
            }
        }
        .foregroundStyle(Style.ink)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.warnArea, in: RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private struct StepNumber: View {
    let number: Int
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 22

    init(_ number: Int) { self.number = number }

    var body: some View {
        Text(verbatim: String(number))
            .font(.system(size: side * 0.62, weight: .semibold))
            .foregroundStyle(Style.paper)
            .frame(width: side, height: side)
            .background(Style.ink, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Aussage und Vorbehalt in einer Zeile. Ist es eng (iPhone SE), eine Stufe kleiner; erst wenn auch das nicht passt, untereinander.
private struct EvidenceLine: View {
    let evidence: WandStartText.Evidence
    let warns: Bool

    var body: some View {
        if evidence.doubt == nil {
            ViewThatFits(in: .horizontal) {
                statement(17, .body).lineLimit(1)
                statement(15, .subheadline).lineLimit(1)
                statement(17, .body).fixedSize(horizontal: false, vertical: true)
            }
        } else {
            ViewThatFits(in: .horizontal) {
                row(17, .body, doubt: 15, .subheadline)
                row(15, .subheadline, doubt: 13, .footnote)
                VStack(alignment: .leading, spacing: 2) {
                    statement(17, .body).fixedSize(horizontal: false, vertical: true)
                    doubt(15, .subheadline).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func row(_ size: CGFloat, _ style: Font.TextStyle, doubt small: CGFloat, _ smallStyle: Font.TextStyle) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            statement(size, style)
            doubt(small, smallStyle)
        }
        .lineLimit(1)
    }

    private func statement(_ size: CGFloat, _ style: Font.TextStyle) -> some View {
        Text(evidence.text)
            .font(Style.text(size, relativeTo: style, bold: warns)).foregroundStyle(warns ? Style.warn : Style.ink)
            .multilineTextAlignment(.leading)
    }

    private func doubt(_ size: CGFloat, _ style: Font.TextStyle) -> some View {
        Text(evidence.doubt ?? "").font(Style.text(size, relativeTo: style)).foregroundStyle(Style.ink)
            .multilineTextAlignment(.leading)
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
