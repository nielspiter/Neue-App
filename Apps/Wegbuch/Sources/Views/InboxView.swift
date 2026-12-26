import SwiftUI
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
    /// Die weiteren offenen Fahrten sind aufgeklappt.
    @State private var showsRest = false
    @AppStorage("wb.swipeHintSeen") private var swipeHintSeen = false
    /// Frage „Vor Ablauf der Frist erinnern?“ wurde beantwortet.
    @AppStorage("wb.reminderAsked") private var reminderAsked = false
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @State private var canAskReminder = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Liest den Tageszähler: Bei Tageswechsel rechnen Fristen und Datum neu.
        let _ = store.dayStamp
        let open = store.openTrips
        let state = InboxState(store: store, open: open)
        NavigationStack {
            VStack(spacing: 0) {
                if showsHead(state) { head(state) }
                list(open, state: state)
                    .listStyle(.plain)
                    .listSectionSpacing(0)
                    .scrollContentBackground(.hidden)
                    .environment(\.defaultMinListRowHeight, 1)
            }
            .overlay(alignment: .bottom) { undo }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.inbox"))
            .task(id: store.dayStamp) { await checkReminderPermission() }
            .sheet(isPresented: $explainDeadline) {
                DeadlineSheet(open: open)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: Kopf

    /// Größte Schrift: Bei offenen Fahrten gehört der Platz der dringendsten Fahrt samt Knopf; der Stand steht unter „Neu“.
    private func showsHead(_ state: InboxState) -> Bool {
        !(typeSize.isAccessibilitySize && state.kind == .open && state.stand != nil)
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
        .padding(.top, 8)
        .padding(.bottom, 4)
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
                title(state)
                if let problem = problemText {
                    Text(problem).weg(.bodyStrong).foregroundStyle(W.danger)
                        .fixedSize(horizontal: false, vertical: true)
                        .wegMargin()
                        .padding(.top, 14)
                }
                switch state.kind {
                case .running: runningPart(open)
                case .open: openPart(open)
                case .incomplete: incompletePart
                case .gaps: gapPart(state.gap)
                case .first: firstPart
                case .done: donePart
                }
                if state.kind == .open || state.kind == .running, !store.incompleteTrips.isEmpty { incompleteList }
                if asksForReminder { reminderQuestion.wegMargin() }
                if showsAutoStatus(state.kind) { autoStatus.wegMargin() }
                Color.clear.frame(height: store.pending.isEmpty ? 24 : 88)
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(W.bg)
            .listRowSeparator(.hidden)
        }
    }

    private func title(_ state: InboxState) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(state.title).wegTitle()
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
        .padding(.bottom, 12)
    }

    // MARK: Offene Fahrten

    @ViewBuilder
    private func openPart(_ open: [Trip]) -> some View {
        if let first = open.first {
            urgentStrip(first)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) { trailingSwipes(first) }
                .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipes(first) }
            urgentChoice(first)
            if open.count > 1 {
                WegRule().wegMargin()
                restPart(Array(open.dropFirst()), title: TN("inbox.rest", open.count - 1), due: Rules.nextDue(open))
            }
            confirmRow(open, listed: showsRest)
        }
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

    /// Die Fahrt mit der nächsten Frist: ihr Stück im Band, Strecke und Zeit. Tippen öffnet alle Angaben.
    private func urgentStrip(_ trip: Trip) -> some View {
        let road = store.roadTrips
        // Gerade eingetragen: Das Stück davor bleibt in seiner Farbe stehen, solange „Rückgängig“ möglich ist.
        let booked: Trip? = Rules.tripBefore(trip, in: road).flatMap { store.pending.contains($0.id) ? $0 : nil }
        // Eine angetippte Fahrtart färbt das Stück sofort; der bloße Vorschlag erst beim Eintragen.
        let purpose: Purpose = selected(trip)
        let picked: Bool = choice?.0 == trip.id
        let lacks: Bool = !Rules.missing(Rules.applying(purpose, suggestion: proposal(trip), to: trip)).isEmpty
        return Button { sheet = .edit(trip) } label: {
            VStack(alignment: .leading, spacing: 12) {
                RoadStrip(trip, in: road, target: purpose, filled: picked || (filled && booking == trip.id),
                          lacking: lacks, booked: booked, height: 92, showsStands: !typeSize.isAccessibilitySize)
                    .animation(.easeInOut(duration: reduceMotion ? 0 : 0.35), value: booked?.id)
                VStack(alignment: .leading, spacing: 2) {
                    Text(TripText.route(trip)).weg(.tripName).foregroundStyle(W.fg)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(TripText.when(trip)).wegNote()
                }
                .wegMargin()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("inbox.row.hint"))
        .id(trip.id)
        .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
    }

    /// Fahrtart wählen, Angaben prüfen, eintragen. Bei größter Schrift stehen Angaben und Knopf (er nennt die Fahrtart) zuerst,
    /// damit beides ohne Rollen zu sehen ist; die anderen Fahrtarten folgen darunter.
    private func urgentChoice(_ trip: Trip) -> some View {
        let purpose: Purpose = selected(trip)
        let next = Rules.applying(purpose, suggestion: proposal(trip), to: trip)
        let missing: [MissingField] = Rules.missing(next)
        let large: Bool = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            if !large { urgentPicker(trip, purpose) }
            detailRow(trip, next: next, missing: missing)
                .padding(.top, large ? 0 : 12)
            Button(missing.isEmpty ? TripText.book(purpose) : T("editor.title.complete")) { book(trip, purpose, complete: missing.isEmpty) }
                .buttonStyle(WegButtonStyle())
                .disabled(booking != nil)
                .padding(.top, 10)
            if large {
                Text(T("field.purpose")).weg(.small).foregroundStyle(W.mute)
                    .padding(.top, 22)
                    .padding(.bottom, 8)
                    .accessibilityHidden(true)
                urgentPicker(trip, purpose)
            }
        }
        .wegMargin()
        .padding(.top, large ? 6 : 14)
        .padding(.bottom, 16)
    }

    private func urgentPicker(_ trip: Trip, _ purpose: Purpose) -> some View {
        PurposePicker(selected: purpose) { picked in
            withAnimation(.easeInOut(duration: 0.3)) { choice = (trip.id, picked) }
            Haptics.tick()
        }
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
            if missing.isEmpty { sheet = .edit(trip) } else { sheet = .classify(trip, selected(trip)) }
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
        return T("basis.earlier.date", last.start.dayMonthName)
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
            TripRow(trip: trip, detail: trip.start.dayWord + ", " + T("inbox.ask", T(purpose.titleKey)),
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
            let around = Rules.roadAround(running, in: store.roadTrips)
            TimelineView(.everyMinute) { _ in
                let minutes: Int = max(Int(WegClock.now.timeIntervalSince(running.start) / 60), 0)
                RoadStrip(before: around.before, main: .running, after: .ahead, label: T("inbox.minutes", minutes),
                          start: running.odoStart, showsStands: running.odoStart != nil, beforeKm: around.beforeKm)
            }
            Button(T("plus.record.stop")) { sheet = .record }
                .buttonStyle(WegButtonStyle())
                .wegMargin()
                .padding(.top, 20)
                .padding(.bottom, 24)
            if !open.isEmpty {
                WegRule().wegMargin()
                restPart(open, title: TN("inbox.head.open", open.count), due: [])
                confirmRow(open, listed: showsRest)
            }
        }
    }

    // MARK: Fehlende Angaben

    /// Nichts offen, aber eingeordneten Fahrten fehlt noch etwas: die älteste oben, mit eigenem Knopf.
    @ViewBuilder
    private var incompletePart: some View {
        let list = store.incompleteTrips
        if let first = list.first {
            RoadStrip(first, in: store.roadTrips)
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
            TripRow(trip: trip, detail: trip.start.dayWord + ", " + (trip.purpose.map { T($0.titleKey) } ?? ""),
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
            let around = Rules.roadAround(gapFrom: gap.fromKm, to: gap.toKm, in: store.roadTrips, vehicleID: store.drivingVehicleID)
            RoadStrip(before: around.before, main: .hole, after: around.after, label: TripText.km(gap.km), km: gap.km,
                      start: gap.fromKm, end: gap.toKm, beforeKm: around.beforeKm, afterKm: around.afterKm)
            Button(T("gap.fill")) { sheet = .fillGap(gap.fromKm, gap.toKm) }
                .buttonStyle(WegButtonStyle())
                .wegMargin()
                .padding(.top, 20)
                .padding(.bottom, 16)
        }
    }

    /// Alles im Buch: jede Fahrt des Monats in einem geschlossenen Bild, die Summe groß und der Weg zum PDF. Hat der laufende
    /// Monat noch keine Fahrt, steht hier der letzte; dann ist sein PDF die Hauptsache.
    @ViewBuilder
    private var donePart: some View {
        let month: BookMonth? = Rules.bookMonth(store.roadTrips, vehicleID: store.drivingVehicleID, now: WegClock.now)
        let isOver: Bool = (month?.back ?? 0) > 0
        VStack(alignment: .leading, spacing: 0) {
            if let month {
                // Gerade wurde die letzte Fahrt eingetragen: Das Bild schließt sich Reihe für Reihe.
                RoadWall(parts: month.parts, closes: !store.pending.isEmpty && !reduceMotion)
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("report.km", month.km.kmShort)).weg(.display).foregroundStyle(W.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Text(T(month.isSeamless ? "inbox.month.closed" : "inbox.inMonth", month.date.monthName)).wegSection()
                }
                .accessibilityElement(children: .combine)
                .padding(.top, 14)
            }
            Button(T("plus.record")) { sheet = .record }
                .buttonStyle(WegButtonStyle(kind: isOver ? .soft : .main))
                .padding(.top, 22)
            // Der Bericht bietet den laufenden Monat und zwei davor an.
            if let month, month.back <= 2 {
                Button(T("inbox.month.pdf", month.date.monthName.capitalizedFirst)) { openReport(month.back) }
                    .buttonStyle(WegButtonStyle(kind: isOver ? .main : .soft))
                    .padding(.top, 10)
            }
        }
        .wegMargin()
        .padding(.top, 4)
        .padding(.bottom, 12)
    }

    /// Vor der ersten Fahrt: die freie Straße ab dem ersten Stand ist die Startfläche; darunter, was die drei Zeichen bedeuten.
    private var firstPart: some View {
        VStack(alignment: .leading, spacing: 0) {
            RoadStart(before: nil, stand: store.suggestedOdoStart(vehicleID: store.drivingVehicleID)) { sheet = .record }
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

    /// Automatik-Zeile: bei leerem Eingang immer, sonst nur bei fehlendem Standort oder laufender Erkennung.
    private func showsAutoStatus(_ kind: InboxState.Kind) -> Bool {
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
        return WegRow(T("more.auto"), sub: sub, value: value, line: false) { openMore() }
    }

    @ViewBuilder
    private var undo: some View {
        if !store.pending.isEmpty {
            UndoBar(trips: store.pending.trips) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    if store.undoPending() > 0 { Haptics.tap() }
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
            .transition(.opacity)
        }
    }

    // MARK: Einordnen

    /// Vollständig: das Stück füllt sich, dann rückt das Band weiter (mit „Rückgängig“). Fehlt etwas: das Blatt an der Fehlstelle.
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
            withAnimation(.easeInOut(duration: 0.35)) {
                store.stageClassify(trip, as: purpose)
                choice = nil
            }
            booking = nil
            filled = false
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

    init(store: LogbookStore, open: [Trip], now: Date = WegClock.now) {
        let vehicleID = store.drivingVehicleID
        stand = store.suggestedOdoStart(vehicleID: vehicleID)
        let incomplete = store.incompleteTrips.count
        let mine = store.trips.filter { !$0.deleted && $0.vehicleID == vehicleID }
        let gaps = Rules.gaps(mine, vehicleID: vehicleID, startingInMonthOf: now)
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
            title = T("gap.title", gap.km.kmShort)
            line = gaps.count > 1 ? TN("trips.gaps", gaps.count) : T("inbox.head.gaps")
            first = gap
        } else if mine.isEmpty {
            kind = .first
            title = T("inbox.head.first")
            line = stand.map { T("inbox.first.text", $0.odo) } ?? T("inbox.empty.message")
        } else {
            kind = .done
            title = T("inbox.head.done")
            line = nil
        }
        self.gap = first
    }
}

extension Rules {
    /// Lücken, nach denen im Monat von `date` weitergefahren wurde (ältere mahnt die Startseite nicht mehr an).
    static func gaps(_ trips: [Trip], vehicleID: String, startingInMonthOf date: Date,
                     calendar: Calendar = .current) -> [OdometerGap] {
        let current = Set(trips.filter { calendar.isDate($0.start, equalTo: date, toGranularity: .month) }.map(\.id))
        return gaps(trips, vehicleID: vehicleID).filter { current.contains($0.beforeTripID) }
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
        let days = InboxView.weekDays(open, today: Calendar.current.startOfDay(for: WegClock.now))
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
            Text(day.date.formatted(.dateTime.weekday(.short).locale(WegLanguage.locale))).weg(.small)
            Text(day.date.formatted(.dateTime.day().locale(WegLanguage.locale))).weg(.small)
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
