import SwiftUI
import SwiftData
import PhotoCore

/// Neue Startseite (`LookVariant.bold`): die jetzige Arbeit oben, darunter das Foto der Stelle mit den Fundstellen, der Rasenstreifen des
/// Monats mit dem Mäher, was danach kommt, und fest unten „Erledigt“. Gehört kein Foto zur Arbeit, steht der Mäher groß an seiner Stelle.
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
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Schrift der Schilder auf Bild und Gras; bei größter Schrift stehen „Neues Foto“ und der Stand als Text darunter.
    private var pillFont: CGFloat { min(labelSize, 21) }

    var body: some View {
        let page = MowPage.make(book, wholeLawn: wholeLawn)
        let hero = self.hero(page)
        return GeometryReader { proxy in
            let isSmall = max(tallest, proxy.size.height) < 560
            ScrollView {
                content(page, hero, size: proxy.size, isSmall: isSmall)
            }
            .onChange(of: proxy.size.height, initial: true) { _, height in tallest = max(tallest, height) }
        }
        .bottomBar(fade: 12) { mainButton(page) }
    }

    private func content(_ page: MowPage, _ hero: Hero?, size: CGSize, isSmall: Bool) -> some View {
        let share: CGFloat = isLarge ? 0.34 : (isSmall ? 0.44 : 0.5)
        let least: CGFloat = isSmall || isLarge ? 170 : 240
        return MowStack(viewport: size.height, least: least, most: size.height * share) {
            head(page, hero, width: size.width, isSmall: isSmall)
                .layoutValue(key: MowPartKey.self, value: .fixed)
            if let hero {
                photo(hero, page)
                    .layoutValue(key: MowPartKey.self, value: .photo)
            }
            lawn(page, isBig: hero == nil && (page.current != nil || page.done.isEmpty), width: size.width, isSmall: isSmall)
                .layoutValue(key: MowPartKey.self, value: .fixed)
            openRows(page, isSmall: isSmall)
                .layoutValue(key: MowPartKey.self, value: .fixed)
            rest(page, showsFinding: hero == nil)
                .layoutValue(key: MowPartKey.self, value: .below)
        }
    }

    private func hero(_ page: MowPage) -> Hero? {
        guard page.current != nil, page.showsPhoto, let check = book.latest, let analysis = check.analysis else { return nil }
        guard let data = check.photo, let image = UIImage(data: data) else { return nil }
        return Hero(image: image, marks: MowMarks.shown(analysis))
    }

    // MARK: Kopf

    private func head(_ page: MowPage, _ hero: Hero?, width: CGFloat, isSmall: Bool) -> some View {
        let room: CGFloat = width - 2 * Rasen.margin
        return VStack(alignment: .leading, spacing: 6) {
            if let current = page.current {
                NavigationLink(value: route(current)) {
                    headLink(current, finding: hero == nil ? nil : findingLine, room: room - 30, isSmall: isSmall)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.now")
                details(current)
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
        .padding(.bottom, isSmall ? 8 : 12)
    }

    private func base(_ isSmall: Bool) -> CGFloat { (isSmall ? 30 : 34) * titleScale }

    /// Überschrift, Menge und Befund; der Tipp führt zur Anleitung.
    private func headLink(_ current: MowPage.Row, finding: String?, room: CGFloat, isSmall: Bool) -> some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 1) {
                titleText(current.title, size: MowTitle.size(current.title, room: room, base: base(isSmall)))
                if let line = current.line {
                    Text(line).font(.title3.weight(.semibold)).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                if let finding {
                    Text(finding).font(.body).foregroundStyle(Rasen.ink)
                        .wholeWords()
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            Chevron()
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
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

    /// „Am Zaun: Moos, kahle Stellen“
    private var findingLine: String? {
        guard let check = book.latest, let analysis = check.analysis else { return nil }
        return "\(spotName(check)): \(analysis.shortFinding)"
    }

    private func spotName(_ check: LawnCheck) -> String { check.spot.isEmpty ? T("spot.whole") : check.spot }

    private func spotRoute(_ check: LawnCheck) -> Route { check.spot.isEmpty ? Route.check(check.id) : Route.spot(check.spot) }

    /// Bedingung und Schutzhinweise einer Arbeit. Die Schutzhinweise wachsen in jeder Schriftgröße ganz mit.
    @ViewBuilder private func details(_ row: MowPage.Row) -> some View {
        if let hint = row.hint {
            Text(hint).font(.subheadline).foregroundStyle(Rasen.ink)
                .multilineTextAlignment(.leading)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        StepNoteList(notes: row.notes, showsSign: true).fontWeight(row.isAlarm ? .semibold : .regular)
    }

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

    /// Der Tipp auf das Foto führt zur Stelle, „Neues Foto“ zur Kamera. Unten fest steht dann „Erledigt“.
    private func photo(_ hero: Hero, _ page: MowPage) -> some View {
        let showsButton = page.canFinish && !isLarge
        let button: CGSize? = showsButton ? CGSize(width: MowPill.width(T("result.retake"), size: pillFont) + 32, height: 44) : nil
        let tag: CGSize? = DemoPhoto.isSeeded ? CGSize(width: MowPill.width(T("example"), size: 13), height: 30) : nil
        return ZStack(alignment: .bottomTrailing) {
            if let check = book.latest {
                NavigationLink(value: spotRoute(check)) {
                    MowPhoto(image: hero.image, marks: hero.marks, fontSize: isLarge ? 17 : pillFont, button: button, tag: tag)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(photoLabel(hero))
                .accessibilityIdentifier("home.finding")
            }
            if showsButton { photoButton.padding(MowStrip.edge) }
        }
        .overlay(alignment: .topTrailing) {
            if tag != nil {
                Text(T("example")).modifier(MowPill(size: 13, height: 30))
                    .padding(MowStrip.edge)
                    .allowsHitTesting(false)
            }
        }
    }

    private func photoLabel(_ hero: Hero) -> String {
        let place = findingLine ?? ""
        guard !hero.marks.isEmpty else { return place }
        return "\(place). \(T("mark.label", hero.marks.map(\.title).joined(separator: ", ")))"
    }

    private var photoButton: some View {
        Button(action: scan) {
            HStack(spacing: 8) {
                Image(systemName: "camera").accessibilityHidden(true)
                Text(T("result.retake"))
            }
            .modifier(MowPill(size: pillFont, height: 44))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.scan")
    }

    // MARK: Der Rasen des Monats

    /// Gemäht ist der gemachte Anteil des Monats. Klein unter dem Foto, groß an seiner Stelle.
    @ViewBuilder private func lawn(_ page: MowPage, isBig: Bool, width: CGFloat, isSmall: Bool) -> some View {
        let field = MowField(isBig: isBig, isSmall: isSmall, hasLabels: !isLarge)
        VStack(alignment: .leading, spacing: 8) {
            if isBig {
                bigLawn(page, field, width: width)
            } else {
                smallLawn(page, field, width: width)
            }
            if isLarge {
                Text(longCount(page)).font(.subheadline).foregroundStyle(Rasen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, Rasen.margin)
                    .accessibilityIdentifier("home.month")
            }
        }
        .padding(.bottom, isSmall ? 6 : 14)
    }

    private func share(_ page: MowPage) -> CGFloat {
        page.total > 0 ? CGFloat(page.done.count) / CGFloat(page.total) : 0
    }

    private func smallLawn(_ page: MowPage, _ field: MowField, width: CGFloat) -> some View {
        let long = longCount(page), short = shortCount(page)
        // Ist alles gemacht, ist die ganze Bahn gemäht und der Mäher weg.
        let hasMower = page.current != nil
        let place = MowStrip.place(share: share(page), width: width, back: hasMower ? field.back : 0, front: hasMower ? field.front : 0,
                                   long: MowPill.width(long, size: pillFont), short: MowPill.width(short, size: pillFont))
        return ZStack(alignment: .topLeading) {
            MowMeadow(field: field, width: width, front: hasMower ? (page.done.isEmpty ? 0 : place.mower) : nil)
            if hasMower { mower(field).position(x: place.mower, y: field.mowerY) }
            if !isLarge {
                countPill(place.isLong ? long : short, label: long)
                    .frame(width: max(width - 2 * MowStrip.edge, 0), alignment: hasMower && !place.isRight ? .leading : .trailing)
                    .position(x: width / 2, y: field.sky + field.ground / 2 + 2)
            }
        }
        .frame(width: width, height: field.height)
    }

    /// Ohne passendes Foto. In der Pause steht der Mäher still auf gemähtem Rasen.
    private func bigLawn(_ page: MowPage, _ field: MowField, width: CGFloat) -> some View {
        let start = field.back + MowStrip.edge
        let end = max(width - field.front - MowStrip.edge, start)
        let isPause = page.current == nil
        let wanted: CGFloat = isPause ? width / 2 : width * share(page)
        let x: CGFloat = min(max(wanted, start), end)
        let front: CGFloat? = isPause ? nil : (page.done.isEmpty ? 0 : x)
        return ZStack(alignment: .topLeading) {
            MowMeadow(field: field, width: width, front: front)
            mower(field).position(x: x, y: field.mowerY)
            if !isLarge {
                ViewThatFits(in: .horizontal) {
                    bigLabels(page, longCount(page))
                    bigLabels(page, shortCount(page))
                }
                .padding(.horizontal, MowStrip.edge)
                .frame(width: width, height: field.height - MowStrip.edge, alignment: .bottom)
            }
        }
        .frame(width: width, height: field.height)
    }

    private func bigLabels(_ page: MowPage, _ text: String) -> some View {
        HStack(alignment: .center, spacing: 8) {
            countPill(text, label: longCount(page))
            Spacer(minLength: 0)
            if page.canFinish { photoButton }
        }
        .frame(minHeight: 44)
    }

    private func mower(_ field: MowField) -> some View {
        MowerImage(deck: field.deck, sideways: true)
            .shadow(color: .black.opacity(0.18), radius: 6, y: 4)
            .allowsHitTesting(false)
    }

    private func countPill(_ text: String, label: String) -> some View {
        Text(text).modifier(MowPill(size: pillFont, height: 34))
            .accessibilityLabel(label)
            .accessibilityIdentifier("home.month")
    }

    /// „September: 1 von 4 gemacht“; ohne Arbeiten nur der Monat.
    private func longCount(_ page: MowPage) -> String {
        let month = MonthName.long(book.month)
        return showsCount(page) ? T("home.month.count", month, page.done.count, page.total) : month
    }

    private func shortCount(_ page: MowPage) -> String {
        showsCount(page) ? T("calendar.lane", page.done.count, page.total) : MonthName.long(book.month)
    }

    /// Neben „alles gemacht“ steht nie „3 von 4“: Eine übersprungene Vorarbeit zählt sonst als offen.
    private func showsCount(_ page: MowPage) -> Bool {
        page.total > 0 && (page.current != nil || page.done.count == page.total)
    }

    // MARK: Was danach kommt

    private func openRows(_ page: MowPage, isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(page.open) { row in
                openRow(row, month: book.month, year: book.year)
                    .padding(.vertical, isSmall ? 3 : 6)
                    .wholeLine()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Unter den offenen Arbeiten: das jüngste Foto, wenn es oben nicht steht, das Gemachte und der nächste Monat.
    private func rest(_ page: MowPage, showsFinding: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLarge, page.canFinish {
                Button(action: scan) { Label(T("result.retake"), systemImage: "camera") }
                    .buttonStyle(PillStyle(kind: .soft, height: 48))
                    .accessibilityIdentifier("home.scan")
                    .padding(.horizontal, Rasen.margin)
                    .padding(.vertical, 10)
                    .wholeLine()
            }
            if showsFinding { findingRow.wholeLine() }
            ForEach(page.done) { row in doneRow(row).wholeLine() }
            if let next = page.next { nextMonth(next) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 28)
    }

    @ViewBuilder private var findingRow: some View {
        if let check = book.latest, let analysis = check.analysis {
            NavigationLink(value: spotRoute(check)) {
                HStack(alignment: .center, spacing: 12) {
                    if let photo = check.photo { LawnThumb(data: photo, size: 52) }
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
            Text(MonthName.long(next.month)).font(.title3.weight(.semibold)).foregroundStyle(Rasen.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("home.next")
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 14)
                .padding(.bottom, 4)
                .wholeLine()
            ForEach(next.rows) { row in
                openRow(row, month: next.month, year: next.year)
                    .padding(.vertical, 6)
                    .wholeLine()
            }
        }
    }

    private func openRow(_ row: MowPage.Row, month: Int, year: Int) -> some View {
        NavigationLink(value: Route.step(row.taskID, month: month, year: year)) {
            Group {
                if isLarge {
                    // Größte Schrift: Der Pfeil steht nur neben dem Namen, die Hinweise haben die ganze Breite.
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center, spacing: 8) {
                            rowTitle(row.title)
                            Spacer(minLength: 0)
                            Chevron()
                        }
                        rowDetails(row)
                    }
                } else {
                    HStack(alignment: .center, spacing: 8) {
                        VStack(alignment: .leading, spacing: 0) {
                            rowTitle(row.title)
                            rowDetails(row)
                        }
                        Spacer(minLength: 0)
                        Chevron()
                    }
                }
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
        details(row)
    }

    private func doneRow(_ row: MowPage.Row) -> some View {
        NavigationLink(value: route(row)) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Rasen.halm)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityHidden(true)
                rowTitle(row.title)
                Spacer(minLength: 0)
                Chevron()
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(T("home.markDone"))
        .padding(.horizontal, Rasen.margin)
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

    /// „Erledigt“, solange eine Arbeit dran ist. Sonst (Frage offen, gesperrt, Pause, alles gemacht) die Kamera.
    @ViewBuilder private func mainButton(_ page: MowPage) -> some View {
        if let step = page.step, page.canFinish {
            Button { finish(step) } label: { Text(T("home.markDone")) }
                .buttonStyle(PillStyle())
                .accessibilityLabel(T("step.markDone", T(step.titleKey)))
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

/// Weißes Schild auf Foto und Gras, in Hell und Dunkel gleich.
struct MowPill: ViewModifier {
    let size: CGFloat
    let height: CGFloat

    static let ink = Color(hex: 0x14171A)

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(Self.ink)
            .lineLimit(1)
            .padding(.horizontal, 13)
            .frame(minHeight: height)
            .background(Color.white, in: Capsule())
            .fixedSize()
    }

    /// Breite eines Schildes mit diesem Text, mit etwas Luft.
    static func width(_ text: String, size: CGFloat) -> CGFloat { textWidth(text, size: size) + 26 }

    static func textWidth(_ text: String, size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let raw: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        return (raw * 1.06).rounded(.up)
    }
}

/// Das Foto füllt seinen Rahmen; an jeder Fundstelle des Befunds liegt ein Schild mit Punkt und Wort. Ohne Fundstellen bleibt es frei.
private struct MowPhoto: View {
    let image: UIImage
    let marks: [PhotoMark]
    let fontSize: CGFloat
    /// Unten rechts und oben rechts belegt.
    let button: CGSize?
    let tag: CGSize?

    private var pill: CGFloat { max(34, fontSize + 18) }

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.size
            let rect = MowMarks.imageRect(image.size, in: frame, marks: marks, pill: pill, clearBottom: button == nil ? 0 : 48)
            let placed = MowMarks.place(marks, image: rect, in: frame, pill: pill, blocked: blocked(frame), width: width)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                ForEach(placed, id: \.mark) { item in
                    label(item)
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

    /// Punkt 12 breit, seine Mitte liegt eine halbe Schildhöhe vom Ende.
    private func width(_ mark: PhotoMark) -> CGFloat { pill / 2 + 6 + 8 + MowPill.textWidth(mark.title, size: fontSize) + 13 }

    private func label(_ item: MowMarks.Placed) -> some View {
        HStack(spacing: 8) {
            if item.isDotFirst { dot }
            Text(item.mark.title)
                .font(.system(size: fontSize, weight: .semibold))
                .foregroundStyle(MowPill.ink)
                .lineLimit(1)
                .fixedSize()
            if !item.isDotFirst { dot }
        }
        .padding(item.isDotFirst ? .leading : .trailing, pill / 2 - 6)
        .frame(maxWidth: .infinity, alignment: item.isDotFirst ? .leading : .trailing)
    }

    private var dot: some View { Circle().fill(Color(hex: 0x4F9120)).frame(width: 12, height: 12) }

    private func blocked(_ frame: CGSize) -> [CGRect] {
        var result: [CGRect] = []
        let edge = MowStrip.edge
        if let button {
            result.append(CGRect(x: frame.width - edge - button.width, y: frame.height - edge - button.height, width: button.width, height: button.height))
        }
        if let tag {
            result.append(CGRect(x: frame.width - edge - tag.width, y: edge, width: tag.width, height: tag.height))
        }
        return result
    }
}

/// Maße des Rasenstreifens: `sky` = Platz für die Halmspitzen, `ground` = Gras darunter.
struct MowField: Equatable {
    /// Breite des Mähwerks (`MowerImage.deck`); groß so breit wie bisher auf der Mäher-Bahn.
    let deck: CGFloat
    let sky: CGFloat
    let ground: CGFloat
    /// Mitte des Mähers.
    let mowerY: CGFloat
    let blade: CGFloat

    init(isBig: Bool, isSmall: Bool, hasLabels: Bool) {
        let deck: CGFloat = isBig ? (isSmall ? 66 : 92) : (isSmall ? 39 : 52)
        let mower: CGFloat = deck * 1.43
        let sky: CGFloat = isSmall ? 12 : (isBig ? 20 : 30)
        let ground: CGFloat
        if isBig {
            // Unter dem Mäher die Zeile mit den Schildern.
            ground = mower + 20 + (hasLabels ? 44 + MowStrip.edge : 0)
            mowerY = sky + 10 + mower / 2
        } else {
            ground = isSmall ? 48 : 64
            mowerY = sky + ground / 2
        }
        self.deck = deck
        self.sky = sky
        self.ground = ground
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
    /// Bis hierher ist gemäht; `nil` = alles, 0 = noch nichts.
    let front: CGFloat?

    /// Breite des Übergangs von gemäht zu hoch.
    private static let softness: CGFloat = 24

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            grass(.light).mask(alignment: .leading) { mownMask }
            if let front {
                grass(.tall).mask(alignment: .leading) { tallMask(front) }
            }
        }
        .frame(width: width, height: field.height, alignment: .bottomLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func grass(_ kind: GrassKind) -> some View {
        GrassImage(shape: .meadow(kind), width: width, height: field.ground + GrassSpec.meadowSky, blade: field.blade)
    }

    @ViewBuilder private var mownMask: some View {
        if let front {
            HStack(spacing: 0) {
                Color.black.frame(width: max(front, 0))
                if front > 0 {
                    LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: Self.softness / 2)
                }
                Color.clear
            }
        } else {
            Color.black
        }
    }

    private func tallMask(_ front: CGFloat) -> some View {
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
