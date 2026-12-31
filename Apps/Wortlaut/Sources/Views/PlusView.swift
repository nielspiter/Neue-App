import SwiftUI
import StoreKit
import PhotoCore

/// Öffnet die Bezahlseite von überall in der App.
private struct OpenPlusKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var openPlus: () -> Void {
        get { self[OpenPlusKey.self] }
        set { self[OpenPlusKey.self] = newValue }
    }
}

/// Ein Tarif auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PlusPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet, nur zum Vergleichen.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { isYearly ? T("plus.yearly") : T("plus.monthly") }
    /// „29,99 € pro Jahr“.
    var priceLine: String { isYearly ? T("plus.perYear", price) : T("plus.perMonth", price) }

    /// An diesem Tag der Gratis-Zeit kommt die Erinnerung, zwei Tage vor dem Ende. Kündigen kann man nur bis einen Tag vorher.
    static func reminderDay(trialDays: Int) -> Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    /// „22. Dez.“ für den Zeitstrahl.
    static func shortDay(after days: Int, from today: Date = AppClock.now) -> String {
        shortDay(chargeDay(after: days, from: today))
    }

    static func shortDay(_ date: Date) -> String {
        date.text(Date.FormatStyle().day().month(.abbreviated))
    }

    /// Zeitpunkt der Mitteilung. Dieselbe Rechnung wie in der Zeile am Knopf und bei der Abbuchung (`chargeDay`).
    static func reminderDate(trialDays: Int, from now: Date = .now) -> Date? {
        reminderDay(trialDays: trialDays).map { chargeDay(after: $0, from: now) }
    }

    /// Der Satz zur Erinnerung mit ihrem Datum („Tag 5“ ließ offen, ob heute mitzählt); `nil`, wenn keine zugesagt
    /// werden kann.
    static func reminderText(trialDays: Int, promise: Reminders.Promise, today: Date = AppClock.now) -> String? {
        guard let date = reminderDate(trialDays: trialDays, from: today) else { return nil }
        let day = longDay(date)
        switch promise {
        case .sure: return T("plus.reminder", day)
        case .ifAllowed: return T("plus.reminder.ask", day)
        case .none: return nil
        }
    }

    /// Was nach „Käufe wiederherstellen“ zu sagen ist. Wer selbst abbricht, bekommt keine Meldung; ohne Verbindung steht
    /// nie „kein Abo gefunden“, denn das wüsste niemand.
    static func restoreMessage(_ outcome: Purchases.RestoreOutcome) -> String? {
        switch outcome {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return T("me.restore.unreachable")
        case .cancelled: return nil
        }
    }

    static func chargeDay(after days: Int, from today: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: days, to: today) ?? today
    }

    /// Ohne Gratis-Tage bucht Apple heute ab und dann wieder an diesem Tag.
    static func renewalDay(isYearly: Bool, from today: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: isYearly ? .year : .month, value: 1, to: today) ?? today
    }

    /// Dieser Tag für den Zeitstrahl. Beim Jahrestarif mit Jahr: „17. Dez.“ sähe sonst aus wie heute.
    static func nextDay(isYearly: Bool, from today: Date = AppClock.now) -> String {
        let day = renewalDay(isYearly: isYearly, from: today)
        guard isYearly else { return shortDay(day) }
        return day.text(Date.FormatStyle().day().month(.abbreviated).year())
    }

    /// „24. Dezember“, nie umbrochen.
    private static func longDay(_ date: Date) -> String {
        date.text(Date.FormatStyle().day().month(.wide)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Wann wie viel abgebucht wird, in einem Satz. So liest VoiceOver die Zeile am Kaufknopf vor. Ganz in der Sprache der App.
    static func due(isYearly: Bool, price: String, trialDays: Int, today: Date = AppClock.now) -> String {
        guard trialDays > 0 else { return T(isYearly ? "plus.due.yearly" : "plus.due.monthly", price) }
        let amount = T(isYearly ? "plus.perYear" : "plus.perMonth", price)
        return T("plus.due.trial", longDay(chargeDay(after: trialDays, from: today)), amount)
    }

    /// Dasselbe kurz, für den festen Fuß bei großer Schrift: „ab 24. Dezember“ und darunter „29,99 € pro Jahr“.
    static func dueShort(isYearly: Bool, price: String, trialDays: Int, today: Date = AppClock.now) -> String {
        guard trialDays > 0 else { return due(isYearly: isYearly, price: price, trialDays: 0, today: today) }
        let amount = T(isYearly ? "plus.perYear" : "plus.perMonth", price)
        return T("plus.due.trial.short", longDay(chargeDay(after: trialDays, from: today)), amount)
    }

    /// Fest am Knopf bei großer Schrift, wo die Bedingungen mitrollen: „ab 24. Dezember“ und darunter „29,99 € pro Jahr, verlängert sich“.
    static func dueFixed(isYearly: Bool, price: String, trialDays: Int, today: Date = AppClock.now) -> String {
        let cost: String = trialDays > 0 ? dueShort(isYearly: isYearly, price: price, trialDays: trialDays, today: today)
            : T(isYearly ? "plus.perYear" : "plus.perMonth", price)
        return T("paywall.renewsLine", cost)
    }

    /// Die Zeile unter „7 Tage gratis testen“: „Danach 29,99 € pro Jahr“. Der Tag steht im Zeitstrahl darüber, der immer mit im Bild ist.
    /// Ohne Gratis-Tage die ganze Pflichtzeile.
    static func dueBelowLine(isYearly: Bool, price: String, trialDays: Int) -> String {
        guard trialDays > 0 else { return due(isYearly: isYearly, price: price, trialDays: 0) }
        return T("plus.due.then", T(isYearly ? "plus.perYear" : "plus.perMonth", price))
    }

    /// Neue Gestaltung: Betrag, Zeitraum und „verlängert sich“ in einer Zeile, „Danach 29,99 € pro Jahr, verlängert sich“.
    static func dueRenews(isYearly: Bool, price: String, trialDays: Int) -> String {
        let amount: String = T(isYearly ? "plus.perYear" : "plus.perMonth", price)
        return T("paywall.renewsLine", trialDays > 0 ? T("plus.due.then", amount) : amount)
    }

    /// Dazu das Kleingedruckte: nur noch die Kündigung, die Verlängerung steht schon darüber.
    static func cancel(trialDays: Int) -> String { T(trialDays > 0 ? "plus.cancel.trial" : "plus.cancel") }

    /// Verlängerung und Kündigung, das Kleingedruckte darunter.
    static func renewal(isYearly: Bool, trialDays: Int) -> String {
        guard trialDays > 0 else { return T(isYearly ? "plus.renews.yearly" : "plus.renews.monthly") }
        return T(isYearly ? "plus.renews.yearly.trial" : "plus.renews.monthly.trial")
    }
}

/// Bezahlseite von Fonotinta. Eigene Seite statt der des Kerns: Deren Texte und Datumsangaben folgen immer dem iPhone,
/// hier gilt die in der App gewählte Sprache. Käufe laufen weiter über `core.purchases`.
///
/// Zwei Fassungen: Kann dieses iPhone zusammenfassen, zeigt die Seite ein Stück einer Zusammenfassung, der Faden führt zur ersten
/// Aufgabe; die Voraussetzung steht gleich darunter. Kann es das nicht, wirbt die Seite nicht damit und sagt es vor dem Kauf.
///
/// Es gelten dieselben Regeln wie im Kern: Groß steht nur der Betrag, den Apple abbucht. Das Jahr ist vorausgewählt.
/// Der Tag der Abbuchung steht einmal, im Zeitstrahl; der Betrag in der Karte und deutlich unter dem Knopf, darunter Verlängerung und
/// Kündigung. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct PlusView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// `-shotPlan monthly` nur für Bildschirmfotos.
    @State private var selectedID: String? = UserDefaults.standard.string(forKey: "shotPlan")
    @State private var isBuying = false
    @State private var message: String?
    @State private var reminder: Reminders.Promise = .none
    /// Das Beispielgespräch, als Beispiel beschriftet.
    @State private var sample = DemoData.appointment()
    /// Neue Gestaltung ohne Zusammenfassung: vier Gespräche als Beispiel.
    @State private var week = DemoData.week()
    /// Erst beim Blättern trennt eine Linie den festen Kopf vom Inhalt.
    @State private var isScrolled = false

    private typealias P = AppRecipe.Palette
    private var purchases: Purchases { core.purchases }
    /// Neue Gestaltung, größte Schrift auf kurzen iPhones: Titel und Karten etwas kleiner, damit beide Preise über den Knopf passen.
    private var isCramped: Bool { isBold && Self.isShortScreen && typeSize.isAccessibilitySize }
    private var cardLimit: DynamicTypeSize { isCramped ? .accessibility1 : .accessibility2 }
    /// Luft über dem Titel.
    private var titleTop: CGFloat {
        guard isBold else { return 4 }
        return Self.isShortScreen ? 8 : 14
    }
    /// Bei großer Schrift bleibt unten nur der Knopf mit Betrag und Tag fest, der Rest scrollt mit.
    private var scrollsAll: Bool { typeSize >= .xxLarge }
    private static let space = "plus"
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    private static var isShortScreen: Bool { UIScreen.main.bounds.height < 700 }

    var body: some View {
        VStack(spacing: 0) {
            if scrollsAll {
                closeButton
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, AppRecipe.margin)
                    .padding(.top, 2).padding(.bottom, 6)
                    .overlay(alignment: .bottom) { edge.opacity(isScrolled ? 1 : 0) }
                ScrollView { largePage }
                    .coordinateSpace(name: Self.space)
                    .scrollBounceBehavior(.basedOnSize)
                    .defaultScrollAnchor(shotAnchor)
            } else {
                HStack(alignment: .top, spacing: 12) {
                    PageTitle(text: titleText, size: isBold && Self.isShortScreen ? 28 : 34).frame(maxWidth: .infinity, alignment: .leading)
                    closeButton
                }
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, titleTop)
                Group {
                    if !isBold { classicPages } else if canSummarize { boldTaskPages } else { boldWeekPages }
                }
                // Neue Gestaltung: Was übrig ist, verteilt sich auf oben und unten, nie zwischen Bild und Häkchen.
                .frame(maxHeight: .infinity, alignment: isBold ? .center : .top)
            }
            buyBar
        }
        .background(P.paper.ignoresSafeArea())
        .task { await purchases.loadProducts() }
        .task { if showsSamples { reminder = .sure } else { reminder = await Self.reminderPromise() } }
        .onChange(of: purchases.hasPlus) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.ok")) {}
        }
    }

    /// Passt nicht alles, lässt sich der obere Teil blättern.
    private var classicPages: some View {
        ViewThatFits(in: .vertical) {
            page(showsSample: true)
            page(showsSample: true, isTight: true)
            page(showsSample: true, isTight: true, isSmall: true)
            page(showsSample: true, isTight: true, isSmall: true, gap: 4)
            // Auf kleinen Geräten zuerst ohne Beispiel: Was enthalten ist und was nicht, muss ohne Blättern zu sehen sein.
            page(showsSample: false)
            ScrollView { page(showsSample: true) }
        }
    }

    // MARK: Neue Gestaltung (nur in Testversionen)

    /// Maße einer Stufe: Von oben nach unten wird das Bild kleiner, bis alles ohne Blättern passt.
    private struct TaskStep {
        /// Schriftgröße des gesprochenen Satzes.
        let quote: CGFloat
        /// Schriftgröße der Aufgabe: deutlich unter dem Titel (34) und unter den Preisen (28).
        let task: CGFloat
        let air: CGFloat
        var gap: CGFloat = 8
        var pad: CGFloat = 14
        var tail: CGFloat = 16
        /// Die Voraussetzung steht immer bei der Aufgabe und, wo Platz ist, auch beim Häkchen.
        var repeatsNeed = false
        /// Die Aufgabe zeigt die Zusammenfassung schon: Auf kleinen Bildschirmen entfällt deren Häkchen.
        var repeatsSummary = true
        var isOneLine = false
        var showsSpeaker = true
        var showsQuote = true
    }

    /// Aus dem gesprochenen Satz wird die Aufgabe: die Sprechblase, ihre Spitze am Kästchen. Gleich darunter die Häkchen.
    private var boldTaskPages: some View {
        ViewThatFits(in: .vertical) {
            boldTaskPage(TaskStep(quote: 19, task: 24, air: 22, gap: 12, tail: 18, repeatsNeed: true))
            boldTaskPage(TaskStep(quote: 19, task: 24, air: 16, gap: 10, repeatsNeed: true))
            boldTaskPage(TaskStep(quote: 19, task: 24, air: 12, pad: 12, repeatsNeed: true))
            boldTaskPage(TaskStep(quote: 18, task: 22, air: 10, pad: 12, tail: 14))
            boldTaskPage(TaskStep(quote: 17, task: 22, air: 6, gap: 6, pad: 10, tail: 14))
            boldTaskPage(TaskStep(quote: 17, task: 22, air: 7, gap: 8, pad: 10, tail: 14, repeatsSummary: false))
            boldTaskPage(TaskStep(quote: 17, task: 20, air: 6, gap: 6, pad: 9, tail: 12, repeatsSummary: false))
            boldTaskPage(TaskStep(quote: 16, task: 19, air: 4, gap: 4, pad: 8, tail: 12, repeatsSummary: false, isOneLine: true))
            boldTaskPage(TaskStep(quote: 16, task: 19, air: 2, gap: 4, pad: 7, tail: 10, repeatsSummary: false, isOneLine: true, showsSpeaker: false))
            // Kleinster Bildschirm: wenigstens die Aufgabe, sonst steht der Titel ohne Erklärung da.
            boldTaskPage(TaskStep(quote: 16, task: 20, air: 6, gap: 4, repeatsSummary: false, showsSpeaker: false, showsQuote: false))
            boldTaskPage(TaskStep(quote: 16, task: 18, air: 2, gap: 4, repeatsSummary: false, isOneLine: true, showsSpeaker: false, showsQuote: false))
            // Was enthalten ist und was nicht, muss ohne Blättern zu sehen sein.
            boldPlainPage
            ScrollView { boldTaskPage(TaskStep(quote: 17, task: 22, air: 8)) }
        }
    }

    private func boldTaskPage(_ step: TaskStep) -> some View {
        let list: [String] = step.repeatsSummary ? advantages : advantages.filter { $0 != T("plus.f.ai") }
        return boldColumn {
            VStack(alignment: .leading, spacing: step.air > 6 ? 8 : 4) {
                sampleNote
                boldBubble(step)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, step.air)
            boldList(list, gap: step.gap, isShort: !step.repeatsNeed).padding(.top, step.air + (step.air > 6 ? 12 : 6))
        }
    }

    private var boldPlainPage: some View {
        boldColumn {
            if !canSummarize { boldNotice.padding(.top, 12) }
            boldList(advantages, gap: 8, isShort: false).padding(.top, 16)
        }
    }

    private func boldColumn(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0, content: content)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppRecipe.margin)
            .padding(.bottom, 4)
    }

    private var sampleTask: String? { SummaryLine.parse(T("demo.1.summary")).first(where: \.isTask)?.text }

    /// Der Absatz des Beispiels, aus dem die Aufgabe entsteht. Nennt der Text sie nicht eindeutig, gilt die zuletzt markierte Stelle: Dort
    /// wird der nächste Termin besprochen.
    static func source(of task: String?, in sample: [Segment]) -> Segment? {
        let found: Double? = task.flatMap { SummaryLine.time(of: $0, in: sample) }
        if let found, let segment = sample.first(where: { $0.start == found }) { return segment }
        return sample.last(where: \.marked)
    }

    /// „Dr. Brandt, 06:06“ und darunter „Machen Sie vorn bitte einen Termin in drei Monaten.“
    @ViewBuilder
    private func boldBubble(_ step: TaskStep) -> some View {
        if let task = sampleTask, let source = Self.source(of: task, in: sample) {
            let clock: String = TimeText.clock(source.start)
            let caption: String = source.speaker.map { Speaker.display($0) + ", " + clock } ?? clock
            BubbleToTask(caption: step.showsSpeaker ? caption : nil, quote: TranscriptSearch.firstSentence(source.text), task: task, need: need,
                         quoteSize: step.quote, taskSize: step.task, pad: step.pad, tail: step.tail, isOneLine: step.isOneLine, showsQuote: step.showsQuote)
        }
    }

    /// Ohne Zusammenfassung: vier Gespräche untereinander, jedes mit seinem Titel darüber oder, wo der Platz knapp ist, mit dem Wochentag
    /// links. Der Hinweis hat zwischen Bild und Häkchen seinen eigenen Platz.
    private var boldWeekPages: some View {
        ViewThatFits(in: .vertical) {
            boldWeekPage(lane: 10, gap: 14, air: 14, hasTitles: true)
            boldWeekPage(lane: 8, gap: 12, air: 10, hasTitles: true)
            boldWeekPage(lane: 6, gap: 10, air: 10, hasTitles: true)
            boldWeekPage(lane: 12, gap: 12, air: 10)
            boldWeekPage(lane: 10, gap: 12, air: 8)
            boldWeekPage(lane: 8, gap: 10, air: 8)
            boldWeekPage(lane: 6, gap: 8, air: 6)
            boldPlainPage
            ScrollView { boldWeekPage(lane: 10, gap: 12, air: 8) }
        }
    }

    private func boldWeekPage(lane: CGFloat, gap: CGFloat, air: CGFloat, hasTitles: Bool = false) -> some View {
        boldColumn {
            VStack(alignment: .leading, spacing: 8) {
                weekNote
                boldWeek(lane: lane, gap: gap, hasTitles: hasTitles)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, air)
            boldNotice.padding(.top, 18)
            boldList(advantages, gap: 8, isShort: true).padding(.top, 16)
        }
    }

    private func boldWeek(lane: CGFloat, gap: CGFloat, hasTitles: Bool) -> some View {
        VStack(alignment: .leading, spacing: gap) {
            ForEach(week.indices, id: \.self) { index in
                let talk = week[index]
                let layout = hasTitles ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 10))
                layout {
                    ZStack(alignment: .leading) {
                        // Alle vier Streifen beginnen auf einer Linie: Platz für den breitesten Wochentag.
                        if !hasTitles { ForEach(week.indices, id: \.self) { Text(week[$0].day).hidden() } }
                        Text(hasTitles ? talk.title : talk.day).foregroundStyle(P.ink)
                    }
                    .font(.footnote.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: !hasTitles, vertical: true)
                    ConversationBand(band: talk.band, lane: lane, showsFlags: false)
                }
            }
        }
    }

    private var weekNote: some View {
        FitText(text: T("plus.sample.week"), style: .subheadline, isStyleSize: true).foregroundStyle(P.muted)
    }

    private var boldNotice: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "info.circle").font(.system(size: 15, weight: .semibold)).frame(width: 18).accessibilityHidden(true)
            Text(noSummaryText).font(.footnote).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(P.ink)
        .accessibilityElement(children: .combine)
    }

    private func boldList(_ list: [String], gap: CGFloat, isShort: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            boldChecks(list, .body, gap: gap, isShort: isShort)
            boldChecks(list, .callout, gap: gap, isShort: isShort)
            boldChecks(list, .subheadline, gap: gap, isShort: isShort)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func boldChecks(_ list: [String], _ font: Font, gap: CGFloat, isShort: Bool) -> some View {
        VStack(alignment: .leading, spacing: gap) {
            ForEach(list, id: \.self) { checkRow($0, font: font, isShort: isShort) }
        }
    }

    /// Große Schrift: dasselbe Bild unter den Vorteilen, die Beschriftung darunter.
    private var boldLargeExample: some View {
        VStack(alignment: .leading, spacing: 10) {
            if canSummarize {
                boldBubble(TaskStep(quote: 22, task: 24, air: 0))
                sampleNote
            } else {
                boldWeek(lane: 12, gap: 14, hasTitles: false)
                weekNote
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Teile

    /// Fasst dieses iPhone Gespräche in der Sprache des Nutzers zusammen? `-shotAI YES` und `-shotAI NO` nur für Bildschirmfotos: Ein
    /// Simulator auf einem Mac mit Apple Intelligence kann es, einer ohne nicht.
    private var canSummarize: Bool {
        #if DEBUG
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "shotAI") != nil { return defaults.bool(forKey: "shotAI") }
        #endif
        return OnDeviceSummary.speaks(Recorder.preferredLanguage)
    }

    private var titleText: String { canSummarize ? T("plus.title.todo") : T("plus.title") }

    /// Ein Beispiel, nicht mehr: mit Zusammenfassung eine Aufgabe, ohne sie ein markierter Satz. Sein Satz bleibt kleiner als die Preise, `isTight` stellt alles enger, `isSmall`
    /// macht es kleiner, die Häkchen (`gap`) rücken erst zuletzt zusammen.
    private func page(showsSample: Bool, isTight: Bool = false, isSmall: Bool = false, size: CGFloat = 22,
                      gap: CGFloat = 8) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsSample {
                example(size: isSmall ? 20 : size, lane: 10)
                    .padding(.top, isTight ? 8 : 18)
                // Was übrig ist, verteilt sich: Über dem Zeitstrahl soll kein Loch stehen.
                Color.clear.frame(minHeight: 0, idealHeight: 0, maxHeight: 56)
            }
            benefits(spacing: gap, hasSample: showsSample).padding(.top, isTight ? 14 : 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.bottom, isTight ? 2 : 6)
    }

    /// Bei großer Schrift: gleich unter der Überschrift beide Tarife, damit die Wahl ohne Blättern zu sehen ist, dann, was man bekommt.
    /// Betrag und Tag stehen immer unten am Knopf.
    private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Die Überschrift bricht hier selbst um.
            FitText(text: titleText.replacingOccurrences(of: "\n", with: " "), size: isCramped ? 28 : 34, weight: .semibold, style: .largeTitle).foregroundStyle(P.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityAddTraits(.isHeader)
            // Bis hier wachsen die Karten: So steht jeder Preis in einer Zeile, und beide Tarife passen über den Knopf.
            planList.dynamicTypeSize(...cardLimit).padding(.top, isCramped ? 12 : 16)
            benefits(spacing: 22).padding(.top, 36)
            Group {
                if isBold { boldLargeExample } else { example(size: 25) }
            }
            .padding(.top, 40)
            if let selected { dayRows(selected).padding(.top, 32) }
            finePrint.padding(.top, 28)
            links.padding(.top, 24)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.bottom, 20)
        .background {
            GeometryReader { geo in
                let isAway = geo.frame(in: .named(Self.space)).minY < -2
                Color.clear.onChange(of: isAway, initial: true) { _, isAway in isScrolled = isAway }
            }
        }
    }

    private var closeButton: some View {
        Button { Haptics.tap(); onClose() } label: {
            HeadIcon(symbol: "xmark")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("rec.close"))
        .accessibilityIdentifier("plus.close")
    }

    /// Vom Streifen zum Ergebnis: die erste Aufgabe aus der Zusammenfassung des Beispiels, dieselbe wie in der App, oder, wo es die nicht
    /// gibt, ein markierter Satz. „Beispiel …“ steht nur da, wenn auch eines zu sehen ist; bei großer Schrift darunter, sonst bliebe
    /// das Wort allein am unteren Rand stehen.
    @ViewBuilder
    private func example(size: CGFloat, lane: CGFloat = 14) -> some View {
        let task = canSummarize ? SummaryLine.parse(T("demo.1.summary")).first(where: \.isTask)?.text : nil
        let highlight = canSummarize ? nil : Highlight.make(from: sample)
        if let task {
            labelled { taskExample(task, size: size, lane: lane) }
        } else if let highlight {
            labelled { sentenceExample(highlight, size: size, lane: lane) }
        }
    }

    private func labelled<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !scrollsAll { sampleNote }
            content()
            if scrollsAll { sampleNote }
        }
        .accessibilityElement(children: .combine)
    }

    private var sampleBand: Band { Band.make(segments: sample, duration: DemoData.appointmentLength) }

    /// Unter der Aufgabe steht, was sie braucht: „mit Apple Intelligence, ab iOS 26“. Bei großer Schrift steht es schon bei den Vorteilen.
    private func taskExample(_ task: String, size: CGFloat, lane: CGFloat) -> some View {
        let band = sampleBand
        let ring = SummaryLine.time(of: task, in: sample).map { band.middle(at: $0) }
        return SoundThread(band: band, ring: ring, lane: lane, showsFlags: false) {
            TaskAtThread(text: task, size: size) { TaskBox().accessibilityHidden(true) } detail: {
                if !scrollsAll, let need {
                    Text(need).font(.subheadline).foregroundStyle(P.muted).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Die zweite Zeile des ersten Vorteils: die Voraussetzung.
    private var need: String? {
        let lines = Self.joined(T("plus.f.ai")).components(separatedBy: "\n")
        return lines.count > 1 ? lines[1] : nil
    }

    private func sentenceExample(_ highlight: Highlight, size: CGFloat, lane: CGFloat) -> some View {
        SoundThread(band: sampleBand, ring: highlight.time, lane: lane, showsFlags: false) {
            VStack(alignment: .leading, spacing: 4) {
                ThreadCaption(name: highlight.speaker.map { Speaker.display($0) } ?? "")
                ThreadSentence(text: highlight.text, size: size)
            }
        }
    }

    private var sampleNote: some View {
        FitText(text: T("plus.sample"), style: .subheadline, isStyleSize: true).foregroundStyle(P.muted)
    }

    // MARK: Was man bekommt

    /// Was auf diesem iPhone wirklich geht. Ohne Apple Intelligence fehlt die Zusammenfassung; dann stehen die übrigen Vorteile mit Zahlen da.
    private var advantages: [String] { Self.advantages(canSummarize: canSummarize) }

    /// Die Gratis-Grenze steht in beiden Fassungen dabei.
    static func advantages(canSummarize: Bool) -> [String] {
        let talks = T("plus.f.talks.week", Allowance.freePerWeek)
        if canSummarize { return [T("plus.f.ai"), talks, T("plus.f.more")] }
        return [talks, T("plus.f.folders", FoldersView.freeFolders), T("plus.f.files")]
    }

    /// Warum es hier keine Zusammenfassung gibt: Dem Modell fehlt nur die Sprache, oder es gibt keines.
    private var noSummaryText: String {
        let hasModel = OnDeviceSummary.isAvailable && !showsSamples
        return Self.joined(hasModel ? T("plus.f.noLanguage") : T("plus.f.noSummary"))
    }

    /// Die „26“ steht nie allein in einer Zeile.
    private static func joined(_ text: String) -> String { text.replacingOccurrences(of: "iOS 26", with: "iOS\u{00A0}26") }

    /// Je Vorteil eine Zeile. Fehlt das Beispiel, steht die Voraussetzung klein unter dem ersten.
    private func benefits(spacing: CGFloat, hasSample: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            if scrollsAll {
                // „Zusammenfassung“ passt so ungeteilt in die Zeile, und alle Zeilen bleiben gleich groß.
                ForEach(advantages, id: \.self) { largeCheck($0) }.dynamicTypeSize(...DynamicTypeSize.accessibility3)
            } else {
                // Alle Zeilen gleich groß: Passt eine nicht, werden alle etwas kleiner.
                ViewThatFits(in: .horizontal) {
                    checks(.body, spacing: spacing, isShort: hasSample)
                    checks(.callout, spacing: spacing, isShort: hasSample)
                    checks(.subheadline, spacing: spacing, isShort: hasSample)
                }
                // Ohne feste Höhe schrumpft nur die zweizeilige erste Zeile.
                .fixedSize(horizontal: false, vertical: true)
            }
            if !canSummarize {
                FitText(text: noSummaryText, style: .footnote, isStyleSize: true).foregroundStyle(P.ink)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func checks(_ font: Font, spacing: CGFloat, isShort: Bool) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(advantages, id: \.self) { checkRow($0, font: font, isShort: isShort) }
        }
    }

    /// Was nach einem Zeilenumbruch im Text steht („mit Apple Intelligence, ab iOS 26“), kommt klein darunter; mit `isShort` steht es schon
    /// beim Beispiel.
    private func checkRow(_ text: String, font: Font, isShort: Bool) -> some View {
        let lines = Self.joined(text).components(separatedBy: "\n")
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark").font(.system(size: 14, weight: .semibold)).frame(width: 18).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                // Nie unter 13 Punkt: Passt es auch in der kleinsten Stufe nicht in eine Zeile, werden es zwei.
                Text(lines[0]).font(font).foregroundStyle(P.ink).lineLimit(2)
                if lines.count > 1, !isShort { Text(lines[1]).font(.footnote).foregroundStyle(P.muted).lineLimit(2) }
            }
        }
        .foregroundStyle(P.ink)
        .accessibilityElement(children: .combine)
    }

    private func largeCheck(_ text: String) -> some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 32 : 18
        let line = Self.joined(text).replacingOccurrences(of: "\n", with: " ")
        return HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "checkmark").font(.system(size: side * 0.8, weight: .semibold)).frame(width: side).accessibilityHidden(true)
            FitText(text: line, style: .subheadline, isStyleSize: true, inset: side + 12).multilineTextAlignment(.leading)
        }
        .foregroundStyle(P.ink)
        .accessibilityElement(children: .combine)
    }

    // MARK: Wann wie viel

    /// Heute und die Tage, an denen etwas geschieht; dieselben Angaben als Zeitstrahl und bei großer Schrift untereinander.
    private func moments(_ plan: PlusPlan) -> [ChargeLine.Moment] {
        guard plan.trialDays > 0 else {
            return [ChargeLine.Moment(day: T("day.today"), text: T("plus.line.charge"), start: 0),
                    ChargeLine.Moment(day: PlusPlan.nextDay(isYearly: plan.isYearly), text: T("plus.line.charge"), start: ChargeLine.free)]
        }
        var result = [ChargeLine.Moment(day: T("day.today"), text: T("plus.line.free"), start: 0),
                      ChargeLine.Moment(day: PlusPlan.shortDay(after: plan.trialDays), text: T("plus.line.charge"), start: ChargeLine.free)]
        if reminder == .sure, let day = PlusPlan.reminderDay(trialDays: plan.trialDays) {
            let moment = ChargeLine.Moment(day: PlusPlan.shortDay(after: day), text: T("plus.line.reminder"),
                                           start: ChargeLine.free * CGFloat(day) / CGFloat(plan.trialDays))
            // Im Zeitstrahl nur, wenn sie neben der Abbuchung Platz hat; sonst steht sie im Kleingedruckten.
            if scrollsAll || ChargeLine.hasRoom(for: moment, before: result[1], width: UIScreen.main.bounds.width - AppRecipe.margin * 2) {
                result.insert(moment, at: 1)
            }
        }
        return result
    }

    @ViewBuilder
    private var chargeLine: some View {
        if let selected { ChargeLine(freeDays: selected.trialDays, moments: moments(selected)) }
    }

    private func dayRows(_ plan: PlusPlan) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(moments(plan)) { moment in
                VStack(alignment: .leading, spacing: 0) {
                    FitText(text: moment.day.replacingOccurrences(of: " ", with: "\u{00A0}"), weight: .semibold, isStyleSize: true).foregroundStyle(P.ink)
                    FitText(text: moment.text, style: .subheadline, isStyleSize: true).foregroundStyle(P.muted)
                }
                .monospacedDigit()
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Steht die Erinnerung schon beim Datum, wiederholt das Kleingedruckte sie nicht.
    private var spokenReminder: String? {
        guard let selected, reminder != .sure || moments(selected).count < 3 else { return nil }
        return reminderText
    }

    private var edge: some View { Rectangle().fill(P.line).frame(height: 1) }

    @ViewBuilder
    private var planList: some View {
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(T("plus.noPrices")).font(.subheadline).foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("common.retry")) { Task { await purchases.reloadProducts() } }
                        .font(.body.weight(.semibold)).foregroundStyle(P.ink).underline().frame(minHeight: 44)
                    if purchases.canUseDeveloperUnlock {
                        Button(T("plus.testUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(.footnote).foregroundStyle(P.muted).frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            // Nebeneinander, solange jeder Preis in eine Zeile passt.
            ViewThatFits(in: .horizontal) {
                if !typeSize.isAccessibilitySize {
                    HStack(spacing: 10) { ForEach(plans) { planCard($0, isWide: false) } }.fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: 12) { ForEach(plans) { planCard($0, isWide: true) } }
            }
        }
    }

    /// Der gewählte Tarif hat einen kräftigen Rand und den Haken. Groß steht nur der Betrag, den Apple abbucht.
    private func planCard(_ plan: PlusPlan, isWide: Bool) -> some View {
        let isSelected = plan.id == selected?.id
        let isLarge = typeSize.isAccessibilitySize
        let shape = RoundedRectangle(cornerRadius: isLarge ? 24 : 18, style: .continuous)
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    FitText(text: plan.title, size: 18, weight: .semibold, style: .headline, inset: 90).foregroundStyle(P.ink)
                    Spacer(minLength: 0)
                    mark.opacity(isSelected ? 1 : 0)
                }
                if isLarge {
                    FitText(text: plan.priceLine, weight: .semibold, isStyleSize: true, inset: 40).monospacedDigit().foregroundStyle(P.ink)
                    FitText(text: planNote(plan), style: .subheadline, isStyleSize: true, inset: 40).monospacedDigit().foregroundStyle(P.muted)
                } else {
                    price(plan, isWide: isWide)
                    Text(planNote(plan)).font(isWide ? .subheadline : .footnote).monospacedDigit().foregroundStyle(P.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, isLarge ? 18 : 14).padding(.vertical, isLarge ? 14 : 13)
            .frame(maxWidth: .infinity, maxHeight: isWide ? nil : .infinity, alignment: .topLeading)
            .background(P.card, in: shape)
            .overlay { shape.strokeBorder(isSelected ? P.ink : P.voice3, lineWidth: isSelected ? (isLarge ? 3 : 2) : 1) }
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    /// Der Betrag groß, „pro Jahr“ daneben (breite Karte) oder darunter.
    private func price(_ plan: PlusPlan, isWide: Bool) -> some View {
        let layout = isWide ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 6)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        return layout {
            Text(plan.price).typo(Self.isShortScreen ? 24 : 28, .semibold, relativeTo: .title2).foregroundStyle(P.ink)
            Text(Self.period(of: plan)).font(.body).foregroundStyle(P.ink)
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    /// „pro Jahr“: die Preiszeile ohne den Betrag (er steht in allen Sprachen vorn).
    static func period(of plan: PlusPlan) -> String {
        plan.priceLine.replacingOccurrences(of: plan.price, with: "").trimmingCharacters(in: .whitespaces)
    }

    private func planNote(_ plan: PlusPlan) -> String { plan.perMonth.map { T("plus.equals", $0) } ?? trialText(plan) }

    private func trialText(_ plan: PlusPlan) -> String { plan.trialDays > 0 ? T("plus.trialDays", plan.trialDays) : T("plus.noTrial") }

    private var mark: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 32 : 24
        return ZStack {
            Circle().fill(P.ink)
            Image(systemName: "checkmark").font(.system(size: side / 2, weight: .bold)).foregroundStyle(P.paper)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    /// Luft zwischen Karten, Zeitleiste und Knopf; kurze iPhones haben dafür keinen Platz.
    private var buyGap: CGFloat {
        if isBold { return Self.isShortScreen ? 10 : 20 }
        return Self.isShortScreen ? 16 : 24
    }

    /// Zwischen Zeitleiste und Knopf; in der neuen Gestaltung mehr als darüber.
    private var buttonGap: CGFloat {
        guard isBold else { return buyGap }
        return Self.isShortScreen ? 16 : 28
    }

    /// Luft über den Preiskarten: Sie trennt, was man bekommt, von dem, was es kostet.
    private var barTop: CGFloat {
        if scrollsAll || Self.isShortScreen { return 10 }
        return isBold ? 22 : 18
    }

    private var buyBar: some View {
        VStack(spacing: 0) {
            if !scrollsAll {
                planList.padding(.bottom, buyGap)
                // Unter den Tarifen: Er gilt für den gewählten.
                chargeLine.padding(.bottom, buttonGap)
            }
            Button { Haptics.tap(); Task { await buy() } } label: {
                if isBuying {
                    ProgressView().tint(P.paper)
                } else {
                    Text((selected?.trialDays ?? 0) > 0 ? T("plus.cta.trial", selected?.trialDays ?? 0) : T("plus.cta"))
                }
            }
            .buttonStyle(PillButtonStyle())
            .disabled(selected == nil || isBuying)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if scrollsAll {
                dueLine.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 10)
            } else {
                Group {
                    if isBold { boldDueLine } else { dueLine }
                }
                .padding(.top, 12)
                finePrint.padding(.top, 2)
                links.padding(.top, 2)
            }
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, barTop)
        .padding(.bottom, scrollsAll ? ScreenEdge.gap(36) : 0)
        // Deckende Fläche mit klarer Oberkante, kein Verlauf über dem Text.
        .background(P.paper)
        .overlay(alignment: .top) { if scrollsAll { edge } }
    }

    /// Der Betrag, immer am Knopf und deutlich größer als das Kleingedruckte. Bei großer Schrift steht auch der Tag hier, denn dort rollt der
    /// Zeitstrahl mit weg.
    @ViewBuilder
    private var dueLine: some View {
        if let selected {
            let text = scrollsAll ? PlusPlan.dueFixed(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays)
                : PlusPlan.dueBelowLine(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays)
            Text(text).font(.subheadline.weight(scrollsAll ? .medium : .semibold)).monospacedDigit().foregroundStyle(P.ink)
                .multilineTextAlignment(.center)
                // Wer den Tarif wechselt, sieht den Betrag zum neuen laufen.
                .contentTransition(reduceMotion ? .identity : .numericText())
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: selected.id)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                // Vorgelesen immer mit Tag und Betrag.
                .accessibilityLabel(scrollsAll ? text : PlusPlan.due(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays))
                .accessibilityIdentifier("plus.due")
        }
    }

    /// Neue Gestaltung: „verlängert sich“ gehört in diese Zeile und steht nur hier. Ist sie zu lang, wird sie einen Punkt kleiner, dann bricht
    /// sie um; gekürzt wird sie nie.
    @ViewBuilder
    private var boldDueLine: some View {
        if let selected {
            let text: String = PlusPlan.dueRenews(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays)
            let spoken: String = PlusPlan.due(isYearly: selected.isYearly, price: selected.price, trialDays: selected.trialDays)
            ViewThatFits(in: .horizontal) {
                Text(text).font(.subheadline.weight(.semibold))
                Text(text).typo(14, .semibold, relativeTo: .subheadline)
                Text(text).font(.subheadline.weight(.semibold))
            }
            .monospacedDigit()
            .foregroundStyle(P.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isStaticText)
            .accessibilityLabel(T("paywall.renewsLine", spoken))
            .accessibilityIdentifier("plus.due")
        }
    }

    @ViewBuilder
    private var finePrint: some View {
        if let selected {
            let terms: String = isBold ? PlusPlan.cancel(trialDays: selected.trialDays)
                : PlusPlan.renewal(isYearly: selected.isYearly, trialDays: selected.trialDays)
            let text = [spokenReminder, terms].compactMap { $0 }.joined(separator: " ")
            if typeSize.isAccessibilitySize {
                FitText(text: text, style: .subheadline, isStyleSize: true).foregroundStyle(P.muted)
            } else {
                Text(text).font(scrollsAll ? .callout : .footnote).foregroundStyle(P.muted)
                    .multilineTextAlignment(scrollsAll ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: scrollsAll ? .leading : .center)
            }
        }
    }

    @ViewBuilder
    private var links: some View {
        if scrollsAll {
            VStack(alignment: .leading, spacing: 0) {
                edge
                link(T("plus.restore")) { Task { await restore() } }
                edge
                link(T("plus.terms")) { openURL(core.config.legal.terms) }
                edge
                link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
            }
            .foregroundStyle(P.ink)
        } else {
            // Volle Tippfläche oberhalb des Home-Strichs: Die Leiste endet am sicheren Bereich.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { linkButtons }
                // Zu lang für eine Zeile: zwei Zeilen statt kleinerer Schrift.
                VStack(spacing: 0) {
                    link(T("plus.restore")) { Task { await restore() } }
                    HStack(spacing: 24) {
                        link(T("plus.terms")) { openURL(core.config.legal.terms) }
                        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
                    }
                }
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(P.muted)
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("plus.restore")) { Task { await restore() } }
        Spacer(minLength: 0)
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        Spacer(minLength: 0)
        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            if scrollsAll {
                FitText(text: title, style: .subheadline, isStyleSize: true).multilineTextAlignment(.leading)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                    .contentShape(Rectangle())
            } else {
                Text(title).lineLimit(1)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Tarife

    /// Nur für automatische Bildschirmfotos (`-showPaywall YES`): Der Simulator bekommt von Apple keine Preise.
    private var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    /// Nur für automatische Bildschirmfotos (`-shotEnd YES`, `-shotMiddle YES`): die Seite unten oder in der Mitte.
    private var shotAnchor: UnitPoint? {
        #if DEBUG
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "shotEnd") ? .bottom : defaults.bool(forKey: "shotMiddle") ? .center : nil
        #else
        return nil
        #endif
    }

    private var plans: [PlusPlan] {
        let config = purchases.config
        if showsSamples {
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale)) }
            return [
                PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice), perMonth: money(config.sampleYearlyPrice / 12),
                         trialDays: config.trialDays, product: nil),
                PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
            ]
        }
        var result: [PlusPlan] = []
        if let yearly = purchases.yearly {
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                   perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle),
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PlusPlan? { plans.first { $0.id == selectedID } ?? plans.first }

    // MARK: Erinnerung vor Ende der Gratis-Tage

    /// Zugesagt wird nur, was kommen kann. Leise Mitteilungen (ohne ausdrückliche Erlaubnis) zählen nicht als zugesagt.
    private static func reminderPromise() async -> Reminders.Promise {
        switch await AlertPermission.status() {
        case .allowed: return .sure
        case .open: return .ifAllowed
        case .denied: return .none
        }
    }

    private var reminderText: String? {
        PlusPlan.reminderText(trialDays: selected?.trialDays ?? 0, promise: reminder)
    }

    private func buy() async {
        guard let plan = selected, let product = plan.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if let date = PlusPlan.reminderDate(trialDays: plan.trialDays), await Reminders.requestPermission() {
                    await Reminders.scheduleOnce(id: "wortlaut.trial", at: date,
                                                 title: core.config.displayName, body: T("plus.reminder.body"))
                }
                onClose()
            case .pending: message = T("plus.pending")
            case .cancelled: break
            }
        } catch {
            message = T("plus.error")
        }
    }

    private func restore() async {
        let outcome = await purchases.restorePurchases()
        // Bei Erfolg schließt sich die Seite von selbst.
        if outcome == .restored { Haptics.success() } else { message = PlusPlan.restoreMessage(outcome) }
    }
}

/// Die Wörter unter dem Zeitstrahl: Jedes beginnt links an seinem Feld oder, wenn es lang ist, wenige Punkte davor.
private struct ChargeLabels: Layout {
    /// Anfänge als Anteil der Breite.
    let starts: [CGFloat]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        return CGSize(width: proposal.width ?? sizes.map(\.width).reduce(0, +), height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        // Von rechts nach links: Das letzte Wort rückt so weit nach links, dass es ganz zu sehen ist, die davor weichen ihm aus.
        var end = bounds.width
        for (view, start) in zip(subviews, starts).reversed() {
            let size = view.sizeThatFits(.unspecified)
            let x = max(0, min(bounds.width * start, end - size.width))
            end = x - ChargeLine.air
            view.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY), proposal: ProposedViewSize(size))
        }
    }
}

/// Wann wie viel, auf einen Blick: grau ist gratis, je Tag ein Feld; dunkel beginnt mit einer Abbuchung.
struct ChargeLine: View {
    struct Moment: Identifiable, Equatable {
        let day: String
        let text: String
        /// Anfang seines Felds als Anteil der Breite.
        let start: CGFloat
        var id: CGFloat { start }
    }

    /// 0 = heute wird abgebucht.
    let freeDays: Int
    let moments: [Moment]

    private typealias P = AppRecipe.Palette
    private static let bar: CGFloat = 7
    private static let gap: CGFloat = 2
    /// Anteil der Breite bis zur nächsten Abbuchung.
    static let free: CGFloat = 280.0 / 353.0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Canvas { context, size in draw(in: context, size: size) }.frame(height: Self.bar)
            ChargeLabels(starts: moments.map(\.start)) {
                ForEach(moments) { moment in
                    VStack(alignment: .leading, spacing: 0) {
                        Text(moment.day).fontWeight(.semibold).foregroundStyle(P.ink)
                        Text(moment.text).monospacedDigit().foregroundStyle(P.muted)
                    }
                    .font(.footnote)
                    .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Abstand zweier Wörter.
    nonisolated static let air: CGFloat = 14
    /// So weit darf ein langes Wort („Przypomnienie“) vor seinem Feld beginnen: gut ein halber Tag, es steht also noch bei ihm.
    private static let shift: CGFloat = 24

    /// Bleibt zwischen diesem Wort und dem nächsten genug Abstand?
    @MainActor
    static func hasRoom(for moment: Moment, before next: Moment, width: CGFloat) -> Bool {
        let nextStart = min(width * next.start, width - labelWidth(next))
        return width * moment.start - shift + labelWidth(moment) + air <= nextStart
    }

    @MainActor
    private static func labelWidth(_ moment: Moment) -> CGFloat {
        let size = UIFont.preferredFont(forTextStyle: .footnote).pointSize
        func width(_ text: String, _ weight: UIFont.Weight) -> CGFloat {
            (text as NSString).size(withAttributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
        }
        return max(width(moment.day, .semibold), width(moment.text, .regular)).rounded(.up)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        // Sehr lange Gratis-Zeiten als ein Stück; einzelne Tage wären dann nur noch Striche.
        let pieces = freeDays > 14 ? 1 : max(freeDays, 1)
        let charge = size.width * Self.free
        let step = charge / CGFloat(pieces)
        func field(_ x: CGFloat, _ width: CGFloat, _ color: Color) {
            context.fill(Path(roundedRect: CGRect(x: x, y: 0, width: width, height: size.height), cornerRadius: 3), with: .color(color))
        }
        for index in 0..<pieces { field(CGFloat(index) * step, step - Self.gap, freeDays > 0 ? P.voice3 : P.ink) }
        field(charge, size.width - charge, P.ink)
    }
}
