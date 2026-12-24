import SwiftUI
import PhotoCore

/// Startseite „Eingang“: oben Datum und Titel, darunter das Zählwerk (Markenzeichen „Der Tacho“) mit dem Stand, bis zu dem
/// alles eingeordnet ist; beim Bestätigen rollt es weiter. Die Frist-Karte zeigt den nächsten Fristtag und die letzten
/// sieben Tage mit der Zahl offener Fahrten. Jede offene Fahrt ist eine eigene Karte; eingeordnete Fahrten, denen noch
/// Angaben fehlen, stehen darunter. Unten der Hauptknopf „3 Fahrten prüfen“ und „… bestätigen“ als Textknopf.
struct InboxView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(AutoTracker.self) private var tracker
    @Binding var sheet: Sheet?
    /// Springt zu „Mehr“ (Schalter „Fahrten automatisch erkennen“).
    var openMore: () -> Void = {}
    @State private var confirmedCount: Int?
    @State private var explainDeadline = false
    @AppStorage("wb.swipeHintSeen") private var swipeHintSeen = false
    /// Frage „Vor Ablauf der Frist erinnern?“ wurde beantwortet.
    @AppStorage("wb.reminderAsked") private var reminderAsked = false
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @State private var canAskReminder = false

    /// Seitenrand (24 pt, auf schmalen Bildschirmen 16 pt), gemessen an der Breite der Liste.
    @State private var width: CGFloat = 0

    var body: some View {
        // Liest den Tageszähler: Bei Tageswechsel rechnen Fristen und Datum neu.
        let _ = store.dayStamp
        let open = store.openTrips
        let incomplete = store.incompleteTrips
        let edge = WegStyle.margin(forWidth: width)
        NavigationStack {
            List {
                Group {
                    if let running = store.running {
                        runningBand(running)
                            .listRowInsets(EdgeInsets(top: 8, leading: edge, bottom: 0, trailing: edge))
                    }
                    titleBlock(open)
                        .listRowInsets(EdgeInsets(top: 20, leading: edge, bottom: 16, trailing: edge))
                    odoHeader(open)
                        .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 20, trailing: edge))
                    if let problem = problemText {
                        problemCard(problem)
                            .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: W.cardGap, trailing: edge))
                    }
                    heroCard(open)
                        .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 24, trailing: edge))
                    if asksForReminder {
                        reminderCard
                            .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: W.cardGap, trailing: edge))
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                if open.isEmpty {
                    emptyCard
                        .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 16, trailing: edge))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    let firstDays: Int = open.map { Rules.daysLeft($0, now: .now) }.min() ?? Int.max
                    ForEach(Array(open.enumerated()), id: \.element.id) { index, trip in
                        row(trip, index: index, firstDays: firstDays)
                            .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: W.cardGap - 4, trailing: edge))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button { classify(trip, .privat) } label: { Text(T("purpose.privat")) }
                                    .tint(W.pv)
                                Button { classify(trip, .commute) } label: { Text(T("purpose.commute")) }
                                    .tint(W.mute)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button { classify(trip, .business) } label: { Text(T("purpose.business")) }
                                    .tint(W.ac)
                            }
                    }
                    if !swipeHintSeen {
                        swipeHint
                            .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 0, trailing: edge))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
                if !incomplete.isEmpty {
                    Text(TN("inbox.incomplete.title", incomplete.count))
                        .font(.system(.title3, design: .default, weight: .semibold)).foregroundStyle(W.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .listRowInsets(EdgeInsets(top: 12, leading: edge, bottom: 10, trailing: edge))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    ForEach(incomplete) { trip in
                        incompleteRow(trip)
                            .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: W.cardGap - 4, trailing: edge))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 1)
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { width = geo.size.width }
                        .onChange(of: geo.size.width) { _, new in width = new }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    if !store.pending.isEmpty { undoBar(edge) }
                    if !open.isEmpty { bottomBar(open, edge: edge) }
                }
                // Karten der Liste laufen weich aus, statt mit harter Kante über dem Knopf hervorzuschauen.
                .wegTopFade(height: open.isEmpty && store.pending.isEmpty ? 0 : 24)
            }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.inbox"))
            .task(id: store.dayStamp) {
                confirmedCount = nil
                await checkReminderPermission()
            }
            .alert(T("inbox.deadline.title"), isPresented: $explainDeadline) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("inbox.deadline.explain"))
            }
        }
    }

    // MARK: Kopf

    /// „Fahrt läuft seit …“ als helle, schwebende Pille mit feiner Linie und leichtem Schatten.
    private func runningBand(_ running: Trip) -> some View {
        let shape = Capsule(style: .continuous)
        return Button { sheet = .record } label: {
            HStack(spacing: 8) {
                Circle().fill(W.ac).frame(width: 8, height: 8)
                Text(T("inbox.running.band", running.start.timeShort)).weg(.noteStrong).foregroundStyle(W.fg)
                Spacer(minLength: 8)
                Text(T("inbox.running.end")).weg(.noteStrong).foregroundStyle(W.ac)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(W.card, in: shape)
            .overlay(shape.strokeBorder(W.line, lineWidth: W.hairline))
            .shadow(color: W.shadowColor, radius: 8, x: 0, y: 4)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("inbox.running", running.start.timeShort))
    }

    private var screenTitle: some View {
        Text(T("tab.inbox")).weg(.screenTitle).foregroundStyle(W.fg)
            .minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    /// Datum klein, „Eingang“ groß, rechts die „7-Tage-Frist“ als helle Pille (öffnet die Erklärung).
    private func titleBlock(_ open: [Trip]) -> some View {
        let nextDays: Int? = open.map { Rules.daysLeft($0, now: .now) }.min()
        return VStack(alignment: .leading, spacing: 4) {
            Text(Date().formatted(.dateTime.weekday(.wide).day().month(.wide).locale(WegLanguage.locale)))
                .weg(.note)
                .foregroundStyle(W.mute)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    screenTitle.fixedSize()
                    Spacer(minLength: 8)
                    deadlineButton(nextDays).fixedSize()
                }
                VStack(alignment: .leading, spacing: 8) {
                    screenTitle
                    deadlineButton(nextDays)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Zählwerk mit dem Stand, bis zu dem alles eingeordnet ist. Ohne bekannten Stand führt es zum Eintragen.
    private func odoHeader(_ open: [Trip]) -> some View {
        let id = store.drivingVehicleID
        let stand = Rules.sortedUpTo(open: open, trips: store.trips, readings: store.readings, vehicleID: id)
        let plate = [store.drivingVehicle?.name ?? "", store.drivingVehicle?.plate ?? ""]
            .filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
        return Button { sheet = .odometer } label: {
            VStack(alignment: .leading, spacing: 8) {
                OdoCounter(value: stand)
                Text(stand == nil ? T("odo.header.none") : T("odo.header", plate))
                    .weg(.note).foregroundStyle(W.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("plus.odometer.sub"))
    }

    // MARK: Hinweise

    private var problemText: String? {
        switch store.fileState {
        case .locked: return T("error.locked")
        case .damaged: return T("error.damaged")
        case .ready: break
        }
        if store.chainProblem != nil { return T("error.chain") }
        return store.lastError
    }

    private func problemCard(_ text: String) -> some View {
        Text(text)
            .weg(.body)
            .foregroundStyle(W.danger)
            .fixedSize(horizontal: false, vertical: true)
            .wegCard(padding: 18)
    }

    private var asksForReminder: Bool {
        canAskReminder && remindersOn && !reminderAsked && !store.trips.isEmpty
    }

    /// Erst fragen, wenn es etwas zu erinnern gibt. Danach kommt die Systemabfrage von iOS.
    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("reminder.ask.title")).weg(.rowTitle).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("reminder.ask.text")).weg(.body).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Task {
                    let allowed = await Reminders.requestPermission()
                    reminderAsked = true
                    if allowed { store.planReminders() }
                }
            } label: {
                Text(T("reminder.ask.yes")).weg(.button).multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
            Button { reminderAsked = true } label: {
                Text(T("auto.explain.later")).weg(.bodyStrong).foregroundStyle(W.mute)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .wegCard()
    }

    private func checkReminderPermission() async {
        let promise: Reminders.Promise = await Reminders.promise()
        if case .ifAllowed = promise { canAskReminder = true } else { canAskReminder = false }
    }

    /// Eingeordnet, aber noch nicht vollständig: Tippen öffnet die fehlenden Angaben.
    private func incompleteRow(_ trip: Trip) -> some View {
        let missing: String = Rules.missing(trip).map { T($0.titleKey) }.joined(separator: ", ")
        return Button { sheet = .complete(trip) } label: {
            VStack(alignment: .leading, spacing: 6) {
                RouteLines(trip: trip)
                Text(verbatim: "\(trip.start.dayMonth) · \(trip.purpose.map { T($0.titleKey) } ?? "")")
                    .weg(.note).foregroundStyle(W.mute)
                Text(T("trip.missing", missing)).weg(.noteStrong).foregroundStyle(W.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegFrame()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Frist-Karte: „Nächste Frist“, der Fristtag groß und leicht („18.“ · „Dez“), rechts die Frist in Worten,
    /// darunter „3 Fahrten offen · 51 km“ und die letzten sieben Tage.
    /// Ohne offene Fahrt: „Alles eingeordnet“ bzw. „3 Fahrten bestätigt.“ und die Automatik-Zeile.
    private func heroCard(_ open: [Trip]) -> some View {
        let km = open.reduce(0.0) { $0 + $1.distance }
        let nextDays: Int? = open.map { Rules.daysLeft($0, now: .now) }.min()
        let line: String = open.count == 1 ? T("inbox.sign.one", km.kmShort) : T("inbox.sign.many", open.count, km.kmShort)
        let doneLine: String = {
            if let count = confirmedCount, count > 0 { return TN("inbox.confirmed", count) }
            return T("inbox.empty.title")
        }()
        return VStack(alignment: .leading, spacing: 0) {
            if let nextDays {
                deadlineBlock(days: nextDays, line: line)
            } else {
                Text(doneLine)
                    .font(.system(.title2, design: .rounded, weight: .semibold))
                    .foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            weekStrip(open)
                .padding(.top, 20)
            // Ruhig: die Automatik-Zeile nur, wenn nichts offen ist oder sie Aufmerksamkeit braucht.
            if showsAutoStatus(openCount: open.count) {
                autoStatus
                    .padding(.top, 12)
            }
        }
        .wegCard()
    }

    private var autoState: AutoLine {
        Rules.autoLine(enabled: tracker.enabled, isOn: tracker.isOn, driving: tracker.isDriving, trips: store.trips)
    }

    /// Automatik-Zeile: bei leerem Eingang immer, sonst nur bei fehlendem Standort oder laufender Erkennung.
    private func showsAutoStatus(openCount: Int) -> Bool {
        if openCount == 0 { return true }
        switch autoState {
        case .blocked, .driving: return true
        default: return false
        }
    }

    /// Fristtag groß (SF Pro Rounded, leicht) mit Monat klein daneben, rechts die Frist in Worten.
    private func deadlineBlock(days: Int, line: String) -> some View {
        let today = Calendar.current.startOfDay(for: .now)
        let due = Calendar.current.date(byAdding: .day, value: max(days, 0), to: today) ?? today
        let dayNumber = due.formatted(.dateTime.day().locale(WegLanguage.locale))
        let dayText: String = WegLanguage.locale.identifier.hasPrefix("de") ? dayNumber + "." : dayNumber
        let urgent: Bool = days <= 1
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("inbox.next")).weg(.note).foregroundStyle(W.mute)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(dayText)
                    .font(W.number(56))
                    .foregroundStyle(W.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(due.monthShort).weg(.body).foregroundStyle(W.mute)
                Spacer(minLength: 8)
                HStack(spacing: 6) {
                    if urgent {
                        Circle().fill(W.signal).frame(width: 8, height: 8)
                            .accessibilityHidden(true)
                    }
                    Text(Self.dueWord(days))
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                        .foregroundStyle(W.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            Text(line).weg(.body).monospacedDigit().foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// Die letzten sieben Tage (heute rechts) mit Wochentag und Datum; auf einem Tag mit offenen Fahrten steht ihre Zahl.
    /// Gelb ist nur der Tag, dessen Frist als Nächstes endet und knapp ist.
    private func weekStrip(_ open: [Trip]) -> some View {
        let today = Calendar.current.startOfDay(for: .now)
        let days = Self.weekDays(open, today: today)
        let openDays: Int = days.filter { $0.count > 0 }.count
        return HStack(alignment: .top, spacing: 5) {
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                weekCell(day, isToday: index == 6)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("inbox.week.a11y", openDays))
    }

    private func weekCell(_ day: WeekDay, isToday: Bool) -> some View {
        let fill: Color = day.count == 0 ? W.line : (day.urgent ? W.signal : W.ac)
        let ink: Color = day.urgent ? W.onAc2 : W.onAc
        let font: Font = .system(size: 11, weight: isToday ? .bold : .medium, design: .rounded)
        return VStack(spacing: 5) {
            ZStack {
                Capsule(style: .continuous).fill(fill)
                    .frame(height: day.count == 0 ? 6 : 20)
                if day.count > 0 {
                    Text(verbatim: String(day.count))
                        .font(.system(size: 12, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(ink)
                }
            }
            .frame(height: 20)
            Text(day.date.formatted(.dateTime.weekday(.short).locale(WegLanguage.locale)))
                .font(font)
            Text(day.date.formatted(.dateTime.day().locale(WegLanguage.locale)))
                .font(font.monospacedDigit())
        }
        .foregroundStyle(isToday ? W.fg : W.mute)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity)
    }

    struct WeekDay: Equatable {
        let date: Date
        /// Offene Fahrten dieses Tages; ältere zählen zum ersten Tag.
        var count = 0
        /// Frist endet hier als Nächstes und ist knapp (höchstens 2 Tage).
        var urgent = false
    }

    /// Sieben Tage, älteste links.
    static func weekDays(_ open: [Trip], today: Date, calendar cal: Calendar = .current) -> [WeekDay] {
        var days: [WeekDay] = (0..<7).map { WeekDay(date: cal.date(byAdding: .day, value: $0 - 6, to: today) ?? today) }
        var urgentIndex: Int?
        var urgentDays = Int.max
        for trip in open {
            let ago: Int = cal.dateComponents([.day], from: cal.startOfDay(for: trip.end), to: today).day ?? 0
            let index: Int = min(max(6 - ago, 0), 6)
            days[index].count += 1
            let left = Rules.daysLeft(trip, now: today, calendar: cal)
            if left <= 2 && left < urgentDays {
                urgentDays = left
                urgentIndex = index
            }
        }
        if let urgentIndex { days[urgentIndex].urgent = true }
        return days
    }

    /// Frist in einem Wort: „Heute“, „Morgen“, „in 3 Tagen“, „Überfällig“.
    static func dueWord(_ days: Int) -> String {
        if days < 0 { return T("due.word.over") }
        if days == 0 { return T("due.word.today") }
        return days == 1 ? T("due.word.tomorrow") : T("due.word.days", days)
    }

    /// Kleine Statuszeile „Automatik an · zuletzt 08:41“ bzw. „aus · einschalten“; Tippen führt zu Mehr.
    private var autoStatus: some View {
        let state: AutoLine = autoState
        let text: String
        let dot: Color
        switch state {
        case .off:
            text = T("inbox.auto.off"); dot = W.line
        case .blocked:
            text = T("inbox.auto.blocked"); dot = W.ac2
        case .driving:
            text = T("inbox.auto.driving"); dot = W.ac
        case .on(let last):
            dot = W.ac
            if let last {
                let date = Date(timeIntervalSince1970: last)
                let when: String = Calendar.current.isDateInToday(date) ? date.timeShort : date.dayShort + " · " + date.timeShort
                text = T("inbox.auto.last", when)
            } else {
                text = T("inbox.auto.none")
            }
        }
        return Button { openMore() } label: {
            HStack(spacing: 6) {
                Circle().fill(dot).frame(width: 7, height: 7)
                Text(text).weg(.note).monospacedDigit().foregroundStyle(W.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                WegIcon(kind: .arrowRight, size: 12).foregroundStyle(W.mute)
            }
            .frame(minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// „7-Tage-Frist“ als ruhige, weiße Pille; bei knapper Frist mit kleinem gelben Punkt. Öffnet die Erklärung.
    private func deadlineButton(_ nextDays: Int?) -> some View {
        let urgent: Bool = (nextDays ?? Int.max) <= 1
        return Button { explainDeadline = true } label: {
            HStack(spacing: 6) {
                if urgent {
                    Circle().fill(W.ac2).frame(width: 8, height: 8)
                }
                Text(T("inbox.deadline.short")).weg(.noteStrong)
                WegIcon(kind: .arrowRight, size: 14)
            }
            .foregroundStyle(W.mute)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(W.card, in: Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("inbox.deadline.title"))
    }

    // MARK: Liste

    /// Eine offene Fahrt als eigene weiße Karte: Strecke fett einzeilig, darunter „11.12. · 23 km“ grau, darunter der
    /// Vorschlag als kleine Kobalt-Marke („Geschäftlich?“) mit der Begründung. Nur die dringendste Fahrt trägt rechts oben
    /// den kleinen gelben Punkt mit der Frist.
    private func row(_ trip: Trip, index: Int, firstDays: Int) -> some View {
        let days = Rules.daysLeft(trip, now: .now)
        let highlighted = (index == 0 && days <= firstDays) || days <= 1
        let suggestion = store.suggestion(for: trip)
        let basis = store.suggestionBasis(for: trip)
        let question = T("inbox.ask", T(suggestion.purpose.titleKey))
        let kmText: String = trip.distance > 0 ? trip.distance.kmShort + " " + T("unit.km") : "–"
        return Button { sheet = .edit(trip) } label: {
            VStack(alignment: .leading, spacing: 6) {
                if highlighted {
                    HStack(spacing: 5) {
                        Circle().fill(W.signal).frame(width: 7, height: 7)
                            .accessibilityHidden(true)
                        Text(DueText.cell(days)).weg(.note).foregroundStyle(W.fg)
                    }
                }
                RouteLines(trip: trip)
                Text(verbatim: "\(trip.start.dayMonth) · \(kmText)")
                    .weg(.note).monospacedDigit().foregroundStyle(W.mute)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        WegChip(text: question)
                        Text(BasisText.short(basis)).weg(.note).foregroundStyle(W.mute)
                            .fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        WegChip(text: question)
                        Text(BasisText.short(basis)).weg(.note).foregroundStyle(W.mute)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegFrame()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(trip.origin == .automatic ? trip.start.timeShort + " · " + T("trip.origin.auto") : "")
        .accessibilityHint(T("inbox.row.hint"))
    }

    /// Wisch-Hinweis als eine ruhige Zeile unter der Liste, nur bis zum ersten Wischen.
    private var swipeHint: some View {
        Text(T("inbox.swipe.right") + "   " + T("inbox.swipe.left"))
            .weg(.note)
            .foregroundStyle(W.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
            .padding(.bottom, 16)
    }

    /// Leerer Eingang: eine ruhige Karte mit dem Hinweis und „Fahrt von Hand“.
    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("inbox.empty.message")).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Button { sheet = .newTrip } label: {
                HStack(spacing: 8) {
                    WegIcon(kind: .pencil, size: 18)
                    Text(T("plus.manual")).weg(.button)
                }
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
        }
        .wegCard()
    }

    /// Unten: schwarzer Hauptknopf „4 Fahrten prüfen“ (öffnet das Einordnen, das Fahrt für Fahrt weitergeht),
    /// darunter „Alle … bestätigen“ als Textknopf in Kobalt (mit Rückgängig).
    private func bottomBar(_ open: [Trip], edge: CGFloat) -> some View {
        VStack(spacing: 4) {
            let split = store.confirmable
            let ready = split.ready.count
            let waiting = split.incomplete.count
            Button {
                if let first = open.first { sheet = .edit(first) }
            } label: {
                Text(open.count == 1 ? T("inbox.review.one") : T("inbox.review", open.count))
                    .weg(.button)
                    .multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .block))
            Button {
                // Mit „Rückgängig“: ins Buch erst nach 5 Sekunden (`LogbookStore.stageConfirmAll`).
                let result = store.stageConfirmAll()
                confirmedCount = result.staged
                if result.staged > 0 { Haptics.success() }
            } label: {
                // Nebenaktion leicht: nur Text in der Akzentfarbe, ohne Fläche und Rahmen.
                HStack(spacing: 8) {
                    WegIcon(kind: .check, size: 16)
                    Text(confirmTitle(ready: ready, open: open.count))
                        .weg(.bodyStrong)
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(ready == 0 ? W.mute : W.ac)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(ready == 0)
            // Früher eigene Fußnote („1 Fahrt braucht noch Angaben …“); jetzt als Hinweis am Knopf.
            .accessibilityHint(waiting == 0 ? "" : (waiting == 1 ? T("inbox.needsInfo.one") : T("inbox.needsInfo.many", waiting)))
        }
        .padding(.horizontal, edge)
        .padding(.top, 12)
        // Mehr Luft über der Menüleiste.
        .padding(.bottom, 20)
        .background(W.bg)
    }

    /// „Alle 3 bestätigen“, wenn alles vollständig ist; sonst „2 vollständige bestätigen“; ohne vollständige Fahrt aus.
    private func confirmTitle(ready: Int, open: Int) -> String {
        if ready == 0 { return T("inbox.confirmNone") }
        if ready == open { return open == 1 ? T("inbox.confirmOne") : T("inbox.confirmAll", open) }
        return T("inbox.confirmReady", ready)
    }

    /// Wisch: sofort aus dem Eingang, ins Buch erst nach 5 Sekunden (bis dahin „Rückgängig“).
    private func classify(_ trip: Trip, _ purpose: Purpose) {
        store.stageClassify(trip, as: purpose)
        Haptics.tick()
        swipeHintSeen = true
    }

    /// „3 eingeordnet · Rückgängig“; neue Einordnung = neue Leiste mit voller Frist.
    private func undoBar(_ edge: CGFloat) -> some View {
        UndoBar(count: store.pending.count) {
            if store.undoPending() > 0 {
                Haptics.tap()
                confirmedCount = nil
            }
        }
        .id(store.pending.since ?? 0)
        .padding(.horizontal, edge)
        .padding(.top, 8)
        .background(W.bg)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

/// Begründung eines Vorschlags in Worten.
enum BasisText {
    /// Kurz für die Liste („gespeicherter Ort“, „in der Arbeitszeit“).
    static func short(_ basis: SuggestionBasis) -> String {
        switch basis {
        case .place: return T("basis.place.short")
        case .homeWork: return T("basis.homeWork.short")
        case .earlierTrip: return T("basis.earlier.short")
        case .inWorkHours: return T("basis.inHours.short")
        case .outsideWorkHours: return T("basis.outHours.short")
        case .noWorkHours: return T("basis.none.short")
        }
    }

    /// Ganzer Satz für „weil: …“ beim Einordnen.
    static func long(_ basis: SuggestionBasis) -> String {
        switch basis {
        case .place(let name): return T("basis.place", name)
        case .homeWork: return T("basis.homeWork")
        case .earlierTrip(let to): return T("basis.earlier", to)
        case .inWorkHours(let a, let b): return T("basis.inHours", a, b)
        case .outsideWorkHours(let a, let b): return T("basis.outHours", a, b)
        case .noWorkHours: return T("basis.none")
        }
    }
}

extension LogbookStore {
    func suggestionBasis(for trip: Trip) -> SuggestionBasis {
        Rules.suggestionBasis(for: trip, history: trips, places: places, workHours: workHours)
    }
}
