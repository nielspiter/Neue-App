import SwiftUI
import PhotoCore

/// „Fahrten“: der Monat als senkrechtes Band von Tachostand zu Tachostand. Jede Fahrt ist ein gleich breites Stück, dessen
/// Höhe ihre Kilometer zeigt, nach Tagen gegliedert, und beginnt bei dem Stand, bei dem die vorige endete; wo Kilometer fehlen, bleibt ein Loch und lässt sich
/// dort schließen.
struct TripsView: View {
    @Environment(LogbookStore.self) private var store
    @Binding var sheet: Sheet?
    @State private var month: Date?
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Tageswechsel: neuer Monat, neue Fristen.
        let _ = store.dayStamp
        let vehicleID = store.activeVehicleID
        let all = store.trips.filter { $0.vehicleID == vehicleID }
        let readings = store.readings
        let everyGap = Rules.gaps(all, readings: readings, vehicleID: vehicleID)
        let months = monthStarts(all, gaps: everyGap)
        let selected = month.flatMap { m in months.first { $0 == m } } ?? months.last ?? Self.startOfMonth(WegClock.now)
        let list = sorted(all.filter { Self.startOfMonth($0.localStart) == selected })
        let interval = TextLanguage.calendar.dateInterval(of: .month, for: selected) ?? DateInterval(start: selected, duration: 0)
        let spans = Rules.spans(all, readings: readings, vehicleID: vehicleID, in: interval, checks: store.checks)
        let gaps = spans.filter(\.isGap).map(\.gap)
        let deviations = spans.filter(\.isDeviation)
        let differences = spans.filter { !$0.isDeviation && (!Rules.visibleDifference([$0]).isEmpty || $0.checkedTime != nil) }
        let conflicts = Rules.odoConflicts(all, readings: readings, vehicleID: vehicleID)
        let overlaps = Rules.overlapping(all, vehicleID: vehicleID)
        let misread = Rules.readingConflicts(all, readings: readings, vehicleID: vehicleID)
            .filter { interval.holds(Rules.localTime($0, trips: all)) }
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                monthHead(months, selected: selected)
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        vehicleSwitch
                        if !list.isEmpty || !gaps.isEmpty { sums(RoadSum(list, gaps: gaps, differences: spans)).padding(.top, 16) }
                        ForEach(misread, id: \.time) { reading in
                            WegWarning(T("report.conflict.reading", reading.value.odo, Rules.localTime(reading, trips: all).dayYear))
                                .padding(.top, 12)
                        }
                        ForEach(deviations, id: \.gap.toTime) { span in
                            WegWarning(ReportBuilder.differenceText(span)).padding(.top, 12)
                        }
                        ForEach(Array(differences.enumerated()), id: \.offset) { _, span in
                            Text(T("report.difference") + ": " + ReportBuilder.differenceValue([span.difference]) + ". "
                                + ReportBuilder.differenceNote(span)).wegNote().padding(.top, 12)
                        }
                        if let problem = store.chainProblem {
                            Text(chainText(problem)).weg(.bodyStrong).foregroundStyle(W.danger)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 14)
                        }
                        if list.isEmpty && gaps.isEmpty {
                            empty.padding(.top, 20)
                        } else {
                            column(Rules.chain(Rules.column(list, gaps: gaps)), conflicts: conflicts, overlaps: overlaps,
                                   scale: Self.scale(longest: list.map(\.distance).max() ?? 0)).padding(.top, 14)
                        }
                    }
                    .wegMargin()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 24)
                }
            }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.trips"))
            .navigationDestination(for: UUID.self) { id in
                TripDetailView(tripID: id, sheet: $sheet)
            }
        }
        .task { await openForShot() }
    }

    /// Nur für Bildschirmfotos: die berichtigte Fahrt groß zeigen (`-shotOpen detail`) oder die mit gerechnetem Stand (`confirm`).
    private func openForShot() async {
        #if DEBUG
        let wish: String? = UserDefaults.standard.string(forKey: "shotOpen")
        guard wish == "detail" || wish == "confirm", path.isEmpty else { return }
        try? await Task.sleep(nanoseconds: 600_000_000)
        if wish == "confirm" {
            path = store.trips.first(where: \.hasEstimatedOdo).map { [$0.id] } ?? []
        } else if let trip = store.trips.first(where: { store.history(of: $0.id).contains { $0.reason == T("demo.correction") } }) { path = [trip.id] }
        #endif
    }

    // MARK: Kopf

    /// Monat als Titel (antippen: alle Monate) mit Pfeilen zum Blättern.
    private func monthHead(_ months: [Date], selected: Date) -> some View {
        let index: Int = months.firstIndex(of: selected) ?? 0
        return HStack(spacing: 8) {
            Menu {
                Picker(T("report.period"), selection: Binding(get: { selected }, set: { month = $0 })) {
                    ForEach(months.reversed(), id: \.self) { Text($0.monthYear.capitalizedFirst).tag($0) }
                }
            } label: {
                Text(selected.monthTitle).wegTitle()
                    .multilineTextAlignment(.leading)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(.plain)
            // Ein Pfeil steht nur da, wenn es in seine Richtung einen Monat gibt; sein Platz bleibt frei, damit der andere nicht springt.
            if months.count > 1 {
                monthArrow("chevron.left", T("trips.month.previous"), to: index > 0 ? months[index - 1] : nil)
                monthArrow("chevron.right", T("trips.month.next"), to: index + 1 < months.count ? months[index + 1] : nil)
            }
        }
        .wegMargin()
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func monthArrow(_ symbol: String, _ label: String, to target: Date?) -> some View {
        if let target {
            WegRoundButton(symbol: symbol, label: label) { month = target }
        } else {
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        }
    }

    /// Umschalter, nur bei mehreren Fahrzeugen.
    @ViewBuilder
    private var vehicleSwitch: some View {
        if store.vehicles.count > 1 {
            Menu {
                Picker(T("trips.vehicle"), selection: Binding(get: { store.activeVehicleID }, set: { store.selectVehicle($0) })) {
                    ForEach(store.vehicles) { Text($0.name).tag($0.id) }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(TripText.vehicle(store.activeVehicle)).weg(.body).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.down").font(.system(.footnote, weight: .semibold))
                }
                .foregroundStyle(W.fg)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(T("more.vehicle.switch"))
        }
    }

    /// „141 km im Buch“, „61 offen“, „13 fehlen“ mit ihren Farben; erklärt zugleich das Band darunter.
    private func sums(_ sum: RoadSum) -> some View {
        FlowLayout(spacing: 14) {
            legend(nil, T("undo.km", sum.inBook.kmShort))
            if sum.open > 0 { legend(.open, T("trips.sum.open", sum.open.kmShort)) }
            if sum.missing > 0 { legend(.hole, T("trips.sum.missing", sum.missing.kmShort)) }
        }
    }

    private func legend(_ kind: RoadKind?, _ text: String) -> some View {
        HStack(spacing: 7) {
            RoadMark(kind: kind)
            Text(text).weg(.note).foregroundStyle(W.fg).lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            RoadBlock(kind: .ahead).frame(width: 44, height: 104)
            Text(T("trips.empty.message")).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("plus.manual")) { sheet = .newTrip }
                .buttonStyle(WegButtonStyle(kind: .soft))
        }
    }

    // MARK: Band

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Breite des Bands; so breit, dass ein sechsstelliger Stand darüber passt.
    private var trackWidth: CGFloat { large ? 14 : 52 }

    private func column(_ items: [ChainItem], conflicts: Set<UUID>, overlaps: Set<UUID>, scale: CGFloat) -> some View {
        let days: [Int: DayHead] = Rules.dayHeads(items)
        return VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                switch item {
                case .stand(let value):
                    if let day = days[index] { dayRow(day, stand: value, isFirst: index == 0) } else { standRow(value) }
                case .step(.trip(let trip)): 
                    tripRow(trip, conflict: conflicts.contains(trip.id), overlap: overlaps.contains(trip.id), scale: scale)
                case .step(.gap(let gap)): gapRow(gap, scale: scale)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Kilometerstand als Marke zwischen zwei Stücken, zugleich die Trennlinie.
    private func standRow(_ value: Double?) -> some View {
        HStack(spacing: 16) {
            if let value {
                Text(value.odo).weg(.small).foregroundStyle(W.mute)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: trackWidth, alignment: .leading)
            } else {
                Color.clear.frame(width: trackWidth, height: 1)
            }
            WegRule()
        }
        // Vorgelesen wird der Stand bei der Fahrt.
        .accessibilityHidden(true)
    }

    /// Ein neuer Tag: das Datum einmal, rechts die Summe seiner Fahrten (nur ab zwei), links wie immer der Stand.
    private func dayRow(_ day: DayHead, stand: Double?, isFirst: Bool) -> some View {
        let title = Text(day.date.dayWord).wegSection()
        let sum: String? = day.count > 1 ? T("report.km", day.km.kmShort) : nil
        return HStack(alignment: .lastTextBaseline, spacing: 16) {
            if !large {
                Text(stand?.odo ?? "").weg(.small).foregroundStyle(W.mute)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: trackWidth, alignment: .leading)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                if large, let stand { Text(stand.odo).weg(.small).foregroundStyle(W.mute).accessibilityHidden(true) }
                title
            }
            if let sum { Text(sum).weg(.note).foregroundStyle(W.mute).fixedSize() }
        }
        .padding(.top, isFirst ? 0 : 14)
        // Die größere Überschrift reicht tiefer als die Tachozahl; so ist diese hier genauso nah am Stück wie zwischen zwei Fahrten.
        .padding(.bottom, large ? 2 : -2)
    }

    /// Punkte je Kilometer, für den ganzen Monat gleich: 3,2, bei langen Fahrten so viel weniger, dass die längste auf 96
    /// passt. Unter 1,2 geht es nicht, sonst wäre der Alltag neben einer Urlaubsfahrt nicht mehr zu sehen.
    static func scale(longest: Double) -> CGFloat {
        guard longest > 0 else { return 3.2 }
        return min(max(96 / CGFloat(longest), 1.2), 3.2)
    }

    /// Höhe eines Stücks im Maßstab; nur sehr kurze Fahrten bekommen ein Mindestmaß, sehr lange enden bei 96.
    static func height(km: Double, scale: CGFloat) -> CGFloat { min(max(CGFloat(km) * scale, 10), 96) }

    /// Stück und Text. Das Stück beginnt immer oben, damit jede Tachozahl gleich weit über ihrem Stück steht. Die Zeile bleibt antippbar hoch, auch wenn das Stück kürzer ist. Bei großer Schrift ist der Text viel
    /// höher als jedes Stück; dort begleitet ein schmaler Streifen in der Farbe die ganze Zeile.
    private func track<Block: View, Words: View>(km: Double, scale: CGFloat, @ViewBuilder block: () -> Block,
                                                 @ViewBuilder words: () -> Words) -> some View {
        let length: CGFloat = Self.height(km: km, scale: scale)
        return HStack(alignment: .top, spacing: 16) {
            block().frame(width: trackWidth, height: large ? nil : length)
            words()
                .padding(.vertical, large ? 6 : 1)
                .frame(maxWidth: .infinity, minHeight: large ? 44 : max(length, 44), alignment: .leading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
    }

    private func tripRow(_ trip: Trip, conflict: Bool, overlap: Bool, scale: CGFloat) -> some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
        let ink: Color = trip.deleted ? W.mute : W.fg
        let isOpen: Bool = !trip.deleted && RoadKind(trip) == .open
        return Button { path.append(trip.id) } label: {
            track(km: trip.distance, scale: scale) {
                if trip.deleted {
                    RoundedRectangle(cornerRadius: W.corner, style: .continuous).strokeBorder(W.line, lineWidth: 2)
                } else {
                    RoadBlock(kind: RoadKind(trip)).overlay { if isOpen { question(km: trip.distance, scale: scale) } }
                }
            } words: {
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(TripText.route(trip)).weg(isOpen ? .bodyStrong : .body).foregroundStyle(ink)
                            .strikethrough(trip.deleted)
                        HStack(spacing: 6) {
                            if !trip.deleted { RoadMark(kind: RoadKind(trip), width: 12) }
                            Text(what(trip)).weg(.note).foregroundStyle(W.mute)
                        }
                        TripFlags(trip: trip, conflict: conflict, overlap: overlap)
                        if let change = lastChange(trip) {
                            Text(ChangeText.when(change.date, trip: trip)).weg(.note).foregroundStyle(W.mute)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text(TripText.km(trip)).weg(.cellFigure).foregroundStyle(ink).fixedSize()
                }
                .multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(trip.localStart.dayWord + (trip.deleted ? "" : ", " + spoken(trip)))
        .accessibilityHint(T("trips.row.hint"))
    }

    /// Fragezeichen im gelben Stück. Auf sehr niedrigen Stücken und im schmalen Streifen der großen Schrift ist dafür kein Platz;
    /// dort steht die Frage nur daneben.
    @ViewBuilder
    private func question(km: Double, scale: CGFloat) -> some View {
        let length: CGFloat = Self.height(km: km, scale: scale)
        if !large && length >= 18 {
            Text(verbatim: "?")
                .font(.custom("SofiaSans-SemiBold", fixedSize: min(length * 0.7, 26)))
                .foregroundStyle(W.onAc2)
                .accessibilityHidden(true)
        }
    }

    /// Bedeutung und Stände zum Vorlesen: „Geschäftlich, 84.131 bis 84.155“.
    private func spoken(_ trip: Trip) -> String {
        guard let start = trip.odoStart, let end = trip.odoEnd else { return RoadKind(trip).spoken }
        return RoadKind(trip).spoken + ", " + T("range", start.odo, end.odo)
    }

    /// Fehlende Kilometer: ein Loch im Band, daneben „13 km fehlen“, von wo bis wo, und der Knopf, sie nachzutragen.
    private func gapRow(_ gap: OdometerGap, scale: CGFloat) -> some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 10))
        return track(km: gap.km, scale: scale) {
            RoadBlock(kind: .hole)
        } words: {
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T(gap.mayBeMeasuring ? "gap.maybe.title" : "gap.missing", gap.km.kmShort)).weg(.bodyStrong).foregroundStyle(W.fg)
                    Text(T("range", gap.fromKm.odo, gap.toKm.odo)).weg(.note).foregroundStyle(W.mute)
                    if !gap.tripIDs.isEmpty || gap.mayBeMeasuring { Text(ReportBuilder.gapText(gap)).weg(.note).foregroundStyle(W.mute) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                Button(Sheet.closingTitle(gap)) { sheet = .closing(gap, trips: store.trips, vehicleID: store.activeVehicleID) }
                    .buttonStyle(WegSmallButtonStyle(ink: W.acText))
                    .lineLimit(1)
                    .fixedSize()
                    .accessibilityHint(gap.tripIDs.isEmpty && !gap.mayBeMeasuring ? T("gap.hint") : "")
            }
        }
    }

    /// Zweite Zeile der Fahrt; offen mit dem Vorschlag als Frage wie im Eingang, gelöschte Fahrten als „gelöscht“.
    private func what(_ trip: Trip) -> String {
        let suggested: Purpose = trip.purpose ?? store.suggestion(for: trip).purpose
        return Self.word(trip, suggested: suggested)
    }

    /// Immer in Worten: „Geschäftlich · Kundentermin“, „Privat“, „Offen · Geschäftlich?“.
    static func word(_ trip: Trip, suggested: Purpose) -> String {
        if trip.deleted { return T("trip.deleted") }
        guard let purpose = trip.purpose else { return T("trips.kind.open") + " · " + T("inbox.ask", T(suggested.titleKey)) }
        let name: String = T(purpose.titleKey)
        if RoadKind(trip) == .open { return T("trips.kind.open") + " · " + name }
        let reason: String = trip.reason.trimmed
        return purpose == .business && !reason.isEmpty ? name + " · " + reason : name
    }

    /// Letzte echte Änderung (nicht das bloße Einordnen).
    private func lastChange(_ trip: Trip) -> SealedEntry? {
        let classified = T("reason.classified")
        return store.history(of: trip.id).last(where: { ($0.reason ?? "") != classified })
    }

    /// Liste nach Tachostand absteigend; Fahrten ohne Stand nach Datum dahinter.
    private func sorted(_ trips: [Trip]) -> [Trip] {
        trips.sorted { a, b in
            switch (a.odoEnd ?? a.odoStart, b.odoEnd ?? b.odoStart) {
            case let (x?, y?): return x == y ? Trip.inOrder(b, a) : x > y
            case (.some, .none): return true
            case (.none, .some): return false
            case (.none, .none): return Trip.inOrder(b, a)
            }
        }
    }

    /// Monate mit Fahrten oder mit einer Lücke bis zu einem abgelesenen Stand.
    private func monthStarts(_ trips: [Trip], gaps: [OdometerGap]) -> [Date] {
        var set = Set(trips.map { Self.startOfMonth($0.localStart) })
        for gap in gaps where gap.beforeTripID == nil { set.insert(Self.startOfMonth(gap.localEnd)) }
        set.insert(Self.startOfMonth(WegClock.now))
        return set.sorted()
    }

    static func startOfMonth(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? date
    }

    private func chainText(_ problem: SealedChain.Problem) -> String {
        if case .broken(let line) = problem { return T("chain.broken", line + 1) }
        return T("error.chain")
    }
}

/// Eine Fahrt groß: ihr Stück im Band, alle Angaben und der Verlauf ihrer Änderungen.
struct TripDetailView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let tripID: UUID
    @Binding var sheet: Sheet?
    /// Gerechneter Stand, der gerade als abgelesen bestätigt wird.
    @State private var confirming: Double?
    /// Fehlerstand beim Öffnen: Ältere Meldungen gehören nicht hierher.
    @State private var errorsBefore: Int?

    var body: some View {
        if let trip = store.trips.first(where: { $0.id == tripID }) {
            if trip.deleted {
                WegPage("", lead: .back, onLeave: { dismiss() }) { content(trip) }
            } else {
                WegPage("", lead: .back, onLeave: { dismiss() }) { content(trip) } foot: { button(trip) }
            }
        }
    }

    private func button(_ trip: Trip) -> some View {
        Button(trip.isOpen ? T("editor.title.classify") : T("detail.change")) { sheet = .edit(trip) }
            .buttonStyle(WegButtonStyle(kind: trip.isOpen ? .main : .soft))
    }

    private func content(_ trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text(TripText.route(trip)).weg(.tripName).foregroundStyle(trip.deleted ? W.mute : W.fg)
                    .strikethrough(trip.deleted)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(TripText.when(trip)).wegNote()
            }
            .wegMargin()
            .padding(.top, 4)
            RoadStrip(trip, in: store.trips, readings: store.readings)
                .opacity(trip.deleted ? 0.4 : 1)
                .padding(.top, 16)
            VStack(alignment: .leading, spacing: 0) {
                facts(trip).padding(.top, 14)
                history(trip).padding(.top, 24)
            }
            .wegMargin()
        }
        .onAppear { errorsBefore = store.errorCount }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func facts(_ trip: Trip) -> some View {
        let conflict: Bool = Rules.odoConflicts(store.trips, readings: store.readings, vehicleID: trip.vehicleID)
            .contains(trip.id)
        let missing: [MissingField] = trip.purpose == nil ? [] : Rules.missing(trip)
        let byLocation: Bool = trip.origin == .automatic && (trip.odoStart == nil || trip.odoEnd == nil)
        VStack(alignment: .leading, spacing: 0) {
            if !missing.isEmpty && !trip.deleted {
                WegWarning(T("trip.missing", missing.map { T($0.titleKey) }.joined(separator: ", ")))
                    .padding(.vertical, 8)
            }
            if !trip.deleted && conflict { WegWarning(T("trip.conflict")).padding(.vertical, 8) }
            if !trip.deleted && Rules.classifiedLate(trip) { Text(T("trip.late")).wegNote().padding(.vertical, 6) }
            TripDoubts(trip: trip)
            if !trip.deleted {
                MeasureCheckButton(trip: trip)
                confirmStands(trip)
                // Ließ sich eine Bestätigung nicht ins Buch schreiben.
                if let error = store.error(since: errorsBefore) { Text(error).wegNote(W.danger).padding(.vertical, 8) }
            }
            if byLocation { WegLine(T("field.km.gps"), TripText.km(trip)) }
            WegLine(T("field.purpose"), trip.deleted ? T("trip.deleted") : trip.purpose.map { T($0.titleKey) } ?? T("report.open"))
            Group {
                if !trip.reason.isEmpty { WegLine(T("field.reason"), trip.reason) }
                if !trip.partner.isEmpty { WegLine(T("field.partner"), trip.partner) }
                if !trip.detour.isEmpty { WegLine(T("field.detour"), trip.detour) }
                if !trip.note.isEmpty { WegLine(T("field.note"), trip.note) }
            }
            if let zone = trip.timeZone, zone != TimeZone.current.identifier { WegLine(T("report.zone"), zone) }
            if store.vehicles.count > 1 { WegLine(T("trips.vehicle"), store.vehicle(trip.vehicleID)?.name ?? "–") }
            if trip.origin == .automatic { WegLine(T("field.origin"), T("trip.origin.auto")) }
        }
    }

    /// Nachgesehen und der gerechnete Stand stimmt: ein Knopf je Stand; die Bestätigung steht im Änderungsprotokoll.
    private func confirmStands(_ trip: Trip) -> some View {
        let stands: [Double] = Rules.calculatedStands(of: trip, readings: store.readings, trips: store.trips)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(stands, id: \.self) { stand in
                WegTextButton(title: T("odo.confirm", stand.odo)) { confirming = stand }
            }
        }
        .alert(T("odo.confirm.title", (confirming ?? 0).odo),
               isPresented: Binding(get: { confirming != nil }, set: { if !$0 { confirming = nil } }), presenting: confirming) { stand in
            Button(T("odo.confirm.yes")) { store.confirmStand(stand, vehicleID: trip.vehicleID) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("odo.confirm.message"))
        }
    }

    private func history(_ trip: Trip) -> some View {
        let lines: [ChangeLine] = store.changeLines(of: trip.id)
        return VStack(alignment: .leading, spacing: 12) {
            Text(T("detail.history")).wegSection()
            if lines.isEmpty { Text(T("detail.history.none")).wegNote() }
            ForEach(lines) { item in changeRow(item, trip: trip) }
        }
    }

    /// Eine Korrektur: Grund, Zeitpunkt und jede geänderte Angabe mit altem (durchgestrichen) und neuem Wert.
    private func changeRow(_ item: ChangeLine, trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(item.entry.reason ?? "").weg(.bodyStrong).foregroundStyle(W.fg)
            ForEach(item.changes) { change in
                let spoken: String = T(change.titleKey) + ": " + change.old + " → " + change.new
                let old = Text(change.old).strikethrough().foregroundColor(W.mute)
                let new = Text(verbatim: "  " + change.new).foregroundColor(W.fg)
                let title = Text(T(change.titleKey) + ": ").foregroundColor(W.fg)
                (title + old + new).weg(.body)
                    .accessibilityLabel(spoken)
            }
            Text(ChangeText.when(item.entry.date, trip: trip) + ", " + item.entry.date.timeShort).weg(.note)
                .foregroundStyle(W.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.leading, 20)
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .leading) { Capsule().fill(W.ac).frame(width: 6).accessibilityHidden(true) }
        .accessibilityElement(children: .combine)
    }
}

/// „Geändert am 29. Nov., 3 Tage nach der Fahrt“.
enum ChangeText {
    static func when(_ date: Date, trip: Trip) -> String {
        let days = Rules.delayDays(changedAt: date, trip: trip)
        if days == 0 { return T("change.sameDay", date.dayMonthShort) }
        return TN("change.later", days, date.dayMonthShort)
    }
}
