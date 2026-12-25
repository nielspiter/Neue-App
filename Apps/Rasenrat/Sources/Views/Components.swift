import SwiftUI
import PhotoCore

extension LawnAnalysis {
    /// Kurz für Zeilen: die ersten zwei Probleme, sonst die Überschrift.
    var shortFinding: String {
        problems.isEmpty ? headline : problems.prefix(2).map(\.title).joined(separator: ", ").capitalizedFirst
    }
}

/// Stufe eines Merkmals als drei Felder: je mehr gefüllt, desto besser. Ohne Farben, die etwas behaupten.
struct LevelBar: View {
    let level: TraitLevel

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...3, id: \.self) { step in
                Capsule().fill(step <= level.rank ? Rasen.ink : Rasen.line).frame(width: 22, height: 8)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Die vier Merkmale untereinander: Name, Stufe als Wort und Balken, darunter woran erkannt.
struct TraitRows: View {
    let traits: LawnTraits

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(traits.all.enumerated()), id: \.offset) { index, item in
                if index > 0 { Hairline() }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 10) {
                        Text(T("trait.\(item.key)")).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                        Spacer(minLength: 0)
                        Text(T("level.\(item.trait.level.rawValue)")).font(.subheadline).foregroundStyle(Rasen.mute)
                        LevelBar(level: item.trait.level)
                    }
                    if item.trait.level != .notVisible, !item.trait.reason.isEmpty {
                        Text(item.trait.reason).font(.subheadline).foregroundStyle(Rasen.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 12)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Verlauf der Merkmale: Zeilen = Merkmale, Säulen = Fotos (ältestes links), höher = besser.
struct TraitHistory: View {
    let checks: [LawnCheck]
    private static let keys = ["density", "color", "moss", "weeds"]

    private struct Column: Identifiable {
        let id: UUID
        let date: Date
        let levels: [String: TraitLevel]
    }

    private var columns: [Column] {
        checks.compactMap { check in
            check.analysis.map { analysis in
                Column(id: check.id, date: check.date,
                       levels: Dictionary(uniqueKeysWithValues: analysis.traits.all.map { ($0.key, $0.trait.level) }))
            }
        }
    }

    var body: some View {
        let columns = columns
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Self.keys, id: \.self) { key in
                HStack(alignment: .bottom, spacing: 8) {
                    Text(T("trait.\(key)")).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.ink)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width: 84, alignment: .leading)
                    ForEach(columns) { column in
                        bar(column.levels[key] ?? .notVisible)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("trait.\(key)"))
                .accessibilityValue(columns.map { T("level.\(($0.levels[key] ?? .notVisible).rawValue)") }.joined(separator: ", "))
            }
            HStack(spacing: 8) {
                Color.clear.frame(width: 84, height: 1)
                ForEach(columns) { column in
                    Text(column.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLocale.current)))
                        .font(.caption).foregroundStyle(Rasen.mute)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func bar(_ level: TraitLevel) -> some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(level == .notVisible ? Rasen.line : Rasen.ink)
            .frame(maxWidth: 28)
            .frame(height: level == .notVisible ? 3 : CGFloat(level.rank) * 9)
            .frame(maxWidth: .infinity)
            .frame(height: 28, alignment: .bottom)
    }
}

/// Nummerierte Zeile mit Wert rechts („2 Schattenrasen nachsäen 200 g“).
struct NumberedRow: View {
    let number: Int
    let text: String
    var value: String = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        layout {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("\(number)").foregroundStyle(Rasen.mute).monospacedDigit().frame(minWidth: 14, alignment: .leading)
                Text(text).foregroundStyle(Rasen.ink).fixedSize(horizontal: false, vertical: true)
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            if !value.isEmpty { Text(value).fontWeight(.semibold).monospacedDigit().foregroundStyle(Rasen.ink) }
        }
        .font(.body)
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }
}

/// Alles zu einem Unkraut: wie sicher, was es über den Boden sagt, was hilft. Ohne Gift.
struct WeedInfo: View {
    let weed: Weed
    var showsName = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsName {
                Text(weed.name).font(.title2.weight(.semibold)).tracking(-0.3).foregroundStyle(Rasen.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            if !weed.botanical.isEmpty { Text(weed.botanical).font(.subheadline).italic().foregroundStyle(Rasen.mute) }
            Text("\(T("confidence.\(weed.confidence)")), \(T("spread.\(weed.spread)"))").font(.subheadline).foregroundStyle(Rasen.mute)
            if !weed.indicator.isEmpty {
                Text(weed.indicator).font(.body).foregroundStyle(Rasen.ink).padding(.top, 10)
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(weed.solutions.enumerated()), id: \.offset) { index, solution in
                    if index > 0 { Hairline() }
                    VStack(alignment: .leading, spacing: 0) {
                        NumberedRow(number: index + 1, text: solution.step)
                        Text(T("method.\(solution.kind.rawValue)")).font(.footnote).foregroundStyle(Rasen.mute)
                            .padding(.leading, 26).padding(.bottom, 10)
                    }
                }
            }
            .padding(.top, 8)
            Text(T("weeds.nochem")).font(.footnote).foregroundStyle(Rasen.mute).padding(.top, 6)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Quadratisches Foto; ohne Foto ein Stück Rasen.
struct LawnThumb: View {
    let data: Data?
    var size: CGFloat = 48

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                GrassImage(shape: .year(current: 13, progress: 0, wide: size / 12), width: size * 4, height: size + 16)
                    .frame(width: size, height: size)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.25, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Breites Foto mit runden Ecken; in den Beispieldaten mit Schild.
struct WidePhoto: View {
    let data: Data?
    var height: CGFloat = 136
    var showsExample = DemoPhoto.isSeeded

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                if let data, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    GeometryReader { proxy in
                        GrassImage(shape: .year(current: 13, progress: 0, wide: 20), width: proxy.size.width, height: height + 20)
                            .offset(y: -8)
                    }
                }
            }
            .overlay(alignment: .bottomLeading) { if showsExample { ExampleTag() } }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Das mitgelieferte Rasenfoto, quadratisch, mit Schild „Beispiel“.
struct ExamplePhoto: View {
    var body: some View {
        Color.clear
            .frame(width: 96, height: 96)
            .overlay { if let moss = DemoPhoto.moss { Image(uiImage: moss).resizable().scaledToFill() } }
            .overlay(alignment: .bottomLeading) { ExampleTag() }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

/// Zwischenüberschrift auf einer Seite.
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.title2.weight(.semibold)).tracking(-0.3).foregroundStyle(Rasen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Erinnern am Monatsanfang, im Kalender und auf „Ich“.
struct ReminderToggle: View {
    let tasks: [CareTask]
    @AppStorage(CareReminders.storageKey) private var isOn = false

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("calendar.reminders")).font(.body).foregroundStyle(Rasen.ink)
                Text(T("calendar.reminders.d")).font(.footnote).foregroundStyle(Rasen.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Rasen.halm)
        .padding(.vertical, 10)
        .onChange(of: isOn) { _, on in
            if on { CareReminders.schedule(tasks) } else { CareReminders.cancelAll() }
        }
    }
}

/// Erster Buchstabe groß („märz“ wird „März“).
extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

/// Monatsnamen in der Sprache der App.
enum MonthName {
    private static func pick(_ symbols: [String], _ month: Int) -> String { symbols[max(0, min(11, month - 1))].capitalizedFirst }

    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = AppLocale.current
        return calendar
    }()

    static func long(_ month: Int) -> String { pick(calendar.standaloneMonthSymbols, month) }
    static func letter(_ month: Int) -> String { pick(calendar.veryShortStandaloneMonthSymbols, month) }
}
