import SwiftUI
import SwiftData
import PhotoCore

/// Morgen-Eintrag (Nachtdruck, Platz 1 Astra-2-2): Gefühl als fünf Wortzeilen, ein Tipp genügt, alles Weitere freiwillig.
/// Nichts ist vorausgewählt. Dient auch zum Ändern einer Nacht.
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
                    Text(T("morning.title") + " · " + (night.wakeTime ?? night.bedtime).local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                    SerifTitle(T("morning.feeling"), style: .title)
                    timesBar
                    feelingCard
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("morning.more")).font(Typo.title(21))
                        Text(T("morning.more.sub")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                    }
                    .padding(.top, 10)
                    latencyCard
                    wakeupsCard
                    memoCard
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(T("morning.evening"))
                        NoteChips(selection: $notes)
                    }
                    .nachtCard(padding: 14)
                    Text(T("morning.private")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Text(T("morning.delete")).font(Typo.text(16)).foregroundStyle(Palette.accentInk).frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .padding(.horizontal, 22).padding(.vertical, 12)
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

    /// Fünf Zeilen von „Sehr gut“ bis „Sehr schlecht“, Auswahl Mint mit Haken (Wort statt Gesicht, alle Sprachen).
    private var feelingCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(Feeling.range).reversed(), id: \.self) { value in
                let on = night.feeling == value
                Button { night.feeling = value } label: {
                    HStack(spacing: 22) {
                        Text("\(value)").font(Typo.book(22, relativeTo: .title3)).frame(minWidth: 18)
                        Text(Feeling.title(value)).font(Typo.text(18, relativeTo: .body, bold: on))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        if on { Image(systemName: "checkmark").font(.body.weight(.semibold)) }
                    }
                    .foregroundStyle(on ? Palette.accentInk : Palette.ink)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 56)
                    .background(on ? Palette.accentSoft : .clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Feeling.title(value))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(6)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }

    /// Bettzeit als Linie von–bis, ganze Zeile antippbar („Bettzeiten ändern“). Dauer = Zeit im Bett, nicht Schlaf.
    private var timesBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { withAnimation { editTimes.toggle() } } label: {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 10) {
                        Text(night.bedtime.local(date: .omitted, time: .shortened)).monospacedDigit()
                        Rectangle().fill(Palette.accent).frame(height: 1)
                        Text(wake.local(date: .omitted, time: .shortened)).monospacedDigit()
                        Text(T("morning.inbed", SleepMath.durationText(max(0, wake.timeIntervalSince(night.bedtime)))))
                            .font(Typo.text(16, bold: true))
                    }
                    .font(Typo.text(16))
                    Text(T("morning.times.hint")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.mint)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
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
                            .font(Typo.text(16, bold: on))
                            .lineLimit(2).minimumScaleFactor(0.85).multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(on ? Palette.accentInk : Palette.ink)
                            .background(on ? Palette.accentSoft : Palette.card, in: Capsule())
                            .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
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
                    .font(Typo.book(26, relativeTo: .title2)).monospacedDigit()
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
                .foregroundStyle(Palette.accentInk)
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
