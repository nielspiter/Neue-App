import SwiftUI
import PhotoCore

/// Gemeinsamer Zustand der Navigation: welcher Reiter offen ist und welche Stelle der Leser zeigen soll.
@Observable
final class AppNav {
    var tab: String = "today"
    /// Reiter, zu dem der Zurück-Knopf im Leser führt (der Leser blendet die Menüleiste aus).
    var returnTab: String = "today"
    var reader: ChapterRef = Prefs.lastChapter
    /// Vers, der nach dem Öffnen kurz hervorgehoben wird.
    var focusVerse: Int?
    /// Plan-Tag, der beim Lesen abgehakt werden kann.
    var planContext: PlanContext?

    struct PlanContext: Equatable {
        let planID: String
        let day: Int
    }

    /// Reiter wechseln; beim Wechsel in den Leser merkt sich die App, woher man kam.
    func go(_ id: String) {
        if id == "bible" && tab != "bible" { returnTab = tab }
        tab = id
    }

    func open(_ ref: ChapterRef, verse: Int? = nil, plan: PlanContext? = nil) {
        reader = ref
        focusVerse = verse
        planContext = plan
        go("bible")
    }

    /// Zurück aus dem Leser.
    func leaveReader() {
        tab = returnTab == "bible" ? "today" : returnTab
    }
}

/// Schriften nach Projektstandard Design (koordination/DESIGN_STANDARD.md): Systemschrift (SF Pro) für alles,
/// Literata (im App-Paket, `UIAppFonts`) nur für den Bibeltext selbst, weil sie für langes Lesen gezeichnet ist.
/// Alle Größen wachsen mit der eingestellten Textgröße.
enum AppFont {
    /// PostScript-Name aus der Datei (gelesen mit fc-scan).
    static let scriptureName = "Literata-Regular"

    /// Bibeltext (Literata).
    static func scripture(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        Font.custom(scriptureName, size: size, relativeTo: style)
    }

    /// Bedientext (SF Pro): die Textstufe, deren Grundgröße am nächsten liegt, damit Dynamic Type greift.
    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        Font.system(nearestStyle(size))
    }

    /// Titel (SF Pro), Gewicht über `.weight(...)`.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        Font.system(nearestStyle(size))
    }

    /// Textstufe zur gewünschten Größe (Grundgrößen von iOS bei Standard-Textgröße).
    static func nearestStyle(_ size: CGFloat) -> Font.TextStyle {
        switch size {
        case 32...: return .largeTitle
        case 25..<32: return .title
        case 21..<25: return .title2
        case 19..<21: return .title3
        case 17..<19: return .body
        case 16..<17: return .callout
        case 14.5..<16: return .subheadline
        case 12.5..<14.5: return .footnote
        default: return .caption
        }
    }

    /// Großer Seitentitel („Pläne“, „Ich“).
    static var pageTitle: Font { head(32, relativeTo: .largeTitle).weight(.bold) }
}

/// Fläche wie ein Kalenderblatt: Haarlinie, 2 pt Rundung, kein Schatten.
struct PaperCard: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }
}

extension View {
    func paperCard(padding: CGFloat = 16) -> some View { modifier(PaperCard(padding: padding)) }

    /// Grund für ganze Bildschirme.
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }

    /// Haarlinie unter einer Zeile.
    func hairlineBelow() -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Kleine Abschnittsüberschrift: Großbuchstaben, gesperrt, leise (wie im Stundenbuch).
struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Schlanker Fortschrittsbalken (4 pt, fast eckig).
struct ThinProgress: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(Palette.track)
                Rectangle().fill(Palette.accent).frame(width: max(4, geo.size.width * min(1, max(0, value))))
            }
        }
        .frame(height: 4)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement()
        .accessibilityValue(Text("\(Int(value * 100)) %"))
    }
}

/// Runder Haken zum Abhaken: gefüllt in Indigo, sonst nur ein Ring.
struct CheckCircle: View {
    let done: Bool
    var size: CGFloat = 26
    var body: some View {
        ZStack {
            Circle().fill(done ? Palette.accent : Color.clear)
            Circle().strokeBorder(done ? Palette.accent : Palette.line, lineWidth: 2)
            if done {
                Image(systemName: "checkmark").font(.system(size: size * 0.5, weight: .bold)).foregroundStyle(Palette.onAccent)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Zeile mit Symbol, Titel, Zusatz und Pfeil, getrennt durch Haarlinien.
struct LineRow: View {
    let symbol: String
    let title: String
    var detail: String? = nil
    var value: String? = nil
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.body)
                .foregroundStyle(Palette.accent)
                .frame(width: 26)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                if let detail { Text(detail).font(.footnote).foregroundStyle(Palette.muted) }
            }
            Spacer(minLength: 8)
            if let value { Text(value).font(.subheadline).foregroundStyle(Palette.muted).lineLimit(1) }
            if chevron {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}

/// Serien-Anzeige „6 Tage in Folge“ (Flamme in Gold, Schrift in Tinte).
struct StreakBadge: View {
    let days: Int
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame").foregroundStyle(Palette.gold)
            Text(T(days == 1 ? "streak.days1" : "streak.days", days)).foregroundStyle(Palette.ink)
        }
        .font(.subheadline.weight(.bold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(days == 1 ? "streak.days1" : "streak.days", days))
    }
}

/// Wochenstreifen Mo–So mit Haken für Lesetage; künftige Tage gestrichelt.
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
                VStack(spacing: 4) {
                    Text(day.formatted(.dateTime.weekday(.abbreviated).locale(AppLang.locale)))
                        .font(.footnote).foregroundStyle(Palette.muted)
                    ZStack {
                        Circle().fill(done ? Palette.accent : Color.clear)
                        Circle().strokeBorder(done ? Color.clear : Palette.line,
                                              style: StrokeStyle(lineWidth: 2, dash: day > today ? [3, 3] : []))
                        if done { Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(Palette.onAccent) }
                    }
                    .frame(width: 34, height: 34)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(day.formatted(.dateTime.weekday(.wide).locale(AppLang.locale))) + Text(done ? ", " + T("week.read") : ""))
            }
        }
    }
}

/// Haupt-Knopf: Indigo, fast eckig, Titelschrift.
struct InkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.head(17, relativeTo: .body).weight(.bold))
            .foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 18)
            .frame(minHeight: 44)
            .background(Palette.accent.opacity(configuration.isPressed ? 0.8 : 1), in: Capsule())
    }
}

/// Zweiter Knopf: nur Haarlinie.
struct LineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(configuration.isPressed ? Palette.selection : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }
}

/// Dunkler Knopf (Tinte auf Grund), z. B. „Plan verschieben“.
struct DarkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Palette.paper)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(Palette.ink.opacity(configuration.isPressed ? 0.8 : 1), in: Capsule())
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
}

extension ButtonStyle where Self == LineButtonStyle {
    static var line: LineButtonStyle { LineButtonStyle() }
}

extension ButtonStyle where Self == DarkButtonStyle {
    static var dark: DarkButtonStyle { DarkButtonStyle() }
}

/// Auswahl-Chip (gewählt: Indigo gefüllt wie die Haupt-Knöpfe; sonst Haarlinie).
struct Chip: View {
    let title: String
    let on: Bool
    var stretch = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                .padding(.horizontal, 10)
                .frame(maxWidth: stretch ? CGFloat.infinity : nil, minHeight: 36)
                .background(on ? Palette.accent : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(on ? Color.clear : Palette.line, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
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

/// Ein Buchrücken: oben leicht schräg, wie ein Band im Regal.
struct SpineShape: Shape {
    func path(in rect: CGRect) -> Path {
        let slant = min(rect.width * 0.25, 6)
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + slant))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Buchrücken-Fortschritt (Markenzeichen): wachsende Rücken, gelesene gefüllt in Indigo, offene nur umrandet.
/// `highlight` hebt einen Rücken mit Haken hervor (der eben geschaffte Tag).
struct BookSpines: View {
    let completed: Set<Int>
    let length: Int
    var highlight: Int? = nil
    var height: CGFloat = 80
    var maxSpineWidth: CGFloat = 22

    var body: some View {
        let slots = Spines.slots(length: length)
        HStack(alignment: .bottom, spacing: maxSpineWidth * 0.3) {
            ForEach(0..<slots, id: \.self) { slot in
                spine(slot: slot)
                    .frame(minWidth: 6, maxWidth: maxSpineWidth)
                    .frame(height: height * (0.4 + 0.6 * CGFloat(slot + 1) / CGFloat(slots)))
            }
        }
        .frame(height: height, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("done.ofDays", completed.filter { $0 >= 0 && $0 < length }.count, length))
    }

    @ViewBuilder
    private func spine(slot: Int) -> some View {
        let lineWidth: CGFloat = maxSpineWidth > 30 ? 2.5 : 1.5
        if slot == highlight {
            ZStack {
                SpineShape().fill(Palette.tint)
                SpineShape().stroke(Palette.accent, lineWidth: lineWidth)
                VStack(spacing: 0) {
                    band(Palette.accent).padding(.top, maxSpineWidth * 0.55)
                    Spacer(minLength: 4)
                    Image(systemName: "checkmark")
                        .font(.system(size: max(10, maxSpineWidth * 0.5), weight: .bold))
                        .foregroundStyle(Palette.accent)
                        .padding(.bottom, maxSpineWidth * 0.5)
                }
            }
        } else if Spines.isFilled(slot: slot, completed: completed, length: length) {
            ZStack(alignment: .top) {
                SpineShape().fill(Palette.accent)
                band(Palette.paper).padding(.top, maxSpineWidth * 0.55)
            }
        } else {
            ZStack(alignment: .top) {
                SpineShape().stroke(Palette.accent, lineWidth: lineWidth)
                band(Palette.accent).padding(.top, maxSpineWidth * 0.55)
            }
        }
    }

    /// Kleines Rückenschild (Querstrich).
    private func band(_ color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(height: maxSpineWidth > 30 ? 3 : 2)
            .padding(.horizontal, maxSpineWidth * 0.2)
    }
}
