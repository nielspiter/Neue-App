import SwiftUI
import PhotoCore

extension LawnAnalysis {
    /// Kurz für Zeilen: die ersten zwei Probleme, sonst die Überschrift.
    var shortFinding: String {
        problems.isEmpty ? headline : LawnProblem.list(Array(problems.prefix(2)))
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

/// Verlauf der Merkmale: Zeilen = Merkmale, Spalten = Fotos (ältestes links). Je länger die Rasenbahn, desto besser;
/// die Namen sagen, was gut ist („wenig Moos“).
struct TraitHistory: View {
    let checks: [LawnCheck]
    private static let keys = ["density", "color", "moss", "weeds"]
    private static let nameWidth: CGFloat = 112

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
                HStack(alignment: .center, spacing: 8) {
                    Text(T("trend.\(key)")).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.ink)
                        .lineLimit(1).minimumScaleFactor(0.75)
                        .frame(width: Self.nameWidth, alignment: .leading)
                    ForEach(columns) { column in
                        bar(column.levels[key] ?? .notVisible)
                    }
                }
                .wholeLine()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("trait.\(key)"))
                .accessibilityValue(columns.map { T("level.\(($0.levels[key] ?? .notVisible).rawValue)") }.joined(separator: ", "))
            }
            HStack(alignment: .top, spacing: 8) {
                Color.clear.frame(width: Self.nameWidth, height: 1)
                ForEach(columns) { column in
                    Text(column.date.formatted(.appDateTime.day().month(.abbreviated).locale(AppLocale.current)))
                        .font(.caption).foregroundStyle(Rasen.mute)
                        // Bei sechs Fotos ist die Spalte schmal: Tag und Monat dann untereinander statt winzig.
                        .lineLimit(2).minimumScaleFactor(0.92)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .wholeLine()
            .accessibilityHidden(true)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    /// Eine kleine Rasenbahn auf leerem Grund, zu einem, zwei oder drei Dritteln mit Gras.
    private func bar(_ level: TraitLevel) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rasen.empty
                GrassImage(shape: .strip(.dark), width: max(proxy.size.width, 1), height: 48, blade: 0.8)
                    .frame(width: proxy.size.width * CGFloat(level.rank) / 3, height: 18, alignment: .leading)
                    .clipped()
            }
        }
        .frame(height: 18)
        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        .opacity(level == .notVisible ? 0.5 : 1)
        .frame(maxWidth: .infinity)
    }
}

/// Wert zwischen Minus und Plus, auf der Schritt-Seite und im Mengenrechner.
struct AmountStepper: View {
    let value: String
    let hint: String
    let label: String
    /// `true` = mehr.
    let change: (Bool) -> Void

    var body: some View {
        HStack(spacing: 12) {
            button("minus", up: false)
            VStack(spacing: 0) {
                Text(value).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(Rasen.ink)
                Text(hint).font(.footnote).foregroundStyle(Rasen.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            button("plus", up: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(value), \(hint)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change(true)
            case .decrement: change(false)
            @unknown default: break
            }
        }
    }

    private func button(_ symbol: String, up: Bool) -> some View {
        Button {
            Haptics.tick()
            change(up)
        } label: { RoundIcon(symbol: symbol) }
            .buttonStyle(.plain)
            .buttonRepeatBehavior(.enabled)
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
            if !weed.botanical.isEmpty, weed.botanical != weed.name { Text(weed.botanical).font(.subheadline).italic().foregroundStyle(Rasen.mute) }
            Text("\(T("confidence.\(weed.confidence)")), \(T("spread.\(weed.spread)"))").font(.subheadline).foregroundStyle(Rasen.mute)
            PlantNotes(warning: weed.warning).padding(.top, 10)
            // Woran man sie erkennt und was sie über den Boden sagt: feste Texte der App.
            if let look = weed.look { Text(look).font(.body).foregroundStyle(Rasen.ink).padding(.top, 10) }
            ForEach(weed.soil, id: \.self) { line in
                Text(line).font(.body).foregroundStyle(Rasen.ink).padding(.top, 10)
            }
            // Bei Giftigem steht das schon im Hinweis oben.
            if weed.warning == .unknown { StepNoteList(notes: digNotes).padding(.top, 10) }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(weed.steps.enumerated()), id: \.offset) { index, step in
                    if index > 0 { Hairline() }
                    VStack(alignment: .leading, spacing: 0) {
                        NumberedRow(number: index + 1, text: step.text)
                        Text(T("method.\(step.method.rawValue)")).font(.footnote).foregroundStyle(Rasen.mute)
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

    /// Dass über Gift nichts bekannt ist, steht schon oben.
    private var digNotes: [String] {
        if weed.needsCare { return [StepNotes.plants([weed], digs: false)].compactMap { $0 } }
        return weed.steps.contains { $0.method == .byHand } ? [T("safety.dig")] : []
    }
}

/// Ruhiger Warnhinweis unter jeder Bestimmung. Der Satz „Nie essen oder verfüttern“ steht immer da.
struct PlantNotes: View {
    let warning: PlantWarning

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let text = warning.text { Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.warn) }
            Text(T("safety.never")).font(.subheadline).foregroundStyle(Rasen.ink)
            if warning != .unknown { Text(T("safety.emergency")).font(.subheadline).foregroundStyle(Rasen.ink) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("plant.warning")
    }
}

/// Hinweise direkt am Schritt (`StepNotes`), überall gleich.
struct StepNoteList: View {
    let notes: [String]
    /// Die neue Startseite stellt vor jeden Hinweis ein Warnzeichen.
    var showsSign = false
    /// Gehört zu einer späteren Arbeit: derselbe Satz in Textfarbe, nur das Zeichen in der Warnfarbe.
    var isCalm = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var sign: String { isCalm ? "exclamationmark.triangle" : "exclamationmark.triangle.fill" }

    var body: some View {
        if !notes.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(notes, id: \.self) { note in
                    if showsSign, typeSize.isAccessibilitySize {
                        // Größte Schrift: Das Zeichen steht im Satz, so bleibt die ganze Breite für die Wörter.
                        (Text(Image(systemName: sign)).foregroundColor(Rasen.warn) + Text("\u{00A0}" + note)).accessibilityLabel(note)
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            if showsSign { Image(systemName: sign).foregroundStyle(Rasen.warn).accessibilityHidden(true) }
                            Text(note)
                        }
                    }
                }
            }
            .font(.subheadline)
            .foregroundStyle(isCalm ? Rasen.ink : Rasen.warn)
            .multilineTextAlignment(.leading)
            // Warnungen brechen nur zwischen Wörtern um („Einwässern“, nicht „Einwäs-sern“).
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("step.notes")
        }
    }
}

/// Nach Dünger und Kalk: Kinder und Tiere fernhalten; dazu Eisensulfat im Moosvernichter-Dünger.
struct SafetyNotes: View {
    let iron: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("safety.pets"))
            if iron { Text(T("safety.iron")) }
        }
        .font(.subheadline)
        .foregroundStyle(Rasen.ink)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Vor der ersten Menge, mit einem Tipp: ob mehr Stickstoff auf der Packung steht, als die App annimmt. Ohne Antwort keine Menge.
struct FeedQuestion: View {
    let slot: FeedSlot

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("feed.ask")).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button { answer(Nitrogen.assumedPercent) } label: { Text(T("feed.ask.no")) }
                .buttonStyle(PillStyle(kind: .soft, height: 48))
                .accessibilityIdentifier("feed.ask.no")
            Button { answer(Nitrogen.percentRange.upperBound) } label: { Text(T("feed.ask.yes")) }
                .buttonStyle(PillStyle(kind: .soft, height: 48))
                .accessibilityIdentifier("feed.ask.yes")
        }
    }

    private func answer(_ percent: Double) {
        Haptics.tick()
        FeedPacks.answer(percent, for: slot)
        Stand.bump()
    }
}

/// Angaben von der Dünger-Packung: Stickstoff, Art und Menge je m². Mehr als die Grenze lässt sich nicht einstellen.
struct FeedSettings: View {
    let dose: FeedDose
    let year: FeedYear

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            AmountStepper(value: T("feed.percent", Int(dose.percent)), hint: T(percentHint),
                          label: T("feed.percent.label")) { up in changePercent(up) }
            Picker(T("feed.kind"), selection: Binding(get: { dose.isOrganic }, set: { setOrganic($0) })) {
                Text(T("feed.kind.mineral")).tag(false)
                Text(T("feed.kind.organic")).tag(true)
            }
            .pickerStyle(.segmented)
            AmountStepper(value: T("plan.per.grams", Int(dose.grams)), hint: T("feed.nitrogen", Self.number(dose.nitrogen)),
                          label: T("calc.per")) { up in changeGrams(up) }
            Text(T("feed.year", Self.number(dose.yearTotal), Self.number(year.limit)))
                .font(.footnote).foregroundStyle(Rasen.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Nach „Ja, mehr“ steht der höchste Wert da, bis der eigene eingestellt ist.
    private var percentHint: String {
        if dose.isAssumed { return "feed.percent.assumed" }
        return dose.percent == Nitrogen.percentRange.upperBound ? "feed.percent.max" : "feed.percent.own"
    }

    static func number(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...1)).locale(AppLocale.current)) }

    private func changePercent(_ up: Bool) {
        var pack = FeedPacks.pack(dose.slot)
        let range = Nitrogen.percentRange
        pack.percent = min(max(dose.percent + (up ? 1 : -1), range.lowerBound), range.upperBound)
        // Der eigene Wert je m² gehörte zum alten Gehalt.
        pack.grams = nil
        save(pack)
    }

    private func setOrganic(_ value: Bool) {
        var pack = FeedPacks.pack(dose.slot)
        pack.isOrganic = value
        save(pack)
    }

    private func changeGrams(_ up: Bool) {
        var pack = FeedPacks.pack(dose.slot)
        pack.grams = min(max(dose.grams + (up ? 1 : -1), Nitrogen.smallestGrams), dose.maxGrams)
        save(pack)
    }

    private func save(_ pack: FeedPack) {
        FeedPacks.save(pack, for: dose.slot)
        Stand.bump()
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

/// Rechnet, welcher Ausschnitt des Fotos zu sehen ist und wo die Schilder der Fundstellen stehen.
enum MarkLayout {
    struct Placed: Equatable {
        let mark: PhotoMark
        let point: CGPoint
        let label: CGRect
    }

    static let labelHeight: CGFloat = 26

    /// Lage des ganzen Fotos, wenn es den Rahmen füllt; der Ausschnitt rückt so, dass die Fundstellen im freien Teil liegen.
    static func imageRect(_ image: CGSize, in frame: CGSize, marks: [PhotoMark], clearTop: CGFloat) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale = max(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        var x = (frame.width - size.width) / 2
        var y = (frame.height - size.height) / 2
        let xs = marks.map { CGFloat($0.x) }, ys = marks.map { CGFloat($0.y) }
        if let left = xs.min(), let right = xs.max(), let top = ys.min(), let bottom = ys.max() {
            x = frame.width / 2 - (left + right) / 2 * size.width
            y = (clearTop + frame.height) / 2 - (top + bottom) / 2 * size.height
        }
        return CGRect(x: min(0, max(frame.width - size.width, x)), y: min(0, max(frame.height - size.height, y)),
                      width: size.width, height: size.height)
    }

    /// Schild über dem Punkt, sonst darunter, rechts oder links, ohne ein anderes Schild oder einen Punkt zu verdecken.
    /// Was außerhalb des Ausschnitts liegt oder keinen Platz hat, fehlt.
    static func place(_ marks: [PhotoMark], image: CGRect, in frame: CGSize, clearTop: CGFloat, blocked: [CGRect] = [],
                      labelWidth: (PhotoMark) -> CGFloat) -> [Placed] {
        let free = CGRect(x: 8, y: clearTop, width: max(frame.width - 16, 0), height: max(frame.height - clearTop - 8, 0))
        let points = marks.map { CGPoint(x: image.minX + CGFloat($0.x) * image.width, y: image.minY + CGFloat($0.y) * image.height) }
        let dots = points.map { CGRect(x: $0.x - 7, y: $0.y - 7, width: 14, height: 14) }
        var taken = blocked
        var result: [Placed] = []
        for (index, mark) in marks.enumerated() where free.contains(points[index]) {
            let point = points[index]
            let width = labelWidth(mark), gap: CGFloat = 11
            let x = min(max(point.x - width / 2, free.minX), max(free.maxX - width, free.minX))
            let origins = [
                CGPoint(x: x, y: point.y - gap - labelHeight),
                CGPoint(x: x, y: point.y + gap),
                CGPoint(x: point.x + gap, y: point.y - labelHeight / 2),
                CGPoint(x: point.x - gap - width, y: point.y - labelHeight / 2)
            ]
            let label = origins.map { CGRect(origin: $0, size: CGSize(width: width, height: labelHeight)) }.first { rect in
                free.contains(rect) && !(taken + dots).contains { $0.intersects(rect) }
            }
            guard let label else { continue }
            taken.append(label)
            result.append(Placed(mark: mark, point: point, label: label))
        }
        return result
    }
}

/// Foto, das seinen Rahmen füllt, mit den Fundstellen als Punkt und Schild direkt im Bild.
struct MarkedPhoto: View {
    let image: UIImage
    var marks: [PhotoMark] = []
    /// Oben von Uhr und Knöpfen verdeckt.
    var clearTop: CGFloat = 8
    var showsExample = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var fontSize: CGFloat { typeSize.isAccessibilitySize ? 17 : 13 }

    private func width(_ mark: PhotoMark) -> CGFloat {
        let font = UIFont.systemFont(ofSize: fontSize, weight: .semibold)
        return (mark.title as NSString).size(withAttributes: [.font: font]).width.rounded(.up) + 20
    }

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.size
            let rect = MarkLayout.imageRect(image.size, in: frame, marks: marks, clearTop: clearTop)
            // Unten links steht das Schild „Beispiel“.
            let blocked = showsExample ? [CGRect(x: 0, y: frame.height - 40, width: 120, height: 40)] : []
            let placed = MarkLayout.place(marks, image: rect, in: frame, clearTop: clearTop, blocked: blocked, labelWidth: width)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                ForEach(placed, id: \.mark) { item in
                    Circle().fill(Color.white)
                        .overlay { Circle().strokeBorder(Color(hex: 0x14171A), lineWidth: 3) }
                        .frame(width: 14, height: 14)
                        .position(item.point)
                    Text(item.mark.title)
                        .font(.system(size: fontSize, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x14171A))
                        .lineLimit(1)
                        .frame(width: item.label.width, height: item.label.height)
                        .background(Color.white.opacity(0.94), in: Capsule())
                        .position(x: item.label.midX, y: item.label.midY)
                }
            }
            .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("mark.label", marks.map(\.title).joined(separator: ", ")))
        .accessibilityHidden(marks.isEmpty)
    }
}

/// Breites Foto mit runden Ecken; in den Beispieldaten mit Schild.
struct WidePhoto: View {
    let data: Data?
    var height: CGFloat = 136
    var marks: [PhotoMark] = []
    var showsExample = DemoPhoto.isSeeded

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                if let data, let image = UIImage(data: data) {
                    MarkedPhoto(image: image, marks: marks, showsExample: showsExample)
                } else {
                    GeometryReader { proxy in
                        GrassImage(shape: .year(current: 13, progress: 0, wide: 20), width: proxy.size.width, height: height + 20)
                            .offset(y: -8)
                    }
                }
            }
            .overlay(alignment: .bottomLeading) { if showsExample { ExampleTag() } }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .accessibilityHidden(marks.isEmpty)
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
    let book: LawnBook
    @AppStorage(CareReminders.storageKey) private var isOn = false
    /// Mitteilungen sind in den iPhone-Einstellungen ausgeschaltet.
    @State private var isDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("calendar.reminders")).font(.body).foregroundStyle(Rasen.ink)
                    Text(T("calendar.reminders.d")).font(.footnote).foregroundStyle(Rasen.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Rasen.halm)
            .padding(.vertical, 10)
            if isDenied {
                Text(T("calendar.reminders.denied")).font(.footnote).foregroundStyle(Rasen.warn)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("calendar.reminders.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Rasen.ink)
                .frame(minHeight: 44)
                .buttonStyle(.plain)
            }
        }
        .onChange(of: isOn) { _, on in
            guard on else { return CareReminders.cancelAll() }
            isDenied = false
            Task {
                let allowed = await CareReminders.turnOn(book.reminders())
                if !allowed {
                    isOn = false
                    isDenied = true
                }
            }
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
    /// Im Satz, gebeugt und klein wie in der Sprache üblich: „do października“, „jusqu’en octobre“.
    static func inText(_ month: Int) -> String { calendar.monthSymbols[max(0, min(11, month - 1))] }
    static func letter(_ month: Int) -> String { pick(calendar.veryShortStandaloneMonthSymbols, month) }
}
