import WidgetKit
import SwiftUI
import UIKit

/// Widget „Vers des Tages“ für Home- und Sperrbildschirm. Liest nur die App-Gruppe; kein Netz, keine eigenen Einträge.
@main
struct LuceviaWidgetBundle: WidgetBundle {
    var body: some Widget { VerseWidget() }
}

struct VerseWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: VerseWidgetData.kind, provider: VerseProvider()) { entry in
            VerseWidgetView(entry: entry)
                .containerBackground(for: .widget) { WidgetColor.paper }
                // Tipp öffnet „Heute“.
                .widgetURL(URL(string: "lucevia://today"))
        }
        .configurationDisplayName(W("widget.name"))
        .description(W("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline])
    }
}

struct VerseEntry: TimelineEntry {
    let date: Date
    /// `nil`: Die App war noch nie offen.
    let data: VerseWidgetData?
    var verse: VerseWidgetData.Verse? { data?.verse(on: date) }
}

struct VerseProvider: TimelineProvider {
    func placeholder(in context: Context) -> VerseEntry { VerseEntry(date: .now, data: VerseWidgetData.read()) }

    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        completion(VerseEntry(date: .now, data: VerseWidgetData.read()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<VerseEntry>) -> Void) {
        let data = VerseWidgetData.read()
        let entries = VerseWidgetData.changes(from: Date()).map { VerseEntry(date: $0, data: data) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct VerseWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: VerseEntry

    var body: some View {
        if let data = entry.data, let verse = entry.verse {
            switch family {
            case .accessoryInline: Text(verse.place)
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 1) {
                    Text(verse.place).font(.caption2.weight(.semibold)).widgetAccentable().lineLimit(1)
                    Text(verse.text).font(scripture(13)).lineLimit(3).minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            default: page(data, verse)
            }
        } else if family == .accessoryInline {
            Text(W("widget.setup.short"))
        } else {
            Text(W("widget.setup"))
                .font(.footnote)
                .foregroundStyle(WidgetColor.muted)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    private func page(_ data: VerseWidgetData, _ verse: VerseWidgetData.Verse) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            words(verse.text)
                .foregroundStyle(WidgetColor.ink)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            VStack(alignment: .leading, spacing: 0) {
                Text(verse.place).font(.footnote.weight(.semibold)).foregroundStyle(WidgetColor.accent)
                // Im kleinen Widget zählt der Platz für den Vers.
                if family != .systemSmall { Text(data.edition).font(.caption2).foregroundStyle(WidgetColor.muted) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(data.title): \(verse.text) \(verse.place)")
    }

    /// Die größte Schrift, in der der ganze Vers Platz hat. Erst wenn auch die kleinste nicht reicht, endet er mit „…“.
    private func words(_ text: String) -> some View {
        ViewThatFits(in: .vertical) {
            if family == .systemLarge { Text(text).font(scripture(26)) }
            if family == .systemLarge { Text(text).font(scripture(22)) }
            Text(text).font(scripture(18))
            Text(text).font(scripture(16))
            Text(text).font(scripture(14))
            Text(text).font(scripture(12))
        }
    }

    private func scripture(_ size: CGFloat) -> Font { .custom("Literata-Regular", fixedSize: size) }
}

/// Dieselben Farben wie in der App (`Palette`).
private enum WidgetColor {
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    static let muted = dynamic(0x5B6170, 0xA1A6B3)
    static let accent = dynamic(0x2D3A9E, 0x8E9BFF)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Texte des Widgets (eigene Localizable.strings, 8 Sprachen).
private func W(_ key: String) -> String { NSLocalizedString(key, comment: "") }
