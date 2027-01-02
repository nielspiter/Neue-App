import SwiftUI
import Combine
import PhotoCore

/// Startseite. Die Fahrt mit der nächsten Frist als Stück im Band, mit einem Knopf eingetragen; die übrigen offenen sind eine
/// Zeile („2 weitere, 37 km“). Aufgeklappt zeigt sie jede mit ihrem Vorschlag, und erst dort steht „Alle … eintragen“: Niemand
/// bestätigt etwas, das er nicht gesehen hat. Ist alles
/// im Buch, steht dort der Monat als geschlossenes Bild. Je Zustand eine Aussage und ein Hauptknopf.
struct InboxView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(AutoTracker.self) private var tracker
    @Binding var sheet: Sheet?
    /// Springt zu „Mehr“ (Schalter „Fahrten automatisch erkennen“).
    var openMore: () -> Void = {}
    /// Öffnet den Bericht; 0 = laufender Monat, 1 = der davor.
    var openReport: (Int) -> Void = { _ in }
    @State private var explainDeadline = false
    /// Vom Nutzer gewählte Fahrtart der obersten Fahrt (mit ihrer Fahrt, damit sie nicht auf die nächste übergeht).
    @State private var choice: (UUID, Purpose)?
    /// Fahrt, deren Stück sich gerade füllt.
    @State private var booking: UUID?
    @State private var filled = false
    /// … und danach um ein Stück im Band weiterrückt.
    @State private var slid = false
    /// Höhe der Liste; danach richtet sich das Stück der laufenden Fahrt.
    @State private var listHeight: CGFloat = 560
    /// Höhe des festen Knopfs „Fahrt beenden“; „Rückgängig“ steht darüber.
    @State private var stopHeight: CGFloat = 78
    /// Die weiteren offenen Fahrten sind aufgeklappt.
    @State private var showsRest = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: auf der Straße angetippte offene Fahrt; ohne Auswahl die mit der nächsten Frist.
    @State private var picked: UUID?
    /// Neue Gestaltung: Solange eine direkte Antwort („Privat“) eingetragen wird, bleiben Frage und Knöpfe stehen.
    @State private var held: HeldQuestion?
    /// Neue Gestaltung: angetippte Lücke, die gerade erklärt wird, und ob sie danach geschlossen werden soll.
    @State private var explainedGap: LueckenInfo?
    @State private var closesGap: OdometerGap?
    /// Gemessene Höhen der Blöcke im ersten Blick (`FrageMass.spaces`).
    @State private var blocks: [Block: CGFloat] = [:]
    @AppStorage("wb.swipeHintSeen") private var swipeHintSeen = false
    /// Frage „Vor Ablauf der Frist erinnern?“ wurde beantwortet.
    @AppStorage("wb.reminderAsked") private var reminderAsked = false
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @State private var canAskReminder = false
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Neue Gestaltung (`StrassenBild`); in den Bedienungshilfen-Größen bleibt der bisherige Aufbau.
    private var showsRoad: Bool { LookVariant.shown(lookRaw) == .bold && !typeSize.isAccessibilitySize }

    /// Die Frage, wie sie vor einer direkten Antwort stand; `purpose` ist `nil`, wenn es keinen Vorschlag gab.
    private struct HeldQuestion {
        let id: UUID
        let purpose: Purpose?
    }

    /// Blöcke der offenen Fahrt in der neuen Gestaltung, von oben nach unten.
    private enum Block: Hashable {
        case title, stop, strip, answer, due, rest, hint
    }

    var body: some View {
        // Liest den Tageszähler: Bei Tageswechsel rechnen Fristen und Datum neu.
        let _ = store.dayStamp
        let open = store.openTrips
        let state = InboxState(store: store, open: open)
        NavigationStack {
            VStack(spacing: 0) {
                if showsHead(state) { headArea(state).zIndex(1) }
                list(open, state: state)
                    .listStyle(.plain)
                    .listSectionSpacing(0)
                    .scrollContentBackground(.hidden)
                    .environment(\.defaultMinListRowHeight, 1)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
                    // Offene Fahrt in größter Schrift: Fahrzeug, Stände, Angaben, Knopf und Fahrtarten sollen zusammen zu sehen sein.
                    .dynamicTypeSize(...(state.kind == .open ? DynamicTypeSize.accessibility1 : .accessibility2))
                if state.kind == .running { stopButton }
            }
            .overlay(alignment: .bottom) {
                if !undoOnTop(state) { undo(bottom: store.running == nil ? 8 : stopHeight + 8) }
            }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.inbox"))
            .task(id: store.dayStamp) { await checkReminderPermission() }
            .onAppear {
                // Nur für Bildschirmfotos (`-shotPick 2`): die zweite offene Fahrt ist gewählt.
                if let number = WegShot.number("shotPick"), Int(number) <= open.count { picked = open[Int(number) - 1].id }
                // `-shotGapInfo 1`: die Erklärung der ersten Lücke auf der Straße.
                if WegShot.number("shotGapInfo") != nil { explainedGap = firstGap }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange).receive(on: DispatchQueue.main)) { _ in
                lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            }
            .sheet(isPresented: $explainDeadline) {
                DeadlineSheet(open: open)
                    .presentationDetents([.medium, .large])
            }
            .sheet(item: $explainedGap, onDismiss: closeExplainedGap) { info in
                LueckenBlatt(gap: info.gap) { closesGap = info.gap }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    /// Erst wenn die Erklärung zu ist, öffnet sich das Blatt zum Nachtragen.
    private func closeExplainedGap() {
        guard let gap = closesGap else { return }
        closesGap = nil
        sheet = .closing(gap, trips: store.trips, vehicleID: store.drivingVehicleID)
    }

    private var firstGap: LueckenInfo? {
        for case .gap(let gap) in ownRoad { return LueckenInfo(gap: gap) }
        return nil
    }

    /// Neue Gestaltung: Das Fahrzeug steht nur da, wenn es mehrere gibt, noch kein Stand abgelesen ist oder das Buch gerade erst beginnt
    /// (da zeigt es, für welches Auto; am Gerät blind 3:0 besser). Ablesen geht sonst über „Neu“.
    private func showsHead(_ state: InboxState) -> Bool {
        !showsRoad || store.usableVehicles.count > 1 || state.stand == nil || state.kind == .first
    }

    /// Während einer Fahrt ist unten Platz, in den Bedienungshilfen-Größen bleibt der bisherige Aufbau. Ohne Fahrzeugzeile läge die Leiste
    /// oben auf der nächsten Frage; dann steht sie unten, wo die Frist ist.
    private func undoOnTop(_ state: InboxState) -> Bool { showsRoad && state.kind != .running && showsHead(state) }

    // MARK: Kopf

    private func headArea(_ state: InboxState) -> some View {
        head(state)
            // Neue Gestaltung mit mehreren Fahrzeugen: „24 km im Buch“ liegt kurz über Fahrzeug und Stand, unten verdeckte es die Fahrtarten.
            .accessibilityHidden(undoOnTop(state) && !store.pending.isEmpty)
            .overlay(alignment: .top) {
                if undoOnTop(state) { undo(bottom: 0).padding(.top, 4) }
            }
    }

    /// Fahrzeug und Stand (führt zum Ablesen). Eine Fahrt startet über „Neu“ oder, wenn nichts offen ist, mit dem Hauptknopf.
    private func head(_ state: InboxState) -> some View {
        Button { sheet = .odometer } label: {
            Text(vehicleLine(state)).weg(.note).foregroundStyle(W.mute)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("plus.odometer.sub"))
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .wegMargin()
        .padding(.top, typeSize.isAccessibilitySize ? 0 : 8)
        .padding(.bottom, typeSize.isAccessibilitySize ? 0 : 4)
    }

    private func vehicleLine(_ state: InboxState) -> String {
        let name: String = store.drivingVehicle?.name ?? T("vehicle.default")
        guard let stand = state.stand else { return T("odo.header.none") }
        if state.kind == .first { return TripText.vehicle(store.drivingVehicle) }
        return name + ", " + T("report.km", stand.odo)
    }

    private func list(_ open: [Trip], state: InboxState) -> some View {
        List {
            Group {
                if showsRoad, state.kind == .open, let trip = shownTrip(open) {
                    question(trip, open: open, hasHead: showsHead(state))
                } else {
                    title(state).padding(.top, showsHead(state) ? 0 : 10)
                }
                if let problem = problemText {
                    Text(problem).weg(.bodyStrong).foregroundStyle(W.danger)
                        .fixedSize(horizontal: false, vertical: true)
                        .wegMargin()
                        .padding(.top, 14)
                }
                switch state.kind {
                case .running: runningPart(open)
                case .open: if showsRoad { askPart(open, state: state) } else { openPart(open) }
                case .incomplete: if showsRoad { incompleteRoadPart } else { incompletePart }
                case .gaps: gapPart(state.gap)
                case .first: if showsRoad { firstRoadPart(state.stand) } else { firstPart }
                case .done: donePart(state)
                }
                if state.kind == .open || state.kind == .running, !store.incompleteTrips.isEmpty { incompleteList }
                if asksForReminder { reminderQuestion.wegMargin() }
                // Im fertigen Monat der neuen Gestaltung steht die Zeile schon über der Monatswand.
                if showsAutoStatus(state.kind), !(showsRoad && state.kind == .done) { autoStatus.wegMargin() }
                Color.clear.frame(height: store.pending.isEmpty || undoOnTop(state) ? 24 : 88)
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(W.bg)
            .listRowSeparator(.hidden)
        }
    }

    private func title(_ state: InboxState) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(headline(state)).wegTitle()
            // Vor der ersten Fahrt steht der Stand groß in der Startfläche.
            if let line = state.line, state.kind != .first || state.stand == nil {
                if state.kind == .open {
                    Button { explainDeadline = true } label: {
                        // Eine knappe Frist steht kräftig da, eine ferne ruhig.
                        HStack(spacing: 6) {
                            Text(line).weg(state.isPressing ? .noteStrong : .note)
                                .foregroundStyle(state.isPressing ? W.fg : W.mute)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : nil, alignment: .leading)
                            WegChevron()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("inbox.deadline.title"))
                } else {
                    Text(line).wegNote()
                }
            }
        }
        .wegMargin()
        .padding(.top, 4)
        // Über der Straße ist im Bild schon Luft.
        .padding(.bottom, showsRoad ? 0 : 12)
    }

    /// Neue Gestaltung: Fehlt nur einer Fahrt genau eine Angabe, steht sie gleich in der Überschrift („Es fehlt: Reisezweck“).
    private func headline(_ state: InboxState) -> String {
        guard showsRoad, state.kind == .incomplete else { return state.title }
        let list: [Trip] = store.incompleteTrips
        guard list.count == 1, let first = list.first, Rules.missing(first).count == 1 else { return state.title }
        return T("trip.missing", missingWords(first))
    }

    // MARK: Offene Fahrten

    @ViewBuilder
    private func openPart(_ open: [Trip]) -> some View {
        if let first = shownTrip(open) {
            if let stop = stopSuggestion(open) { stopQuestion(stop.first, stop.second).wegMargin() }
            urgentStrip(first, open: open)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) { trailingSwipes(first) }
                .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipes(first) }
            urgentChoice(first)
            if open.count > 1 {
                WegRule().wegMargin()
                restPart(open.filter { $0.id != first.id }, title: TN("inbox.rest", open.count - 1), due: Rules.nextDue(open))
            }
            confirmRow(open, listed: showsRest)
        }
    }

    // MARK: Offene Fahrt als Frage (neue Gestaltung)

    /// Misst einen Block für den ersten Blick.
    private func measured<Content: View>(_ block: Block, _ content: Content) -> some View {
        content.onGeometryChange(for: CGFloat.self) { $0.size.height } action: { blocks[block] = $0 }
    }

    private func question(_ trip: Trip, open: [Trip], hasHead: Bool) -> some View {
        let number: Int = (open.firstIndex { $0.id == trip.id } ?? 0) + 1
        let head = FrageKopf(which: FrageText.which(trip, number: number, of: open.count),
                             question: FrageText.ask(trip, purpose: shownAnswer(trip)))
            .wegMargin()
            .padding(.top, hasHead ? 0 : (isTight ? 10 : 14))
            .padding(.bottom, 2)
        return measured(.title, head)
    }

    /// Straße, Strecke, Antworten und Frist; darunter ruhig die weiteren offenen Fahrten.
    @ViewBuilder
    private func askPart(_ open: [Trip], state: InboxState) -> some View {
        if let first = shownTrip(open) {
            let stop = stopSuggestion(open)
            let space: [Block: CGFloat] = askSpaces(hasStop: stop != nil, hasRest: open.count > 1, isPressing: state.isPressing)
            if let stop { measured(.stop, stopQuestion(stop.first, stop.second).wegMargin()) }
            measured(.strip, urgentStrip(first, open: open))
                .swipeActions(edge: .trailing, allowsFullSwipe: true) { trailingSwipes(first) }
                .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipes(first) }
            // Eine heute oder morgen endende Frist steht vor den Antworten und rückt nie aus dem ersten Blick.
            if let line = state.line, state.isPressing {
                measured(.due, deadlineButton(line, isPressing: true))
            }
            measured(.answer, answerPart(first))
            if let line = state.line, !state.isPressing {
                spacer(space[.due])
                measured(.due, deadlineButton(line, isPressing: false))
            }
            if open.count > 1 {
                spacer(space[.rest])
                WegRule().wegMargin()
                restPart(open.filter { $0.id != first.id }, title: TN("inbox.rest", open.count - 1), due: Rules.nextDue(open))
            }
            spacer(space[.hint])
            measured(.hint, confirmRow(open, listed: showsRest))
        }
    }

    @ViewBuilder
    private func spacer(_ height: CGFloat?) -> some View {
        if let height, height > 0 { Color.clear.frame(height: height).accessibilityHidden(true) }
    }

    /// Der erste Blick endet an einer ganzen Zeile: Frist, weitere Fahrten und Wisch-Hinweis rücken darunter, wenn sie halb abgeschnitten wären.
    private func askSpaces(hasStop: Bool, hasRest: Bool, isPressing: Bool) -> [Block: CGFloat] {
        guard problemText == nil, !showsRest else { return [:] }
        var above: [Block] = hasStop ? [.title, .stop, .strip] : [.title, .strip]
        if isPressing { above.append(.due) }
        above.append(.answer)
        var below: [Block] = isPressing ? [] : [.due]
        if hasRest { below.append(.rest) }
        below.append(.hint)
        let order: [Block] = above + below
        // Noch nicht alles gemessen: nichts verschieben.
        guard above.allSatisfy({ blocks[$0] != nil }) else { return [:] }
        // Linie und eine Zeile von `restPart`.
        let heights: [CGFloat] = order.map { $0 == .rest ? 57 : (blocks[$0] ?? 0) }
        let spaces: [CGFloat] = FrageMass.spaces(heights, movable: above.count, viewport: listHeight)
        return Dictionary(uniqueKeysWithValues: zip(order, spaces))
    }

    /// Welche Fahrtart die Frage nennt; `nil`, wenn keine Regel passt und noch nichts gewählt ist.
    private func shownAnswer(_ trip: Trip) -> Purpose? {
        if let held, held.id == trip.id { return held.purpose }
        if let choice, choice.0 == trip.id { return choice.1 }
        if case .noWorkHours = store.suggestionBasis(for: trip) { return nil }
        return proposal(trip).purpose
    }

    /// „Ja, Arbeitsweg“ und darunter die anderen Antworten. Anlass und Partner einer geschäftlichen Fahrt stehen immer über dem Knopf.
    private func answerPart(_ trip: Trip) -> some View {
        let purpose: Purpose? = shownAnswer(trip)
        return VStack(alignment: .leading, spacing: 0) {
            if let purpose { mainAnswer(trip, purpose) }
            AntwortKnoepfe(purposes: Purpose.allCases.filter { $0 != purpose }) { answer(trip, $0) }
                .disabled(booking != nil)
                .padding(.top, purpose == nil ? 6 : (isTight ? 8 : 10))
        }
        .wegMargin()
        .padding(.top, 4)
        .padding(.bottom, isTight ? 2 : 8)
    }

    /// Geschäftlich oder unvollständig: Über dem Knopf steht eine Zeile mit den Angaben.
    private func showsDetails(_ trip: Trip) -> Bool {
        guard let purpose = shownAnswer(trip) else { return false }
        let next: Trip = Rules.applying(purpose, suggestion: proposal(trip), to: trip)
        return purpose == .business || !Rules.missing(next).isEmpty
    }

    @ViewBuilder
    private func mainAnswer(_ trip: Trip, _ purpose: Purpose) -> some View {
        let next: Trip = Rules.applying(purpose, suggestion: proposal(trip), to: trip)
        let missing: [MissingField] = Rules.missing(next)
        let isComplete: Bool = missing.isEmpty
        if showsDetails(trip) { detailRow(trip, next: next, missing: missing) }
        Button { book(trip, purpose, complete: isComplete) } label: {
            Text(isComplete ? FrageText.yes(purpose) : T("editor.title.complete"))
                .frame(minHeight: isTight ? 38 : 42)
        }
        .buttonStyle(WegButtonStyle())
        .disabled(booking != nil)
        .accessibilityHint(isComplete ? TripText.book(purpose) : "")
        .padding(.top, 8)
    }

    /// Eine andere Antwort. Arbeitsweg und Privat tragen vollständige Fahrten gleich ein (mit „Rückgängig“); geschäftlich und alles, dem noch
    /// etwas fehlt, zeigt zuerst die Angaben.
    private func answer(_ trip: Trip, _ purpose: Purpose) {
        guard booking == nil else { return }
        let next: Trip = Rules.applying(purpose, suggestion: proposal(trip), to: trip)
        let isReady: Bool = purpose != .business && Rules.missing(next).isEmpty && !Rules.odometerProblem(next)
        if isReady { held = HeldQuestion(id: trip.id, purpose: shownAnswer(trip)) }
        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.3)) { choice = (trip.id, purpose) }
        if isReady { book(trip, purpose, complete: true) } else { Haptics.tick() }
    }

    private func deadlineButton(_ line: String, isPressing: Bool) -> some View {
        Button { explainDeadline = true } label: { FristZeile(text: line, isPressing: isPressing) }
            .buttonStyle(.plain)
            .accessibilityHint(T("inbox.deadline.title"))
            .wegMargin()
            .padding(.bottom, 2)
    }

    /// Die Fahrt, um die es geht: in der neuen Gestaltung die angetippte, sonst die mit der nächsten Frist.
    private func shownTrip(_ open: [Trip]) -> Trip? {
        guard showsRoad, let picked, let trip = open.first(where: { $0.id == picked }) else { return open.first }
        return trip
    }

    // MARK: Kurzer Halt

    private func stopSuggestion(_ open: [Trip]) -> (first: Trip, second: Trip)? {
        let waiting = Set(store.pending.trips.map(\.id))
        let booked: [Trip] = store.trips.filter { !waiting.contains($0.id) }
        return Rules.stopSuggestion(open: open, trips: booked, readings: store.readings)
    }

    private func stopQuestion(_ first: Trip, _ second: Trip) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("stop.ask", second.from)).weg(.note).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            WegTextButton(title: T("stop.merge")) {
                if store.merge(first, with: second) { Haptics.success() }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 10)
    }

    /// Die übrigen offenen Fahrten als eine Zeile mit ihren Kilometern; Tippen klappt sie auf und zu.
    @ViewBuilder
    private func restPart(_ trips: [Trip], title: String, due: [Trip]) -> some View {
        let km: Double = trips.reduce(0) { $0 + $1.distance }
        Button {
            withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.25)) { showsRest.toggle() }
            Haptics.tick()
        } label: {
            HStack(spacing: 10) {
                Text(km > 0 ? title + ", " + TripText.km(km) : title).weg(.body).foregroundStyle(W.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.down")
                    .font(.system(.footnote, weight: .semibold))
                    .foregroundStyle(W.mute)
                    .rotationEffect(.degrees(showsRest ? 180 : 0))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(showsRest ? "inbox.rest.hide" : "inbox.rest.show"))
        .wegMargin()
        if showsRest { restRows(trips, due: due) }
    }

    /// Jede weitere offene Fahrt mit ihrem Vorschlag und Wischgesten.
    private func restRows(_ trips: [Trip], due: [Trip]) -> some View {
        ForEach(trips) { trip in
            openRow(trip, due: due)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) { trailingSwipes(trip) }
                .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipes(trip) }
        }
    }

    /// Tage bis zur Frist, wenn sie knapp ist und oben noch nicht genannt wird.
    private func urgentDays(_ trip: Trip, due: [Trip]) -> Int? {
        let days = Rules.daysLeft(trip, now: WegClock.now)
        return days <= 1 && !due.contains { $0.id == trip.id } ? days : nil
    }

    private func proposal(_ trip: Trip) -> (purpose: Purpose, reason: String, partner: String) {
        store.suggestion(for: trip)
    }

    private func selected(_ trip: Trip) -> Purpose {
        if let choice, choice.0 == trip.id { return choice.1 }
        return proposal(trip).purpose
    }

    /// Die Fahrt mit der nächsten Frist: ihr Stück im Band, Strecke und Zeit. Tippen öffnet alle Angaben, ein beschriftetes
    /// Nachbarstück öffnet dessen Fahrt. Nach dem Eintragen liegt das Band schon dort, wo die nächste Fahrt beginnt; deshalb
    /// wird nur noch überblendet.
    private func urgentStrip(_ trip: Trip, open: [Trip]) -> some View {
        let road: StrassenBild? = showsRoad ? self.road(trip, open: open) : nil
        let stands: String? = road == nil ? nil : Self.stands(trip)
        return ZStack(alignment: .top) {
            VStack(alignment: .leading, spacing: isTight ? 6 : 12) {
                if let road { road } else { strip(trip) }
                Button { sheet = .edit(trip) } label: {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(TripText.route(trip)).weg(.tripName).foregroundStyle(W.fg)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            if road == nil {
                                Text(TripText.when(trip)).wegNote()
                            } else if let stands {
                                // Die Zeit steht schon über der Frage.
                                Text(stands).wegNote()
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        // Ohne eigene Zeile für die Angaben zeigt der Pfeil hier, dass sich alles öffnen lässt.
                        if road != nil && !showsDetails(trip) { WegChevron() }
                    }
                    .wegMargin()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(T("inbox.row.hint"))
            }
            .id(trip.id)
            .transition(.opacity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func strip(_ trip: Trip) -> some View {
        let road = store.roadTrips
        // Eine angetippte Fahrtart färbt das Stück sofort; der bloße Vorschlag erst beim Eintragen.
        let purpose: Purpose = selected(trip)
        let picked: Bool = choice?.0 == trip.id
        let isBooking: Bool = booking == trip.id
        let lacks: Bool = !Rules.missing(Rules.applying(purpose, suggestion: proposal(trip), to: trip)).isEmpty
        let around = Rules.roadNeighbours(trip, in: road, readings: store.readings)
        let taps = RoadTaps(main: { sheet = .edit(trip) }, before: opening(around.before), after: opening(around.after))
        return RoadStrip(trip, in: road, readings: store.readings, target: purpose, filled: picked || (filled && isBooking), lacking: lacks,
                         names: true, slides: slid && isBooking, taps: booking == nil ? taps : nil, height: 92)
    }

    // MARK: Straße (neue Gestaltung)

    /// „Kilometerstand 84.259 bis 84.283“ unter der Strecke; auf der Straße stehen nur die Orte. Fehlt ein Stand, der andere mit Namen.
    private static func stands(_ trip: Trip) -> String? {
        switch (trip.odoStart, trip.odoEnd) {
        case let (start?, end?): return T("inbox.stands", start.odo, end.odo)
        case let (start?, nil): return T("field.odoStart") + " " + start.odo
        case let (nil, end?): return T("field.odoEnd") + " " + end.odo
        default: return nil
        }
    }

    /// Die letzten Fahrten als Straße mit ihren Kilometern, an der gefragten Start und Ziel. Der Ausschnitt richtet sich
    /// nach der Fahrt mit der nächsten Frist und bleibt stehen, wenn eine andere gewählt wird: Nur Farbe und Schilder wandern.
    private func road(_ trip: Trip, open: [Trip]) -> StrassenBild {
        let all: [RoadStep] = Rules.road(store.roadTrips, readings: store.readings, vehicleID: trip.vehicleID)
        func place(_ id: UUID?) -> Int? {
            all.firstIndex { step in
                if case .trip(let other) = step { return other.id == id }
                return false
            }
        }
        let own: Int = place(trip.id) ?? 0
        let main: Int = place(open.first?.id) ?? own
        let first: Range<Int> = Rules.roadWindow(count: all.count, anchor: main, before: 1, sections: 6)
        // Liegt die gewählte Fahrt außerhalb, zählt sie.
        let anchor: Int = first.contains(own) ? main : own
        let window: Range<Int> = first.contains(own) ? first : Rules.roadWindow(count: all.count, anchor: own, before: 1, sections: 6)
        let purpose: Purpose = selected(trip)
        let isFilled: Bool = choice?.0 == trip.id || (filled && booking == trip.id)
        let lacks: Bool = !Rules.missing(Rules.applying(purpose, suggestion: proposal(trip), to: trip)).isEmpty
        return StrassenBild(steps: Array(all[window]), anchor: anchor - window.lowerBound, selected: own - window.lowerBound,
                            startsBook: window.lowerBound == 0, hasCar: window.upperBound == all.count,
                            target: isFilled ? purpose : nil, asks: !isFilled || lacks,
                            start: StrassenOrt(place: trip.from, stand: trip.odoStart), end: StrassenOrt(place: trip.to, stand: trip.odoEnd),
                            hint: T("road.select"), holeHint: T("gap.explain.hint"), isRoomy: true,
                            height: FrageMass.roadHeight(screen: UIScreen.main.bounds.height, hasHead: store.usableVehicles.count > 1)) { step in
            guard booking == nil else { return }
            if case .gap(let gap) = step {
                explainedGap = LueckenInfo(gap: gap)
                return
            }
            if case .trip(let other) = step, other.id != trip.id, open.contains(where: { $0.id == other.id }) {
                picked = other.id
                Haptics.tick()
            } else {
                opening(step)?()
            }
        }
    }

    /// Öffnet die Fahrt oder Lücke neben der gezeigten; `nil`, wo die Straße noch frei ist.
    private func opening(_ step: RoadStep?) -> (() -> Void)? {
        guard let step else { return nil }
        return {
            switch step {
            case .gap(let gap):
                sheet = .closing(gap, trips: store.trips, vehicleID: store.drivingVehicleID)
            case .trip(let trip):
                // Gerade erst eingetragen: jetzt ins Buch, damit das Blatt den gültigen Stand zeigt.
                if store.pending.contains(trip.id) { store.commitPending() }
                sheet = .edit(store.trips.first { $0.id == trip.id } ?? trip)
            }
        }
    }

    /// Angaben prüfen, eintragen. Der Knopf nennt die vorgeschlagene Fahrtart, darunter stehen nur die beiden anderen. Fehlt eine
    /// Pflichtangabe, nennt der Knopf keine Fahrtart; dann stehen alle drei da.
    private func urgentChoice(_ trip: Trip) -> some View {
        let purpose: Purpose = selected(trip)
        let next = Rules.applying(purpose, suggestion: proposal(trip), to: trip)
        let missing: [MissingField] = Rules.missing(next)
        let large: Bool = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            detailRow(trip, next: next, missing: missing)
            Button(missing.isEmpty ? TripText.book(purpose) : T("editor.title.complete")) { book(trip, purpose, complete: missing.isEmpty) }
                .buttonStyle(WegButtonStyle())
                .disabled(booking != nil)
                .padding(.top, 10)
            PurposePicker(selected: purpose, othersOnly: missing.isEmpty) { picked in
                withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.3)) { choice = (trip.id, picked) }
                Haptics.tick()
            }
            .disabled(booking != nil)
            .padding(.top, 12)
        }
        .wegMargin()
        .padding(.top, large ? 4 : 12)
        .padding(.bottom, 16)
    }

    /// „Kundentermin, Meier GmbH“ oder was noch fehlt; ohne solche Angaben der Grund des Vorschlags. Ausführlich steht der
    /// Grund immer beim Einordnen.
    private func detailRow(_ trip: Trip, next: Trip, missing: [MissingField]) -> some View {
        let business: Bool = next.purpose == .business
        let words: String = [next.reason.trimmed, next.partner.trimmed].filter { !$0.isEmpty }.joined(separator: ", ")
        let gap: String = missing.map { T($0.titleKey) }.joined(separator: ", ")
        let hasWords: Bool = business && !words.isEmpty
        // Neben Reisezweck und Partner nur das Datum der früheren Fahrt, von der beides stammt.
        let suggested: Bool = selected(trip) == proposal(trip).purpose
        let origin: String = !suggested ? "" : (hasWords ? earlierText(trip) ?? "" : originText(trip))
        return Button {
            // Neue Gestaltung: eine selbst gewählte Fahrtart gilt auch beim Ändern der Angaben.
            let isChosen: Bool = showsRoad && choice?.0 == trip.id
            if missing.isEmpty && !isChosen { sheet = .edit(trip) } else { sheet = .classify(trip, selected(trip)) }
        } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    if !missing.isEmpty {
                        Text(gap).weg(.body).foregroundStyle(W.fg)
                    } else if hasWords {
                        Text(words).weg(.body).foregroundStyle(W.fg)
                    }
                    if missing.isEmpty && !origin.isEmpty { Text(origin).weg(.note).foregroundStyle(W.mute) }
                    if missing.isEmpty && origin.isEmpty && !hasWords {
                        Text(T("classify.allDetails")).weg(.body).foregroundStyle(W.fg)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !missing.isEmpty { MissTag() }
                WegChevron()
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("inbox.row.hint"))
    }

    /// „wie am 3. Dezember“, wenn der Vorschlag von einer früheren Fahrt stammt.
    private func earlierText(_ trip: Trip) -> String? {
        guard case .earlierTrip = store.suggestionBasis(for: trip),
              let last = Rules.earlierTrip(for: trip, history: store.trips) else { return nil }
        return T("basis.earlier.date", last.localStart.dayMonthName)
    }

    /// „wie am 3. Dezember“, sonst der kurze Grund des Vorschlags.
    private func originText(_ trip: Trip) -> String {
        earlierText(trip) ?? T("inbox.suggestion", BasisText.short(store.suggestionBasis(for: trip)))
    }

    /// Eine weitere offene Fahrt mit allem, was „Alle … eintragen“ ins Buch schriebe: Fahrtart, bei geschäftlichen auch
    /// Reisezweck und Partner. Fehlt etwas, steht es gelb dabei; dann bleibt die Fahrt offen. Tippen öffnet das Einordnen.
    private func openRow(_ trip: Trip, due: [Trip]) -> some View {
        let purpose: Purpose = selected(trip)
        let next: Trip = Rules.applying(purpose, suggestion: proposal(trip), to: trip)
        let missing: [MissingField] = Rules.missing(next)
        let words: [String] = purpose == .business ? [next.reason.trimmed, next.partner.trimmed].filter { !$0.isEmpty } : []
        let lacks: String? = missing.isEmpty ? nil : T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", "))
        let urgent: String? = urgentDays(trip, due: due).map { DueText.short($0) }
        let odometer: String? = Rules.odometerProblem(next) ? T("wait.odo") : nil
        let notes: [String] = [lacks, odometer, urgent].compactMap { $0 }
        return Button { sheet = .edit(trip) } label: {
            TripRow(trip: trip, detail: trip.localStart.dayWord + ", " + T("inbox.ask", T(purpose.titleKey)),
                    extra: words.isEmpty ? nil : words.joined(separator: ", "),
                    note: notes.isEmpty ? nil : notes.joined(separator: ", "))
                .wegMargin()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("inbox.row.hint"))
    }

    /// Alles Vollständige auf einmal, genau wie darüber gezeigt (auch eine oben geänderte Fahrtart gilt), mit „Rückgängig“;
    /// nur ab zwei Fahrten und nur, wenn alle aufgeklappt sind (`listed`). Darunter bis zum ersten Mal der Wisch-Hinweis.
    @ViewBuilder
    private func confirmRow(_ open: [Trip], listed: Bool) -> some View {
        let chosen: [UUID: Purpose] = choice.map { [$0.0: $0.1] } ?? [:]
        let ready = store.readyToConfirm(chosen: chosen).ready.count
        VStack(alignment: .leading, spacing: 0) {
            if listed && ready > 1 {
                WegTextButton(title: ready < open.count ? T("inbox.confirmReady", ready)
                              : (ready == 2 ? T("inbox.confirmBoth") : T("inbox.confirmAll", ready))) {
                    // Ins Buch erst nach 5 Sekunden (`LogbookStore.stageConfirmAll`).
                    withAnimation(.easeInOut(duration: 0.35)) {
                        if store.stageConfirmAll(chosen: chosen).staged > 0 { Haptics.success() }
                        choice = nil
                    }
                }
                .disabled(booking != nil)
            }
            if !swipeHintSeen { Text(T("classify.swipeHint")).wegNote().padding(.top, 6) }
        }
        .wegMargin()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func trailingSwipes(_ trip: Trip) -> some View {
        Button { classify(trip, .privat) } label: { Text(T("purpose.privat")) }.tint(Color(hex: 0x5D6472))
        Button { classify(trip, .commute) } label: { Text(T("purpose.commute")) }.tint(Color(hex: 0x3D5FB8))
    }

    private func leadingSwipes(_ trip: Trip) -> some View {
        Button { classify(trip, .business) } label: { Text(T("purpose.business")) }.tint(Color(hex: 0x1F4FD8))
    }

    // MARK: Unterwegs

    @ViewBuilder
    private func runningPart(_ open: [Trip]) -> some View {
        if let running = store.running {
            let around = Rules.roadAround(running, in: store.roadTrips, readings: store.readings)
            let before: [RoadStep] = showsRoad ? roadBefore(running) : []
            TimelineView(.everyMinute) { _ in
                let minutes: Int = max(Int(WegClock.now.timeIntervalSince(running.start) / 60), 0)
                if before.isEmpty {
                    RoadRunning(before: around.before, beforeKm: around.beforeKm, from: running.from.trimmed,
                                label: T("inbox.minutes", minutes), stand: running.odoStart, height: runningHeight)
                } else {
                    runningRoad(running, before: before, label: T("inbox.minutes", minutes))
                }
            }
            .padding(.bottom, 16)
            if !open.isEmpty {
                WegRule().wegMargin()
                restPart(open, title: TN("inbox.head.open", open.count), due: [])
                confirmRow(open, listed: showsRest)
            }
        }
    }

    /// Was vor der laufenden Fahrt auf der Straße liegt; leer vor der ersten Fahrt des Buchs.
    private func roadBefore(_ running: Trip) -> [RoadStep] {
        let others: [Trip] = store.roadTrips.filter { $0.id != running.id }
        let all: [RoadStep] = Rules.road(others + [running], readings: store.readings, vehicleID: running.vehicleID)
        return Array(all.prefix { step in
            if case .trip(let trip) = step { return trip.id != running.id }
            return true
        })
    }

    /// Neue Gestaltung: das Auto auf dem Stück, das gerade gefahren wird, am Anfang der Ort; darunter groß die Zeit.
    private func runningRoad(_ running: Trip, before all: [RoadStep], label: String) -> some View {
        let window: Range<Int> = Rules.roadBeforeRunning(count: all.count)
        let steps: [RoadStep] = Array(all[window])
        let from: String = running.from.trimmed
        let stand: String = running.odoStart.map { T("field.odoStart") + " " + $0.odo } ?? ""
        let words: String = [from.isEmpty ? "" : T("field.from") + " " + from, stand].filter { !$0.isEmpty }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 4) {
            StrassenBild(steps: steps, anchor: steps.count, startsBook: window.lowerBound == 0,
                         running: StrassenOrt(place: running.from, stand: running.odoStart)) { step in
                opening(step)?()
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(label).weg(.display).foregroundStyle(W.acText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if !words.isEmpty { Text(words).wegNote() }
            }
            .wegMargin()
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }

    /// Das Stück füllt die Seite, lässt aber Platz für Titel, die Zeile der offenen Fahrten und den Rand.
    private var runningHeight: CGFloat { min(max(listHeight - 200, 250), 380) }

    /// „Fahrt beenden“ steht fest über der Leiste, in Reichweite des Daumens.
    private var stopButton: some View {
        Button(T("plus.record.stop")) { sheet = .record }
            .buttonStyle(WegButtonStyle())
            .wegMargin()
            .padding(.vertical, 12)
            .background(W.bg)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { stopHeight = $0 }
    }

    // MARK: Fehlende Angaben

    /// Nichts offen, aber eingeordneten Fahrten fehlt noch etwas: die älteste oben, mit eigenem Knopf.
    @ViewBuilder
    private var incompletePart: some View {
        let list = store.incompleteTrips
        if let first = list.first {
            RoadStrip(first, in: store.roadTrips, readings: store.readings)
            VStack(alignment: .leading, spacing: 2) {
                Text(TripText.route(first)).weg(.tripName).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                Text(TripText.when(first)).wegNote()
                HStack(spacing: 8) {
                    Text(missingWords(first)).weg(.body).foregroundStyle(W.fg)
                    MissTag()
                }
                .padding(.top, 12)
                Button(T("editor.title.complete")) { sheet = .complete(first) }
                    .buttonStyle(WegButtonStyle())
                    .padding(.top, 16)
            }
            .wegMargin()
            .padding(.top, 12)
            .padding(.bottom, 24)
            ForEach(list.dropFirst()) { incompleteRow($0) }
        }
    }

    /// Neue Gestaltung: die Fahrt als gelbes Stück der Straße; darunter zuerst, was fehlt, dann, was schon im Buch steht.
    @ViewBuilder
    private var incompleteRoadPart: some View {
        let list: [Trip] = store.incompleteTrips
        if let first = list.first {
            incompleteRoad(first)
            VStack(alignment: .leading, spacing: 0) {
                Text(TripText.route(first)).weg(.tripName).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                Text(TripText.when(first)).wegNote()
                VStack(spacing: 0) {
                    ForEach(Rules.missing(first), id: \.self) { missingRow($0, of: first) }
                    presentRows(first)
                }
                .padding(.top, 8)
                Button(T("editor.title.complete")) { sheet = .complete(first) }
                    .buttonStyle(WegButtonStyle())
                    .padding(.top, 14)
            }
            .wegMargin()
            .padding(.top, 4)
            .padding(.bottom, 20)
            ForEach(list.dropFirst()) { incompleteRow($0) }
        }
    }

    @ViewBuilder
    private func incompleteRoad(_ trip: Trip) -> some View {
        let all: [RoadStep] = Rules.road(store.roadTrips, readings: store.readings, vehicleID: trip.vehicleID)
        let place: Int? = all.firstIndex { step in
            if case .trip(let other) = step { return other.id == trip.id }
            return false
        }
        if let place {
            let window: Range<Int> = Rules.roadWindow(count: all.count, anchor: place)
            let own: Int = place - window.lowerBound
            StrassenBild(steps: Array(all[window]), anchor: own, selected: own, startsBook: window.lowerBound == 0,
                         hasCar: window.upperBound == all.count, asks: true,
                         start: StrassenOrt(place: trip.from, stand: trip.odoStart), end: StrassenOrt(place: trip.to, stand: trip.odoEnd)) { step in
                if case .trip(let other) = step, other.purpose != nil, !Rules.missing(other).isEmpty {
                    sheet = .complete(other)
                } else {
                    opening(step)?()
                }
            }
        } else {
            RoadStrip(trip, in: store.roadTrips, readings: store.readings).padding(.vertical, 12)
        }
    }

    private func missingRow(_ field: MissingField, of trip: Trip) -> some View {
        Button { sheet = .complete(trip) } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous).fill(W.ac2)
                        .frame(width: 20, height: 20)
                        .accessibilityHidden(true)
                    Text(T(field.titleKey)).weg(.bodyStrong).foregroundStyle(W.fg)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    MissTag()
                }
                .frame(minHeight: 46)
                WegRule()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("trip.missing", T(field.titleKey)))
    }

    /// Was schon eingetragen ist, mit Haken. Sind beide Tachostände da, stehen sie in einer Zeile.
    @ViewBuilder
    private func presentRows(_ trip: Trip) -> some View {
        let fields: [MissingField] = Rules.present(trip)
        if fields.contains(.reason) { presentRow(T("field.reason"), trip.reason.trimmed) }
        if fields.contains(.partner) { presentRow(T("field.partner"), trip.partner.trimmed) }
        if let start = trip.odoStart, let end = trip.odoEnd {
            presentRow(T("incomplete.odo"), T("range", start.odo, end.odo))
        } else if let start = trip.odoStart {
            presentRow(T("field.odoStart"), start.odo)
        } else if let end = trip.odoEnd {
            presentRow(T("field.odoEnd"), end.odo)
        }
    }

    private func presentRow(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark")
                    .font(.system(.footnote, weight: .bold))
                    .foregroundStyle(W.acText)
                    .frame(width: 20)
                    .accessibilityHidden(true)
                Text(title).weg(.body).foregroundStyle(W.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(value).weg(.note).foregroundStyle(W.mute)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(minHeight: 46)
            WegRule()
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var incompleteList: some View {
        let list = store.incompleteTrips
        Text(TN("inbox.incomplete.title", list.count)).wegSection().wegMargin().padding(.top, 22)
        ForEach(list) { incompleteRow($0) }
    }

    private func missingWords(_ trip: Trip) -> String {
        Rules.missing(trip).map { T($0.titleKey) }.joined(separator: ", ")
    }

    /// Eingeordnet, aber noch nicht vollständig: Tippen öffnet die fehlenden Angaben.
    private func incompleteRow(_ trip: Trip) -> some View {
        Button { sheet = .complete(trip) } label: {
            TripRow(trip: trip, detail: trip.localStart.dayWord + ", " + (trip.purpose.map { T($0.titleKey) } ?? ""),
                    note: T("trip.missing", missingWords(trip)))
                .wegMargin()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Nichts offen

    /// Im laufenden Monat fehlen Kilometer: das Loch im Band und der Weg, es zu schließen.
    @ViewBuilder
    private func gapPart(_ gap: OdometerGap?) -> some View {
        if let gap {
            let around = Rules.roadAround(gapFrom: gap.fromKm, to: gap.toKm, in: store.roadTrips, readings: store.readings,
                                          vehicleID: store.drivingVehicleID)
            if showsRoad, let index = gapPlace(gap) {
                gapRoad(gap, at: index)
            } else {
                RoadStrip(before: around.before, main: .hole, after: around.after, label: TripText.km(gap.km), km: gap.km,
                          start: gap.fromKm, end: gap.toKm, beforeKm: around.beforeKm, afterKm: around.afterKm)
            }
            if !gap.tripIDs.isEmpty || gap.mayBeMeasuring { Text(ReportBuilder.gapText(gap)).wegNote().wegMargin().padding(.top, 12) }
            Button(Sheet.closingTitle(gap)) { sheet = .closing(gap, trips: store.trips, vehicleID: store.drivingVehicleID) }
                .buttonStyle(WegButtonStyle())
                .wegMargin()
                .padding(.top, 20)
                .padding(.bottom, 16)
        }
    }

    private var ownRoad: [RoadStep] {
        Rules.road(store.roadTrips, readings: store.readings, vehicleID: store.drivingVehicleID)
    }

    private func gapPlace(_ gap: OdometerGap) -> Int? {
        ownRoad.firstIndex { step in
            if case .gap(let other) = step { return other.fromKm == gap.fromKm && other.toKm == gap.toKm }
            return false
        }
    }

    /// Neue Gestaltung: die Lücke in der Straße, an beiden Enden der Ort; darunter die Stände und von wann bis wann sie liegt.
    private func gapRoad(_ gap: OdometerGap, at index: Int) -> some View {
        let all: [RoadStep] = ownRoad
        let window: Range<Int> = Rules.roadWindow(count: all.count, anchor: index)
        let ends = Rules.gapHint(from: gap.fromKm, to: gap.toKm, trips: store.roadTrips, readings: store.readings,
                                 vehicleID: store.drivingVehicleID, activeID: store.drivingVehicleID)
        let from: Date = Trip.local(Date(timeIntervalSince1970: gap.fromTime), zone: gap.zone)
        return VStack(alignment: .leading, spacing: 2) {
            StrassenBild(steps: Array(all[window]), anchor: index - window.lowerBound, selected: index - window.lowerBound,
                         startsBook: window.lowerBound == 0, hasCar: window.upperBound == all.count,
                         start: StrassenOrt(place: ends.start, stand: gap.fromKm), end: StrassenOrt(place: ends.end, stand: gap.toKm)) { step in
                opening(step)?()
            }
            .padding(.bottom, 8)
            Group {
                Text(T("range", gap.fromKm.odo, gap.toKm.odo)).weg(.tripName).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("gap.between", from.dayMonthName, gap.localEnd.dayMonthName)).wegNote()
            }
            .wegMargin()
        }
    }

    /// Neue Gestaltung: die letzten Fahrten als Straße.
    private func doneRoad(_ month: BookMonth) -> some View {
        let all: [RoadStep] = ownRoad
        let window: Range<Int> = Rules.roadEnd(count: all.count)
        let shown: [RoadStep] = Array(all[window])
        // Etwas flacher, damit auf großen iPhones auch „Fahrten automatisch erkennen“ ins erste Bild passt.
        let height: CGFloat = max(StrassenBild.height - 50, min(StrassenBild.height, 214))
        return StrassenBild(steps: shown, anchor: min(1, max(shown.count - 1, 0)), startsBook: window.lowerBound == 0, height: height) { step in
            opening(step)?()
        }
        // Rechts oben ist nie Straße.
        .overlay(alignment: .topTrailing) {
            if let count = Rules.lastTrips(shown, monthKm: month.km) {
                Text(TN("road.last", count)).weg(.note).foregroundStyle(W.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: 190, alignment: .trailing)
                    .padding(.top, 4)
                    .padding(.trailing, W.margin)
                    .allowsHitTesting(false)
            }
        }
        .padding(.horizontal, -W.margin)
    }

    /// Die Fahrtarten unter der Summe, die sie zusammen ergeben; auch die Farben, die nur in den gezeigten Fahrten vorkommen.
    private func doneLegend(_ month: BookMonth) -> some View {
        let all: [RoadStep] = ownRoad
        let shown: [RoadKind] = all[Rules.roadEnd(count: all.count)].map(\.kind)
        return StrassenLegende(kinds: month.parts.map(\.kind) + shown, km: Rules.purposeKm(month.parts, total: month.km))
    }

    /// Alles im Buch: jede Fahrt des Monats in einem geschlossenen Bild, die Summe groß und der Weg zum PDF. Hat der laufende
    /// Monat noch keine Fahrt, steht hier der letzte; dann ist sein PDF die Hauptsache.
    @ViewBuilder
    private func donePart(_ state: InboxState) -> some View {
        let month: BookMonth? = state.month
        let isOver: Bool = (month?.back ?? 0) > 0
        VStack(alignment: .leading, spacing: 0) {
            if let month {
                // Gerade wurde die letzte Fahrt eingetragen: Das Bild schließt sich Reihe für Reihe.
                if showsRoad { doneRoad(month) } else { RoadWall(parts: month.parts, closes: !store.pending.isEmpty && !reduceMotion) }
                VStack(alignment: .leading, spacing: 0) {
                    monthSum(month, words: T(state.isSeamless ? "inbox.month.closed" : "inbox.inMonth", month.date.monthName))
                    if !month.differenceKm.isEmpty {
                        Text(T("report.difference") + ": " + ReportBuilder.differenceValue(month.differenceKm)).wegNote().padding(.top, 4)
                    }
                }
                .accessibilityElement(children: .combine)
                .padding(.top, showsRoad ? 10 : 14)
                if showsRoad { doneLegend(month).padding(.top, 8) }
            }
            if let trip = state.deviating {
                WegRow(T("inbox.deviating"), sub: trip.localStart.dayYear + ", " + TripText.deviation(trip, store: store)) {
                    sheet = .deviations(nil, T("inbox.differences.all"), vehicleID: store.drivingVehicleID)
                }
                .padding(.top, 8)
            }
            if let text = state.checkedTripsText {
                WegRow(text) { sheet = .deviations(nil, T("inbox.differences.all"), vehicleID: store.drivingVehicleID) }.padding(.top, 8)
            }
            if state.hasDifferences {
                WegRow(T("inbox.differences"), sub: state.checkedText) {
                    sheet = .differences(nil, T("inbox.differences.all"), vehicleID: store.drivingVehicleID)
                }
                .padding(.top, 8)
            }
            if state.plateMissing { WegRow(T("report.needs.plate")) { openReport(0) }.padding(.top, 8) }
            if state.needsReading { WegRow(T("inbox.read")) { sheet = .odometer }.padding(.top, 8) }
            Button(T("plus.record")) { sheet = .record }
                .buttonStyle(WegButtonStyle(kind: isOver ? .soft : .main))
                .padding(.top, isTight ? 14 : (showsRoad ? 16 : 22))
            // Der Bericht bietet den laufenden Monat und zwei davor an.
            if let month, month.back <= 2 {
                Button(T("inbox.month.pdf", month.date.monthName.capitalizedFirst)) { openReport(month.back) }
                    .buttonStyle(WegButtonStyle(kind: isOver ? .main : .soft))
                    .padding(.top, 10)
            }
            if showsRoad { autoStatus.padding(.top, 4) }
            // Neue Gestaltung: Unter den Knöpfen bleibt der ganze Monat zu sehen; die Straße zeigt nur seine letzten Fahrten.
            if showsRoad, let month {
                Text(month.date.monthName.capitalizedFirst).wegSection().padding(.top, 28).padding(.bottom, 10)
                RoadWall(parts: month.parts, closes: !store.pending.isEmpty && !reduceMotion)
            }
        }
        .wegMargin()
        .padding(.top, 4)
        .padding(.bottom, 12)
    }

    /// Neue Gestaltung auf dem iPhone SE: Beide Knöpfe sollen ganz über der Leiste stehen.
    private var isTight: Bool { showsRoad && UIScreen.main.bounds.height < 700 }

    /// Die Summe groß, darunter der Monat; auf dem iPhone SE kleiner und, wenn es passt, in einer Zeile.
    @ViewBuilder
    private func monthSum(_ month: BookMonth, words: String) -> some View {
        let sum: String = T("report.km", month.km.kmShort)
        if isTight {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(sum).weg(.screenTitle).foregroundStyle(W.fg).fixedSize()
                    Text(words).weg(.section).foregroundStyle(W.fg).fixedSize()
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(sum).weg(.screenTitle).foregroundStyle(W.fg).lineLimit(1).minimumScaleFactor(0.5)
                    Text(words).wegSection()
                }
            }
        } else {
            Text(sum).weg(.display).foregroundStyle(W.fg)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(words).wegSection()
        }
    }

    /// Vor der ersten Fahrt: die freie Straße ab dem ersten Stand ist die Startfläche; darunter, was die drei Zeichen bedeuten.
    private var firstPart: some View {
        VStack(alignment: .leading, spacing: 0) {
            RoadStart(before: nil, stand: store.startStand(vehicleID: store.drivingVehicleID)) { sheet = .record }
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 14) {
                    legend(.open, T("legend.open"))
                    legend(nil, T("legend.booked"))
                    legend(.hole, T("legend.hole"))
                }
                .padding(.top, 26)
                .padding(.bottom, 18)
                WegRule()
                WegRow(T("plus.manual")) { sheet = .newTrip }
            }
            .wegMargin()
        }
    }

    /// Neue Gestaltung vor der ersten Fahrt: groß das Auto am Anfang der leeren Straße, darunter der Stand, mit dem das Buch beginnt, und der
    /// Knopf. Was die Farben bedeuten und welche Frist gilt, steht dort, wo sie vorkommen.
    private func firstRoadPart(_ known: Double?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            StrassenBild(steps: [], anchor: 0, height: Strasse.freshHeight(screen: UIScreen.main.bounds.size)) { _ in }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                if let stand = known { firstStand(stand) }
                Button(T("plus.record")) { sheet = .record }
                    .buttonStyle(WegButtonStyle())
                    .padding(.top, isTight ? 8 : 12)
                    .padding(.bottom, isTight ? 8 : 18)
                WegRule()
                WegRow(T("plus.manual")) { sheet = .newTrip }
            }
            .wegMargin()
        }
    }

    private func firstStand(_ stand: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("first.begins")).weg(.note).foregroundStyle(W.mute)
            Text(T("report.km", stand.odo)).weg(isTight ? .price : .display).foregroundStyle(W.fg)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func legend(_ kind: RoadKind?, _ text: String) -> some View {
        HStack(spacing: 14) {
            RoadMark(kind: kind, width: 44, height: 22).frame(width: 50, alignment: .leading)
            Text(text).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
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

    private var asksForReminder: Bool {
        canAskReminder && remindersOn && !reminderAsked && !store.trips.isEmpty
    }

    /// Erst fragen, wenn es etwas zu erinnern gibt. Danach kommt die Systemabfrage von iOS.
    private var reminderQuestion: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("reminder.ask.title")).weg(.bodyStrong).foregroundStyle(W.fg)
            Text(T("reminder.ask.text")).weg(.note).foregroundStyle(W.mute)
            FlowLayout(spacing: 24) {
                WegTextButton(title: T("reminder.ask.yes")) {
                    Task {
                        let allowed = await Reminders.requestPermission()
                        reminderAsked = true
                        if allowed { store.planReminders() }
                    }
                }
                WegTextButton(title: T("auto.explain.later")) { reminderAsked = true }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 22)
    }

    private func checkReminderPermission() async {
        let promise: Reminders.Promise = await Reminders.promise()
        if case .ifAllowed = promise { canAskReminder = true } else { canAskReminder = false }
    }

    private var autoState: AutoLine {
        Rules.autoLine(enabled: tracker.enabled, isOn: tracker.isOn, driving: tracker.isDriving, trips: store.trips)
    }

    private var autoWarning: AutoWarning? {
        Rules.autoWarning(enabled: tracker.enabled, hasAccess: tracker.hasAccess, permission: tracker.permission, lowPower: lowPower)
    }

    /// Automatik-Zeile: bei leerem Eingang immer, sonst nur bei einer Störung oder laufender Erkennung.
    private func showsAutoStatus(_ kind: InboxState.Kind) -> Bool {
        if autoWarning != nil { return true }
        if kind == .first || kind == .done || kind == .gaps { return true }
        switch autoState {
        case .blocked, .driving: return true
        default: return false
        }
    }

    /// „Fahrten automatisch erkennen … aus“; Tippen führt zu Mehr.
    private var autoStatus: some View {
        let value: String
        var sub: String?
        switch autoState {
        case .off: value = T("toggle.off")
        case .blocked: value = T("inbox.auto.blocked")
        case .driving: value = T("inbox.auto.driving")
        case .on(let last):
            value = T("toggle.on")
            sub = last.map { T("auto.status.last", Date(timeIntervalSince1970: $0).dayAndTimeInside) }
        }
        return VStack(alignment: .leading, spacing: 4) {
            WegRow(T("more.auto"), sub: sub, value: value, line: false) { openMore() }
            if let warning = autoWarning {
                WegWarning(T(warning.textKey))
                // Die iOS-Seite der App hilft nur beim Standort, nicht beim Stromsparen.
                if warning != .lowPower { SystemSettingsButton() }
            }
        }
    }

    @ViewBuilder
    private func undo(bottom: CGFloat) -> some View {
        if !store.pending.isEmpty {
            UndoBar(trips: store.pending.trips) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    if store.undoPending() > 0 { Haptics.tap() }
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, bottom)
            .transition(.opacity)
        }
    }

    // MARK: Einordnen

    /// Vollständig: das Stück füllt sich mit seiner Farbe, dann rückt es ins Band (mit „Rückgängig“). Bei „Bewegung reduzieren“
    /// wechselt nur die Farbe. Fehlt etwas: das Blatt an der Fehlstelle.
    private func book(_ trip: Trip, _ purpose: Purpose, complete: Bool) {
        guard complete, !Rules.odometerProblem(trip) else {
            sheet = .classify(trip, purpose)
            return
        }
        guard booking == nil else { return }
        booking = trip.id
        Haptics.success()
        withAnimation(.easeInOut(duration: reduceMotion ? 0.2 : 0.45)) { filled = true }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: reduceMotion ? 250_000_000 : 480_000_000)
            if !reduceMotion && !showsRoad {
                withAnimation(.easeInOut(duration: 0.4)) { slid = true }
                try? await Task.sleep(nanoseconds: 420_000_000)
            }
            withAnimation(.easeInOut(duration: 0.25)) {
                store.stageClassify(trip, as: purpose)
                choice = nil
                booking = nil
                filled = false
                slid = false
                held = nil
            }
        }
    }

    /// Wisch: sofort aus dem Eingang, ins Buch erst nach 5 Sekunden (bis dahin „Rückgängig“).
    private func classify(_ trip: Trip, _ purpose: Purpose) {
        store.stageClassify(trip, as: purpose)
        Haptics.tick()
        swipeHintSeen = true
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
}

/// Was die Startseite sagt. Reihenfolge: laufende Fahrt, offene Fahrten, fehlende Angaben, Lücken im Monat, fertig.
@MainActor
struct InboxState {
    enum Kind: Equatable, Sendable {
        case running, open, incomplete, gaps, first, done
    }

    let kind: Kind
    let title: String
    let line: String?
    /// Die nächste Frist endet heute oder morgen oder ist vorbei.
    let isPressing: Bool
    /// Älteste Lücke im laufenden Monat, wenn sonst nichts offen ist.
    let gap: OdometerGap?
    let stand: Double?
    /// Nichts offen, aber seit der letzten Fahrt nicht abgelesen: Der Weg zum Ablesen steht mit da.
    private(set) var needsReading = false
    /// Unterschiede zum Tacho, offene oder bestätigte: Der Weg dorthin steht mit da.
    private(set) var hasDifferences = false
    /// Zahl der als Messabweichung bestätigten Abschnitte und Fahrten.
    private(set) var checked = 0
    /// Fahrten mit der Angabe „Tacho stimmt, Messung war ungenau“, mit der Summe in Kilometern.
    private(set) var checkedTripsText: String?
    /// Was davon geprüft ist, mit der Summe in Kilometern.
    private(set) var checkedText: String?
    /// Die jüngste Fahrt, deren Tacho deutlich von den gemessenen Kilometern abweicht.
    private(set) var deviating: Trip?
    /// Auch das Kennzeichen steht in der Prüfliste.
    private(set) var plateMissing = false
    /// „lückenlos“ unter dem Bild: nie, solange irgendwo im Buch eine Messabweichung nur bestätigt ist.
    private(set) var isSeamless = false
    /// Der Monat im Bild, wenn nichts offen ist.
    private(set) var month: BookMonth?

    init(store: LogbookStore, open: [Trip], now: Date = WegClock.now) {
        let vehicleID = store.drivingVehicleID
        stand = store.suggestedOdoStart(vehicleID: vehicleID)
        let incomplete = store.incompleteTrips.count
        let mine = store.trips.filter { !$0.deleted && $0.vehicleID == vehicleID }
        let gaps = Rules.gaps(mine, readings: store.readings, vehicleID: vehicleID, startingInMonthOf: now, checks: store.checks)
        var first: OdometerGap?
        isPressing = open.first.map { Rules.daysLeft($0, now: now) <= 1 } ?? false
        if let running = store.running {
            kind = .running
            title = T("inbox.head.running", running.start.timeShort)
            line = T("inbox.running.text")
        } else if !open.isEmpty {
            kind = .open
            title = TN("inbox.head.open", open.count)
            line = DueText.line(open, now: now)
        } else if incomplete > 0 {
            kind = .incomplete
            title = TN("inbox.incomplete.title", incomplete)
            line = nil
        } else if let gap = gaps.first {
            kind = .gaps
            // Kann es ein Messfehler sein, fehlt vielleicht gar keine Fahrt.
            title = T(gap.mayBeMeasuring ? "gap.maybe.title" : "gap.title", gap.km.kmShort)
            line = gaps.count > 1 ? TN("trips.gaps", gaps.count) : T(gap.mayBeMeasuring ? "gap.maybe.line" : "inbox.head.gaps")
            first = gap
        } else if mine.isEmpty {
            kind = .first
            title = T("inbox.head.first")
            line = stand.map { T("inbox.first.text", $0.odo) } ?? T("inbox.empty.message")
        } else {
            kind = .done
            // Eingeordnet heißt noch nicht vollständig: „Alles im Buch“ nur, wenn der Tacho es belegt.
            let book: BookState = Rules.bookState(store.roadTrips, readings: store.readings, vehicleID: vehicleID, now: now,
                                                  checks: store.checks)
            checked = book.checked + book.checkedTrips
            checkedTripsText = ReportBuilder.checkedTripsText(book.checkedTrips, book.checkedTripKm)
            plateMissing = store.drivingVehicle?.plate.trimmed.isEmpty ?? true
            title = !book.isWhole || plateMissing ? T("inbox.head.sorted") : checked > 0 ? TN("inbox.head.checked", checked) : T("inbox.head.done")
            hasDifferences = book.hasDifferences
            checkedText = ReportBuilder.checkedText(book.checked, book.checkedKm)
            deviating = book.deviating.first
            let notes: [String] = Self.notes(book) + (plateMissing ? [T("report.needs.plate")] : [])
            line = notes.isEmpty ? nil : notes.joined(separator: "\n")
            needsReading = book.needsReading
            month = book.month
            isSeamless = checked == 0 && book.deviating.isEmpty && book.deviations == 0 && (book.month?.isSeamless ?? false)
        }
        self.gap = first
    }

    /// Was gegen „Alles im Buch“ spricht, je ein kurzer Satz.
    private static func notes(_ book: BookState) -> [String] {
        var result: [String] = []
        if book.conflicts > 0 { result.append(TN("report.needs.conflicts", book.conflicts)) }
        if book.overlaps > 0 { result.append(TN("report.needs.overlaps", book.overlaps)) }
        let deviations: Int = book.deviating.count + book.deviations
        if deviations > 0 { result.append(TN("report.needs.deviations", deviations)) }
        if let other = book.other {
            var parts: [String] = []
            if other.missing > 0 { parts.append(T(other.isDoubt ? "gap.maybe.title" : "gap.missing", other.missing.kmShort)) }
            if !other.differenceKm.isEmpty { parts.append(T("report.difference") + " " + ReportBuilder.differenceValue(other.differenceKm)) }
            result.append(other.date.monthTitle + ": " + parts.joined(separator: ", "))
        }
        // Nennt schon ein Monat seinen Unterschied, ist die Summe dieselbe Sache.
        if let drift = book.drift, book.other == nil, book.month?.differenceKm.isEmpty ?? true {
            let period: String = (drift.isYear ? ReportBuilder.year(containing: drift.date) : ReportBuilder.month(containing: drift.date)).title
            result.append(period.capitalizedFirst + ": " + T("report.needs.drift") + " " + ReportBuilder.differenceValue([drift.km]))
        }
        if book.needsReading { result.append(T("inbox.unread")) }
        return result
    }
}

extension Rules {
    /// Lücken, nach denen im Monat von `date` weitergefahren oder der Stand abgelesen wurde (ältere mahnt die Startseite nicht
    /// mehr an).
    static func gaps(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String, startingInMonthOf date: Date,
                     calendar: Calendar = TextLanguage.calendar, checks: [DifferenceCheck] = []) -> [OdometerGap] {
        guard let month = calendar.dateInterval(of: .month, for: date) else { return [] }
        return spans(trips, readings: readings, vehicleID: vehicleID, in: month, checks: checks).filter(\.isGap).map(\.gap)
    }
}

/// Erklärung der 7-Tage-Frist: die letzten sieben Tage mit den offenen Fahrten, darunter der Text.
struct DeadlineSheet: View {
    let open: [Trip]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        WegPage(T("inbox.deadline.title"), note: DueText.line(open), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 20) {
                if !typeSize.isAccessibilitySize { weekStrip }
                Text(T("inbox.deadline.explain")).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .wegMargin()
            .padding(.top, 20)
        }
    }

    /// Ein Stück je Tag (heute rechts), Zahl = offene Fahrten; gelb, wo etwas fehlt.
    private var weekStrip: some View {
        let days = InboxView.weekDays(open, today: TextLanguage.calendar.startOfDay(for: WegClock.now))
        return HStack(spacing: 3) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in cell(day) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("inbox.week.a11y", days.filter { $0.count > 0 }.count))
    }

    private func cell(_ day: InboxView.WeekDay) -> some View {
        VStack(spacing: 4) {
            RoadBlock(kind: day.count == 0 ? .ahead : .open)
                .frame(height: 48)
                .overlay {
                    if day.count > 0 { Text(verbatim: String(day.count)).weg(.figure).foregroundStyle(W.onAc2) }
                }
            Text(day.date.formatted(.dateTime.weekday(.short).weg())).weg(.small)
            Text(day.date.formatted(.dateTime.day().weg())).weg(.small)
        }
        .foregroundStyle(W.mute)
        .frame(maxWidth: .infinity)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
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
