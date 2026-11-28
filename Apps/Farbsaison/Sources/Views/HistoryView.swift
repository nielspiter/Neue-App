import SwiftUI
import SwiftData
import PhotoCore

/// "Verlauf": alle Selfies mit Licht und Ergebnis. Zeigt, wie oft der Typ bestätigt wurde
/// und wo ein Selfie abwich (der Typ bleibt festgeschrieben, bis man selbst wechselt).
struct HistoryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let current = readings.first?.type {
                        summary(current)
                        SectionHeader(T("history.list"))
                        ForEach(readings) { row($0, current: current) }
                        SectionHeader(T("history.badges"))
                        BadgeGrid(store: badges)
                    } else {
                        EmptyStateView(systemImage: "clock.arrow.circlepath", title: T("history.empty.title"),
                                       message: T("history.empty.body"), actionTitle: T("welcome.start"), action: onScan)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.history"))
            .toolbar {
                if !readings.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: exportText, preview: SharePreview(T("history.export.title"))) {
                            Label(T("history.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    /// Verlauf als Text (Tabelle mit Semikolon), frei und ohne Abo (Messlatte A17: Daten nie eingesperrt).
    private var exportText: String {
        ColorInsights.exportCSV(readings)
    }

    private func summary(_ type: SeasonType) -> some View {
        let confirmations = ColorInsights.confirmations(readings, for: type)
        let selfies = readings.filter { !$0.isManual }.count
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                StatTile(value: "\(confirmations)", label: T("history.confirmed"), systemImage: "checkmark.seal.fill")
                StatTile(value: "\(selfies)", label: T("history.selfies"), systemImage: "camera.fill")
            }
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Text(confirmations >= 2 ? T("history.steady", type.title) : T("history.open", type.title))
                        .font(theme.font(.subheadline, weight: .semibold))
                    Text(T("history.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    if confirmations < 2 {
                        Button(action: onScan) { Label(T("next.confirm.go"), systemImage: "camera.fill") }
                            .buttonStyle(.secondary)
                        Button(T("next.remind")) { Task { await ConfirmReminder.schedule() } }
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                }
            }
        }
    }

    private func row(_ reading: TypeReading, current: SeasonType) -> some View {
        Card(padding: 14) {
            HStack(spacing: 12) {
                Group {
                    if let data = reading.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        LinearGradient(colors: reading.detected.bannerColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(reading.detected.title).font(theme.font(.subheadline, weight: .semibold))
                    Text(reading.date.formatted(date: .abbreviated, time: .omitted))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                status(reading, current: current)
            }
        }
        .accessibilityElement(children: .combine)
        .contextMenu {
            Button(T("history.delete"), systemImage: "trash", role: .destructive) {
                context.delete(reading)
                try? context.save()
                Achievements.evaluate(context: context, badges: badges)
            }
        }
    }

    @ViewBuilder
    private func status(_ reading: TypeReading, current: SeasonType) -> some View {
        if reading.isManual {
            InfoPill(T("history.manual"), systemImage: "hand.point.up.left.fill", tint: .secondary)
        } else if reading.detected == current {
            VStack(alignment: .trailing, spacing: 4) {
                InfoPill(T("history.match"), systemImage: "checkmark", tint: theme.accent)
                Text(T("lighting.\(reading.lighting)")).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
        } else {
            VStack(alignment: .trailing, spacing: 4) {
                InfoPill(T("history.other"), systemImage: "arrow.left.arrow.right", tint: .secondary)
                Text(T("lighting.\(reading.lighting)")).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
        }
    }
}
