import SwiftUI
import SwiftData
import PhotoCore

// MARK: - Tritte zählen (wie Leitbild: Start, je Tritt ein Tipp, Fertig; zusätzlich nachtragen)

struct KickCounterView: View {
    @Environment(DayClock.self) private var day
    @Environment(\.modelContext) private var context
    @Query(sort: \KickSession.start, order: .reverse) private var sessions: [KickSession]
    @State private var showManual = false

    private var running: KickSession? { sessions.first { $0.end == nil } }

    /// Nach dem Ende der Begleitung nur noch die eigenen Aufzeichnungen, kein Zählen und kein Text zu Kindsbewegungen.
    private let closed = PregnancyPhase.current().isClosed

    var body: some View {
        List {
            if !closed { counter }
            history
        }
        .passBackground()
        .navigationTitle(T("tool.kicks"))
        .toolbar {
            if !closed {
                Button { showManual = true } label: { Label(T("kick.manual"), systemImage: "plus") }
            }
        }
        .sheet(isPresented: $showManual) { ManualKickSheet() }
        .onAppear(perform: closeForgotten)
        .onChange(of: day.now) { _, _ in closeForgotten() }
    }

    @ViewBuilder
    private var counter: some View {
        Section {
            VStack(spacing: 16) {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    VStack(spacing: 4) {
                        Text("\(running?.count ?? 0)")
                            .font(Pass.number(88))
                            .foregroundStyle(Pass.ink)
                            .contentTransition(.numericText())
                        Text(running.map { T("kick.running", DurationText.clock($0.duration)) } ?? T("kick.idle"))
                            .font(Pass.body(15))
                            .foregroundStyle(Pass.mute)
                    }
                }
                Button(T("kick.button"), action: kick)
                .buttonStyle(PassButtonStyle(height: 66))
                .accessibilityHint(T("kick.button.hint"))
                if running != nil {
                    Button(T("kick.finish"), action: finish)
                        .font(Pass.body(16, bold: true))
                        .foregroundStyle(Pass.ink)
                        .frame(minHeight: 44)
                        .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
        }
        // Steht immer da, auch nach zehn Tritten: Eine Zahl beruhigt nicht, das eigene Gefühl zählt.
        Section {
            Text(T("kick.footer")).font(Pass.body(16)).foregroundStyle(Pass.ink)
            UrgentLink()
        }
    }

    private var history: some View {
        Section(T("kick.history")) {
            if sessions.filter({ $0.end != nil }).isEmpty {
                Text(T("kick.empty")).foregroundStyle(Pass.mute)
            }
            ForEach(sessions.filter { $0.end != nil }) { session in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(session.start.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale)))
                        if session.manual { Text(T("kick.manual.tag")).font(Pass.caption).foregroundStyle(Pass.mute) }
                    }
                    Spacer()
                    Text(KickRules.text(session))
                        .monospacedDigit()
                        .foregroundStyle(Pass.mute)
                }
            }
            .onDelete { offsets in
                let done = sessions.filter { $0.end != nil }
                offsets.map { done[$0] }.forEach { context.delete($0) }
                try? context.save()
            }
        }
    }

    private func closeForgotten() {
        if KickRules.closeForgotten(sessions) { try? context.save() }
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
        try? context.save()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func finish() {
        running?.end = .now
        try? context.save()
    }
}

/// Tritte nachtragen (Wunsch aus den Bewertungen des Leitbilds).
private struct ManualKickSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var start = Date.now.addingTimeInterval(-3600)
    @State private var minutes = 30
    @State private var count = 10

    var body: some View {
        NavigationStack {
            Form {
                DatePicker(T("kick.manual.start"), selection: $start, in: ...Date.now)
                Stepper(T("kick.manual.minutes", minutes), value: $minutes, in: 1...240, step: 5)
                Stepper(T("kick.manual.count", count), value: $count, in: 1...200)
            }
            .navigationTitle(T("kick.manual"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        context.insert(KickSession(start: start, end: min(start.addingTimeInterval(Double(minutes) * 60), .now), count: count, manual: true))
                        try? context.save()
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
    @State private var confirmClear = false

    private var running: Contraction? { all.first { $0.end == nil } }
    private var done: [Contraction] { all.filter { $0.end != nil } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                switch closed ? .none : ContractionMath.advice(all, week: Pregnancy.currentWeek(now: day.now), now: max(day.now, .now)) {
                case .early: call(T("ctr.early"))
                case .call: call(T("ctr.call"))
                case .unknownWeek: call(T("ctr.noweek"))
                case .none:
                    if !closed { Text(T("ctr.safety")).font(Pass.body(16)).foregroundStyle(Pass.ink) }
                }
                NavigationLink { UrgentView() } label: { Label(T("urgent.title"), systemImage: "phone") }
                    .buttonStyle(PassLinkStyle())
                let hour = ContractionMath.lastHour(all)
                if !hour.isEmpty { hourFields(hour) }
                table
                if !closed {
                    Text(T("ctr.rule")).font(Pass.caption).foregroundStyle(Pass.mute)
                    Text(T("ctr.forgotten")).font(Pass.caption).foregroundStyle(Pass.mute)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .passBackground()
        .safeAreaInset(edge: .bottom) { if !closed { clockAndButton } }
        // Astra Runde 1 (hoch): kein roter Prüfknopf direkt unter dem Stopp-Knopf.
        .hidesShellScanButton()
        .navigationTitle(T("tool.contractions"))
        .toolbar {
            if !all.isEmpty {
                Menu {
                    // Der häufigste Fehler ist ein Tipp zu viel; dafür muss nicht alles weg.
                    Button(T("ctr.clear.last"), systemImage: "arrow.uturn.backward") { deleteLast() }
                    Button(T("ctr.clear"), systemImage: "trash", role: .destructive) { confirmClear = true }
                } label: {
                    Label(T("common.delete"), systemImage: "trash")
                }
            }
        }
        .onAppear(perform: closeForgotten)
        .onChange(of: day.now) { _, _ in closeForgotten() }
        .confirmationDialog(T("ctr.clear.q"), isPresented: $confirmClear, titleVisibility: .visible) {
            Button(T("ctr.clear"), role: .destructive) {
                all.forEach { context.delete($0) }
                try? context.save()
            }
        }
    }

    private func call(_ text: String) -> some View {
        Label(text, systemImage: "phone.fill")
            .font(Pass.head(20, relativeTo: .title3))
            .foregroundStyle(Verdict.avoid.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private func hourFields(_ hour: [Contraction]) -> some View {
        let interval = ContractionMath.averageInterval(hour).map(DurationText.clock) ?? "–"
        let duration = ContractionMath.averageDuration(hour).map(DurationText.clock) ?? "–"
        // Große Schrift / lange Sprachen: untereinander statt nebeneinander (Blindtest v2).
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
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
        .background(Pass.paper, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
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
                    Text(item.start.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguage.locale))).frame(maxWidth: .infinity, alignment: .leading)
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

    private var clockAndButton: some View {
        VStack(spacing: 8) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                VStack(spacing: 0) {
                    Text(running.map { DurationText.clock(context.date.timeIntervalSince($0.start)) }
                         ?? done.first.map { DurationText.clock(context.date.timeIntervalSince($0.start)) } ?? "0:00")
                        .font(Pass.number(52))
                        .monospacedDigit()
                        .foregroundStyle(Pass.ink)
                    Text(running != nil ? T("ctr.during") : (done.isEmpty ? T("ctr.idle") : T("ctr.since")))
                        .font(Pass.body(14))
                        .foregroundStyle(Pass.mute)
                }
            }
            Button(running == nil ? T("ctr.start") : T("ctr.stop"), action: toggle)
                .buttonStyle(PassButtonStyle(height: 66))
        }
        .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 6)
        .background(Pass.background)
    }

    private func closeForgotten() {
        if ContractionMath.closeForgotten(all) { try? context.save() }
    }

    private func deleteLast() {
        guard let last = all.first else { return }
        context.delete(last)
        try? context.save()
    }

    private func toggle() {
        if let running {
            ContractionMath.finish(running)
        } else {
            context.insert(Contraction())
        }
        try? context.save()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
