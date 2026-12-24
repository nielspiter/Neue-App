import SwiftUI
import PhotoCore

// MARK: - Messbrett-Leiste (Markenzeichen 1)

/// Feine Längenskala: Haarlinie oben, kurze Striche, jeder fünfte länger, jeder zehnte ganz lang (Stil „Messbrett“).
/// Als leise Trennlinie unter großen Titeln.
struct FangRuler: View {
    /// Abstand der Teilstriche in Punkten.
    var spacing: CGFloat = 8
    var height: CGFloat = 6
    var color: Color = FangStyle.petrol
    /// Tusche-Linie an der Oberkante.
    var baseline = true

    var body: some View {
        Canvas { context, size in
            if baseline {
                context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: FangStyle.rule)), with: .color(color))
            }
            var index = 0
            var x: CGFloat = 0
            while x <= size.width {
                let long = index % 10 == 0
                let mid = index % 5 == 0
                let tick: CGFloat = long ? size.height : (mid ? size.height * 0.7 : size.height * 0.42)
                let width: CGFloat = 1
                context.fill(Path(CGRect(x: min(x, size.width - width), y: 0, width: width, height: tick)), with: .color(color))
                index += 1
                x += spacing
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

// MARK: - Überschriften

/// Großer leichter Titel mit feiner Längenskala darunter.
struct FangTitle: View {
    let text: String
    var kicker: String? = nil
    var subtitle: String? = nil
    var size: CGFloat = 48

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let kicker {
                Text(kicker)
                    .font(FangStyle.label(13))
                    .foregroundStyle(FangStyle.sub)
            }
            Text(text)
                .font(FangStyle.display(size, relativeTo: .largeTitle))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(text)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.sub)
            }
            FangRuler().opacity(0.6).padding(.top, 8)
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

// MARK: - Knöpfe

/// Breiter Petrol-Knopf als Pille mit weißer Schrift (Fang eintragen, Ins Fangbuch). Ein Hauptknopf je Bildschirm.
struct FangPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.text(.headline, bold: true))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            // Gesperrt: graue Fläche mit gut lesbarer Schrift statt eines verblassten Knopfs.
            .foregroundStyle(isEnabled ? FangStyle.onChartreuse : FangStyle.sub)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Capsule().fill(isEnabled ? FangStyle.chartreuse : FangStyle.shade))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(Capsule())
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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

/// Textlink in Petrol (z. B. „ohne Foto eintragen“, „ändern“).
struct FangLink: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage).font(.footnote.weight(.semibold)) }
                Text(title)
            }
            .font(FangStyle.text(.subheadline, bold: true))
            .foregroundStyle(FangStyle.chartreuse)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Urteil (früher Stempel)

/// Urteil als ruhige Pille: kleiner Ampelpunkt + Wort auf ganz hellem Grund, ohne Drehung und Rahmen.
/// Name bleibt aus dem Vorgänger-Stil, damit die Ansichten unverändert bleiben.
struct VerdictStamp: View {
    let verdict: Verdict

    var body: some View {
        let tint = VerdictBanner.color(verdict)
        HStack(spacing: 8) {
            Circle().fill(tint).frame(width: 8, height: 8)
            Text(T("stamp.\(verdict.rawValue)"))
                .font(FangStyle.text(.subheadline, bold: true))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(FangStyle.paper))
        .overlay(Capsule().strokeBorder(FangStyle.hairline, lineWidth: FangStyle.hair))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(verdict.title)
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

/// Jahresband mit 12 Monaten, schraffierter Schonzeit und Heute-Linie.
struct SeasonBand: View {
    let segments: [ClosedRange<Double>]
    /// Schonzeiten, die nur in bestimmten Gewässern gelten: gestrichelt, damit sie nie unterschlagen werden.
    var areaSegments: [ClosedRange<Double>] = []
    /// Lage von heute in Monaten (0 bis 12), `nil` = keine Linie.
    var today: Double? = nil
    var height: CGFloat = 22
    /// Text im leeren Band (z. B. „keine Schonzeit“).
    var emptyText: String? = nil

    var body: some View {
        Canvas { context, size in
            let width = size.width
            let x: (Double) -> CGFloat = { CGFloat(min(max($0 / 12, 0), 1)) * width }
            // Monatsfelder
            for month in 1..<12 {
                let mx = x(Double(month))
                context.fill(Path(CGRect(x: mx - 0.5, y: 0, width: FangStyle.hair, height: size.height)), with: .color(FangStyle.hairline))
            }
            for segment in areaSegments {
                let rect = CGRect(x: x(segment.lowerBound), y: 0, width: max(x(segment.upperBound) - x(segment.lowerBound), 2), height: size.height)
                context.stroke(Path(roundedRect: rect.insetBy(dx: 1, dy: 1), cornerRadius: 4), with: .color(FangStyle.bad.opacity(0.7)),
                               style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
            // Schonzeit als leise Fläche mit feiner Kante
            for segment in segments {
                let rect = CGRect(x: x(segment.lowerBound), y: 0, width: max(x(segment.upperBound) - x(segment.lowerBound), 2), height: size.height)
                context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(FangStyle.bad.opacity(0.16)))
                context.stroke(Path(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 4), with: .color(FangStyle.bad.opacity(0.7)), lineWidth: 1)
            }
            // Rahmen
            context.stroke(Path(roundedRect: CGRect(x: 0.5, y: 0.5, width: width - 1, height: size.height - 1), cornerRadius: 6),
                           with: .color(FangStyle.hairline), lineWidth: 1)
            // Heute
            if let today {
                let tx = x(today)
                context.fill(Path(CGRect(x: tx - 1, y: 0, width: FangStyle.rule, height: size.height)), with: .color(FangStyle.ink))
            }
        }
        .frame(height: height)
        .overlay(alignment: .leading) {
            if segments.isEmpty, areaSegments.isEmpty, let emptyText {
                Text(emptyText)
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .background(FangStyle.paper)
                    .padding(.leading, 6)
            }
        }
    }
}

/// Schraffiertes Feld mit Rahmen (Schonzeit-Zeichen, geschätzte Länge).
struct HatchBox: View {
    var color: Color = FangStyle.bad
    var spacing: CGFloat = 5

    var body: some View {
        Canvas { context, size in
            var offset: CGFloat = -size.height
            while offset < size.width + size.height {
                var line = Path()
                line.move(to: CGPoint(x: offset, y: size.height))
                line.addLine(to: CGPoint(x: offset + size.height, y: 0))
                context.stroke(line, with: .color(color), lineWidth: 1.2)
                offset += spacing
            }
            context.stroke(Path(CGRect(x: 0.75, y: 0.75, width: max(size.width - 1.5, 0), height: max(size.height - 1.5, 0))),
                           with: .color(color), lineWidth: 1.5)
        }
        .accessibilityHidden(true)
    }
}

/// Monatsbuchstaben über einem Schonzeit-Band.
struct MonthInitialsRow: View {
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(SeasonBandMath.monthInitials.enumerated()), id: \.offset) { _, initial in
                Text(initial)
                    .font(FangStyle.axis(12))
                    .foregroundStyle(FangStyle.sub)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Strichliste

/// Strichliste: je fünf Striche ein Bündel (vier senkrecht, einer quer).
struct TallyMarks: View {
    let count: Int
    var color: Color = FangStyle.petrol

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

// MARK: - Fangliste als Tabelle (Markenzeichen 2)

/// Spalten der Fangliste: Zeit · Art (darunter Köder und „zurück“) · Länge.
enum CatchTable {
    static let time: CGFloat = 54
    static let cm: CGFloat = 70

    /// Unterzeile unter der Art: Köder und, wenn der Fisch zurückgesetzt wurde, das Wort „zurück“ (reine Logik, getestet).
    static func subline(bait: Bait, released: Bool) -> String {
        [bait == .other ? "" : bait.title, released ? T("table.released") : ""].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Länge in der Tabelle: gemessen nur die Zahl, geschätzt mit „≈“, unbekannt „–“ (reine Logik, getestet).
    static func cmText(lengthCm: Double, measured: Bool) -> String {
        guard lengthCm > 0 else { return "–" }
        let rounded = (lengthCm * 2).rounded() / 2
        let number = rounded.truncatingRemainder(dividingBy: 1) == 0 ? rounded.whole : rounded.oneDecimal
        return measured ? number : "≈" + number
    }

    /// Kurzes Urteil unter der Art, nur wenn es nicht grün ist (Wort in Ampelfarbe).
    static func note(_ verdict: Verdict) -> String? {
        switch verdict {
        case .legal, .notVerified: return nil
        default: return T("stamp.\(verdict.rawValue)")
        }
    }

    static func timeText(_ date: Date) -> String {
        date.formatted(.dateTime.hour().minute().locale(FangLanguage.locale))
    }
}

/// Kopfzeile der Fangliste.
struct CatchTableHeader: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei sehr großer Schrift stehen die Angaben untereinander, dann gibt es keine Spalten zu beschriften.
        if !typeSize.isAccessibilitySize { header }
    }

    private var header: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text(T("table.time")).frame(width: CatchTable.time, alignment: .leading)
                Text(T("table.species")).padding(.leading, 8).frame(maxWidth: .infinity, alignment: .leading)
                Text(T("table.cm")).frame(width: CatchTable.cm, alignment: .trailing)
            }
            .font(FangStyle.label(13))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(FangStyle.ink)
            .padding(.vertical, 6)
            Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
        }
        .accessibilityHidden(true)
    }
}

/// Eine Zeile der Fangliste. Ohne Fang (`item == nil`) eine leere linierte Zeile, auf Wunsch mit Hinweis.
struct CatchTableRow: View {
    let item: Catch?
    var placeholder: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { stacked } else { columns }
        }
        .foregroundStyle(FangStyle.ink)
        .overlay(alignment: .bottom) {
            Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Sehr große Schrift: Art, dann Länge und Uhrzeit, darunter Köder und Urteil über die ganze Breite.
    private var stacked: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let item {
                Text(item.displaySpecies)
                    .font(FangStyle.text(.body, bold: true))
                    .wholeWords(item.displaySpecies, lines: 3)
                Text(item.displayLength + " · " + CatchTable.timeText(item.date))
                    .font(FangStyle.text(.subheadline))
                let sub = CatchTable.subline(bait: item.bait, released: item.released)
                if !sub.isEmpty {
                    Text(sub).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                }
                if item.lengthCm > 0 {
                    LengthBar(lengthCm: item.lengthCm, minCm: item.minSizeCm, measured: item.measured)
                }
                if let note = CatchTable.note(item.verdict) {
                    Text(note).font(FangStyle.label(13)).foregroundStyle(VerdictBanner.color(item.verdict))
                }
            } else if let placeholder {
                Text(placeholder).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
    }

    private var columns: some View {
        HStack(spacing: 0) {
            Text(item.map { CatchTable.timeText($0.date) } ?? "")
                .font(FangStyle.text(.subheadline))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: CatchTable.time, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                if let item {
                    Text(item.displaySpecies)
                        .font(FangStyle.text(.body))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    let sub = CatchTable.subline(bait: item.bait, released: item.released)
                    if !sub.isEmpty {
                        Text(sub)
                            .font(FangStyle.text(.footnote))
                            .foregroundStyle(FangStyle.sub)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    if item.lengthCm > 0 {
                        LengthBar(lengthCm: item.lengthCm, minCm: item.minSizeCm, measured: item.measured)
                            .padding(.vertical, 3)
                    }
                    if let note = CatchTable.note(item.verdict) {
                        Text(note)
                            .font(FangStyle.label(13))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundStyle(VerdictBanner.color(item.verdict))
                    }
                } else if let placeholder {
                    Text(placeholder)
                        .font(FangStyle.text(.subheadline))
                        .foregroundStyle(FangStyle.sub)
                        .lineLimit(2)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(item.map { CatchTable.cmText(lengthCm: $0.lengthCm, measured: $0.measured) } ?? "")
                .font(FangStyle.display(24, relativeTo: .title3))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: CatchTable.cm, alignment: .trailing)
        }
        .frame(minHeight: 48)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Längenbalken einer Fangzeile im Maßstab des Maßbands: Die Spaltenbreite sind bei jedem Fang 100 cm, damit ein Hecht deutlich
/// länger ist als ein Barsch. Kurzer roter Strich beim Mindestmaß (falls es eins gibt). Unter dem Mindestmaß wird der Balken in der Warnfarbe gezeichnet; geschätzte Längen sind heller.
struct LengthBar: View {
    let lengthCm: Double
    let minCm: Double
    var measured = true

    /// Anteil der Länge und des Mindestmaßes an der Balkenbreite (reine Logik, getestet).
    static func fractions(lengthCm: Double, minCm: Double) -> (length: Double, min: Double?) {
        (TapeMath.position(lengthCm, max: TapeMath.standard), minCm > 0 ? TapeMath.position(minCm, max: TapeMath.standard) : nil)
    }

    var body: some View {
        let parts = Self.fractions(lengthCm: lengthCm, minCm: minCm)
        let below = minCm > 0 && lengthCm < minCm
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(FangStyle.hairline).frame(height: 4)
                Capsule()
                    .fill(below ? FangStyle.warn : FangStyle.petrol)
                    .opacity(measured ? 1 : 0.55)
                    .frame(width: max(geo.size.width * parts.length, 4), height: 4)
                if let mark = parts.min {
                    Rectangle().fill(FangStyle.notch)
                        .frame(width: 2, height: 10)
                        .offset(x: geo.size.width * mark - 1)
                }
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }
}
