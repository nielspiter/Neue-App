import SwiftUI
import PhotoCore

/// Gemeinsamer Zustand der Navigation: welcher Reiter offen ist und welche Stelle der Leser zeigen soll.
@Observable
final class AppNav {
    var tab: String = "today"
    var reader: ChapterRef = Prefs.lastChapter
    /// Vers, der nach dem Öffnen kurz hervorgehoben wird.
    var focusVerse: Int?
    /// Plan-Tag, der beim Lesen abgehakt werden kann.
    var planContext: PlanContext?

    struct PlanContext: Equatable {
        let planID: String
        let day: Int
    }

    func open(_ ref: ChapterRef, verse: Int? = nil, plan: PlanContext? = nil) {
        reader = ref
        focusVerse = verse
        planContext = plan
        tab = "bible"
    }
}

/// Karte auf Papiergrund: feine Linie, kleine Rundung, kein Schatten.
struct PaperCard: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }
}

extension View {
    func paperCard(padding: CGFloat = 16) -> some View { modifier(PaperCard(padding: padding)) }

    /// Papiergrund für ganze Bildschirme.
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Kleine Abschnittsüberschrift in Gold.
struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.bold))
            .tracking(1.4)
            .foregroundStyle(Palette.gold)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Schlanker Fortschrittsbalken.
struct ThinProgress: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.track)
                Capsule().fill(Palette.accent).frame(width: max(6, geo.size.width * min(1, max(0, value))))
            }
        }
        .frame(height: 6)
        .accessibilityElement()
        .accessibilityValue(Text("\(Int(value * 100)) %"))
    }
}

/// Zeile mit Symbol, Titel, Zusatz und Pfeil (für Listen auf Papier).
struct LineRow: View {
    let symbol: String
    let title: String
    var detail: String? = nil
    var value: String? = nil
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.body)
                .foregroundStyle(Palette.accent)
                .frame(width: 26)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).textRole(.body).foregroundStyle(Palette.ink)
                if let detail { Text(detail).textRole(.note).foregroundStyle(Palette.muted) }
            }
            Spacer(minLength: 8)
            if let value { Text(value).textRole(.note).foregroundStyle(Palette.muted) }
            if chevron {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 50)
        .contentShape(Rectangle())
    }
}

/// Serien-Anzeige „6 Tage in Folge“.
struct StreakBadge: View {
    let days: Int
    var body: some View {
        Label(T("streak.days", days), systemImage: "flame")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.gold)
            .accessibilityLabel(T("streak.days", days))
    }
}

/// Wochenstreifen Mo–So mit Haken für Lesetage.
struct WeekStrip: View {
    let readDays: Set<Date>
    var now: Date = .now

    var body: some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let weekStart = cal.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let days = (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: weekStart) }
        HStack {
            ForEach(days, id: \.self) { day in
                let done = readDays.contains(cal.startOfDay(for: day))
                VStack(spacing: 6) {
                    ZStack {
                        Circle().fill(done ? Palette.accent : Color.clear)
                        Circle().strokeBorder(done ? Color.clear : Palette.line, style: StrokeStyle(lineWidth: 1.5, dash: day > today ? [3, 3] : []))
                        if done { Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(Palette.onAccent) }
                    }
                    .frame(width: 34, height: 34)
                    Text(day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale))).font(.caption2.weight(.semibold)).foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(day.formatted(.dateTime.weekday(.wide).locale(AppLanguage.locale))) + Text(done ? ", " + T("week.read") : ""))
            }
        }
    }
}

/// Haupt-Knopf in Tannengrün.
struct InkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 20)
            .frame(minHeight: 50)
            .background(Palette.accent.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
}

/// Lesetage für Serie und Wochenstreifen.
enum ReadingStats {
    static func streak(_ days: [ReadingDay]) -> Int {
        Streaks.compute(dates: days.map(\.day)).current
    }

    static func daySet(_ days: [ReadingDay]) -> Set<Date> {
        Set(days.map { Calendar.current.startOfDay(for: $0.day) })
    }
}
