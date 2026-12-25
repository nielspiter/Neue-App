import SwiftUI
import PhotoCore

/// Maßband von 5 bis 40 % mit der geschätzten Spanne. Bewusst ohne empfohlene Bereiche.
struct BodyFatScale: View {
    @Environment(\.theme) private var theme
    let range: BodyFatRange
    private static let marks = Array(5...40)

    var body: some View {
        GeometryReader { geo in
            let step = (geo.size.width - 20) / CGFloat(Self.marks.count - 1)
            ZStack(alignment: .topLeading) {
                ticks(step, inRange: false).stroke(Ink.lineOld, lineWidth: 1.2)
                ticks(step, inRange: true).stroke(theme.accent, lineWidth: 2.6)
                ForEach([10, 20, 30, 40], id: \.self) { mark in
                    Text(verbatim: "\(mark)")
                        .font(.caption)
                        .foregroundStyle(Ink.sub)
                        .position(x: 10 + step * CGFloat(mark - 5), y: 34)
                }
            }
        }
        .frame(height: 44)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("bf.a11y", range.text))
    }

    /// Eine Marke je Prozent, jede fünfte länger; in der Spanne kräftig.
    private func ticks(_ step: CGFloat, inRange: Bool) -> Path {
        let shown = range.shown
        var path = Path()
        for mark in Self.marks {
            let isIn = Double(mark) >= shown.low && Double(mark) <= shown.high
            guard isIn == inRange else { continue }
            let x = 10 + step * CGFloat(mark - 5)
            let length: CGFloat = isIn ? 22 : (mark % 5 == 0 ? 16 : 9)
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: length))
        }
        return path
    }
}

/// Muskelgruppe als Zeile: Name und Stufe in Worten, darunter Satz und Veränderung. Keine Note.
struct RegionLine: View {
    let region: String
    let score: Double
    var previous: Double?
    var comment: String?

    private var level: RegionLevel { RegionLevel(score: score) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    name.lineLimit(1)
                    Spacer(minLength: 8)
                    word.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 4) {
                    name
                    word
                }
            }
            if let comment, !comment.isEmpty { note(comment) }
            if let previous { note(Trend(before: previous, after: score).title) }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(BodyRegion.title(for: region)).font(.body.weight(.medium)).foregroundStyle(Ink.text)
    }

    private var word: some View {
        Text(level.title).font(.subheadline).foregroundStyle(Ink.sub)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }
}

/// Trainings-Schwerpunkt als Text: Bereich, Grund, Übungen.
struct FocusLine: View {
    let focus: FocusArea

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(BodyRegion.title(for: focus.region)).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
            if !focus.why.isEmpty {
                Text(focus.why).font(.subheadline).foregroundStyle(Ink.sub)
            }
            if !focus.exercises.isEmpty {
                Text(focus.exercises.joined(separator: " · ")).font(.subheadline).foregroundStyle(Ink.text)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Ink.hair).frame(height: 1).accessibilityHidden(true) }
}

/// Behutsamer Hinweis mit Hilfe-Adressen.
struct CareNote: View {
    let text: String
    @State private var showHelp = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("care.title")).font(.headline).foregroundStyle(Ink.text)
            Text(text).font(.subheadline).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            Button(T("care.help")) { showHelp = true }.buttonStyle(.formText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }
}

/// Die 12 Wochen als Maßband: je Woche eine Marke, Foto-Termine länger, der vergangene Teil in der Aktionsfarbe.
struct WeekTape: View {
    @Environment(\.theme) private var theme
    let plan: BodyPlan
    /// Je Termin, ob es einen Check-in gibt.
    let done: [Bool]
    let now: Date
    /// Anteil der Breite, in dem keine Marken stehen (auf der Startseite stehen dort die Füße der Figur).
    var gap: ClosedRange<CGFloat>?
    var showsDates = false

    static let baseline: CGFloat = 29

    private var share: CGFloat { CGFloat(plan.share(now: now)) }
    private var step: Int { max(plan.rhythmWeeks, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .topLeading) {
                    base(width, from: share, to: 1).stroke(Ink.lineOld, lineWidth: 1.2)
                    marks(width, past: false).stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                    base(width, from: 0, to: share).stroke(theme.accent, lineWidth: 2.4)
                    marks(width, past: true).stroke(theme.accent, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                    if showsDates {
                        ForEach(done.indices.filter { done[$0] }, id: \.self) { index in
                            Circle().fill(theme.accent).frame(width: 9, height: 9)
                                .position(x: width * CGFloat(min(index * step, BodyPlan.blockWeeks)) / CGFloat(BodyPlan.blockWeeks), y: 5)
                        }
                    }
                }
            }
            .frame(height: 30)
            .padding(.horizontal, showsDates ? 5 : 0)
            if showsDates {
                HStack(alignment: .firstTextBaseline) {
                    Text(plan.startDate.shortDay)
                    Spacer()
                    Text(plan.blockEnd.shortDay)
                }
                .font(.footnote)
                .foregroundStyle(Ink.sub)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.timeline.a11y", done.count, done.filter { $0 }.count))
    }

    private func base(_ width: CGFloat, from: CGFloat, to: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: width * from, y: Self.baseline))
        path.addLine(to: CGPoint(x: width * to, y: Self.baseline))
        return path
    }

    private func marks(_ width: CGFloat, past: Bool) -> Path {
        var path = Path()
        for week in 0...BodyPlan.blockWeeks {
            let place = CGFloat(week) / CGFloat(BodyPlan.blockWeeks)
            guard (place <= share) == past, gap?.contains(place) != true else { continue }
            let length: CGFloat = week % step == 0 ? 17 : 8
            path.move(to: CGPoint(x: width * place, y: Self.baseline))
            path.addLine(to: CGPoint(x: width * place, y: Self.baseline - length))
        }
        return path
    }
}

/// Strichliste der Trainingswoche: erledigte Einheiten als kräftige Striche, offene dünn.
struct TallyMarks: View {
    @Environment(\.theme) private var theme
    let done: Int
    let goal: Int

    private var total: Int { min(max(done, goal), 14) }

    var body: some View {
        HStack(spacing: 11) {
            ForEach(0..<total, id: \.self) { index in
                stroke(index)
                    .stroke(index < done ? theme.accent : Ink.sub, style: StrokeStyle(lineWidth: index < done ? 4.5 : 1.4, lineCap: .round))
                    .frame(width: 6, height: 32)
                    // Nach je fünf Strichen eine Lücke, wie auf Papier.
                    .padding(.leading, index > 0 && index % 5 == 0 ? 8 : 0)
            }
        }
        .accessibilityHidden(true)
    }

    /// Von Hand gesetzt: Jeder Strich steht ein wenig anders.
    private func stroke(_ index: Int) -> Path {
        let lean: [CGFloat] = [2.5, -0.5, 1.5, -1.5, 3]
        let drop: [CGFloat] = [1, 0, 3, 1.5, 0]
        var path = Path()
        path.move(to: CGPoint(x: 3 - lean[index % 5] / 2, y: 31 - drop[index % 5]))
        path.addLine(to: CGPoint(x: 3 + lean[index % 5] / 2, y: 2 + drop[(index + 2) % 5]))
        return path
    }
}

/// Zahl von Hand eingeben, mit Hinweis, wenn sie nicht stimmen kann.
struct NumberField: View {
    let title: String
    let unit: String
    let placeholder: String
    let range: ClosedRange<Double>
    @Binding var text: String

    private var isWrong: Bool { !NumberInput.isEmpty(text) && NumberInput.value(text, in: range) == nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(title).lineLimit(1)
                    Spacer(minLength: 8)
                    field
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                    field
                }
            }
            if isWrong {
                Text(T("number.range", Int(range.lowerBound), Int(range.upperBound))).font(.footnote).foregroundStyle(.red)
            }
        }
        .foregroundStyle(Ink.text)
    }

    private var field: some View {
        HStack(spacing: 6) {
            TextField(placeholder, text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(minWidth: 70, idealWidth: 90, maxWidth: 110, minHeight: 44)
                .accessibilityLabel("\(title) (\(unit))")
            Text(unit).foregroundStyle(Ink.sub).accessibilityHidden(true)
        }
    }
}

/// So steht das iPhone beim ersten Foto: angelehnt, zwei bis drei Meter Abstand, ganzer Körper im Bild.
struct SetupSketch: View {
    @Environment(\.theme) private var theme

    var body: some View {
        GeometryReader { geo in
            let floor = geo.size.height - 14
            let phone = CGPoint(x: geo.size.width * 0.12, y: floor)
            let person = CGRect(x: geo.size.width * 0.66, y: 0, width: 110, height: floor + ContourShape.inset)
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: floor))
                    path.addLine(to: CGPoint(x: geo.size.width, y: floor))
                }
                .stroke(Ink.lineOld, lineWidth: 1.2)
                sight(from: phone, person: person).stroke(Ink.sub, style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
                support(phone).stroke(Ink.sub, style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(Ink.text, lineWidth: 2.2)
                    .background(Ink.ground, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .frame(width: 9, height: 40)
                    .rotationEffect(.degrees(-8))
                    .position(x: phone.x + 4, y: phone.y - 90)
                LineShape(points: ExampleBody.curve())
                    .stroke(theme.accent, style: StrokeStyle(lineWidth: 2.6, lineJoin: .round))
                    .frame(width: person.width, height: person.height)
                    .position(x: person.midX, y: person.midY)
                Text(T("setup.distance"))
                    .font(.wide(.subheadline)).foregroundStyle(Ink.text)
                    .position(x: (phone.x + person.minX) / 2 + 14, y: floor - 16)
            }
        }
        .frame(height: 210)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityHidden(true)
    }

    /// Blickfeld der Kamera: vom iPhone zu Scheitel und Fußsohle.
    private func sight(from phone: CGPoint, person: CGRect) -> Path {
        var path = Path()
        let eye = CGPoint(x: phone.x + 12, y: phone.y - 90)
        path.move(to: eye)
        path.addLine(to: CGPoint(x: person.midX - 14, y: 4))
        path.move(to: eye)
        path.addLine(to: CGPoint(x: person.midX - 22, y: phone.y - 4))
        return path
    }

    /// Hocker, an dem das iPhone in Hüfthöhe lehnt.
    private func support(_ phone: CGPoint) -> Path {
        var path = Path()
        path.addRect(CGRect(x: phone.x - 24, y: phone.y - 70, width: 48, height: 6))
        for x in [phone.x - 18, phone.x + 18] {
            path.move(to: CGPoint(x: x, y: phone.y - 64))
            path.addLine(to: CGPoint(x: x, y: phone.y))
        }
        return path
    }
}

/// Kopf der Bezahlseite: die gezeichnete Beispiel-Linie groß angeschnitten, nie der Körper des Nutzers.
struct PaywallLines: View {
    @Environment(\.theme) private var theme
    private static let old = ExampleBody.curve(.init(waist: 0.016, arms: 0.022))
    private static let middle = ExampleBody.curve(.init(shoulders: 0.003, waist: 0.008, arms: -0.010))
    private static let new = ExampleBody.curve(.init(shoulders: 0.0045))

    var body: some View {
        ZStack {
            LineShape(points: Self.old).stroke(Ink.line(0, of: 3), lineWidth: 1.2)
            LineShape(points: Self.middle).stroke(Ink.line(2, of: 3), lineWidth: 1.6)
            LineShape(points: Self.new).stroke(theme.accent, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
        }
        .frame(height: 560)
        .frame(maxWidth: .infinity)
        // Vom Hals bis zur Hüfte: Es geht um die Linie, nicht um ein Gesicht.
        .offset(y: -64)
        .frame(height: 210, alignment: .top)
        .clipped()
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.12), .init(color: .black, location: 0.72), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
        .padding(.top, -28)
    }
}
