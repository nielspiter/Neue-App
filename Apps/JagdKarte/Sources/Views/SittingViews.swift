import SwiftUI
import PhotoCore

/// Laufender Ansitz als Zeile auf Karte und Ansitz: „Ansitz seit 15:40“, darunter der Sitz. Tipp öffnet den Sitz.
struct RunningSittingRow: View {
    let sitting: Sitting
    let action: () -> Void

    var body: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 10) {
                SeatIcon(size: 22, line: 2).foregroundStyle(AppRecipe.onInk)
                    .frame(width: 34, height: 34)
                    .background(AppRecipe.ink, in: Circle())
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("sitting.since", sitting.startText())).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
                    Text(sitting.seatName).jk(13).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right").jk(13, .semibold).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .padding(.leading, 6)
            .padding(.trailing, 14)
            .padding(.vertical, 5)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Kopf des laufenden Ansitzes: wie lange schon, groß, darunter der Streifen vom Beginn bis zum letzten Licht.
struct RunningSittingHead: View {
    let sitting: Sitting
    let place: Coord
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Läuft auch dann mit, wenn sich sonst nichts auf der Seite ändert.
        TimelineView(.periodic(from: .now, by: 30)) { _ in content(ScreenshotSupport.now) }
    }

    private func content(_ now: Date) -> some View {
        let day = Astro.day(now, lat: place.lat, lon: place.lon)
        let light = Astro.light(now, lat: place.lat, lon: place.lon)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("sitting.lead")).jk(15).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
            Text(sitting.duration(now: now).hoursMinutes).jk(typeSize.isAccessibilitySize ? 40 : 54, .light).monospacedDigit()
                .foregroundStyle(AppRecipe.ink).lineLimit(1).minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            if let bar = SittingBar(start: sitting.start, now: now, dawn: day.civilDawn, dusk: day.civilDusk) {
                strip(bar).padding(.top, 10)
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    since(now)
                    Spacer(minLength: 0)
                    if let light { Text(light.line) }
                }
                VStack(alignment: .leading, spacing: 1) {
                    since(now)
                    if let light { Text(light.line) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .jk(15).monospacedDigit().foregroundStyle(AppRecipe.muted)
            .padding(.top, 7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func since(_ now: Date) -> some View { Text(T("sitting.start") + " " + sitting.startText(now: now)) }

    /// Schwarz ist gesessen, Gelb das Licht, das noch kommt.
    private func strip(_ bar: SittingBar) -> some View {
        Canvas { ctx, size in
            func part(_ from: Double, _ to: Double) -> Path {
                Path(CGRect(x: size.width * CGFloat(from), y: 0, width: max(size.width * CGFloat(to - from), 0), height: size.height))
            }
            // Mindestens eine runde Kuppe, damit auch die erste Minute zu sehen ist.
            let done = max(bar.done, Double(size.height / max(size.width, 1)))
            ctx.fill(part(0, 1), with: .color(AppRecipe.yellow))
            if let dawn = bar.dawn { ctx.fill(part(0, dawn), with: .color(AppRecipe.night)) }
            ctx.fill(part(0, done + 0.006), with: .color(AppRecipe.page))
            ctx.fill(part(0, done), with: .color(AppRecipe.ink))
        }
        .frame(height: 14)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }
}

/// Beginn und Ende eines Ansitzes ändern oder ihn löschen. Auch für einen vergessenen: Dann fragt die Seite nach dem Ende.
struct SittingSheet: View {
    let sitting: Sitting
    let onSave: (Date, Date) -> Void
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var start: Date
    @State private var end: Date
    @State private var confirmDelete = false
    @State private var asksDrop = false

    private var isChanged: Bool { start != sitting.start || end != (sitting.end ?? sitting.start) }

    init(sitting: Sitting, onSave: @escaping (Date, Date) -> Void, onDelete: @escaping () -> Void) {
        self.sitting = sitting
        self.onSave = onSave
        self.onDelete = onDelete
        _start = State(initialValue: sitting.start)
        // Vergessen: nichts vermuten, das Ende steht zuerst auf dem Beginn und muss gewählt werden.
        _end = State(initialValue: sitting.end ?? sitting.start)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("sitting.start"), selection: $start, in: entryDates())
                    DatePicker(T("sitting.end"), selection: $end, in: start...max(start, entryDates().upperBound))
                } header: {
                    Text(sitting.seatName)
                } footer: {
                    if sitting.end == nil { Text(T("sitting.forgotten")) }
                }
                Button(role: .destructive) { confirmDelete = true } label: { Text(T("sitting.delete")).foregroundStyle(AppRecipe.bad) }
            }
            .scrollContentBackground(.hidden)
            .background(AppRecipe.page)
            .navigationTitle(T("tab.sit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if isChanged { asksDrop = true } else { dismiss() } }
                        .askBeforeDropping($asksDrop) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { onSave(start, end); dismiss() }.disabled(end <= start)
                }
            }
            .onChange(of: start) { _, new in if end < new { end = new } }
            .confirmationDialog(T("form.delete.named", sitting.seatName), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) { onDelete(); dismiss() }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
        .tint(AppRecipe.ink)
        .interactiveDismissDisabled(isChanged)
        .presentationDetents([.medium, .large])
        .presentationBackground(AppRecipe.page)
    }
}
