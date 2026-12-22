import SwiftUI
import PhotoCore

/// Neutrale Skala von 5 bis 40 % mit der geschätzten Spanne. Bewusst ohne "Ideal"-Zonen.
struct BodyFatScale: View {
    @Environment(\.theme) private var theme
    let range: BodyFatRange
    private let minValue: Double = 5
    private let maxValue: Double = 40

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let start = position(range.shown.low) * geo.size.width
                let end = position(range.shown.high) * geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Ink.hair)
                    Capsule().fill(theme.accent).frame(width: max(end - start, 10)).offset(x: start)
                }
            }
            .frame(height: 8)
            HStack {
                Text(verbatim: "5 %")
                Spacer()
                Text(verbatim: "40 %")
            }
            .font(.caption)
            .foregroundStyle(Ink.sub)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("bf.a11y", range.text))
    }

    private func position(_ value: Double) -> Double {
        min(max((value - minValue) / (maxValue - minValue), 0), 1)
    }
}

/// Muskelgruppe als Zeile: Name, Stufe in Worten, drei kurze Striche, darunter Satz und Veränderung. Keine Note.
struct RegionLine: View {
    @Environment(\.theme) private var theme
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
                    marks
                }
                VStack(alignment: .leading, spacing: 4) {
                    name
                    HStack(spacing: 10) {
                        word
                        marks
                    }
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

    private var marks: some View {
        HStack(spacing: 3) {
            ForEach(1...3, id: \.self) { step in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(step <= level.rawValue ? theme.accent : Ink.hair)
                    .frame(width: 14, height: 4)
            }
        }
        .accessibilityHidden(true)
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

/// Zeitstrahl des 12-Wochen-Blocks: ein Punkt je Termin, erledigte gefüllt, darunter Start, nächster Termin und Ende.
struct PlanTimeline: View {
    @Environment(\.theme) private var theme
    let dates: [Date]
    let done: [Bool]

    private var next: Int? { done.firstIndex(of: false) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 0) {
                ForEach(dates.indices, id: \.self) { index in
                    if index > 0 {
                        Rectangle()
                            .fill(isDone(index) && isDone(index - 1) ? theme.accent : Ink.lineOld)
                            .frame(height: 1.5)
                    }
                    dot(index)
                }
            }
            HStack(alignment: .firstTextBaseline) {
                Text(dates.first?.shortDay ?? "")
                Spacer()
                Text(dates.last?.shortDay ?? "")
            }
            .font(.footnote)
            .foregroundStyle(Ink.sub)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.timeline.a11y", dates.count, done.filter { $0 }.count))
    }

    private func isDone(_ index: Int) -> Bool { done.indices.contains(index) && done[index] }

    @ViewBuilder
    private func dot(_ index: Int) -> some View {
        if isDone(index) {
            Circle().fill(theme.accent).frame(width: 12, height: 12)
        } else if index == next {
            Circle().strokeBorder(theme.accent, lineWidth: 2.5).frame(width: 18, height: 18)
        } else {
            Circle().strokeBorder(Ink.lineOld, lineWidth: 1.5).frame(width: 12, height: 12)
        }
    }
}
