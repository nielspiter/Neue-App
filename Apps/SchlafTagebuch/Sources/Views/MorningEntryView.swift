import SwiftUI
import SwiftData
import PhotoCore

/// Morgen-Eintrag (Entwurf Ablauf-B1): alles auf einer Seite, mit vier Tipps fertig. Dient auch zum Ändern einer Nacht.
struct MorningEntryView: View {
    @Bindable var night: Night
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var editTimes = false
    @State private var confirmDelete = false
    @State private var wake: Date = .now
    @State private var notes: Set<EveningNote> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        SerifTitle(T("morning.title"), style: .title)
                        Text((night.wakeTime ?? night.bedtime).formatted(.dateTime.weekday(.wide).day().month(.wide)))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    feelingCard
                    timesBar
                    latencyCard
                    HStack(alignment: .top, spacing: 12) {
                        wakeupsCard
                        memoCard
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(T("morning.evening"))
                        NoteChips(selection: $notes)
                    }
                    .nachtCard(padding: 14)
                    Text(T("morning.private")).font(.footnote).foregroundStyle(Palette.muted)
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Text(T("morning.delete")).frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .padding(16)
            }
            .nachtBackground()
            .safeAreaInset(edge: .bottom) {
                Button(T("morning.save"), action: save)
                    .buttonStyle(.primary)
                    .disabled(!Feeling.range.contains(night.feeling))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    .background(Palette.ground)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("morning.later")) { dismiss() }
                }
            }
            .confirmationDialog(T("morning.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("morning.delete"), role: .destructive) {
                    context.delete(night)
                    try? context.save()
                    dismiss()
                }
            }
            .onAppear {
                wake = night.wakeTime ?? .now
                notes = Set(night.notes)
            }
        }
    }

    private var feelingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(T("morning.feeling"))
            HStack(spacing: 4) {
                ForEach(Array(Feeling.range), id: \.self) { value in
                    let on = night.feeling == value
                    Button { night.feeling = value } label: {
                        VStack(spacing: 6) {
                            FeelingFace(value: value, size: 44)
                                .padding(4)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(on ? Palette.accent : .clear, lineWidth: 2))
                            Text(Feeling.title(value))
                                .font(.caption.weight(on ? .bold : .regular))
                                .foregroundStyle(on ? Palette.accent : Palette.muted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Feeling.title(value))
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
        .nachtCard(padding: 14)
    }

    private var timesBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { withAnimation { editTimes.toggle() } } label: {
                HStack {
                    Image(systemName: "moon.fill")
                    Text("\(night.bedtime.formatted(date: .omitted, time: .shortened)) – \(wake.formatted(date: .omitted, time: .shortened))")
                        .monospacedDigit()
                    Spacer()
                    Text(SleepMath.durationText(SleepMath.sleepDuration(bed: night.bedtime, wake: wake, latencyMinutes: night.latency.rawValue)))
                        .font(.system(.title3, design: .serif, weight: .semibold))
                    Image(systemName: editTimes ? "chevron.up" : "pencil")
                }
                .foregroundStyle(Palette.nightInk)
                .padding(.horizontal, 16)
                .frame(minHeight: 54)
                .background(Palette.night, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("morning.times.hint"))
            if editTimes {
                VStack(spacing: 4) {
                    DatePicker(T("morning.times.bed"), selection: $night.bedtime, in: ...wake, displayedComponents: [.date, .hourAndMinute])
                    DatePicker(T("morning.times.wake"), selection: $wake, in: night.bedtime..., displayedComponents: [.date, .hourAndMinute])
                }
                .nachtCard(padding: 12)
            }
        }
    }

    private var latencyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("morning.latency"))
            HStack(spacing: 6) {
                ForEach(Latency.allCases.filter { $0 != .unknown }) { value in
                    let on = night.latency == value
                    Button { night.latency = on ? .unknown : value } label: {
                        Text(value.title)
                            .font(.subheadline.weight(.medium))
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(on ? Palette.accent : Palette.ink)
                            .background(on ? Palette.accentSoft : Palette.card, in: Capsule())
                            .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: on ? 1.5 : 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
        .nachtCard(padding: 14)
    }

    private var wakeupsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("morning.wakeups"))
            HStack(spacing: 10) {
                stepButton("minus") { night.wakeups = max(0, night.wakeups - 1) }
                Text("\(night.wakeups)")
                    .font(.system(.title2, design: .serif, weight: .semibold)).monospacedDigit()
                    .frame(minWidth: 28)
                    .foregroundStyle(Palette.ink)
                stepButton("plus") { night.wakeups = min(20, night.wakeups + 1) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityValue("\(night.wakeups)")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: night.wakeups = min(20, night.wakeups + 1)
                case .decrement: night.wakeups = max(0, night.wakeups - 1)
                @unknown default: break
                }
            }
        }
        .nachtCard(padding: 14)
    }

    private var memoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("morning.memo"))
            TextField(T("morning.memo.placeholder"), text: $night.memo, axis: .vertical)
                .lineLimit(2...3)
                .foregroundStyle(Palette.ink)
        }
        .nachtCard(padding: 14)
    }

    private func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(Palette.accent)
                .frame(width: 44, height: 44)
                .background(Palette.accentSoft, in: Circle())
        }
        .buttonStyle(.plain)
    }

    private func save() {
        night.wakeTime = wake
        night.notes = EveningNote.allCases.filter { notes.contains($0) }
        try? context.save()
        core.notePositiveMoment()
        dismiss()
    }
}
