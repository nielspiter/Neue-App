import SwiftUI
import SwiftData
import PhotoCore

/// Neue Startseite (`LookVariant.bold`): das Foto der Stelle randlos bis unter die Uhr, darauf nur die Fundstellen. Darüber schiebt sich eine weiße Fläche
/// mit runden Ecken: groß die jetzige Arbeit, ein kurzer Text (Ort, Arbeit danach, Menge, Bedingung) und die Schutzhinweise. Fest unten „Erledigt“,
/// darunter gleich hoch „So geht’s“ und „Neues Foto“ und eine ruhige Zeile mit allen Arbeiten des Monats. Ohne passendes eigenes Foto steht oben ein Beispielfoto
/// zur Arbeit (`MowExample`), bei einer Giftwarnung das eigene Foto der genannten Pflanze, beim Mähen und Laub der Mäher, in der Winterruhe das letzte
/// eigene Foto mit seinem Datum.
struct MowHomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var titleScale: CGFloat = 1
    @ScaledMetric(relativeTo: .subheadline) private var labelSize: CGFloat = 15
    let book: LawnBook
    let wholeLawn: Bool
    let onScan: () -> Void

    /// Größte gemessene Höhe samt Knöpfen: Die Zeile „Rückgängig machen“ soll die Seite nicht auf das Maß kleiner iPhones umstellen.
    @State private var tallest: CGFloat = 0
    /// Zwei schnelle Tipps haken nicht gleich die nächste Arbeit mit ab.
    @State private var lastFinish = Date.distantPast
    /// Das Foto ist weggerollt: Hinter der Uhr liegt dann die Seite.
    @State private var isPhotoAway = false

    /// Das Foto oben auf der Seite.
    private struct Hero {
        let image: UIImage
        let marks: [PhotoMark]
        let check: LawnCheck
        /// Schild unten auf dem Foto, wenn es nicht zur jetzigen Arbeit gehört: „Hahnenfuß · Foto vom 4. September“.
        var caption: String?
        /// Steht für die Pflanze, vor der gewarnt wird.
        var isPlant = false
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Schrift der Schilder auf dem Bild.
    private var pillFont: CGFloat { isLarge ? 17 : min(labelSize, 21) }
    /// Schrift von „Beispiel“ und der Bildunterschrift.
    private var tagFont: CGFloat { min(max(labelSize - 1, 14), 17) }
    private static let tagHeight: CGFloat = 30
    /// So weit liegt die weiße Fläche über dem Foto; zugleich der Radius ihrer Ecken.
    private static let overlap: CGFloat = 28
    private static let secondHeight: CGFloat = 46

    var body: some View {
        let page = MowPage.make(book, wholeLawn: wholeLawn)
        let hero = self.hero(page) ?? plantHero(page) ?? restingHero(page)
        let example = hero == nil ? self.example(page) : nil
        let isOnPhoto = (hero != nil || example != nil) && !isPhotoAway
        let bar = barHeight(page)
        return GeometryReader { proxy in
            let clock: CGFloat = proxy.safeAreaInsets.top
            let whole: CGFloat = proxy.size.height + bar
            let isSmall = max(tallest, whole) < 620
            ZStack(alignment: .top) {
                ScrollView {
                    content(page, hero, example, size: proxy.size, clock: clock, isSmall: isSmall)
                }
                .scrollBounceBehavior(.basedOnSize)
                .ignoresSafeArea(edges: .top)
                if !isOnPhoto { clockGround }
            }
            .onChange(of: whole, initial: true) { _, height in tallest = max(tallest, height) }
        }
        .bottomBar(fade: 12) { buttons(page) }
        .clockTone(isOnPhoto ? .light : .system)
    }

    /// Seitengrund hinter der Uhr, wenn dort kein Foto liegt: Gerollter Text läuft nicht durch sie hindurch.
    private var clockGround: some View {
        Color.clear.frame(height: 1)
            .background(Rasen.bg, ignoresSafeAreaEdges: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func content(_ page: MowPage, _ hero: Hero?, _ example: UIImage?, size: CGSize, clock: CGFloat, isSmall: Bool) -> some View {
        let viewport: CGFloat = size.height + clock
        let least: CGFloat = clock + Self.overlap + (isSmall ? 90 : 130)
        // Das Foto füllt, was die Texte übrig lassen.
        let most: CGFloat = isLarge ? viewport * 0.36 : viewport
        let hasPicture = hero != nil || example != nil || !page.isQuiet
        return MowStack(viewport: viewport, least: least, most: most, overlap: Self.overlap) {
            if let hero {
                photo(hero, clock: clock)
                    .layoutValue(key: MowPartKey.self, value: .photo)
            } else if let example {
                examplePhoto(example, clock: clock)
                    .layoutValue(key: MowPartKey.self, value: .photo)
            } else if !page.isQuiet {
                lawn(page, width: size.width, isSmall: isSmall)
                    .padding(.top, clock + 6)
                    .layoutValue(key: MowPartKey.self, value: .picture)
            }
            sheet(page, hero, room: size.width - 2 * Rasen.margin, isSmall: isSmall)
                .padding(.top, hasPicture ? (isSmall ? 18 : 24) : clock + 8)
                .background { sheetGround(isRound: hasPicture, clock: clock) }
            rest(page, hero)
        }
    }

    private func sheetGround(isRound: Bool, clock: CGFloat) -> some View {
        let radius: CGFloat = isRound ? Self.overlap : 0
        return UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius, style: .continuous)
            .fill(Rasen.bg)
            .overlay {
                GeometryReader { proxy in
                    Color.clear.onChange(of: proxy.frame(in: .global).minY < clock, initial: true) { _, away in isPhotoAway = away }
                }
            }
            .accessibilityHidden(true)
    }

    /// Das Foto führt, wenn es zur Arbeit gehört oder alles gemacht ist. Dann ohne Ringe: Sie würden wie offene Arbeit aussehen.
    private func hero(_ page: MowPage) -> Hero? {
        guard !page.isResting, page.showsPhoto || page.isQuiet, let check = book.latest, let analysis = check.analysis else { return nil }
        guard let data = check.photo, let image = UIImage(data: data) else { return nil }
        return Hero(image: image, marks: page.isQuiet ? [] : MowMarks.shown(analysis), check: check, caption: page.showsPhoto ? nil : findingLine)
    }

    /// Die Warnung nennt eine Pflanze, und kein Foto führt: dann das eigene Foto genau dieser Pflanze, nie das Beispiel einer anderen.
    private func plantHero(_ page: MowPage) -> Hero? {
        guard page.current?.isAlarm == true, let plant = book.warnedPlant, let check = book.warnedPlantCheck,
              let image = check.photo.flatMap({ UIImage(data: $0) }) else { return nil }
        // Pilze haben keinen Namen.
        let line = [plant.name, MowPhotoDay.title(check.date, year: book.year)].filter { !$0.isEmpty }.joined(separator: " · ")
        return Hero(image: image, marks: [], check: check, caption: line, isPlant: true)
    }

    /// Winterruhe: das letzte eigene Foto, immer mit seinem Datum. Ein sattgrünes Foto vom September neben „bei Frost nicht betreten“ sähe sonst nach
    /// heute aus. Bei größter Schrift steht es klein neben dem Befund.
    private func restingHero(_ page: MowPage) -> Hero? {
        guard page.isResting, !isLarge, let check = book.latest, check.analysis != nil,
              let image = check.photo.flatMap({ UIImage(data: $0) }) else { return nil }
        return Hero(image: image, marks: [], check: check, caption: MowPhotoDay.title(check.date, year: book.year))
    }

    private func example(_ page: MowPage) -> UIImage? {
        MowExample.photo(page, plant: page.current?.isAlarm == true ? book.warnedPlant : nil).flatMap { DemoPhoto.data($0) }.flatMap { UIImage(data: $0) }
    }

    // MARK: Weiße Fläche

    /// Die jetzige Arbeit groß, darunter ein kurzer Text und jeder Schutzhinweis im vollen Wortlaut. Bei größter Schrift rollen die Zweitknöpfe hier mit.
    private func sheet(_ page: MowPage, _ hero: Hero?, room: CGFloat, isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: isSmall ? 6 : 8) {
            if let current = page.current {
                now(current, page, hero, room: room, isSmall: isSmall)
            } else {
                let text = T(page.done.isEmpty ? "home.month.none" : "home.month.allDone")
                titleText(text, size: MowTitle.size(text, room: room, base: base(isSmall) * 0.85))
                if page.next == nil, let next = nextLine { paragraph(next) }
            }
            if let row = page.follow {
                // Arbeit und ihr Schutzhinweis erscheinen nur zusammen.
                VStack(alignment: .leading, spacing: isSmall ? 6 : 8) {
                    if !page.joinsFollow { paragraph(MowText.follow(row)).padding(.top, 2) }
                    notes(row, isLater: true)
                }
                .wholeLine()
            }
            if isLarge {
                secondButtons(page).padding(.top, 10)
                if page.total > 0 { monthRow(page) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Rasen.margin)
        .padding(.bottom, isSmall ? 4 : 8)
    }

    @ViewBuilder private func now(_ current: MowPage.Row, _ page: MowPage, _ hero: Hero?, room: CGFloat, isSmall: Bool) -> some View {
        titleText(current.title, size: MowTitle.size(current.title, room: room, base: base(isSmall)))
        if let line = current.line {
            Text(line).font(.title3.weight(.semibold)).foregroundStyle(Rasen.ink)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        let lead = page.lead(place: place(page, hero))
        // Die Giftwarnung steht direkt unter der Arbeit, vor allem anderen Text.
        if current.isAlarm { notes(current, isLater: false) }
        if !lead.isEmpty { paragraph(lead).wholeLine() }
        if !current.isAlarm { notes(current, isLater: false) }
        if let hold = page.hold { holdBlock(hold).padding(.top, 4) }
    }

    private func paragraph(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(Rasen.ink)
            .lineSpacing(2)
            .multilineTextAlignment(.leading)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func base(_ isSmall: Bool) -> CGFloat { (isSmall ? 30 : 34) * titleScale }

    /// „Am Zaun“, wenn das Foto zur Arbeit gehört. Was dort fehlt, sagen die Ringe; ohne sie steht es hier: „Am Zaun: Moos, kahle Stellen“.
    private func place(_ page: MowPage, _ hero: Hero?) -> String? {
        guard page.showsPhoto, let hero, !hero.isPlant else { return nil }
        if hero.marks.isEmpty { return placedVerdict(page) }
        return hero.check.spot.isEmpty ? nil : hero.check.spot
    }

    private func titleText(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.6)
            .foregroundStyle(Rasen.ink)
            .multilineTextAlignment(.leading)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// „Am Zaun: Moos, kahle Stellen“, nur was noch offen ist; `nil`, wenn der Befund kein Problem nennt.
    private func placedVerdict(_ page: MowPage) -> String? {
        guard let check = book.latest, let analysis = check.analysis, let verdict = page.verdict(analysis) else { return nil }
        return T("finding.place", spotName(check), verdict)
    }

    /// „Am Zaun: Moos, kahle Stellen“
    private var findingLine: String? {
        guard let check = book.latest, let analysis = check.analysis else { return nil }
        return "\(spotName(check)): \(analysis.shortFinding)"
    }

    private func spotName(_ check: LawnCheck) -> String { check.spot.isEmpty ? T("spot.whole") : check.spot }

    private func spotRoute(_ check: LawnCheck) -> Route { check.spot.isEmpty ? Route.check(check.id) : Route.spot(check.spot) }

    /// Schutzhinweise einer Arbeit; sie wachsen in jeder Schriftgröße ganz mit.
    /// `isLater`: Die Arbeit kommt erst noch; dann ist der Dünger-Hinweis ruhig (`isCalm`), im gleichen Wortlaut.
    @ViewBuilder private func notes(_ row: MowPage.Row, isLater: Bool) -> some View {
        if row.notes.isEmpty {
            EmptyView()
        } else if row.isAlarm {
            // Die Giftwarnung steht abgesetzt in ihrem eigenen Kasten, immer im vollen Wortlaut.
            StepNoteList(notes: row.notes, showsSign: true).fontWeight(.semibold)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Self.warnGround, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        } else {
            StepNoteList(notes: row.notes, showsSign: true, isCalm: isLater && row.isCalm)
        }
    }

    private static let warnGround = Rasen.dynamic(0xFDF0EA, 0x2C1B15)

    @ViewBuilder private func holdBlock(_ hold: MowPage.Hold) -> some View {
        switch hold {
        case .pack(let slot):
            FeedQuestion(slot: slot)
        case .blocked(let text, let asksAmount):
            VStack(alignment: .leading, spacing: 12) {
                Text(text).font(.body).foregroundStyle(Rasen.ink)
                    .wholeWords()
                    .fixedSize(horizontal: false, vertical: true)
                if asksAmount { FeedEstimateButton(estimates: book.estimates) }
            }
        }
    }

    private var nextLine: String? {
        guard let next = book.upcoming(limit: 3).first(where: { $0.month != book.month }), let task = next.tasks.first else { return nil }
        return T("home.nextMonth", MonthName.long(next.month), T(task.titleKey))
    }

    // MARK: Foto

    /// Der Tipp auf das Foto führt zur Stelle, bei einer Pflanze zu ihrem eigenen Befund.
    private func photo(_ hero: Hero, clock: CGFloat) -> some View {
        let tag: CGSize? = DemoPhoto.isSeeded ? CGSize(width: MowPill.width(T("example"), size: tagFont), height: Self.tagHeight) : nil
        let target: Route = hero.isPlant ? Route.check(hero.check.id) : spotRoute(hero.check)
        return NavigationLink(value: target) {
            MowPhoto(image: hero.image, marks: hero.marks, fontSize: pillFont, tag: tag, clock: clock, covered: Self.overlap)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(photoLabel(hero))
        .accessibilityIdentifier("home.finding")
        .overlay(alignment: .top) { clockShade(clock) }
        .overlay(alignment: .topTrailing) { if tag != nil { exampleTag(clock: clock) } }
        .overlay(alignment: .bottomLeading) { if let caption = hero.caption { captionTag(caption) } }
    }

    /// Dunkler Verlauf hinter der hellen Uhr.
    private func clockShade(_ clock: CGFloat) -> some View {
        LinearGradient(colors: [Color.black.opacity(0.6), Color.black.opacity(0.35), Color.black.opacity(0)], startPoint: .top, endPoint: .bottom)
            .frame(height: clock + 36)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// „Beispiel“ halbfett auf vollem Weiß, auch über hellem Gras in der Sonne lesbar.
    private func exampleTag(clock: CGFloat) -> some View {
        Text(T("example")).font(.system(size: tagFont, weight: .semibold))
            .foregroundStyle(MowPill.ink)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 13)
            .frame(minHeight: Self.tagHeight)
            .background(Color.white, in: Capsule())
            .padding(.trailing, MowMarks.edge)
            .padding(.top, clock + MowMarks.tagTop)
            .allowsHitTesting(false)
    }

    /// Was das Foto zeigt und von wann es ist. VoiceOver liest es am Foto.
    private func captionTag(_ text: String) -> some View {
        Text(text).font(.system(size: tagFont, weight: .semibold))
            .foregroundStyle(MowPill.ink)
            .multilineTextAlignment(.leading)
            .lineLimit(2)
            .wholeWords()
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .padding(.horizontal, MowMarks.edge)
            .padding(.bottom, Self.overlap + 12)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func photoLabel(_ hero: Hero) -> String {
        let place = hero.caption ?? findingLine ?? ""
        guard !hero.marks.isEmpty else { return place }
        return "\(place). \(T("mark.label", hero.marks.map(\.title).joined(separator: ", ")))"
    }

    // MARK: Ohne passendes Foto

    /// Mitgeliefertes Foto zur Arbeit, immer mit „Beispiel“: Es zeigt nicht den Rasen des Nutzers und führt deshalb nirgends hin.
    private func examplePhoto(_ image: UIImage, clock: CGFloat) -> some View {
        MowPhoto(image: image, marks: [], fontSize: pillFont, tag: nil, clock: clock, covered: Self.overlap)
            .accessibilityHidden(true)
            .overlay(alignment: .top) { clockShade(clock) }
            .overlay(alignment: .topTrailing) { exampleTag(clock: clock).accessibilityHidden(true) }
    }

    /// Beim Mähen und Laub: Links gemäht ist der gemachte Anteil des Monats, dort steht der Mäher.
    private func lawn(_ page: MowPage, width: CGFloat, isSmall: Bool) -> some View {
        let field = MowField(isSmall: isSmall, under: Self.overlap)
        let start: CGFloat = field.back + MowMarks.edge
        let end: CGFloat = max(width - field.front - MowMarks.edge, start)
        let share: CGFloat = page.total > 0 ? CGFloat(page.done.count) / CGFloat(page.total) : 0
        let x: CGFloat = min(max(width * share, start), end)
        let front: CGFloat = page.done.isEmpty ? 0 : x
        return ZStack(alignment: .topLeading) {
            MowMeadow(field: field, width: width, front: front)
            mower(field).position(x: x, y: field.mowerY)
        }
        .frame(width: width, height: field.height)
    }

    private func mower(_ field: MowField) -> some View {
        MowerImage(deck: field.deck, sideways: true)
            .shadow(color: .black.opacity(0.18), radius: 6, y: 4)
            .allowsHitTesting(false)
    }

    // MARK: Darunter

    /// In einer Zeile: „September: alle Arbeiten“, rechts „1 von 4 gemacht“; was nicht nebeneinander passt, steht untereinander.
    private func monthRow(_ page: MowPage) -> some View {
        NavigationLink(value: Route.month(book.month, year: book.year)) {
            HStack(alignment: .center, spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        monthName.lineLimit(1)
                        Spacer(minLength: 12)
                        if showsCount(page) { monthCount(page).lineLimit(1) }
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        monthName.fixedSize(horizontal: false, vertical: true)
                        if showsCount(page) { monthCount(page).fixedSize(horizontal: false, vertical: true) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.subheadline)
                .foregroundStyle(Rasen.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .multilineTextAlignment(.leading)
                Chevron()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.month")
    }

    private var monthName: some View { Text(T("home.month.all", MonthName.long(book.month))).wholeWords() }

    private func monthCount(_ page: MowPage) -> Text { Text(T("calendar.lane", page.done.count, page.total)) }

    /// Neben „alles gemacht“ steht nie „3 von 4“: Eine übersprungene Vorarbeit zählt sonst als offen.
    private func showsCount(_ page: MowPage) -> Bool { !page.isQuiet || page.done.count == page.total }

    /// Unter der Arbeit: der jüngste Befund, wenn sein Foto oben nicht zur Arbeit gehört, und der nächste Monat.
    private func rest(_ page: MowPage, _ hero: Hero?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if page.isResting {
                // Das Bild steht schon oben; ohne gespeichertes Foto und bei größter Schrift klein daneben.
                if hero == nil { restingPhoto.wholeLine() } else { findingLink(size: nil).wholeLine() }
            } else if showsFinding(page, hero) {
                findingRow.wholeLine()
            }
            if let next = page.next { nextMonth(next) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, isLarge ? 28 : 4)
    }

    /// Zeigt das Foto die Pflanze, vor der gewarnt wird, und gehört der jüngste Befund zur selben Arbeit, wäre „Am Zaun, Unkraut“ nur doppelt.
    private func showsFinding(_ page: MowPage, _ hero: Hero?) -> Bool {
        guard let hero else { return true }
        return hero.isPlant && !page.showsPhoto
    }

    /// Ohne gespeichertes Foto und bei größter Schrift: klein neben dem Befund, mit dem Tag als Überschrift.
    @ViewBuilder private var restingPhoto: some View {
        if let check = book.latest, check.analysis != nil {
            VStack(alignment: .leading, spacing: 0) {
                Hairline().padding(.horizontal, Rasen.margin)
                sectionTitle(MowPhotoDay.title(check.date, year: book.year)).padding(.top, 14)
                findingLink(size: 104)
            }
            .padding(.bottom, 10)
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text).font(.title3.weight(.semibold)).foregroundStyle(Rasen.ink)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, Rasen.margin)
            .padding(.bottom, 4)
    }

    private var findingRow: some View { findingLink(size: 52) }

    /// `size == nil`: ohne Bild, weil es schon darüber steht.
    @ViewBuilder private func findingLink(size: CGFloat?) -> some View {
        if let check = book.latest, let analysis = check.analysis {
            NavigationLink(value: spotRoute(check)) {
                HStack(alignment: .center, spacing: 12) {
                    if let size, let photo = check.photo {
                        LawnThumb(data: photo, size: size)
                            .overlay(alignment: .bottomLeading) { if size >= 100, DemoPhoto.isSeeded { ExampleTag() } }
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        rowTitle(spotName(check))
                        Text(analysis.shortFinding).font(.subheadline).foregroundStyle(Rasen.ink)
                            .wholeWords()
                            .fixedSize(horizontal: false, vertical: true)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.vertical, 6)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Rasen.margin)
            .accessibilityIdentifier("home.finding")
        }
    }

    /// Bleibt diesen Monat nichts mehr offen, steht hier, was als Nächstes kommt.
    private func nextMonth(_ next: MowPage.NextMonth) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLarge {
                nextTitle(next).wholeLine()
            } else {
                // Die Überschrift steht nie ohne ihre erste Arbeit über dem Knopf.
                VStack(alignment: .leading, spacing: 0) {
                    nextTitle(next)
                    if let first = next.rows.first { openRow(first, month: next.month, year: next.year).padding(.vertical, 6) }
                }
                .wholeLine()
            }
            ForEach(isLarge ? next.rows : Array(next.rows.dropFirst())) { row in
                openRow(row, month: next.month, year: next.year)
                    .padding(.vertical, 6)
                    .wholeLine()
            }
        }
    }

    private func nextTitle(_ next: MowPage.NextMonth) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Hairline().padding(.horizontal, Rasen.margin)
            sectionTitle(T("home.month.next", MonthName.long(next.month)))
                .accessibilityIdentifier("home.next")
        }
        .padding(.top, 4)
    }

    private func openRow(_ row: MowPage.Row, month: Int, year: Int) -> some View {
        NavigationLink(value: Route.step(row.taskID, month: month, year: year)) {
            // Der Pfeil steht nur neben dem Namen, die Hinweise haben die ganze Breite.
            VStack(alignment: .leading, spacing: isLarge ? 4 : 1) {
                HStack(alignment: .center, spacing: 8) {
                    rowTitle(row.title)
                    Spacer(minLength: 0)
                    Chevron()
                }
                rowDetails(row)
            }
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Rasen.margin)
    }

    @ViewBuilder private func rowDetails(_ row: MowPage.Row) -> some View {
        ForEach([row.line, row.hint].compactMap { $0 }, id: \.self) { line in
            Text(line).font(.subheadline).foregroundStyle(Rasen.ink)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        notes(row, isLater: true)
    }

    /// Bei größter Schrift begrenzt, sonst bricht „Schattenrasen“ mitten im Wort.
    private func rowTitle(_ text: String) -> some View {
        Text(text).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
            .multilineTextAlignment(.leading)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private func route(_ row: MowPage.Row) -> Route { .step(row.taskID, month: book.month, year: book.year) }

    // MARK: Die Knöpfe unten

    /// Fest unten: der Hauptknopf, darunter gleich hoch die zwei Zweitknöpfe und die Zeile zum Monat. Bei größter Schrift nur der Hauptknopf.
    private func buttons(_ page: MowPage) -> some View {
        VStack(spacing: 0) {
            mainButton(page)
            if !isLarge {
                if hasSecondButtons(page) { secondButtons(page).padding(.top, 10) }
                if page.total > 0 { monthRow(page).padding(.top, 2) }
            }
        }
    }

    /// Etwa so hoch ist der feste Teil unten, samt seinem Rand.
    private func barHeight(_ page: MowPage) -> CGFloat {
        var height: CGFloat = 80
        guard !isLarge else { return height }
        if hasSecondButtons(page) { height += Self.secondHeight + 10 }
        if page.total > 0 { height += 46 }
        return height
    }

    private func hasSecondButtons(_ page: MowPage) -> Bool { page.current != nil }

    /// „So geht’s“ und „Neues Foto“, gleich breit und gleich hoch. Ist unten schon die Kamera, bleibt nur „So geht’s“.
    @ViewBuilder private func secondButtons(_ page: MowPage) -> some View {
        if isLarge {
            VStack(spacing: 10) { secondPair(page) }
        } else {
            HStack(spacing: 10) { secondPair(page) }
        }
    }

    @ViewBuilder private func secondPair(_ page: MowPage) -> some View {
        if let current = page.current {
            NavigationLink(value: route(current)) { Text(T("finding.how")).lineLimit(isLarge ? 2 : 1) }
                .buttonStyle(PillStyle(kind: .firm, height: Self.secondHeight))
                .accessibilityIdentifier("home.now")
        }
        if page.canFinish {
            Button(action: scan) { Text(T("result.retake")).lineLimit(isLarge ? 2 : 1) }
                .buttonStyle(PillStyle(kind: .firm, height: Self.secondHeight))
                .accessibilityIdentifier("home.scan")
        }
    }

    /// „Erledigt“, solange eine Arbeit dran ist; VoiceOver nennt sie dazu. Sonst (Frage offen, gesperrt, Winterruhe, Pause, alles gemacht) die Kamera.
    @ViewBuilder private func mainButton(_ page: MowPage) -> some View {
        if let step = page.step, page.canFinish {
            Button { finish(step) } label: { Text(T("home.markDone")) }
                .buttonStyle(PillStyle())
                .accessibilityLabel(MowFinish.message(step))
                .accessibilityIdentifier("home.done")
        } else {
            Button(action: scan) { Label(scanTitle, systemImage: "camera") }
                .buttonStyle(PillStyle())
                .accessibilityIdentifier("home.scan")
        }
    }

    private var scanTitle: String {
        guard book.latest == nil else { return T("result.retake") }
        return isLarge ? T("scan.short") : T("scan.lawn")
    }

    private var isTooSoon: Bool { Date.now.timeIntervalSince(lastFinish) < 0.7 }

    private func scan() {
        guard !isTooSoon else { return }
        onScan()
    }

    private func finish(_ step: WorkStep) {
        guard !isTooSoon else { return }
        lastFinish = Date.now
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
            _ = MowFinish.finish(step, book: book, context: context, badges: badges)
        }
    }
}

/// Größe der Überschrift: so groß wie vorgesehen. Etwas kleiner nur, wenn sie dann in einer Zeile steht oder das längste Wort sonst nicht passt.
enum MowTitle {
    /// Bis hierher wird die Überschrift für eine einzige Zeile kleiner.
    static let oneLine: CGFloat = 0.85

    static func size(_ text: String, room: CGFloat, base: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: base, weight: .semibold)
        let whole: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        if whole > room, whole > 0, room / whole >= oneLine { return (base * room / whole).rounded(.down) }
        let words = text.split(separator: " ").map { String($0) }
        let widest = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard widest > room, widest > 0, room > 0 else { return base }
        return max(base * room / widest, base * 0.6).rounded(.down)
    }
}

/// Weißes Schild auf dem Foto, in Hell und Dunkel gleich.
enum MowPill {
    static let ink = Color(hex: 0x14171A)

    /// Breite eines Schildes mit diesem Text, mit etwas Luft.
    static func width(_ text: String, size: CGFloat) -> CGFloat { textWidth(text, size: size) + 26 }

    static func textWidth(_ text: String, size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let raw: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        return (raw * 1.06).rounded(.up)
    }
}

/// Das Foto füllt seinen Rahmen; um jede Fundstelle des Befunds liegt ein Ring, sein Wort steht daneben. Ohne Fundstellen bleibt
/// es frei.
private struct MowPhoto: View {
    let image: UIImage
    let marks: [PhotoMark]
    let fontSize: CGFloat
    /// Oben rechts belegt: „Beispiel“.
    let tag: CGSize?
    /// Oben unter der Uhr und unten unter der weißen Fläche: Dort liegt nie ein Schild.
    let clock: CGFloat
    let covered: CGFloat

    private var pill: CGFloat { max(34, fontSize + 18) }

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.size
            let rect = MowMarks.imageRect(image.size, in: frame, marks: marks, pill: pill, top: clock, bottom: covered)
            let placed = MowMarks.place(marks, image: rect, in: frame, pill: pill, blocked: blocked(frame), top: clock, bottom: covered, width: width)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                ForEach(placed, id: \.mark) { item in
                    ring.position(item.spot)
                }
                ForEach(placed, id: \.mark) { item in
                    label(item.mark.title)
                        .frame(width: item.frame.width, height: item.frame.height)
                        .background(Color.white, in: Capsule())
                        .position(x: item.frame.midX, y: item.frame.midY)
                }
            }
            .frame(width: frame.width, height: frame.height, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
        }
    }

    private func width(_ mark: PhotoMark) -> CGFloat { MowPill.width(mark.title, size: fontSize) }

    private func label(_ title: String) -> some View {
        Text(title)
            .font(.system(size: fontSize, weight: .semibold))
            .foregroundStyle(MowPill.ink)
            .lineLimit(1)
            .fixedSize()
    }

    /// Nur ein Umriss: Innen bleibt das Foto, wie es ist.
    private var ring: some View {
        let size = MowMarks.ring(pill: pill)
        return Circle().strokeBorder(Color.white, lineWidth: 2.5)
            .shadow(color: .black.opacity(0.45), radius: 3)
            .frame(width: size, height: size)
    }

    private func blocked(_ frame: CGSize) -> [CGRect] {
        guard let tag else { return [] }
        let edge = MowMarks.edge
        return [CGRect(x: frame.width - edge - tag.width, y: clock + MowMarks.tagTop, width: tag.width, height: tag.height)]
    }
}

/// Maße des Rasens ohne passendes Foto: `sky` = Platz für die Halmspitzen, `ground` = Gras darunter.
struct MowField: Equatable {
    /// Breite des Mähwerks (`MowerImage.deck`).
    let deck: CGFloat
    let sky: CGFloat
    let ground: CGFloat
    /// Mitte des Mähers.
    let mowerY: CGFloat
    let blade: CGFloat

    /// `under`: so viel Gras liegt noch unter der weißen Fläche.
    init(isSmall: Bool, under: CGFloat) {
        let deck: CGFloat = isSmall ? 66 : 92
        let mower: CGFloat = deck * 1.43
        let sky: CGFloat = isSmall ? 12 : 20
        self.deck = deck
        self.sky = sky
        ground = mower + 20 + under
        mowerY = sky + 10 + mower / 2
        blade = isSmall ? 0.8 : 1.15
    }

    var height: CGFloat { sky + ground }
    /// Vom Mähwerk bis zum Griff und bis zur Vorderkante, wie im Bild `MaeherQuer`.
    var back: CGFloat { deck * 1.48 }
    var front: CGFloat { deck * 0.64 }
}

/// Aufrechtes Gras über die ganze Breite: links gemäht, rechts hoch. Die Halmspitzen dürfen oben überstehen.
private struct MowMeadow: View {
    let field: MowField
    let width: CGFloat
    /// Bis hierher ist gemäht; 0 = noch nichts.
    let front: CGFloat

    /// Breite des Übergangs von gemäht zu hoch.
    private static let softness: CGFloat = 24

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            grass(.light).mask(alignment: .leading) { mownMask }
            grass(.tall).mask(alignment: .leading) { tallMask }
        }
        .frame(width: width, height: field.height, alignment: .bottomLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func grass(_ kind: GrassKind) -> some View {
        GrassImage(shape: .meadow(kind), width: width, height: field.ground + GrassSpec.meadowSky, blade: field.blade)
    }

    private var mownMask: some View {
        HStack(spacing: 0) {
            Color.black.frame(width: max(front, 0))
            if front > 0 {
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: Self.softness / 2)
            }
            Color.clear
        }
    }

    private var tallMask: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: max(front - Self.softness / 2, 0))
            if front > 0 {
                LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing).frame(width: Self.softness)
            }
            Color.black
        }
    }
}

/// Was `MowStack` mit einem Teil der Seite macht.
private enum MowPart {
    /// Bekommt den Platz, der bleibt.
    case photo
    /// Bild mit eigener Höhe.
    case picture
    case text
}

private struct MowPartKey: LayoutValueKey {
    static let defaultValue = MowPart.text
}

/// Stapelt die Seite. Das Foto gibt nach, damit die Arbeit mit ihren Schutzhinweisen möglichst ohne Rollen zu sehen ist; die weiße Fläche danach liegt
/// um `overlap` über dem Bild.
private struct MowStack: Layout {
    let viewport: CGFloat
    let least: CGFloat
    let most: CGFloat
    let overlap: CGFloat

    /// Obere Kanten, Höhen und die ganze Höhe.
    private func rows(_ subviews: Subviews, width: CGFloat) -> (tops: [CGFloat], heights: [CGFloat], total: CGFloat) {
        let proposal = ProposedViewSize(width: width, height: nil)
        let parts: [MowPart] = subviews.map { $0[MowPartKey.self] }
        var heights: [CGFloat] = []
        for (index, subview) in subviews.enumerated() {
            heights.append(parts[index] == .photo ? 0 : subview.sizeThatFits(proposal).height)
        }
        let needed: CGFloat = heights.reduce(0, +) - overlap
        let photo = MowPhotoHeight.fit(viewport: viewport, needed: needed, least: least, most: most)
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for index in heights.indices {
            if parts[index] == .photo { heights[index] = photo }
            tops.append(y)
            y += heights[index]
            if parts[index] != .text { y -= overlap }
        }
        return (tops, heights, y)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: rows(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = self.rows(subviews, width: bounds.width)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + rows.tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: rows.heights[index]))
        }
    }
}
