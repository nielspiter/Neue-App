import SwiftUI
import PhotoCore

/// Startseite „Eingang“ – Aufbau aus Platz 1 „Fristen-Tafel mit Leitpfosten“, Aussehen nach Design-Standard:
/// Kopf mit der nächsten Frist groß und leicht in Worten (Gelb nur als kleine Marke), Leitpfosten-Streifen des Monats,
/// Fristliste (Frist links), Wisch zum Einordnen, „Alle … bestätigen“ unten als Pille. Läuft eine Fahrt, steht oben
/// eine helle schwebende Pille.
struct InboxView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(AutoTracker.self) private var tracker
    @Binding var sheet: Sheet?
    /// Springt zu „Mehr“ (Schalter „Fahrten automatisch erkennen“).
    var openMore: () -> Void = {}
    @State private var confirmedCount: Int?
    @State private var explainDeadline = false
    @AppStorage("wb.swipeHintSeen") private var swipeHintSeen = false

    /// Seitenrand (24 pt, auf schmalen Bildschirmen 16 pt), gemessen an der Breite der Liste.
    @State private var width: CGFloat = 0

    var body: some View {
        let open = store.openTrips
        let edge = WegStyle.margin(forWidth: width)
        NavigationStack {
            List {
                Group {
                    if let running = store.running {
                        runningBand(running)
                            .listRowInsets(EdgeInsets(top: 8, leading: edge, bottom: 0, trailing: edge))
                    }
                    sign(open)
                        .listRowInsets(EdgeInsets(top: 24, leading: edge, bottom: 8, trailing: edge))
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                if open.isEmpty {
                    emptyRow
                        .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 0, trailing: edge))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    WegRule()
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                        .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 0, trailing: edge))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    let firstDays: Int = open.map { Rules.daysLeft($0, now: .now) }.min() ?? Int.max
                    ForEach(Array(open.enumerated()), id: \.element.id) { index, trip in
                        row(trip, index: index, firstDays: firstDays, last: index == open.count - 1)
                            .listRowInsets(EdgeInsets(top: 0, leading: edge, bottom: 0, trailing: edge))
                            .listRowBackground(W.bg)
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
                if let error = store.lastError {
                    Text(error)
                        .weg(.bodyStrong)
                        .foregroundStyle(W.danger)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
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
            }
            .wegScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.inbox"))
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

    /// Kopf (Design A1 Buchfalz): Datum klein, „Eingang“ groß, darunter die Fristzeile in der Randspalte: links der
    /// Fristtag groß („15.“, darunter „Dez.“), Doppelfalz, rechts „Nächste Frist“, das Wort („Morgen“) und
    /// „4 Fahrten offen · 166 km“. Ohne offene Fahrt: „Alles eingeordnet“ bzw. „3 Fahrten bestätigt.“
    private func sign(_ open: [Trip]) -> some View {
        let km = open.reduce(0.0) { $0 + $1.distance }
        let nextDays: Int? = open.map { Rules.daysLeft($0, now: .now) }.min()
        let line: String = open.count == 1 ? T("inbox.sign.one", km.kmShort) : T("inbox.sign.many", open.count, km.kmShort)
        let doneLine: String = {
            if let count = confirmedCount, count > 0 { return T("inbox.confirmed", count) }
            return T("inbox.empty.title")
        }()
        return VStack(alignment: .leading, spacing: 4) {
            Text(Date().formatted(.dateTime.weekday(.wide).day().month(.wide).locale(WegLanguage.locale)))
                .weg(.note)
                .foregroundStyle(W.mute)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("tab.inbox")).weg(.screenTitle).foregroundStyle(W.fg)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                deadlineButton(nextDays)
            }
            Group {
                if let nextDays {
                    deadlineRow(days: nextDays, line: line)
                } else {
                    Text(doneLine).weg(.figure).foregroundStyle(W.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 32)
            // Ruhiger Kopf: die Automatik-Zeile nur, wenn nichts offen ist oder sie Aufmerksamkeit braucht.
            if showsAutoStatus(openCount: open.count) {
                autoStatus
                    .padding(.top, 16)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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

    /// Fristzeile in der Randspalte: Tag der nächsten Frist links, Doppelfalz, rechts Frist in Worten.
    private func deadlineRow(days: Int, line: String) -> some View {
        let today = Calendar.current.startOfDay(for: .now)
        let due = Calendar.current.date(byAdding: .day, value: max(days, 0), to: today) ?? today
        let dayNumber = due.formatted(.dateTime.day().locale(WegLanguage.locale))
        let dayText: String = WegLanguage.locale.identifier.hasPrefix("de") ? dayNumber + "." : dayNumber
        return MarginRow(bottom: 4) {
            VStack(alignment: .leading, spacing: 6) {
                Text(dayText).weg(.display).monospacedDigit().foregroundStyle(W.fg)
                Text(due.monthShort).weg(.body).foregroundStyle(W.mute)
            }
        } content: {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("inbox.next")).weg(.body).foregroundStyle(W.mute)
                Text(Self.dueWord(days))
                    .font(.system(.title, design: .default, weight: .semibold))
                    .foregroundStyle(W.fg)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(line).weg(.body).monospacedDigit().foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 4)
        }
        .accessibilityElement(children: .combine)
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
                    .lineLimit(1).minimumScaleFactor(0.8)
                WegIcon(kind: .arrowRight, size: 12).foregroundStyle(W.mute)
            }
            .frame(minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// „7-Tage-Frist“ als ruhiger Hinweis; bei knapper Frist mit kleinem gelben Punkt. Öffnet die Erklärung.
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
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(W.card, in: Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("inbox.deadline.title"))
    }

    // MARK: Liste

    /// Eine offene Fahrt in der Randspalte: links Datum und km, Doppelfalz, rechts der Ort fett und die Frage
    /// („Geschäftlich?“ · Begründung). Nur die dringendste Fahrt trägt den kleinen gelben Punkt mit der Frist in Worten.
    private func row(_ trip: Trip, index: Int, firstDays: Int, last: Bool) -> some View {
        let days = Rules.daysLeft(trip, now: .now)
        let highlighted = (index == 0 && days <= firstDays) || days <= 1
        let suggestion = store.suggestion(for: trip)
        let basis = store.suggestionBasis(for: trip)
        let question = T("inbox.ask", T(suggestion.purpose.titleKey))
        return Button { sheet = .edit(trip) } label: {
            MarginRow(bottom: last ? 8 : 32) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.start.dayMonth).weg(.body).monospacedDigit().foregroundStyle(W.fg)
                    Text(trip.distance > 0 ? trip.distance.kmShort + " " + T("unit.km") : "–")
                        .weg(.body).monospacedDigit().foregroundStyle(W.mute)
                }
            } content: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(TripText.destination(trip)).weg(.bodyStrong).foregroundStyle(W.fg)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text(question + " · " + BasisText.short(basis)).weg(.body).foregroundStyle(W.mute)
                        .lineLimit(2)
                    if highlighted {
                        HStack(spacing: 6) {
                            Circle().fill(W.ac2).frame(width: 8, height: 8)
                            Text(DueText.cell(days)).weg(.body).foregroundStyle(W.fg)
                        }
                        .padding(.top, 4)
                    }
                }
            }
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
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            .padding(.bottom, 16)
    }

    private var emptyRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            WegRule(thick: true)
            Text(T("inbox.empty.message")).weg(.body).foregroundStyle(W.fg)
            Button { sheet = .newTrip } label: {
                HStack(spacing: 8) {
                    WegIcon(kind: .pencil, size: 18)
                    Text(T("plus.manual")).weg(.button)
                }
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
        }
        .padding(.vertical, 6)
    }

    /// Unten: schwarzer Hauptknopf „4 Fahrten prüfen“ (öffnet das Einordnen, das Fahrt für Fahrt weitergeht),
    /// darunter „Alle … bestätigen“ als heller Nebenknopf (mit Rückgängig).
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
            .opacity(ready == 0 ? 0.6 : 1)
            // Früher eigene Fußnote („1 Fahrt braucht noch Angaben …“); jetzt als Hinweis am Knopf.
            .accessibilityHint(waiting == 0 ? "" : (waiting == 1 ? T("inbox.needsInfo.one") : T("inbox.needsInfo.many", waiting)))
        }
        .padding(.horizontal, edge)
        .padding(.top, 12)
        .padding(.bottom, 12)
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
