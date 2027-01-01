import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf unter „Ich“: alle Selfies mit Licht und Ergebnis. Wischen oder „Bearbeiten“ löscht (mit Rückfrage), Teilen als Tabelle.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var toDelete: TypeReading?
    @State private var payload: SharePayload?
    @State private var saveFailed = false

    var body: some View {
        List {
            if let current = readings.first?.type {
                Section {
                    Text(ColorInsights.status(readings)).bodyText().listRowSeparator(.hidden)
                    Text(T("history.hint")).bodyText(Ink.quiet).listRowSeparator(.hidden)
                }
                Section {
                    ForEach(readings) { reading in
                        row(reading, current: current)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(T("common.delete"), role: .destructive) { toDelete = reading }
                            }
                    }
                    // Zweiter, sichtbarer Weg zum Wischen: „Bearbeiten“ in der Kopfzeile. Gefragt wird genauso.
                    .onDelete { offsets in toDelete = offsets.first.map { readings[$0] } }
                }
                Section {
                    ForEach(badges.all) { badge in
                        HStack(alignment: .firstTextBaseline) {
                            Text(T("badge.\(badge.id).d")).bodyText(badges.isUnlocked(badge.id) ? Ink.text : Ink.quiet)
                            Spacer()
                            if badges.isUnlocked(badge.id) { Image(systemName: "checkmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(Ink.text) }
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityValue(badges.isUnlocked(badge.id) ? T("history.done") : T("history.todo"))
                    }
                } header: {
                    Text(T("history.badges")).sectionText().textCase(nil)
                }
            } else {
                Text(T("history.empty")).bodyText(Ink.quiet).listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .navigationTitle(T("history.title"))
        .saveFailedAlert($saveFailed)
        .toolbar {
            if !readings.isEmpty {
                Button(T("history.export"), systemImage: "square.and.arrow.up", action: export)
                EditButton()
            }
        }
        .confirmationDialog(T("history.delete.title"), isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
                            titleVisibility: .visible, presenting: toDelete) { reading in
            Button(T("common.delete"), role: .destructive) { delete(reading) }
        } message: { _ in
            if readings.count == 1 { Text(T("history.delete.last")) }
        }
        .sheet(item: $payload, onDismiss: nil) { payload in
            ShareSheet(items: payload.items) { _ in
                payload.cleanUp()
                self.payload = nil
            }
            .presentationDetents([.medium, .large])
            .onDisappear { payload.cleanUp() }
        }
    }

    private func row(_ reading: TypeReading, current: SeasonType) -> some View {
        HStack(spacing: 14) {
            StripRail(colors: reading.detected.railOrder, height: 44, showsNames: false).frame(width: 84).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(reading.detected.title).bodyText(weight: .semibold)
                Text(detail(reading, current: current)).quietText(14)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func detail(_ reading: TypeReading, current: SeasonType) -> String {
        let day = reading.date.dayMonthYear
        if reading.isManual { return "\(day) · \(T("palette.manual"))" }
        let light = T("lighting.\(reading.lighting)")
        return reading.detected == current ? "\(day) · \(light)" : "\(day) · \(light) · \(T("history.other"))"
    }

    private func delete(_ reading: TypeReading) {
        ColorInsights.prepareDeletion(of: reading, in: readings)
        let isLast = readings.count == 1
        context.delete(reading)
        guard context.keep() else {
            saveFailed = true
            return
        }
        // Das letzte Selfie im Arbeitsspeicher könnte zu diesem Eintrag gehören.
        SelfieMemory.shared.forget()
        if isLast { ConfirmReminder.cancel() }
        Achievements.evaluate(context: context, badges: badges)
    }

    /// Verlauf als CSV-Datei, frei und ohne Abo. Die Zwischendatei wird nach dem Teilen gelöscht.
    private func export() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Farbsaison.csv")
        guard let data = ("\u{FEFF}" + TableRegion.adapted(ColorInsights.exportCSV(readings))).data(using: .utf8),
              (try? data.write(to: url, options: .atomic)) != nil else {
            saveFailed = true
            return
        }
        payload = SharePayload(items: [url], file: url)
    }
}
