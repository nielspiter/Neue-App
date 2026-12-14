import SwiftUI
import SwiftData
import PhotoCore

// MARK: - Tritte zählen (wie Leitbild: Start, je Tritt ein Tipp, Fertig; zusätzlich nachtragen)

struct KickCounterView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \KickSession.start, order: .reverse) private var sessions: [KickSession]
    @State private var showManual = false

    private var running: KickSession? { sessions.first { $0.end == nil } }

    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        VStack(spacing: 4) {
                            Text("\(running?.count ?? 0)")
                                .font(.system(size: 64, weight: .bold, design: theme.fontDesign))
                                .foregroundStyle(theme.accent)
                                .contentTransition(.numericText())
                            Text(running.map { T("kick.running", DurationText.clock($0.duration)) } ?? T("kick.idle"))
                                .font(theme.font(.subheadline))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button(action: kick) {
                        Label(T("kick.button"), systemImage: "shoeprints.fill")
                            .font(theme.font(.title3, weight: .bold))
                            .frame(maxWidth: .infinity, minHeight: 64)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    .accessibilityHint(T("kick.button.hint"))
                    if running != nil {
                        Button(T("kick.finish"), action: finish)
                            .font(theme.font(.headline))
                            .frame(minHeight: 44)
                    }
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
            } footer: {
                Text(T("kick.footer"))
            }
            Section(T("kick.history")) {
                if sessions.filter({ $0.end != nil }).isEmpty {
                    Text(T("kick.empty")).foregroundStyle(.secondary)
                }
                ForEach(sessions.filter { $0.end != nil }) { session in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.start.formatted(date: .abbreviated, time: .shortened))
                            if session.manual { Text(T("kick.manual.tag")).font(.caption).foregroundStyle(.secondary) }
                        }
                        Spacer()
                        Text(T("kick.row", session.count, DurationText.clock(session.duration)))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
                .onDelete { offsets in
                    let done = sessions.filter { $0.end != nil }
                    offsets.map { done[$0] }.forEach { context.delete($0) }
                    try? context.save()
                }
            }
        }
        .navigationTitle(T("tool.kicks"))
        .toolbar {
            Button { showManual = true } label: { Label(T("kick.manual"), systemImage: "plus") }
        }
        .sheet(isPresented: $showManual) { ManualKickSheet() }
    }

    private func kick() {
        if let running {
            running.count += 1
        } else {
            context.insert(KickSession(count: 1))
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
                        context.insert(KickSession(start: start, end: start.addingTimeInterval(Double(minutes) * 60), count: count, manual: true))
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Wehen-Timer (ein Knopf: Wehe beginnt / Wehe endet)

struct ContractionTimerView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Contraction.start, order: .reverse) private var all: [Contraction]
    @State private var confirmClear = false

    private var running: Contraction? { all.first { $0.end == nil } }
    private var done: [Contraction] { all.filter { $0.end != nil } }

    var body: some View {
        List {
            Section {
                Label(T("ctr.safety"), systemImage: "phone.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
            } footer: {
                Text(T("ctr.rule"))
            }
            Section {
                VStack(spacing: 14) {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        VStack(spacing: 4) {
                            Text(running.map { DurationText.clock(context.date.timeIntervalSince($0.start)) }
                                 ?? done.first.map { DurationText.clock(context.date.timeIntervalSince($0.start)) } ?? "0:00")
                                .font(.system(size: 56, weight: .bold, design: theme.fontDesign))
                                .monospacedDigit()
                                .foregroundStyle(running == nil ? Color.primary : theme.accent)
                            Text(running != nil ? T("ctr.during") : (done.isEmpty ? T("ctr.idle") : T("ctr.since")))
                                .font(theme.font(.subheadline))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button(action: toggle) {
                        Text(running == nil ? T("ctr.start") : T("ctr.stop"))
                            .font(theme.font(.title3, weight: .bold))
                            .frame(maxWidth: .infinity, minHeight: 64)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(running == nil ? theme.accent : .orange)
                }
                .padding(.vertical, 8)
            }
            let hour = ContractionMath.lastHour(all)
            if !hour.isEmpty {
                Section(T("ctr.hour")) {
                    LabeledContent(T("ctr.count"), value: "\(hour.count)")
                    if let d = ContractionMath.averageDuration(hour) { LabeledContent(T("ctr.avg.duration"), value: DurationText.clock(d)) }
                    if let g = ContractionMath.averageInterval(hour) { LabeledContent(T("ctr.avg.interval"), value: DurationText.clock(g)) }
                }
            }
            if ContractionMath.suggestsCalling(all) {
                Section {
                    Label(T("ctr.call"), systemImage: "phone.fill")
                        .font(theme.font(.headline))
                        .foregroundStyle(theme.accent)
                }
            }
            Section(T("ctr.list")) {
                if done.isEmpty { Text(T("ctr.empty")).foregroundStyle(.secondary) }
                ForEach(Array(done.enumerated()), id: \.element.id) { index, item in
                    HStack {
                        Text(item.start.formatted(date: .omitted, time: .shortened))
                        Spacer()
                        Text(T("ctr.row.duration", DurationText.clock(item.duration ?? 0))).monospacedDigit()
                        if let gap = ContractionMath.interval(done, at: index) {
                            Text(T("ctr.row.interval", DurationText.clock(gap))).monospacedDigit().foregroundStyle(.secondary)
                        }
                    }
                    .font(theme.font(.subheadline))
                }
            }
        }
        .navigationTitle(T("tool.contractions"))
        .toolbar {
            if !all.isEmpty {
                Button(T("ctr.clear"), role: .destructive) { confirmClear = true }
            }
        }
        .confirmationDialog(T("ctr.clear.q"), isPresented: $confirmClear, titleVisibility: .visible) {
            Button(T("ctr.clear"), role: .destructive) {
                all.forEach { context.delete($0) }
                try? context.save()
            }
        }
    }

    private func toggle() {
        if let running {
            running.end = .now
        } else {
            context.insert(Contraction())
        }
        try? context.save()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
