import SwiftUI
import PhotoCore

// MARK: - Überschriften

/// Seitentitel, halbfett, darunter höchstens ein Satz.
struct FangTitle: View {
    let text: String
    var subtitle: String? = nil
    var size: CGFloat = 34

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(text)
                .font(FangStyle.display(size, relativeTo: .largeTitle, bold: true))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(text)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(FangStyle.text(.body))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Kleine Abschnitts-Überschrift (normale Schreibweise, Nebentextfarbe), auf Wunsch mit Haarlinie darunter.
struct FangLabel: View {
    let text: String
    var trailing: String?
    var ruled: Bool

    init(_ text: String, trailing: String? = nil, ruled: Bool = false) {
        self.text = text
        self.trailing = trailing
        self.ruled = ruled
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(text)
                Spacer(minLength: 8)
                if let trailing { Text(trailing) }
            }
            .font(FangStyle.label(13))
            .foregroundStyle(FangStyle.sub)
            if ruled {
                Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Angabe mit Wert rechts, ohne Zeichen. Bei sehr großer Schrift steht der Wert darunter.
struct FangFact: View {
    let title: String
    let value: String

    var body: some View {
        FangStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title)
                .font(FangStyle.text(.body))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(value)
                .font(FangStyle.text(.body, bold: true))
                .foregroundStyle(FangStyle.ink)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Knöpfe

/// Breiter Petrol-Knopf als Pille mit weißer Schrift (Fang eintragen, Ins Fangbuch). Ein Hauptknopf je Bildschirm.
struct FangPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.font(17, .semibold))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            // Gesperrt: graue Fläche mit gut lesbarer Schrift statt eines verblassten Knopfs.
            .foregroundStyle(isEnabled ? FangStyle.onChartreuse : FangStyle.sub)
            // Zwei Zeilen in großer Schrift bleiben von der Rundung weg.
            .padding(.horizontal, typeSize.isAccessibilitySize ? 30 : 20)
            .padding(.vertical, typeSize.isAccessibilitySize ? 14 : 8)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 76 : 56)
            .background(Capsule().fill(isEnabled ? FangStyle.chartreuse : FangStyle.shade))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
            .contentShape(Capsule())
    }
}

/// Zweitrangiger Knopf: Pille mit Haarlinie auf dem Grund.
struct FangOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.text(.body, bold: true))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? FangStyle.ink : FangStyle.sub)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Capsule().fill(configuration.isPressed ? FangStyle.shade : FangStyle.paper))
            .overlay(Capsule().strokeBorder(FangStyle.hairline, lineWidth: FangStyle.hair))
            .contentShape(Capsule())
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// Zweiter Weg unter dem Hauptknopf: nur Text in Petrol.
struct FangTextButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.font(17, .semibold))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            .foregroundStyle(FangStyle.chartreuse)
            // Bei großer Schrift füllt der Text die Mindesthöhe aus und klebte sonst am Knopf darüber.
            .padding(.vertical, typeSize.isAccessibilitySize ? 14 : 0)
            .frame(maxWidth: .infinity, minHeight: 46)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

/// Textlink in Petrol (z. B. „ohne Foto eintragen“, „ändern“).
struct FangLink: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage).font(.footnote.weight(.semibold)) }
                Text(title).wholeLines(15)
            }
            .font(FangStyle.font(15, .semibold))
            .multilineTextAlignment(.leading)
            .foregroundStyle(FangStyle.chartreuse)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Schonzeit-Band (Markenzeichen 4)

/// Rechnung für das Jahresband: Lage eines Tages und der Schonzeit-Abschnitte in Monaten (0 = 1. Januar, 12 = Jahresende).
/// Reine Logik, getestet.
enum SeasonBandMath {
    /// Tage je Monat (ohne Schaltjahr; der 29. Februar zählt als Monatsende).
    static let daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

    /// Beginn eines Tages auf dem Band.
    static func start(_ day: MonthDay) -> Double {
        let month = min(max(day.month, 1), 12)
        let days = Double(daysInMonth[month - 1])
        return Double(month - 1) + min(Double(max(day.day, 1) - 1), days - 1) / days
    }

    /// Ende eines Tages auf dem Band.
    static func end(_ day: MonthDay) -> Double {
        let month = min(max(day.month, 1), 12)
        return start(day) + 1 / Double(daysInMonth[month - 1])
    }

    /// Mitte eines Tages (für die Heute-Linie).
    static func middle(_ day: MonthDay) -> Double {
        (start(day) + end(day)) / 2
    }

    /// Nur die Schonzeiten, die bloß in bestimmten Gewässern gelten.
    static func areaSegments(_ seasons: [SeasonRule]) -> [ClosedRange<Double>] {
        segments(seasons.filter { $0.area != nil }, includeAreas: true)
    }

    /// Schonzeit-Abschnitte auf dem Band, sortiert und zusammengefasst. Ganzjährig = ganzes Band; über den Jahreswechsel
    /// (z. B. 1.10. bis 15.3.) zwei Abschnitte. Schonzeiten nur für bestimmte Gewässer zählen nur mit `includeAreas`.
    static func segments(_ seasons: [SeasonRule], includeAreas: Bool = false) -> [ClosedRange<Double>] {
        var parts: [ClosedRange<Double>] = []
        for season in seasons where includeAreas || season.area == nil {
            guard let from = season.from, let to = season.to else {
                parts.append(0...12)
                continue
            }
            if from <= to {
                parts.append(start(from)...end(to))
            } else {
                parts.append(start(from)...12)
                parts.append(0...end(to))
            }
        }
        return merged(parts)
    }

    /// Überlappende oder aneinanderstoßende Abschnitte zusammenfassen.
    static func merged(_ parts: [ClosedRange<Double>]) -> [ClosedRange<Double>] {
        var result: [ClosedRange<Double>] = []
        for part in parts.sorted(by: { $0.lowerBound < $1.lowerBound }) {
            if let last = result.last, part.lowerBound <= last.upperBound + 0.0001 {
                result[result.count - 1] = last.lowerBound...max(last.upperBound, part.upperBound)
            } else {
                result.append(part)
            }
        }
        return result
    }

    /// Monate (1 bis 12), die ein Abschnitt berührt (z. B. für die Ansage beim Vorlesen).
    static func months(_ parts: [ClosedRange<Double>]) -> [Int] {
        var months = Set<Int>()
        for part in parts {
            let first = Int(part.lowerBound.rounded(.down))
            let last = Int((part.upperBound - 0.0001).rounded(.down))
            if last >= first { for month in first...last where month < 12 { months.insert(month + 1) } }
        }
        return months.sorted()
    }

    /// Kurze Monatsnamen in der Sprache der App (J F M A …).
    static var monthInitials: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = FangLanguage.locale
        return calendar.veryShortMonthSymbols
    }
}

/// Jahresband: schmale graue Bahn, darauf die Schonzeit als roter Balken und heute als senkrechter Strich.
struct SeasonBand: View {
    let segments: [ClosedRange<Double>]
    /// Schonzeiten, die nur in bestimmten Gewässern gelten: gestrichelt, damit sie nie unterschlagen werden.
    var areaSegments: [ClosedRange<Double>] = []
    /// Lage von heute in Monaten (0 bis 12), `nil` = keine Linie.
    var today: Double? = nil
    var height: CGFloat = 20
    /// Text statt der Bahn, wenn es nichts einzuzeichnen gibt (z. B. „keine Schonzeit“).
    var emptyText: String? = nil

    /// Höhe des Balkens.
    static let bar: CGFloat = 6

    var body: some View {
        if segments.isEmpty, areaSegments.isEmpty, let emptyText {
            Text(emptyText)
                .font(FangStyle.text(.subheadline))
                .foregroundStyle(FangStyle.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        } else {
            band.frame(height: height)
        }
    }

    private var band: some View {
        Canvas { context, size in
            let width = size.width
            let y = (size.height - Self.bar) / 2
            let x: (Double) -> CGFloat = { CGFloat(min(max($0 / 12, 0), 1)) * width }
            let track = CGRect(x: 0, y: y, width: width, height: Self.bar)
            context.fill(Path(roundedRect: track, cornerRadius: Self.bar / 2), with: .color(FangStyle.hairline))
            for segment in areaSegments {
                let rect = CGRect(x: x(segment.lowerBound), y: y, width: max(x(segment.upperBound) - x(segment.lowerBound), 4), height: Self.bar)
                context.fill(Path(roundedRect: rect, cornerRadius: Self.bar / 2), with: .color(FangStyle.paper))
                context.stroke(Path(roundedRect: rect.insetBy(dx: 0.75, dy: 0.75), cornerRadius: Self.bar / 2), with: .color(FangStyle.bad),
                               style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            }
            for segment in segments {
                let rect = CGRect(x: x(segment.lowerBound), y: y, width: max(x(segment.upperBound) - x(segment.lowerBound), 4), height: Self.bar)
                context.fill(Path(roundedRect: rect, cornerRadius: Self.bar / 2), with: .color(FangStyle.bad))
            }
            if let today {
                let tx = min(max(x(today) - 1, 0), width - 2)
                context.fill(Path(CGRect(x: tx, y: 0, width: 2, height: size.height)), with: .color(FangStyle.ink))
            }
        }
    }
}

/// Monatsbuchstaben über den Schonzeit-Bändern. Darunter steht „Heute“ genau über den Strichen, die den Tag in jedem Band zeigen.
struct MonthInitialsRow: View {
    /// Lage von heute in Monaten (0 bis 12), wie in `SeasonBand`.
    var today: Double? = nil
    @State private var width: CGFloat = 353
    @State private var word: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 0) {
                ForEach(Array(SeasonBandMath.monthInitials.enumerated()), id: \.offset) { _, initial in
                    Text(initial)
                        .font(FangStyle.axis(12))
                        .foregroundStyle(FangStyle.sub)
                        .frame(maxWidth: .infinity)
                }
            }
            if let today {
                let x = CGFloat(min(max(today / 12, 0), 1)) * width
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("tab.today"))
                        .font(FangStyle.axis(12))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize()
                        .readsWidth($word)
                        // Im Januar und Dezember bleibt das Wort im Seitenrand.
                        .offset(x: min(max(x - word / 2, 0), max(width - word, 0)))
                    Rectangle().fill(FangStyle.ink).frame(width: 2, height: 6).offset(x: min(max(x - 1, 0), width - 2))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .readsWidth($width)
        .accessibilityHidden(true)
    }
}

// MARK: - Strichliste

/// Strichliste: je fünf Striche ein Bündel (vier senkrecht, einer quer).
struct TallyMarks: View {
    let count: Int
    var color: Color = FangStyle.ink

    /// Bündel zu je fünf, der Rest am Ende; höchstens `maxGroups` Bündel (darüber steht nur die Zahl daneben).
    static func groups(_ count: Int, maxGroups: Int = 8) -> [Int] {
        guard count > 0, maxGroups > 0 else { return [] }
        let capped = min(count, maxGroups * 5)
        var result = Array(repeating: 5, count: capped / 5)
        if capped % 5 > 0 { result.append(capped % 5) }
        return result
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(Self.groups(count).enumerated()), id: \.offset) { _, size in
                Canvas { context, canvas in
                    let step: CGFloat = 4.5
                    for index in 0..<min(size, 4) {
                        let x = 1 + CGFloat(index) * step
                        context.fill(Path(CGRect(x: x, y: 0, width: 1.6, height: canvas.height)), with: .color(color))
                    }
                    if size == 5 {
                        var slash = Path()
                        slash.move(to: CGPoint(x: 0, y: canvas.height * 0.8))
                        slash.addLine(to: CGPoint(x: canvas.width, y: canvas.height * 0.2))
                        context.stroke(slash, with: .color(color), lineWidth: 1.6)
                    }
                }
                .frame(width: size == 5 ? 18 : CGFloat(size) * 4.5 + 1, height: 16)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Texte der Fangzeilen

enum CatchTable {
    /// Unterzeile unter der Art: Köder und, wenn der Fisch zurückgesetzt wurde, das Wort „zurück“ (reine Logik, getestet).
    static func subline(bait: Bait, released: Bool) -> String {
        [bait == .other ? "" : bait.title, released ? T("table.released") : ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Länge als Zahl: gemessen genau die Zahl, geschätzt mit „≈“ auf halbe Zentimeter abgerundet, unbekannt „–“ (reine Logik, getestet).
    static func cmText(lengthCm: Double, measured: Bool) -> String {
        guard lengthCm > 0 else { return "–" }
        return measured ? CatchInsights.exact(lengthCm) : "≈\u{00A0}" + CatchInsights.exact(half(lengthCm, .down))
    }

    /// Grenzen einer geschätzten Spanne auf halbe Zentimeter: unten ab-, oben aufgerundet. So sieht sie nie enger aus, als sie ist, und
    /// ihr unteres Ende nie größer.
    static func spanText(_ span: ClosedRange<Double>) -> (low: String, high: String) {
        (CatchInsights.exact(half(span.lowerBound, .down)), CatchInsights.exact(half(span.upperBound, .up)))
    }

    private static func half(_ value: Double, _ rule: FloatingPointRoundingRule) -> Double { (value * 2).rounded(rule) / 2 }

    /// Kurzes Urteil unter der Art, nur wenn der Fisch entnommen wurde, obwohl er nach der Tabelle hätte zurück müssen oder die Art noch
    /// nicht bestätigt ist.
    static func note(_ verdict: Verdict, released: Bool) -> String? {
        guard !released else { return nil }
        if verdict == .confirmSpecies { return Verdict.confirmSpecies.title }
        guard verdict.suggestsRelease else { return nil }
        return T("stamp.\(verdict.rawValue)")
    }

    /// „Heute, 09:12“, an anderen Tagen „So., 7. Juni, 20:34“ (reine Logik, getestet).
    static func whenText(_ date: Date, now: Date = FangClock.now, calendar: Calendar = WaterTime.calendar) -> String {
        let time = timeText(date, calendar: calendar)
        if calendar.isDate(date, inSameDayAs: now) { return T("calendar.today", time).glued }
        var style = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.wide)
        if !calendar.isDate(date, equalTo: now, toGranularity: .year) { style = style.year() }
        return date.formatted(style.locale(FangLanguage.locale).local(calendar)) + ", " + time
    }

    /// Tag und Monat, bleiben beim Umbruch zusammen.
    static func dayText(_ date: Date, calendar: Calendar = WaterTime.calendar) -> String {
        date.formatted(.dateTime.day().month(.wide).locale(FangLanguage.locale).local(calendar)).glued
    }

    /// „13. Juni“, aus einem anderen Jahr mit Jahr.
    static func shortDay(_ date: Date, now: Date = FangClock.now, calendar: Calendar = WaterTime.calendar) -> String {
        guard !calendar.isDate(date, equalTo: now, toGranularity: .year) else { return dayText(date, calendar: calendar) }
        return date.formatted(.dateTime.day().month(.abbreviated).year().locale(FangLanguage.locale).local(calendar)).glued
    }

    static func timeText(_ date: Date, calendar: Calendar = WaterTime.calendar) -> String {
        date.formatted(.dateTime.hour().minute().locale(FangLanguage.locale).local(calendar))
    }

    /// Angaben mit Komma, leere Teile fallen weg: „09:12, Loisach“ (reine Logik, getestet).
    static func list(_ parts: String...) -> String {
        parts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

extension View {
    /// Tag und Uhrzeit in einem `DatePicker` stehen in der Ortszeit des Gewässers.
    func localTime(_ calendar: Calendar) -> some View {
        environment(\.timeZone, calendar.timeZone).environment(\.calendar, calendar)
    }
}

extension String {
    /// Leerzeichen, an denen nicht umgebrochen wird („22. Dez.“, „78 cm“).
    var glued: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}
