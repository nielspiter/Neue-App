import WidgetKit
import SwiftUI
import UIKit

/// Widget „Noch pro Tag“ für den Startbildschirm. Liest nur die kleine Datei der App-Gruppe; kein Netz, keine Buchungen.
@main
struct QuedoWidgetBundle: WidgetBundle {
    var body: some Widget { PerDayWidget() }
}

struct PerDayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: QuedoStand.kind, provider: PerDayProvider()) { entry in
            PerDayView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
        }
        .configurationDisplayName(W("widget.name"))
        .description(W("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct PerDayEntry: TimelineEntry {
    let date: Date
    /// `nil`: Die App ist noch nicht eingerichtet.
    let stand: QuedoStand?
}

struct PerDayProvider: TimelineProvider {
    func placeholder(in context: Context) -> PerDayEntry { PerDayEntry(date: .now, stand: .sample) }

    func getSnapshot(in context: Context, completion: @escaping (PerDayEntry) -> Void) {
        let stand = QuedoStand.read()
        completion(PerDayEntry(date: .now, stand: context.isPreview ? stand ?? .sample : stand))
    }

    /// Ein Eintrag je Mitternacht: Der Betrag je Tag wechselt von selbst, auch wenn die App zu bleibt.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PerDayEntry>) -> Void) {
        let now = Date.now
        let stand = QuedoStand.read()
        var dates = [now]
        if let stand { dates += stand.days.map(\.start).filter { $0 > now } + (stand.end > now ? [stand.end] : []) }
        // Neues schreibt die App selbst und meldet es dem Widget.
        completion(Timeline(entries: dates.map { PerDayEntry(date: $0, stand: stand) }, policy: .never))
    }
}

extension QuedoStand {
    /// Beispiel für die Auswahl der Widgets.
    static var sample: QuedoStand {
        let start = Calendar(identifier: .gregorian).startOfDay(for: .now)
        let amount = Decimal(24).formatted(.currency(code: "EUR"))
        return QuedoStand(days: [Day(start: start, label: W("widget.sample.label"), amount: amount, note: W("widget.sample.note"))], hidden: nil,
                          button: W("widget.sample.button"), end: .distantFuture)
    }
}

struct PerDayView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PerDayEntry

    /// Violett und Rot der App, hell und dunkel.
    private static let accent = tone(0x6542CE, 0xA690F7)
    private static let fill = tone(0x6542CE, 0x7B5CE6)
    private static let over = tone(0xBD3C56, 0xEC7C96)

    private static func tone(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    var body: some View {
        if let stand = entry.stand {
            if family == .systemMedium {
                // Die Taste führt zum Tastenfeld, der Rest öffnet die App.
                HStack(alignment: .bottom, spacing: 12) {
                    facts(stand)
                    Link(destination: QuedoLink.pad) { button(stand) }
                }
            } else {
                // Klein erlaubt iOS nur ein Ziel: Die ganze Fläche ist die Taste.
                VStack(alignment: .leading, spacing: 6) {
                    facts(stand)
                    button(stand)
                }
                .widgetURL(QuedoLink.pad)
            }
        } else {
            message(W("widget.setup"))
        }
    }

    @ViewBuilder
    private func facts(_ stand: QuedoStand) -> some View {
        if let hidden = stand.hidden {
            message(hidden)
        } else if let day = stand.day(at: entry.date) {
            VStack(alignment: .leading, spacing: 2) {
                Text(day.label).font(.footnote).foregroundStyle(.secondary)
                if !day.amount.isEmpty {
                    Text(day.amount).font(.title2.weight(.semibold)).monospacedDigit()
                        .foregroundStyle(day.isMinus ? Self.over : Self.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        // Bei gesperrtem iPhone (Heute-Ansicht, StandBy) unkenntlich, wenn iOS so eingestellt ist.
                        .privacySensitive()
                    Text(day.note).font(.caption2).foregroundStyle(.secondary).lineLimit(2).minimumScaleFactor(0.8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .accessibilityElement(children: .combine)
        } else {
            message(W("widget.old"))
        }
    }

    private func message(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: "Quedo").font(.footnote.weight(.semibold)).foregroundStyle(Self.accent)
            Text(text).font(.footnote).foregroundStyle(.secondary).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func button(_ stand: QuedoStand) -> some View {
        Label(stand.button, systemImage: "plus")
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .frame(maxWidth: family == .systemMedium ? nil : CGFloat.infinity, minHeight: 34)
            .background(Self.fill, in: Capsule())
    }
}

/// Texte des Widgets selbst; alles andere schreibt die App in ihrer Sprache in die Datei.
func W(_ key: String) -> String { NSLocalizedString(key, comment: "") }
