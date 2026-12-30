import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: speichert den Befund (je Stelle) und zeigt, was hilft.
struct CheckResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0

    let image: UIImage
    let analysis: LawnAnalysis
    let mode: CheckMode
    /// Vorgewählte Stelle (Nachkontrolle), leer = ganzer Rasen.
    let initialSpot: String
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; optional danach einen Bereich zeigen ("calendar", "weeds").
    let onDone: (String?) -> Void

    @State private var path: [Route] = []
    @State private var saved: LawnCheck?
    @State private var didStart = false
    /// Das Sichern hat nicht geklappt; es steht im Ergebnis, mit dem Weg, es noch einmal zu versuchen.
    @State private var isUnsaved = false
    @State private var spot = ""
    @State private var answer: SpotAnswer?
    @State private var askNewSpot = false
    @State private var newSpot = ""

    private var isWeed: Bool { mode == .weed || analysis.isWeedPhoto }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if analysis.isUsable { usable } else { rejected }
            }
            .rasenPage()
            .toolbar(.hidden, for: .navigationBar)
            .rasenRoutes(onScan: { _, _ in })
        }
        // Von hier aus öffnen sich Schritt-Seiten mit Haken: Auch dort lässt sich etwas zurückholen.
        .offersUndo()
        .tellsWhenNotSaved(isCover: true)
        .onAppear {
            guard !didStart else { return }
            didStart = true
            spot = initialSpot
            save()
        }
    }

    // MARK: Brauchbares Foto

    private var photoDate: Date { saved?.date ?? Heute.now }
    private var book: LawnBook { LawnBook(checks: checks, marks: marks, entries: entries, stand: stand) }

    private var usable: some View {
        let help = HelpNow.make(analysis, spot: spot, answer: answer, book: book)
        return ZStack(alignment: .top) {
            page(help)
            HStack {
                RoundButton(symbol: "xmark", label: T("common.close"), onPhoto: true) { onDone(nil) }
                Spacer()
                ShareLink(item: FindingText.make(analysis, date: photoDate, spot: spot, context: book.context(analysis, date: photoDate))) {
                    RoundIcon(symbol: "square.and.arrow.up", onPhoto: true)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("share.finding.button"))
            }
            .padding(.horizontal, Rasen.margin)
            .padding(.top, 4)
        }
        .alert(T("spot.new.title"), isPresented: $askNewSpot) {
            TextField(T("spot.new.placeholder"), text: $newSpot)
            Button(T("common.save")) {
                let name = newSpot.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { setSpot(name) }
                newSpot = ""
            }
            Button(T("common.cancel"), role: .cancel) { newSpot = "" }
        }
    }

    @ViewBuilder private func page(_ help: HelpNow?) -> some View {
        if typeSize.isAccessibilitySize {
            scroll(help)
        } else {
            scroll(help).bottomBar { mainButton(help) }
        }
    }

    private func scroll(_ help: HelpNow?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo
                VStack(alignment: .leading, spacing: 0) {
                    if isDemo && !DemoPhoto.isSeeded { DemoPill().padding(.bottom, 10) }
                    if isUnsaved { unsavedNote.padding(.bottom, 18) }
                    FindingBody(analysis: analysis, isWeed: isWeed, help: help, checkID: saved?.id,
                                notice: HelpNow.notice(analysis, answer: answer, book: book), estimates: HelpNow.estimates(analysis, answer: answer, book: book),
                                context: book.context(analysis, date: photoDate), answer: answer, onAnswer: setAnswer, again: again,
                                action: typeSize.isAccessibilitySize ? AnyView(mainButton(help)) : nil)
                    more.padding(.top, 24)
                }
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 18)
                .padding(.bottom, 24)
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private var unsavedNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("save.failed.title")).font(.body.weight(.semibold)).foregroundStyle(Rasen.warn)
            Text(T("save.failed.text")).font(.body).foregroundStyle(Rasen.ink).fixedSize(horizontal: false, vertical: true)
            Button(action: save) { Text(CoreText.current("common.retry")) }
                .buttonStyle(PillStyle(kind: .soft, height: 48))
        }
        .accessibilityElement(children: .contain)
    }

    /// Fundstellen im Bild. Der eingebaute Beispiel-Befund gehört nicht zum Foto des Nutzers und zeigt dort keine.
    private var photoMarks: [PhotoMark] { isDemo && !DemoPhoto.isSeeded ? [] : analysis.marks ?? [] }

    private var photoHeight: CGFloat {
        if typeSize.isAccessibilitySize { return photoMarks.isEmpty ? 200 : 300 }
        return photoMarks.isEmpty ? 278 : 330
    }

    /// Das eigene Foto bis unter die Statusleiste, oben in den Seitengrund auslaufend, damit die Uhr lesbar bleibt.
    private var photo: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: photoHeight)
            .overlay { MarkedPhoto(image: image, marks: photoMarks, clearTop: 112, showsExample: isDemo) }
            .overlay(alignment: .top) {
                LinearGradient(colors: [Rasen.bg.opacity(0.75), Rasen.bg.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 76)
            }
            .overlay(alignment: .bottomLeading) { if isDemo { ExampleTag().padding(.leading, 12) } }
            .clipped()
            .accessibilityHidden(photoMarks.isEmpty)
    }

    @ViewBuilder private func mainButton(_ help: HelpNow?) -> some View {
        Group {
            if isWeed {
                Button { onDone("weeds") } label: { Text(T("result.toWeeds")) }
            } else if let help {
                Button { path.append(help.route) } label: { Text(T("finding.how")) }
            } else {
                Button { onDone("calendar") } label: { Text(T("result.toCalendar")) }
            }
        }
        .buttonStyle(PillStyle())
        .accessibilityIdentifier("result.main")
    }

    /// Stelle wählen, neues Foto und die Wege in die App.
    private var more: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isWeed {
                Hairline()
                spotMenu
            }
            Hairline()
            Button(action: onRetake) { LinkRow(title: T("result.again")) }.buttonStyle(.plain)
            if !isWeed, HelpNow.make(analysis, spot: spot, answer: answer, book: book) != nil {
                Hairline()
                Button { onDone("calendar") } label: { LinkRow(title: T("result.toCalendar")) }.buttonStyle(.plain)
            }
            if !isWeed, !analysis.weeds.isEmpty {
                Hairline()
                Button { onDone("weeds") } label: { LinkRow(title: T("result.toWeeds")) }.buttonStyle(.plain)
            }
            Hairline()
            Text(T("result.estimate")).font(.footnote).foregroundStyle(Rasen.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    /// Ganzer Rasen, eine gespeicherte Stelle oder eine neue.
    private var spotMenu: some View {
        Menu {
            Button(T("spot.whole")) { setSpot("") }
            ForEach(Spots.names(checks), id: \.self) { name in
                Button(name) { setSpot(name) }
            }
            Divider()
            Button { askNewSpot = true } label: { Label(T("spot.new"), systemImage: "plus") }
        } label: {
            LinkRow(title: T("spot.label"), value: spot.isEmpty ? T("spot.whole") : spot)
        }
        .buttonStyle(.plain)
    }

    // MARK: Unbrauchbares Foto

    private var rejected: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                RoundButton(symbol: "xmark", label: T("common.close")) { onDone(nil) }
                TitleText(T("result.none.title")).padding(.top, 24)
                Text(rejectText).font(.body).foregroundStyle(Rasen.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                Text(T("result.none.free")).font(.body).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                Button(action: onRetake) { Label(T("result.retake"), systemImage: "camera") }
                    .buttonStyle(PillStyle())
                    .padding(.top, 28)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 4)
        }
    }

    private var rejectText: String {
        let key = "reject.\(analysis.rejectReason)"
        let text = T(key)
        if analysis.rejectReason != "none", text != key { return text }
        return T("result.none.body")
    }

    // MARK: Speichern

    private func setSpot(_ name: String) {
        saved?.spot = name
        guard context.keep() else { return }
        spot = name
        Achievements.evaluate(context: context, badges: badges)
    }

    private func setAnswer(_ new: SpotAnswer?) {
        saved?.answerRaw = new?.rawValue ?? ""
        if context.keep() { answer = new }
    }

    /// Schon eine Düngung kurz vorher bekannt: zählt diese extra?
    private var again: FedAgain? {
        guard answer == .fed, let saved, let since = book.feedingBefore(saved.date) else { return nil }
        return FedAgain(since: since, isOn: Binding(get: { saved.fedAgain }, set: { new in
            saved.fedAgain = new
            context.keep()
        }))
    }

    private func save() {
        guard saved == nil, analysis.isUsable else { return }
        // Beim zweiten Versuch gelten die Stelle und die Antwort, die inzwischen gewählt sind.
        let check = LawnCheck(analysis: analysis, mode: mode, spot: spot, photo: ImagePrep.thumbnailJPEG(image))
        check.date = Heute.now
        check.answerRaw = answer?.rawValue ?? ""
        context.insert(check)
        guard context.keep(tells: false) else {
            isUnsaved = true
            return
        }
        isUnsaved = false
        saved = check
        Achievements.evaluate(context: context, badges: badges)
        if analysis.traits.allGood { core.notePositiveMoment() }
        Haptics.success()
    }
}

/// Der Rat zum Befund, fertig gerechnet: Zeilen, Mengen, Zeitfenster.
struct HelpNow {
    struct Line {
        let text: String
        let amount: String
        /// Was vorher stimmen muss; steht direkt unter dem Namen des Schritts.
        var condition: String?
    }

    let step: MainStep
    let lines: [Line]
    let note: String?
    /// Handschuhe, Kinder, Tiere und der angenommene Gehalt: direkt am Schritt.
    let safety: [String]
    /// Monat und Jahr des Schritts.
    let month: Int
    let year: Int

    var route: Route { .step(step.task.id, month: month, year: year) }
    var title: String { step.monthsAway == 0 ? T("finding.now") : T("finding.later", MonthName.long(month)) }

    static func make(_ analysis: LawnAnalysis, spot: String, answer: SpotAnswer?, book: LawnBook, isFresh: Bool = true) -> HelpNow? {
        let profile = book.profile
        guard let step = MainStep.make(analysis: analysis, profile: profile, month: book.month, southern: book.southern, answer: answer,
                                       recentlyFed: book.recentFeed != nil, isFresh: isFresh) else { return nil }
        // Kein Dünger auf trockenen oder frisch gedüngten Rasen, und nie mehr als die Jahresgrenze.
        if book.block(step.task) != nil { return nil }
        let advice = Advice.make(analysis, step: step, profile: profile)
        let isWhole = UserDefaults.standard.bool(forKey: StepPlan.wholeKey)
        let plan = StepPlan.allowsSpot(step.task) && !isWhole
            ? StepPlan.seeding(step.task, lawnArea: profile.area, parts: [LawnBook.seedPart(spot, share: analysis.shareAffected, lawn: profile.area)])
            : book.plan(step.task, wholeLawn: isWhole)
        // Erst der Gehalt der Packung, dann die Menge; die Frage steht auf der Schritt-Seite.
        let asks = book.asksPack(step.task) != nil
        let lines = advice.lines.map { line -> Line in
            switch line {
            case .prepare(let key): return Line(text: T(key), amount: "")
            case .step(let shade):
                return Line(text: T(shade ? "advice.overseed.shade" : step.task.titleKey), amount: asks ? "" : plan?.text ?? "",
                            condition: shade ? T("advice.sun.if") : (step.task.material == .water ? T("water.ban") : nil))
            }
        }
        let target = book.month + step.monthsAway
        // Die Sonnenstunden stehen schon als Bedingung beim Nachsäen.
        let note = advice.note == "advice.sun" ? nil : advice.note.map { T($0) }
        return HelpNow(step: step, lines: lines, note: note, safety: book.resultNotes(analysis, task: step.task, showsAmount: !asks),
                       month: (target - 1) % 12 + 1, year: target > 12 ? book.year + 1 : book.year)
    }

    /// Statt eines Schritts: warum jetzt nicht gedüngt wird.
    static func notice(_ analysis: LawnAnalysis, answer: SpotAnswer?, book: LawnBook) -> String? {
        let diagnosis = Diagnosis.make(analysis, answer: answer, recentlyFed: book.recentFeed != nil)
        if diagnosis.kinds.contains("fed") { return book.recentFeed?.text ?? T("feed.block.said") }
        return block(analysis, answer: answer, book: book)?.text
    }

    /// Düngungen ohne Menge, wenn allein ihre Schätzung den Schritt aufhält; dann steht unter dem Hinweis der Knopf zum Nachtragen.
    static func estimates(_ analysis: LawnAnalysis, answer: SpotAnswer?, book: LawnBook) -> [FeedEstimate] {
        guard case .estimated? = block(analysis, answer: answer, book: book) else { return [] }
        return book.estimates
    }

    private static func block(_ analysis: LawnAnalysis, answer: SpotAnswer?, book: LawnBook) -> FeedBlock? {
        let diagnosis = Diagnosis.make(analysis, answer: answer, recentlyFed: book.recentFeed != nil)
        guard !diagnosis.asks, !diagnosis.kinds.contains("fed"),
              let step = MainStep.make(analysis: analysis, profile: book.profile, month: book.month, southern: book.southern,
                                       answer: answer, recentlyFed: book.recentFeed != nil) else { return nil }
        return book.block(step.task)
    }
}

/// Nachfrage nach „in den letzten sechs Wochen gedüngt“: Ohne Bestätigung zählen beide Meldungen als eine Düngung.
struct FedAgain {
    let since: Date
    let isOn: Binding<Bool>
}

/// Die eine kurze Frage zu gelben oder braunen Stellen; nach der Antwort eine Zeile zum Ändern.
struct SpotQuestion: View {
    let answer: SpotAnswer?
    let onAnswer: (SpotAnswer?) -> Void
    var again: FedAgain?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let answer {
                Hairline()
                Button { onAnswer(nil) } label: { LinkRow(title: T("ask.answer"), value: T("ask.\(answer.rawValue)")) }.buttonStyle(.plain)
                Hairline()
                if let again {
                    Toggle(isOn: again.isOn) {
                        Text(T("ask.fedAgain", again.since.shortDay)).font(.body).foregroundStyle(Rasen.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .tint(Rasen.halm)
                    .padding(.vertical, 10)
                    .accessibilityIdentifier("ask.fedAgain")
                    Hairline()
                }
            } else {
                SectionTitle(T("ask.title"))
                Text(T("ask.why")).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
                ForEach(SpotAnswer.allCases) { item in
                    Hairline()
                    Button {
                        Haptics.tick()
                        onAnswer(item)
                    } label: { LinkRow(title: T("ask.\(item.rawValue)")) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("ask.\(item.rawValue)")
                }
                Hairline()
            }
        }
    }
}

/// Befund, wahrscheinlichste Ursache und was hilft. Für das neue Ergebnis und für gespeicherte Befunde.
struct FindingBody: View {
    let analysis: LawnAnalysis
    let isWeed: Bool
    let help: HelpNow?
    /// Gespeicherter Befund; öffnet die Seite mit allen Einzelheiten.
    let checkID: UUID?
    /// Warum gerade nicht gedüngt wird.
    var notice: String?
    /// Düngungen, deren Menge fehlt und den Hinweis auslöst.
    var estimates: [FeedEstimate] = []
    /// Jahreszeit und Tagebuch zu diesem Befund.
    var context: [String] = []
    var answer: SpotAnswer?
    var onAnswer: (SpotAnswer?) -> Void = { _ in }
    var again: FedAgain?
    /// Größte Schrift: der Hauptknopf gleich unter der Überschrift.
    var action: AnyView?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleText(analysis.headline)
            if let action { action.padding(.top, 16) }
            if analysis.photoQuality != "good" {
                Text(T("result.limitedPhoto")).font(.subheadline).foregroundStyle(Rasen.mute).padding(.top, 6)
            }
            if isWeed {
                weeds
            } else {
                cause
                ForEach(context, id: \.self) { line in mute(line).padding(.top, 8) }
                detailsRow
                if analysis.showsFungus { PlantNotes(warning: .fungus).padding(.top, 14) }
                // Mit Rat steht der Hinweis direkt am Schritt, sonst hier.
                if help == nil || !showsHelp { StepNoteList(notes: found).padding(.top, 14) }
                if Diagnosis.canAsk(analysis) { SpotQuestion(answer: answer, onAnswer: onAnswer, again: again).padding(.top, answer == nil ? 24 : 14) }
                if showsHelp { helpSection }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var showsHelp: Bool { answer != nil || !Diagnosis.canAsk(analysis) || notice != nil }

    /// Heikle Pflanzen auf diesem Foto, auch ohne Rat zum Ausstechen.
    private var found: [String] {
        [StepNotes.plants(analysis.weeds, digs: false), analysis.mayBePoisonous == true ? T("safety.possible") : nil].compactMap { $0 }
    }

    private var weeds: some View {
        VStack(alignment: .leading, spacing: 28) {
            ForEach(analysis.weeds) { weed in WeedInfo(weed: weed, showsName: true) }
            if analysis.weeds.isEmpty { PlantNotes(warning: analysis.showsFungus ? .fungus : (analysis.mayBePoisonous == true ? .possible : .unknown)) }
        }
        .padding(.top, 14)
    }

    @ViewBuilder private var cause: some View {
        if let cause = Advice.topCause(analysis) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T(cause.level == .likely ? "finding.likely" : "finding.possible", cause.name)).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                if !cause.seen.isEmpty { Text(cause.seen).font(.body).foregroundStyle(Rasen.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)
        }
    }

    /// Mögliche Ursachen außer der ersten, jede einmal gezählt.
    private var moreCauses: Int {
        max(Set(analysis.problems.flatMap(\.causes).map { $0.name.lowercased() }).count - 1, 0)
    }

    private var detailsTitle: String {
        switch moreCauses {
        case 0: return T("finding.details")
        case 1: return T("finding.more.one")
        case 2: return T("finding.more.two")
        default: return T("finding.more", moreCauses)
        }
    }

    @ViewBuilder private var detailsRow: some View {
        if let checkID {
            VStack(spacing: 0) {
                Hairline()
                NavigationLink(value: Route.details(checkID)) { LinkRow(title: detailsTitle) }.buttonStyle(.plain)
                Hairline()
            }
            .padding(.top, 14)
        }
    }

    @ViewBuilder private var helpSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let help {
                SectionTitle(help.title)
                ForEach(Array(help.lines.enumerated()), id: \.offset) { index, line in
                    if index > 0 { Hairline() }
                    NumberedRow(number: index + 1, text: line.text, value: line.amount)
                    if let condition = line.condition { mute(condition).padding(.leading, 26).padding(.top, -10).padding(.bottom, 8) }
                }
                StepNoteList(notes: help.safety).padding(.top, 4)
                if let note = help.note { mute(note).padding(.top, 8) }
            } else if let notice {
                SectionTitle(T("finding.now"))
                Text(notice).font(.body).foregroundStyle(Rasen.ink).fixedSize(horizontal: false, vertical: true)
                FeedEstimateButton(estimates: estimates).padding(.top, 8)
                if let cause = Advice.topCause(analysis), !cause.check.isEmpty { mute(cause.check).padding(.top, 6) }
            } else if analysis.traits.allGood {
                SectionTitle(T("finding.now"))
                mute(T("step.rest"))
            } else if let cause = Advice.topCause(analysis), !cause.check.isEmpty {
                SectionTitle(T("finding.check"))
                mute(cause.check)
            }
        }
        .padding(.top, 24)
    }

    private func mute(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(Rasen.mute).fixedSize(horizontal: false, vertical: true)
    }
}

/// Alles zu einem Befund: jede mögliche Ursache mit Probe, die vier Merkmale, Vergleich, Unkraut, Grenzen des Fotos.
struct FindingDetailsView: View {
    let check: LawnCheck
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]

    /// Früherer Befund derselben Stelle.
    private var previous: LawnAnalysis? {
        checks.first { $0.countsForTraits && $0.date < check.date && $0.spot.lowercased() == check.spot.lowercased() }?.analysis
    }

    var body: some View {
        ScrollView {
            if let analysis = check.analysis {
                VStack(alignment: .leading, spacing: 32) {
                    ForEach(analysis.problems) { problem in ProblemSection(problem: problem) }
                    if check.countsForTraits { traits(analysis) }
                    if check.countsForTraits, let previous { comparison(analysis.traits, previous.traits) }
                    if !analysis.weeds.isEmpty {
                        ForEach(analysis.weeds) { weed in WeedInfo(weed: weed) }
                    }
                    limits(analysis)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Rasen.margin)
                .padding(.vertical, 16)
            }
        }
        .rasenSubpage(T("finding.details"))
    }

    private func traits(_ analysis: LawnAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            SectionTitle(T("home.state"))
            if analysis.shareAffected != "none" {
                Text(T("share.\(analysis.shareAffected)")).font(.subheadline).foregroundStyle(Rasen.mute)
            }
            TraitRows(traits: analysis.traits)
        }
    }

    /// Besser, gleich oder schlechter je Merkmal.
    private func comparison(_ now: LawnTraits, _ before: LawnTraits) -> some View {
        let old = before.all.map(\.trait.level)
        return VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("result.compare"))
            ForEach(Array(now.all.enumerated()), id: \.offset) { index, item in
                if item.trait.level != .notVisible, old[index] != .notVisible {
                    let delta = item.trait.level.rank - old[index].rank
                    HStack {
                        Text(T("trait.\(item.key)")).foregroundStyle(Rasen.ink)
                        Spacer(minLength: 0)
                        Text(T(delta > 0 ? "compare.better" : (delta < 0 ? "compare.worse" : "compare.same")))
                            .fontWeight(delta == 0 ? .regular : .semibold)
                            .foregroundStyle(delta == 0 ? Rasen.mute : Rasen.ink)
                    }
                    .font(.body)
                    .frame(minHeight: 44)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    @ViewBuilder private func limits(_ analysis: LawnAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !analysis.notFromPhoto.isEmpty {
                SectionTitle(T("result.notFromPhoto"))
                ForEach(analysis.notFromPhoto, id: \.self) { line in Text(line).font(.body).foregroundStyle(Rasen.ink) }
            }
            if !analysis.note.isEmpty { Text(analysis.note).font(.subheadline).foregroundStyle(Rasen.mute) }
            Text(T("result.estimate")).font(.footnote).foregroundStyle(Rasen.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein Problem mit seinen möglichen Ursachen; je Ursache was im Bild dafür spricht und wie man es prüft.
private struct ProblemSection: View {
    let problem: LawnProblem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(problem.title.capitalizedFirst)
            Text(T("severity.line", T("severity.\(problem.level.rawValue)"))).font(.subheadline).foregroundStyle(Rasen.mute)
            ForEach(Array(problem.causes.enumerated()), id: \.offset) { index, cause in
                if index > 0 { Hairline() }
                VStack(alignment: .leading, spacing: 4) {
                    Text(cause.name.capitalizedFirst).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                    Text(T("likelihood.\(cause.level.rawValue)").capitalizedFirst).font(.subheadline).foregroundStyle(Rasen.mute)
                    if !cause.seen.isEmpty { Text(cause.seen).font(.body).foregroundStyle(Rasen.mute) }
                    if !cause.check.isEmpty {
                        (Text(T("share.finding.check") + " ").fontWeight(.semibold) + Text(cause.check)).font(.body).foregroundStyle(Rasen.ink)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
            }
        }
    }
}

/// Gespeicherten Befund ansehen.
struct CheckDetailView: View {
    let check: LawnCheck
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    /// Nach dem Löschen läuft noch die Zurück-Bewegung: Einen gelöschten Befund darf niemand mehr lesen.
    @State private var isGone = false
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0

    var body: some View {
        ScrollView {
            if !isGone, let analysis = check.analysis {
                VStack(alignment: .leading, spacing: 18) {
                    WidePhoto(data: check.photo, height: (analysis.marks ?? []).isEmpty ? 220 : 260, marks: analysis.marks ?? [])
                    content(analysis)
                    Text(T("result.estimate")).font(.footnote).foregroundStyle(Rasen.mute)
                }
                .padding(.horizontal, Rasen.margin)
                .padding(.vertical, 12)
            }
        }
        .rasenSubpage(isGone ? "" : check.date.shortDay)
        .toolbar {
            // Löschen geht auch ohne langes Drücken in der Liste.
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive, action: delete) { Image(systemName: "trash") }
                    .accessibilityLabel(T("common.delete"))
                    .accessibilityIdentifier("check.delete")
            }
            if !isGone, let analysis = check.analysis {
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: FindingText.make(analysis, date: check.date, spot: check.spot, context: book.context(analysis, date: check.date))) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel(T("share.finding.button"))
                }
            }
        }
    }

    private var book: LawnBook { LawnBook(checks: checks, marks: marks, entries: entries, stand: stand) }

    /// Ohne Nachfrage: „Rückgängig machen“ holt den Befund mit Foto zurück.
    private func delete() {
        guard !isGone else { return }
        isGone = true
        dismiss()
        let doomed = check
        let modelContext = context
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            LawnActions.delete(doomed, context: modelContext)
        }
    }

    private func again(_ book: LawnBook) -> FedAgain? {
        guard check.answer == .fed, let since = book.feedingBefore(check.date) else { return nil }
        return FedAgain(since: since, isOn: Binding(get: { check.fedAgain }, set: { new in
            check.fedAgain = new
            context.keep()
        }))
    }

    @ViewBuilder private func content(_ analysis: LawnAnalysis) -> some View {
        let book = self.book
        let help = HelpNow.make(analysis, spot: check.spot, answer: check.answer, book: book, isFresh: book.isFresh(check))
        FindingBody(analysis: analysis, isWeed: !check.countsForTraits, help: help, checkID: check.id,
                    notice: HelpNow.notice(analysis, answer: check.answer, book: book),
                    estimates: HelpNow.estimates(analysis, answer: check.answer, book: book),
                    context: book.context(analysis, date: check.date), answer: check.answer, onAnswer: { new in
                        check.answerRaw = new?.rawValue ?? ""
                        context.keep()
                    }, again: again(book))
        if check.countsForTraits, let help {
            NavigationLink(value: help.route) { Text(T("finding.how")) }.buttonStyle(PillStyle(kind: .soft))
        }
    }
}
