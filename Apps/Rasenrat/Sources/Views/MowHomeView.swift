import SwiftUI
import SwiftData
import PhotoCore

/// Neue Startseite (`LookVariant.bold`): oben die jetzige Arbeit mit Ort und Befund, darunter groß das Foto der Stelle; darauf liegen nur
/// die Fundstellen. Es füllt die Seite, darunter als Text die Arbeit danach und eine Zeile mit „alle Arbeiten“, dem Stand und „Neues Foto“. Fest unten der Knopf mit dem Namen der Arbeit. Ohne passendes eigenes Foto steht dort ein Beispielfoto
/// zur Arbeit (`MowExample`), bei einer Giftwarnung das eigene Foto der genannten Pflanze; beim Mähen und Laub der Mäher. In der Winterruhe steht das eigene Foto unter seinem Datum, nie ohne.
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

    /// Größte gemessene Höhe: Die Zeile „Rückgängig machen“ soll die Seite nicht auf das Maß kleiner iPhones umstellen.
    @State private var tallest: CGFloat = 0
    /// Zwei schnelle Tipps haken nicht gleich die nächste Arbeit mit ab.
    @State private var lastFinish = Date.distantPast

    /// Das Foto der Stelle, um die es gerade geht.
    private struct Hero {
        let image: UIImage
        let marks: [PhotoMark]
        let check: LawnCheck
        /// Steht das Foto für die Pflanze, vor der gewarnt wird: „Hahnenfuß · Foto vom 4. September“.
        var plantLine: String?
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Schrift der Schilder auf dem Bild.
    private var pillFont: CGFloat { min(labelSize, 21) }
    /// Schrift von „Beispiel“.
    private var tagFont: CGFloat { min(max(labelSize - 1, 14), 17) }
    private static let tagHeight: CGFloat = 30

    var body: some View {
        let page = MowPage.make(book, wholeLawn: wholeLawn)
        let hero = self.hero(page) ?? plantHero(page)
        let example = hero == nil ? self.example(page) : nil
        return GeometryReader { proxy in
            let isSmall = max(tallest, proxy.size.height) < 560
            ScrollView {
                content(page, hero, example, size: proxy.size, isSmall: isSmall)
            }
            .onChange(of: proxy.size.height, initial: true) { _, height in tallest = max(tallest, height) }
        }
        .bottomBar(fade: 12) { mainButton(page) }
    }

    private func content(_ page: MowPage, _ hero: Hero?, _ example: UIImage?, size: CGSize, isSmall: Bool) -> some View {
        let share: CGFloat = isLarge ? 0.34 : (isSmall ? 0.5 : 0.58)
        let resting = restingImage(page)
        let least: CGFloat = resting != nil ? 120 : (isSmall || isLarge ? 170 : 240)
        // Ist sonst nichts offen, gehört der nächste Monat noch ins Bild: Das Foto macht ihm Platz.
        let endsPage = page.open.isEmpty && !isLarge
        // Folgt unter den Arbeiten nichts mehr, füllt das Foto die Seite bis zum Knopf.
        let isLast = endsWithWork(page, hero)
        let most: CGFloat = isLast ? size.height : size.height * share
        return MowStack(viewport: size.height, least: least, most: most) {
            head(page, hero, width: size.width, isSmall: isSmall)
                .layoutValue(key: MowPartKey.self, value: .fixed)
            if let hero {
                photo(hero)
                    .layoutValue(key: MowPartKey.self, value: .photo)
            } else if let example {
                examplePhoto(example)
                    .layoutValue(key: MowPartKey.self, value: .photo)
            } else if !page.isQuiet {
                lawn(page, width: size.width, isSmall: isSmall)
                    .layoutValue(key: MowPartKey.self, value: .fixed)
            }
            if let resting {
                restingTitle
                    .layoutValue(key: MowPartKey.self, value: .fixed)
                restingPicture(resting)
                    .layoutValue(key: MowPartKey.self, value: .photo)
                findingLink(size: nil)
                    .layoutValue(key: MowPartKey.self, value: .fixed)
            }
            work(page, caption: hero.flatMap { $0.plantLine ?? (page.showsPhoto ? nil : findingLine) }, isSmall: isSmall)
                .layoutValue(key: MowPartKey.self, value: .fixed)
            rest(page, showsFinding: hero == nil || hero?.plantLine != nil, photoStandsAbove: resting != nil, bottom: isLast ? 0 : (endsPage ? 8 : 28))
                .layoutValue(key: MowPartKey.self, value: endsPage ? .fixed : .below)
        }
    }

    private func endsWithWork(_ page: MowPage, _ hero: Hero?) -> Bool {
        guard !isLarge, !page.isResting, page.next == nil else { return false }
        return (hero != nil && hero?.plantLine == nil) || book.latest?.analysis == nil
    }

    /// Das Foto führt, wenn es zur Arbeit gehört oder alles gemacht ist. Dann ohne Schilder: Sie würden wie offene Arbeit aussehen.
    /// In der Winterruhe nicht: Ein sattgrünes Foto vom September neben „bei Frost nicht betreten“ sähe nach heute aus.
    private func hero(_ page: MowPage) -> Hero? {
        guard !page.isResting, page.showsPhoto || page.isQuiet, let check = book.latest, let analysis = check.analysis else { return nil }
        guard let data = check.photo, let image = UIImage(data: data) else { return nil }
        return Hero(image: image, marks: page.isQuiet ? [] : MowMarks.shown(analysis), check: check)
    }

    /// Die Warnung nennt eine Pflanze, und kein Foto führt: dann das eigene Foto genau dieser Pflanze, nie das Beispiel einer anderen.
    private func plantHero(_ page: MowPage) -> Hero? {
        guard page.current?.isAlarm == true, let plant = book.warnedPlant, let check = book.warnedPlantCheck,
              let image = check.photo.flatMap({ UIImage(data: $0) }) else { return nil }
        // Pilze haben keinen Namen.
        let line = [plant.name, MowPhotoDay.title(check.date, year: book.year)].filter { !$0.isEmpty }.joined(separator: " · ")
        return Hero(image: image, marks: [], check: check, plantLine: line)
    }

    /// Winterruhe: das letzte eigene Foto, groß unter seinem Datum. Bei größter Schrift bleibt es klein neben dem Befund.
    private func restingImage(_ page: MowPage) -> UIImage? {
        guard page.isResting, !isLarge, let check = book.latest, check.analysis != nil else { return nil }
        return check.photo.flatMap { UIImage(data: $0) }
    }

    private func example(_ page: MowPage) -> UIImage? {
        MowExample.photo(page, plant: page.current?.isAlarm == true ? book.warnedPlant : nil).flatMap { DemoPhoto.data($0) }.flatMap { UIImage(data: $0) }
    }

    // MARK: Kopf

    private func head(_ page: MowPage, _ hero: Hero?, width: CGFloat, isSmall: Bool) -> some View {
        let room: CGFloat = width - 2 * Rasen.margin
        return VStack(alignment: .leading, spacing: 6) {
            if let current = page.current {
                let finding = hero != nil && hero?.plantLine == nil && page.showsPhoto ? placedVerdict(page) : nil
                NavigationLink(value: route(current)) {
                    headLink(current, finding: finding, room: room, isSmall: isSmall)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.now")
                details(current, showsHint: !Self.hintStandsAbove(current, finding: finding))
                if let hold = page.hold { holdBlock(hold).padding(.top, 6) }
            } else {
                let text = T(page.done.isEmpty ? "home.month.none" : "home.month.allDone")
                titleText(text, size: MowTitle.size(text, room: room, base: base(isSmall) * 0.85))
                if page.next == nil, let next = nextLine {
                    Text(next).font(.subheadline).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Rasen.margin)
        .padding(.top, isSmall ? 4 : 2)
        .padding(.bottom, isSmall ? 6 : 10)
    }

    private func base(_ isSmall: Bool) -> CGFloat { (isSmall ? 30 : 34) * titleScale }

    /// Ohne Menge und Befund steht der Hinweis der Arbeit gleich unter der Überschrift, neben „So geht’s“.
    private static func hintStandsAbove(_ row: MowPage.Row, finding: String?) -> Bool { finding == nil && row.line == nil && row.hint != nil }

    /// Die Arbeit groß („Moos ausrechen“), darunter klein wo und warum („Am Zaun: Moos, kahle Stellen“), dann die Menge.
    /// Der Tipp führt zur Anleitung. Das sagt „So geht’s“ daneben, ein Pfeil allein wäre zu wenig.
    private func headLink(_ current: MowPage.Row, finding: String?, room: CGFloat, isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            titleText(current.title, size: MowTitle.size(current.title, room: room, base: base(isSmall)))
            if let finding {
                withGuide { headLine(finding, font: .body) }
                if let line = current.line { headLine(line, font: .body.weight(.semibold)) }
            } else if let line = current.line {
                withGuide { headLine(line, font: .title3.weight(.semibold)) }
            } else if let hint = current.hint {
                withGuide { headLine(hint, font: .subheadline) }
            } else {
                guideLabel.frame(maxWidth: .infinity, alignment: isLarge ? .leading : .trailing)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func headLine(_ text: String, font: Font) -> some View {
        Text(text).font(font).foregroundStyle(Rasen.ink)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// „So geht’s“ steht immer rechts in der ersten Zeile unter der Überschrift; ein längerer Satz bricht links daneben um.
    /// Nur bei größter Schrift steht es darunter.
    @ViewBuilder private func withGuide<Line: View>(@ViewBuilder _ line: () -> Line) -> some View {
        if isLarge {
            VStack(alignment: .leading, spacing: 4) {
                line()
                guideLabel
            }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                line().frame(maxWidth: .infinity, alignment: .leading)
                guideLabel
            }
        }
    }

    private var guideLabel: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(T("finding.how")).underline().lineLimit(1).fixedSize()
            Image(systemName: "chevron.right").imageScale(.small).accessibilityHidden(true)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Rasen.ink)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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

    /// Bedingung und Schutzhinweise einer Arbeit. Die Schutzhinweise wachsen in jeder Schriftgröße ganz mit.
    /// `isLater`: Die Arbeit kommt erst noch; dann ist der Dünger-Hinweis ruhig (`isCalm`), im gleichen Wortlaut.
    @ViewBuilder private func details(_ row: MowPage.Row, showsHint: Bool = true, isLater: Bool = false) -> some View {
        if showsHint, let hint = row.hint {
            Text(hint).font(.subheadline).foregroundStyle(Rasen.ink)
                .multilineTextAlignment(.leading)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        if row.isAlarm, !row.notes.isEmpty {
            // Die Giftwarnung steht abgesetzt in ihrem eigenen Kasten, immer im vollen Wortlaut.
            StepNoteList(notes: row.notes, showsSign: true).fontWeight(.semibold)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Self.warnGround, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.top, 6)
        } else {
            StepNoteList(notes: row.notes, showsSign: true, isCalm: isLater && row.isCalm).fontWeight(row.isAlarm ? .semibold : .regular)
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

    // MARK: Foto der Stelle

    /// Der Tipp auf das Foto führt zur Stelle. Auf dem Bild liegt kein Knopf: Jedes Schild darauf benennt eine Fundstelle.
    private func photo(_ hero: Hero) -> some View {
        let tag: CGSize? = DemoPhoto.isSeeded ? CGSize(width: MowPill.width(T("example"), size: tagFont), height: Self.tagHeight) : nil
        return ZStack {
            let check = hero.check
            // Ein Foto der Pflanze führt zu seinem eigenen Befund.
            let target: Route = hero.plantLine == nil ? spotRoute(check) : Route.check(check.id)
            Group {
                NavigationLink(value: target) {
                    MowPhoto(image: hero.image, marks: hero.marks, fontSize: isLarge ? 17 : pillFont, tag: tag)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(photoLabel(hero))
                .accessibilityIdentifier("home.finding")
            }
        }
        .overlay(alignment: .topTrailing) { if tag != nil { exampleTag } }
    }

    /// „Beispiel“ halbfett auf vollem Weiß, auch über hellem Gras in der Sonne lesbar.
    private var exampleTag: some View {
        Text(T("example")).font(.system(size: tagFont, weight: .semibold))
            .foregroundStyle(MowPill.ink)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 13)
            .frame(minHeight: Self.tagHeight)
            .background(Color.white, in: Capsule())
            .padding(MowMarks.edge)
            .allowsHitTesting(false)
    }

    private func photoLabel(_ hero: Hero) -> String {
        let place = hero.plantLine ?? findingLine ?? ""
        guard !hero.marks.isEmpty else { return place }
        return "\(place). \(T("mark.label", hero.marks.map(\.title).joined(separator: ", ")))"
    }

    // MARK: Ohne passendes Foto

    /// Mitgeliefertes Foto zur Arbeit, immer mit „Beispiel“: Es zeigt nicht den Rasen des Nutzers und führt deshalb nirgends hin.
    private func examplePhoto(_ image: UIImage) -> some View {
        MowPhoto(image: image, marks: [], fontSize: pillFont, tag: nil)
            .accessibilityHidden(true)
            .overlay(alignment: .topTrailing) { exampleTag.accessibilityHidden(true) }
    }

    /// Beim Mähen und Laub: Links gemäht ist der gemachte Anteil des Monats, dort steht der Mäher.
    private func lawn(_ page: MowPage, width: CGFloat, isSmall: Bool) -> some View {
        let field = MowField(isSmall: isSmall)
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

    // MARK: Was danach kommt

    /// Eine Arbeit danach mit ihren Schutzhinweisen, nur zum Lesen: Ihre Anleitung öffnet „alle Arbeiten“. Darunter die Zeile zu allen Arbeiten des Monats.
    private func work(_ page: MowPage, caption: String?, isSmall: Bool) -> some View {
        let gap: CGFloat = isSmall ? 5 : 10
        return VStack(alignment: .leading, spacing: 0) {
            if let caption {
                // Gehört zum Foto darüber; VoiceOver liest es dort.
                Text(caption).font(.subheadline).foregroundStyle(Rasen.ink)
                    .wholeWords()
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, Rasen.margin)
                    .padding(.vertical, 6)
                    .accessibilityHidden(true)
            }
            if let row = page.follow {
                followText(row)
                    .padding(.vertical, gap)
                    .wholeLine()
            }
            if page.total > 0 {
                if page.follow != nil { Hairline().padding(.horizontal, Rasen.margin) }
                lastRow(page)
                    .padding(.vertical, isSmall ? 1 : 2)
                    .wholeLine()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, isSmall ? 4 : 8)
    }

    /// Solange unten abgehakt wird: links „September: alle Arbeiten“ und darunter der Stand, rechts „Neues Foto“.
    /// Sonst ist unten schon die Kamera, und rechts steht der Stand. Bei größter Schrift hat „Neues Foto“ einen eigenen Knopf darunter.
    @ViewBuilder private func lastRow(_ page: MowPage) -> some View {
        if page.canFinish, !isLarge {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    monthLink(page).lineLimit(1)
                    Spacer(minLength: 16)
                    photoLink.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 0) {
                    monthLink(page)
                    photoLink
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Ruhig: Fett sind nur die jetzige Arbeit oben und ihr Knopf unten.
            .font(.subheadline)
            .foregroundStyle(Rasen.ink)
            .padding(.horizontal, Rasen.margin)
        } else {
            monthRow(page)
        }
    }

    private func monthLink(_ page: MowPage) -> some View {
        NavigationLink(value: Route.month(book.month, year: book.year)) {
            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 0) {
                    monthName
                    if showsCount(page) { monthCount(page).foregroundStyle(Rasen.mute) }
                }
                .multilineTextAlignment(.leading)
                Chevron()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.month")
    }

    private var photoLink: some View {
        Button(action: scan) {
            HStack(spacing: 6) {
                Image(systemName: "camera").accessibilityHidden(true)
                Text(T("result.retake")).wholeWords()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.scan")
    }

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
        .padding(.horizontal, Rasen.margin)
        .accessibilityIdentifier("home.month")
    }

    private var monthName: some View { Text(T("home.month.all", MonthName.long(book.month))).wholeWords() }

    private func monthCount(_ page: MowPage) -> Text { Text(T("calendar.lane", page.done.count, page.total)) }

    /// Neben „alles gemacht“ steht nie „3 von 4“: Eine übersprungene Vorarbeit zählt sonst als offen.
    private func showsCount(_ page: MowPage) -> Bool { !page.isQuiet || page.done.count == page.total }

    /// Unter den offenen Arbeiten: das jüngste Foto, wenn es oben nicht steht, und der nächste Monat. Das Gemachte steht auf der Seite des Monats.
    private func rest(_ page: MowPage, showsFinding: Bool, photoStandsAbove: Bool, bottom: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLarge, page.canFinish {
                Button(action: scan) { Label(T("result.retake"), systemImage: "camera") }
                    .buttonStyle(PillStyle(kind: .soft, height: 48))
                    .accessibilityIdentifier("home.scan")
                    .padding(.horizontal, Rasen.margin)
                    .padding(.vertical, 10)
                    .wholeLine()
            }
            if page.isResting {
                if !photoStandsAbove { restingPhoto.wholeLine() }
            } else if showsFinding {
                findingRow.wholeLine()
            }
            if let next = page.next { nextMonth(next) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, bottom)
    }

    /// Winterruhe: Linie und „Foto vom 9. September“ über dem Foto, damit es nicht für heute steht.
    @ViewBuilder private var restingTitle: some View {
        if let check = book.latest {
            VStack(alignment: .leading, spacing: 0) {
                Hairline().padding(.horizontal, Rasen.margin)
                sectionTitle(MowPhotoDay.title(check.date, year: book.year)).padding(.top, 12)
            }
            .padding(.bottom, 4)
        }
    }

    /// Dasselbe Ziel wie die Zeile darunter; VoiceOver liest nur die Zeile.
    @ViewBuilder private func restingPicture(_ image: UIImage) -> some View {
        if let check = book.latest {
            NavigationLink(value: spotRoute(check)) {
                MowPhoto(image: image, marks: [], fontSize: pillFont, tag: nil)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)
            .overlay(alignment: .topTrailing) { if DemoPhoto.isSeeded { exampleTag } }
            .padding(.horizontal, Rasen.margin)
            .accessibilityHidden(true)
        }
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

    /// „Danach Schattenrasen nachsäen“, darunter Menge und Bedingung in einem Satz und jeder Schutzhinweis im vollen Wortlaut.
    private func followText(_ row: MowPage.Row) -> some View {
        let facts: String = [row.line, row.hint].compactMap { $0 }.joined(separator: " · ")
        return VStack(alignment: .leading, spacing: isLarge ? 4 : 2) {
            Text(row.title).font(.body).foregroundStyle(Rasen.ink)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            if !facts.isEmpty {
                Text(facts).font(.subheadline).foregroundStyle(Rasen.ink)
                    .wholeWords()
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            details(row, showsHint: false, isLater: true)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Rasen.margin)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.follow")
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
        if let line = row.line {
            Text(line).font(.subheadline).foregroundStyle(Rasen.ink)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        details(row, isLater: true)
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

    // MARK: Der Knopf unten

    /// „Moos ausrechen: erledigt“, solange eine Arbeit dran ist. Sonst (Frage offen, gesperrt, Winterruhe, Pause, alles gemacht) die Kamera.
    @ViewBuilder private func mainButton(_ page: MowPage) -> some View {
        if let step = page.step, page.canFinish {
            Button { finish(step) } label: { Text(MowFinish.message(step)) }
                .buttonStyle(PillStyle())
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

/// Das Foto füllt seinen Rahmen; um jede Fundstelle des Befunds liegt ein Ring, sein Wort steht mit einer feinen Linie daneben. Ohne Fundstellen bleibt
/// es frei.
private struct MowPhoto: View {
    let image: UIImage
    let marks: [PhotoMark]
    let fontSize: CGFloat
    /// Oben rechts belegt: „Beispiel“.
    let tag: CGSize?

    private var pill: CGFloat { max(34, fontSize + 18) }

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.size
            let rect = MowMarks.imageRect(image.size, in: frame, marks: marks, pill: pill)
            let placed = MowMarks.place(marks, image: rect, in: frame, pill: pill, blocked: blocked(frame), width: width)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                ForEach(placed, id: \.mark) { item in
                    Path { path in
                        path.move(to: item.lineStart)
                        path.addLine(to: item.lineEnd)
                    }
                    .stroke(Color.white, lineWidth: 2)
                    .shadow(color: .black.opacity(0.45), radius: 2)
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
        return [CGRect(x: frame.width - edge - tag.width, y: edge, width: tag.width, height: tag.height)]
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

    init(isSmall: Bool) {
        let deck: CGFloat = isSmall ? 66 : 92
        let mower: CGFloat = deck * 1.43
        let sky: CGFloat = isSmall ? 12 : 20
        self.deck = deck
        self.sky = sky
        ground = mower + 20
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
    /// Soll mit dem Foto zusammen in den ersten Ausschnitt.
    case fixed
    /// Bekommt den Platz, der bleibt.
    case photo
    /// Darf unter dem ersten Ausschnitt liegen.
    case below
}

private struct MowPartKey: LayoutValueKey {
    static let defaultValue = MowPart.below
}

/// Stapelt die Seite. Das Foto gibt nach, damit die offenen Arbeiten mit ihren Schutzhinweisen möglichst ohne Rollen zu sehen sind.
private struct MowStack: Layout {
    let viewport: CGFloat
    let least: CGFloat
    let most: CGFloat

    private func heights(_ subviews: Subviews, width: CGFloat) -> [CGFloat] {
        let proposal = ProposedViewSize(width: width, height: nil)
        let natural: [CGFloat] = subviews.map { $0[MowPartKey.self] == .photo ? 0 : $0.sizeThatFits(proposal).height }
        var needed: CGFloat = 4
        for (index, subview) in subviews.enumerated() where subview[MowPartKey.self] == .fixed { needed += natural[index] }
        let photo = MowPhotoHeight.fit(viewport: viewport, needed: needed, least: least, most: most)
        return subviews.indices.map { subviews[$0][MowPartKey.self] == .photo ? photo : natural[$0] }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: heights(subviews, width: width).reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let heights = self.heights(subviews, width: bounds.width)
        var y = bounds.minY
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: heights[index]))
            y += heights[index]
        }
    }
}
