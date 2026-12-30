import SwiftUI
import SwiftData
import PhotoCore

// MARK: - Tritte zählen (der Bauch ist die Taste; zusätzlich zurücknehmen und nachtragen)

struct KickCounterView: View {
    @Environment(DayClock.self) private var day
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @Query(sort: \KickSession.start, order: .reverse) private var sessions: [KickSession]
    @State private var showManual = false
    /// Platz unter dem Bild für Warntext, Tasten und letzte Runde; wächst mit der Schrift.
    @ScaledMetric(relativeTo: .body) private var textRoom: CGFloat = 310
    /// Beule der Bauchlinie, in Punkt.
    @State private var bump: CGFloat = 0

    private var running: KickSession? { sessions.first { $0.end == nil } }
    private var last: KickSession? { sessions.first { $0.end != nil } }

    /// Nach dem Ende der Begleitung nur noch die eigenen Aufzeichnungen, kein Zählen und kein Text zu Kindsbewegungen.
    private let closed = PregnancyPhase.current().isClosed

    var body: some View {
        if closed { KickHistoryView() } else { counter }
    }

    private var counter: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if typeSize.isAccessibilitySize {
                        largeHeader.padding(.horizontal, Pass.side).padding(.top, proxy.safeAreaInsets.top + 8)
                    } else {
                        picture(width: proxy.size.width, top: proxy.safeAreaInsets.top - Pass.bar,
                                visible: proxy.size.height + proxy.safeAreaInsets.top)
                    }
                    VStack(alignment: .leading, spacing: 16) {
                        // Steht immer da, auch nach zehn Tritten: Eine Zahl beruhigt nicht, das eigene Gefühl zählt.
                        WarningText(text: T("kick.footer"))
                        CallButtons()
                        lastRound
                    }
                    .padding(.horizontal, Pass.side).padding(.top, 14).padding(.bottom, 28)
                }
            }
            .scrollIndicators(.hidden)
            .clearTop()
            .ignoresSafeArea(edges: .top)
        }
        .background(Pass.background.ignoresSafeArea())
        .navigationTitle(T("tool.kicks"))
        .plainBar()
        .barItem {
            Button { showManual = true } label: { PassRound(symbol: "plus") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("kick.manual"))
        }
        .sheet(isPresented: $showManual) { ManualKickSheet() }
        .onAppear(perform: closeForgotten)
        .onChange(of: day.now) { _, _ in closeForgotten() }
    }

    // MARK: Bild

    private var girth: CGFloat {
        guard let due = CalendarDay.date(dueDay) else { return Growing.share(week: 23) }
        let found = Pregnancy.progress(due: due, now: day.now)
        // Ganz früh wäre die Taste zu schmal zum Treffen.
        return max(Growing.share(week: found.week, day: found.day), 0.4)
    }

    /// Das Bild gibt nach, damit auch „Zuletzt“ frei über der Tableiste steht.
    private func picture(width: CGFloat, top: CGFloat, visible: CGFloat) -> some View {
        let wide: CGFloat = width / 393
        let height: CGFloat = min(509, max(visible - top - textRoom, 380))
        let part: CGFloat = height / 509
        let unit: CGFloat = 4.3 * (height - 79) / 430
        let line = BellyLine(girth: girth, apexY: top + 75 + (62 + 3 * girth) * unit, unit: unit, unitX: 4.3 * wide, kick: bump)
        return ZStack(alignment: .topLeading) {
            Button(action: kick) {
                ZStack(alignment: .topLeading) {
                    line.fill(Pass.belly)
                    Text(T("kick.tap")).font(Pass.head(25, relativeTo: .title2)).foregroundStyle(Color.white)
                        .multilineTextAlignment(.leading)
                        .minimumScaleFactor(0.7)
                        .frame(width: 158 * wide, height: 100 * part, alignment: .topLeading)
                        .padding(.leading, 30).padding(.top, top + 281 * part)
                }
                .contentShape(line)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("kick.button"))
            .accessibilityHint(T("kick.button.hint"))
            VStack(alignment: .leading, spacing: 0) {
                // Lange Titel brechen in zwei kleinere Zeilen um, statt abzureißen; die Zahl darunter bleibt an ihrem Platz.
                Text(T("tool.kicks")).font(Pass.head(28, relativeTo: .title)).foregroundStyle(Pass.ink)
                    .lineLimit(2).minimumScaleFactor(0.5)
                    .frame(height: 46, alignment: .topLeading)
                    .accessibilityAddTraits(.isHeader)
                count(size: 104 * part).padding(.top, -16)
            }
            .padding(.leading, 166 * wide).padding(.trailing, 64).padding(.top, top + 3)
            .allowsHitTesting(false)
            if running != nil {
                Button(T("kick.undo"), action: undo)
                    .font(Pass.body(15, bold: true, relativeTo: .subheadline)).foregroundStyle(Color.white)
                    .multilineTextAlignment(.leading)
                    .buttonStyle(.plain)
                    .frame(width: 150 * wide, alignment: .leading)
                    .frame(minHeight: 44)
                    .padding(.leading, 30).padding(.top, top + 384 * part)
                Button(T("kick.finish"), action: finish)
                    .buttonStyle(PassOutlineStyle())
                    .frame(width: 112)
                    .padding(.trailing, Pass.side).padding(.top, top + 443 * part)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .frame(width: width, height: top + height, alignment: .topLeading)
        .clipped()
    }

    /// Zahl und Zeit seit dem ersten Tritt der Runde.
    private func count(size: CGFloat) -> some View {
        TimelineView(.periodic(from: .now, by: 20)) { timeline in
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "\(running?.count ?? 0)")
                    .font(Pass.number(size)).monospacedDigit().foregroundStyle(Pass.ink)
                    .contentTransition(.numericText())
                    .lineLimit(1).minimumScaleFactor(0.5)
                if let running {
                    Text(T("kick.since", max(Int(timeline.date.timeIntervalSince(running.start) / 60), 0)))
                        .font(Pass.body(17)).foregroundStyle(Pass.mute)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Größte Schriften: kein Bild, dafür eine Taste in voller Breite, direkt unter der Zahl.
    private var largeHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("tool.kicks")).font(Pass.head(28, relativeTo: .title)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
            count(size: 80)
            Button(T("kick.button"), action: kick)
                .buttonStyle(PassButtonStyle(height: 66))
                .accessibilityHint(T("kick.button.hint"))
            if running != nil {
                Button(T("kick.undo"), action: undo).buttonStyle(PassLinkStyle())
                Button(T("kick.finish"), action: finish).buttonStyle(PassOutlineStyle())
            } else {
                Text(T("kick.idle")).font(Pass.body(16)).foregroundStyle(Pass.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var lastRound: some View {
        if let last {
            NavigationLink { KickHistoryView() } label: {
                PassRow(title: T("kick.last"), detail: KickRules.text(last) + ", " + RelativeDay.text(last.start), minHeight: 44)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Zählen

    private func closeForgotten() {
        if KickRules.closeForgotten(sessions) { context.keep() }
    }

    private func kick() {
        KickRules.closeForgotten(sessions)
        if let running {
            running.count += 1
            running.last = .now
        } else {
            let session = KickSession(count: 1)
            session.last = session.start
            context.insert(session)
        }
        guard context.keep() else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        guard !reduceMotion else { return }
        withAnimation(.easeOut(duration: 0.09)) {
            bump = 16
        } completion: {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { bump = 0 }
        }
    }

    /// Ein Tipp zu viel: Der erste Tritt einer Runde nimmt die Runde mit zurück.
    private func undo() {
        guard let running else { return }
        if running.count > 1 { running.count -= 1 } else { context.delete(running) }
        context.keep()
        Haptics.tick()
    }

    private func finish() {
        running?.end = .now
        context.keep()
    }
}

/// Alle Runden, zum Löschen nach links wischen.
struct KickHistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \KickSession.start, order: .reverse) private var sessions: [KickSession]
    @Environment(UndoCenter.self) private var undo: UndoCenter?

    private var done: [KickSession] { sessions.filter { $0.end != nil } }

    var body: some View {
        List {
            Section(T("kick.history")) {
                if done.isEmpty { Text(T("kick.empty")).foregroundStyle(Pass.mute) }
                ForEach(done) { row($0) }
                    .onDelete { offsets in
                        let shown = done
                        context.remove(offsets.map { shown[$0] }, undo: undo)
                    }
            }
        }
        .passBackground()
        .navigationTitle(T("tool.kicks"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ session: KickSession) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.start.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))
                if session.manual { Text(T("kick.manual.tag")).font(Pass.caption).foregroundStyle(Pass.mute) }
            }
            Spacer()
            Text(KickRules.text(session))
                .monospacedDigit()
                .foregroundStyle(Pass.mute)
        }
    }
}

/// „Gestern, 21:15“ in der Sprache der App.
enum RelativeDay {
    static func text(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = AppLanguage.locale
        formatter.calendar = CalendarDay.calendar
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter.string(from: date)
    }
}

/// Tritte nachtragen (Wunsch aus den Bewertungen des Leitbilds).
private struct ManualKickSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var start = Date.now.addingTimeInterval(-3600)
    @State private var minutes = 30
    @State private var count = 10
    @State private var saveFailed = false
    @State private var initialStart: Date?

    private var isChanged: Bool { count != 10 || minutes != 30 || (initialStart != nil && initialStart != start) }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker(T("kick.manual.start"), selection: $start, in: ...Date.now).environment(\.calendar, CalendarDay.calendar)
                Stepper(T("kick.manual.minutes", minutes), value: $minutes, in: 1...240, step: 5)
                Stepper(T("kick.manual.count", count), value: $count, in: 1...200)
            }
            .navigationTitle(T("kick.manual"))
            .saveAlert($saveFailed)
            .interactiveDismissDisabled(isChanged)
            .onAppear { if initialStart == nil { initialStart = start } }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        context.insert(KickSession(start: start, end: min(start.addingTimeInterval(Double(minutes) * 60), .now), count: count, manual: true))
                        guard context.keep(tells: false) else { saveFailed = true; return }
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Wehen-Timer (ein Knopf: Wehe beginnt / Wehe endet)

struct ContractionTimerView: View {
    @Environment(DayClock.self) private var day
    @Environment(\.modelContext) private var context
    @Query(sort: \Contraction.start, order: .reverse) private var all: [Contraction]
    private let closed = PregnancyPhase.current().isClosed
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var confirmClear = false
    @Environment(UndoCenter.self) private var undo: UndoCenter?

    private var running: Contraction? { all.first { $0.end == nil } }
    private var done: [Contraction] { all.filter { $0.end != nil } }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if closed {
                        Color.clear.frame(height: proxy.safeAreaInsets.top)
                    } else {
                        header(width: proxy.size.width, top: proxy.safeAreaInsets.top)
                    }
                    VStack(alignment: .leading, spacing: 16) {
                        if !closed {
                            // Der Knopf steht gleich unter der Uhr, darunter in jedem Zustand, wann anzurufen ist.
                            Button(running == nil ? T("ctr.start") : T("ctr.stop"), action: toggle)
                                .buttonStyle(PassButtonStyle(height: 66))
                            advice
                            CallButtons()
                        }
                        let hour = ContractionMath.lastHour(all)
                        if !hour.isEmpty { hourFields(hour) }
                        table
                        if !closed {
                            Text(T("ctr.rule")).font(Pass.caption).foregroundStyle(Pass.mute)
                            Text(T("ctr.forgotten")).font(Pass.caption).foregroundStyle(Pass.mute)
                        }
                    }
                    .padding(.horizontal, Pass.side)
                }
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .clearTop()
            .ignoresSafeArea(edges: .top)
        }
        .background(Pass.background.ignoresSafeArea())
        // Kein Prüfknopf auf dieser Seite: Hier zählt nur der eine Knopf.
        .hidesShellScanButton()
        .navigationTitle(T("tool.contractions"))
        .plainBar()
        .barItem {
            if !all.isEmpty {
                Menu {
                    // Der häufigste Fehler ist ein Tipp zu viel; dafür muss nicht alles weg.
                    Button(T("ctr.clear.last"), systemImage: "arrow.uturn.backward") { deleteLast() }
                    Button(T("ctr.clear"), systemImage: "trash", role: .destructive) { confirmClear = true }
                } label: {
                    PassRound(symbol: "ellipsis")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.more"))
            }
        }
        .onAppear(perform: closeForgotten)
        .onChange(of: day.now) { _, _ in closeForgotten() }
        .confirmationDialog(T("ctr.clear.q"), isPresented: $confirmClear, titleVisibility: .visible) {
            Button(T("ctr.clear"), role: .destructive) {
                all.forEach { context.delete($0) }
                if context.keep() { undo?.clear() }
            }
        }
    }

    // MARK: Kopf: Uhr am Bauch, die Ringe zeigen eine laufende Wehe

    @ViewBuilder
    private func header(width: CGFloat, top: CGFloat) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("tool.contractions")).font(Pass.head(28, relativeTo: .title)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
                clock
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Pass.side)
            .padding(.top, top + 8)
        } else {
            let start: CGFloat = top - Pass.bar
            let wide: CGFloat = width / 393
            VStack(alignment: .leading, spacing: 0) {
                Text(T("tool.contractions")).font(Pass.head(28, relativeTo: .title)).foregroundStyle(Pass.ink)
                    .lineLimit(2).minimumScaleFactor(0.5)
                    .frame(height: 46, alignment: .topLeading)
                    .accessibilityAddTraits(.isHeader)
                clock.padding(.top, -12)
            }
            // Unter der Leiste: Der Titel hält Abstand zum Menüknopf.
            .padding(.leading, 166 * wide).padding(.trailing, Pass.side).padding(.top, top + 6)
            .frame(width: width, alignment: .leading)
            .frame(minHeight: start + 210, alignment: .topLeading)
            // Halb so hoch wie auf den anderen Seiten: Hier ist die Uhr die Hauptsache.
            .background { rings(apexY: start + 154, unitX: 1.6 * wide) }
            .clipped()
        }
    }

    private func rings(apexY: CGFloat, unitX: CGFloat) -> some View {
        let line = BellyLine(girth: 0.944, apexY: apexY, unit: 1.35, unitX: unitX)
        return ZStack(alignment: .topLeading) {
            line.fill(Pass.belly)
            if running != nil {
                ForEach(1..<4, id: \.self) { index in
                    let girth: CGFloat = 0.944 - CGFloat(index) * 0.19
                    let ringY: CGFloat = apexY - CGFloat(index) * 0.77
                    BellyLine(girth: girth, apexY: ringY, unit: 1.35, unitX: unitX, isFilled: false, contour: 0.944)
                        .stroke(Color.white.opacity(0.62 - Double(index) * 0.15), lineWidth: 3 - CGFloat(index) * 0.5)
                }
                .clipShape(line)
            }
        }
        .accessibilityHidden(true)
    }

    private var clock: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            VStack(alignment: .leading, spacing: 2) {
                Text(clockText(timeline.date))
                    .font(Pass.number(76)).tracking(-2).monospacedDigit()
                    .foregroundStyle(Pass.ink)
                    .lineLimit(1).minimumScaleFactor(0.4)
                    // Große Ziffern haben links Luft, die 1 am meisten: So stehen sie bündig unter dem Titel.
                    .offset(x: clockText(timeline.date).hasPrefix("1") ? -9 : -4)
                Text(running != nil ? T("ctr.during") : (done.isEmpty ? T("ctr.idle") : T("ctr.since")))
                    .font(Pass.body(17))
                    .foregroundStyle(Pass.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func clockText(_ now: Date) -> String {
        guard let start = running?.start ?? done.first?.start else { return "0:00" }
        return DurationText.clock(now.timeIntervalSince(start))
    }

    /// Wann anzurufen ist. Ist es so weit, steht es rot und groß da, sonst der allgemeine Satz.
    @ViewBuilder
    private var advice: some View {
        switch ContractionMath.advice(all, week: Pregnancy.currentWeek(now: day.now), now: max(day.now, .now)) {
        case .early: call(T("ctr.early"))
        case .call: call(T("ctr.call"))
        case .unknownWeek: call(T("ctr.noweek"))
        case .none: WarningText(text: T("ctr.safety"))
        }
    }

    private func call(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: Verdict.avoid.symbol).accessibilityHidden(true)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(Pass.head(20, relativeTo: .title3))
        .foregroundStyle(Verdict.avoid.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func hourFields(_ hour: [Contraction]) -> some View {
        let interval = ContractionMath.averageInterval(hour).map(DurationText.clock) ?? "–"
        let duration = ContractionMath.averageDuration(hour).map(DurationText.clock) ?? "–"
        // Große Schrift / lange Sprachen: untereinander statt nebeneinander (Blindtest v2).
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .bottom, spacing: 0) {
                field(T("ctr.avg.interval"), interval)
                Rectangle().fill(Pass.rule).frame(width: 1)
                field(T("ctr.avg.duration"), duration)
                Rectangle().fill(Pass.rule).frame(width: 1)
                field(T("ctr.count"), "\(hour.count)")
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 0) {
                field(T("ctr.avg.interval"), interval)
                field(T("ctr.avg.duration"), duration)
                field(T("ctr.count"), "\(hour.count)")
            }
        }
        .background(Pass.field, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("ctr.hour"))
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            PassCaption(label).lineLimit(2).minimumScaleFactor(0.8)
            Text(value).font(Pass.head(26, relativeTo: .title2)).foregroundStyle(Pass.ink).monospacedDigit()
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var table: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                PassCaption(T("ctr.col.start")).frame(maxWidth: .infinity, alignment: .leading)
                PassCaption(T("ctr.col.duration")).frame(maxWidth: .infinity, alignment: .leading)
                PassCaption(T("ctr.col.interval")).frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 6)
            PassRule()
            if done.isEmpty {
                Text(T("ctr.empty")).font(Pass.body(15)).foregroundStyle(Pass.mute).padding(.vertical, 10)
            }
            ForEach(Array(done.prefix(30).enumerated()), id: \.element.id) { index, item in
                HStack {
                    Text(item.start.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguage.locale).gregorian)).frame(maxWidth: .infinity, alignment: .leading)
                    Text(item.duration.map(DurationText.clock) ?? "–").frame(maxWidth: .infinity, alignment: .leading)
                    Text(ContractionMath.interval(done, at: index).map(DurationText.clock) ?? "–").frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(Pass.body(15))
                .foregroundStyle(Pass.ink)
                .monospacedDigit()
                .padding(.vertical, 8)
                PassRule()
            }
        }
    }

    private func closeForgotten() {
        if ContractionMath.closeForgotten(all) { context.keep() }
    }

    private func deleteLast() {
        guard let last = all.first else { return }
        context.remove([last], undo: undo)
    }

    private func toggle() {
        if let running {
            ContractionMath.finish(running)
        } else {
            context.insert(Contraction())
        }
        guard context.keep() else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
