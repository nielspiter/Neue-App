import SwiftUI
import PhotoCore

// MARK: - Messbrett-Leiste (Markenzeichen 1)

/// Lineal mit Teilstrichen: Tusche-Linie oben, kurze Striche, jeder fünfte länger, jeder zehnte ganz lang.
/// Als Trennlinie unter großen Titeln und als Kante des Fang-Knopfs.
struct FangRuler: View {
    /// Abstand der Teilstriche in Punkten.
    var spacing: CGFloat = 8
    var height: CGFloat = 10
    var color: Color = FangStyle.ink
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
                let width: CGFloat = mid ? 1.5 : 1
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

/// Großer schmaler Titel mit Messbrett-Leiste darunter.
struct FangTitle: View {
    let text: String
    var kicker: String? = nil
    var subtitle: String? = nil
    var size: CGFloat = 48

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let kicker {
                Text(kicker)
                    .font(FangStyle.label(12))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(FangStyle.ink)
            }
            Text(text)
                .font(FangStyle.display(size, relativeTo: .largeTitle))
                .textCase(.uppercase)
                .foregroundStyle(FangStyle.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.ink)
            }
            FangRuler().padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Kleine Überschrift in Großbuchstaben, auf Wunsch mit Tusche-Linie darunter.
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
            .font(FangStyle.label(12))
            .tracking(1.1)
            .textCase(.uppercase)
            .foregroundStyle(FangStyle.ink)
            if ruled {
                Rectangle().fill(FangStyle.ink).frame(height: FangStyle.rule)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Knöpfe

/// Breiter Chartreuse-Knopf mit Tusche-Schrift, Tusche-Rahmen und Lineal-Kante (Fang eintragen, Ins Fangbuch).
struct FangPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.display(26, relativeTo: .title2))
            .textCase(.uppercase)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(FangStyle.onChartreuse)
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(FangStyle.chartreuse)
            .overlay(alignment: .top) {
                FangRuler(spacing: 7, height: 8, color: FangStyle.onChartreuse, baseline: false)
                    .padding(.horizontal, 6)
            }
            .clipShape(RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous)
                    .strokeBorder(FangStyle.onChartreuse, lineWidth: FangStyle.rule)
            )
            .opacity(configuration.isPressed ? 0.8 : (isEnabled ? 1 : 0.45))
            .contentShape(Rectangle())
    }
}

/// Zweitrangiger Knopf: Tusche-Rahmen auf dem Grund.
struct FangOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.text(.body, bold: true))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(FangStyle.ink)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(configuration.isPressed ? FangStyle.shade : FangStyle.paper)
            .overlay(
                RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous)
                    .strokeBorder(FangStyle.ink, lineWidth: FangStyle.rule)
            )
            .opacity(isEnabled ? 1 : 0.45)
            .contentShape(Rectangle())
    }
}

/// Textlink mit Unterstrich (z. B. „ohne Foto eintragen“, „ändern“).
struct FangLink: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage).font(.footnote.weight(.semibold)) }
                Text(title).underline()
            }
            .font(FangStyle.text(.subheadline, bold: true))
            .foregroundStyle(FangStyle.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Stempel-Urteil (Markenzeichen 3)

/// Urteil als leicht gedrehter Stempel mit doppeltem Rahmen in der Ampelfarbe, immer mit Wort.
struct VerdictStamp: View {
    let verdict: Verdict

    var body: some View {
        let tint = VerdictBanner.color(verdict)
        Text(T("stamp.\(verdict.rawValue)"))
            .font(FangStyle.display(22, relativeTo: .title3))
            .tracking(0.8)
            .textCase(.uppercase)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(tint)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(FangStyle.paper)
            .overlay(
                RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous)
                    .strokeBorder(tint, lineWidth: 2.5)
                    .padding(3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous)
                    .strokeBorder(tint, lineWidth: 1)
            )
            .rotationEffect(.degrees(-4))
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
            // Schonzeit schraffiert
            for segment in segments {
                let rect = CGRect(x: x(segment.lowerBound), y: 0, width: max(x(segment.upperBound) - x(segment.lowerBound), 2), height: size.height)
                var hatch = context
                hatch.clip(to: Path(rect))
                var offset: CGFloat = -size.height
                while offset < rect.width + size.height {
                    var line = Path()
                    line.move(to: CGPoint(x: rect.minX + offset, y: size.height))
                    line.addLine(to: CGPoint(x: rect.minX + offset + size.height, y: 0))
                    hatch.stroke(line, with: .color(FangStyle.bad), lineWidth: 1.2)
                    offset += 5
                }
                context.stroke(Path(rect.insetBy(dx: 0.75, dy: 0.75)), with: .color(FangStyle.bad), lineWidth: 1.5)
            }
            // Rahmen
            context.stroke(Path(CGRect(x: 0.75, y: 0.75, width: width - 1.5, height: size.height - 1.5)),
                           with: .color(FangStyle.ink), lineWidth: 1.5)
            // Heute
            if let today {
                let tx = x(today)
                context.fill(Path(CGRect(x: tx - 1, y: 0, width: FangStyle.rule, height: size.height)), with: .color(FangStyle.ink))
            }
        }
        .frame(height: height)
        .overlay(alignment: .leading) {
            if segments.isEmpty, let emptyText {
                Text(emptyText)
                    .font(FangStyle.text(.caption))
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
                    .font(FangStyle.label(11))
                    .foregroundStyle(FangStyle.ink)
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

// MARK: - Fangliste als Tabelle (Markenzeichen 2)

/// Spalten der Fangliste: Zeit · Art · cm · Köder · ✓/↩.
enum CatchTable {
    static let time: CGFloat = 54
    static let cm: CGFloat = 50
    static let bait: CGFloat = 92
    static let mark: CGFloat = 38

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
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text(T("table.time")).frame(width: CatchTable.time, alignment: .leading)
                Text(T("table.species")).padding(.leading, 8).frame(maxWidth: .infinity, alignment: .leading)
                Text(T("table.cm")).padding(.trailing, 8).frame(width: CatchTable.cm, alignment: .trailing)
                Text(T("table.bait")).padding(.leading, 8).frame(width: CatchTable.bait, alignment: .leading)
                HStack(spacing: 1) {
                    Image(systemName: "checkmark")
                    Image(systemName: "arrow.uturn.backward")
                }
                .font(.system(size: 10, weight: .bold))
                .frame(width: CatchTable.mark)
            }
            .font(FangStyle.label(11))
            .tracking(1)
            .textCase(.uppercase)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(FangStyle.ink)
            .padding(.vertical, 6)
            Rectangle().fill(FangStyle.ink).frame(height: FangStyle.rule)
        }
        .accessibilityHidden(true)
    }
}

/// Eine Zeile der Fangliste. Ohne Fang (`item == nil`) eine leere linierte Zeile, auf Wunsch mit Hinweis.
struct CatchTableRow: View {
    let item: Catch?
    var placeholder: String? = nil

    var body: some View {
        HStack(spacing: 0) {
            Text(item.map { CatchTable.timeText($0.date) } ?? "")
                .font(FangStyle.text(.subheadline))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: CatchTable.time, alignment: .leading)
            column
            VStack(alignment: .leading, spacing: 1) {
                if let item {
                    Text(item.displaySpecies)
                        .font(FangStyle.text(.body))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    if let note = CatchTable.note(item.verdict) {
                        Text(note)
                            .font(FangStyle.label(10))
                            .tracking(0.4)
                            .textCase(.uppercase)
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
            .frame(maxWidth: .infinity, alignment: .leading)
            column
            Text(item.map { CatchTable.cmText(lengthCm: $0.lengthCm, measured: $0.measured) } ?? "")
                .font(FangStyle.display(24, relativeTo: .title3))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.trailing, 8)
                .frame(width: CatchTable.cm, alignment: .trailing)
            column
            Text(item?.bait.title ?? "")
                .font(FangStyle.text(.subheadline))
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 8)
                .frame(width: CatchTable.bait, alignment: .leading)
            column
            Group {
                if let item {
                    Image(systemName: item.released ? "arrow.uturn.backward" : "checkmark")
                        .font(.system(size: 16, weight: .semibold))
                        .accessibilityLabel(item.released ? T("result.log.released") : T("result.log.kept"))
                } else {
                    Color.clear
                }
            }
            .frame(width: CatchTable.mark)
        }
        .frame(minHeight: 48)
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(FangStyle.ink)
        .overlay(alignment: .bottom) {
            Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var column: some View {
        Rectangle().fill(FangStyle.hairline).frame(width: FangStyle.hair)
    }
}
