import SwiftUI
import PhotoCore

/// Stimmung, die auf der leeren Tagebuch-Seite angetippt wurde: Mit ihr öffnet sich das Blatt zum Sichern.
struct StartMood: Identifiable, Equatable {
    let mood: Int
    var id: Int { mood }
}

/// Neue Gestaltung (`LookVariant.bold`) des leeren Tagebuchs: Die Frage nach dem Tag steht da und lässt sich gleich beantworten;
/// darunter, was nach 14 Tagen mit Eintrag daraus wird.
struct DiaryStart: View {
    let hasBirth: Bool
    /// Ohne Plus steht dabei, dass das Ergebnis zu Plus gehört.
    let hasAccess: Bool
    let onMood: (Int) -> Void
    let onPhoto: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            question
            SoftButton(title: T("today.diary.photo"), action: onPhoto).padding(.top, 16)
            InkText(T("start.check.title", PatternReport.minimumDays)).padding(.top, 30)
            if !big { DayStrip(count: PatternReport.minimumDays).padding(.top, 14) }
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(Self.steps(hasBirth: hasBirth, hasAccess: hasAccess).enumerated()), id: \.offset) { index, text in
                    NumberedStep(number: index + 1, text: text)
                }
            }
            .padding(.top, 14)
            Text(T("diary.private")).font(InkFont.small()).foregroundStyle(Ink.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)
        }
    }

    @ViewBuilder private var question: some View {
        // Bis 4 Uhr morgens ist noch der Vortag gemeint, wie im Blatt zum Sichern.
        let day: Date = DiaryDay.suggested(now: SkyClock.now)
        Text(big ? DateText.dayShort(day) : DateText.day(day)).font(InkFont.text(15)).foregroundStyle(Ink.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
        Headline(text: T("diary.mood")).padding(.top, 4)
        // Nichts ist vorausgewählt, und ein Tipp sichert noch nichts: Er öffnet das Blatt.
        MoodPicker(mood: Binding<Int?>(get: { nil }, set: { level in if let level { onMood(level) } })).padding(.top, 18)
        Text(T("start.tap")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
    }

    static func steps(hasBirth: Bool, hasAccess: Bool) -> [String] {
        let compare: String = T(hasBirth ? "start.step.compare" : "start.step.compare.birth", PatternReport.minimumDays)
        let result: String = hasAccess ? T("start.step.result") : T("start.step.result") + " " + T("start.step.plus")
        return [T("start.step.collect"), compare, result]
    }
}

/// Nummer im Kreis, daneben ein Satz.
struct NumberedStep: View {
    let number: Int
    let text: String

    var body: some View {
        let side: CGFloat = 26 * InkFont.scaled(15) / 15
        HStack(alignment: .top, spacing: 12) {
            Text(verbatim: "\(number)").font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.midnight)
                .frame(width: side, height: side)
                .background(Ink.card, in: Circle())
            Text(text).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Die Tage bis zur ersten Prüfung als Punkte: links heute, rechts die Prüfung.
struct DayStrip: View {
    let count: Int

    var body: some View {
        VStack(spacing: 6) {
            Canvas { context, size in
                let y: CGFloat = size.height / 2
                let gap: CGFloat = (size.width - 20) / CGFloat(max(count - 1, 1))
                for index in 0..<count {
                    let isEnd: Bool = index == 0 || index == count - 1
                    let r: CGFloat = isEnd ? 8 : 5
                    let x: CGFloat = 10 + gap * CGFloat(index)
                    let dot = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
                    if index == 0 { context.fill(dot, with: .color(Ink.midnight)) }
                    context.stroke(dot, with: .color(isEnd ? Ink.midnight : Ink.horizon), lineWidth: 1.8)
                }
            }
            .frame(height: 20)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("tab.today")).fontWeight(.semibold).foregroundStyle(Ink.ink)
                Spacer(minLength: 0)
                Text(T("start.check")).foregroundStyle(Ink.mute)
            }
            .font(InkFont.small())
        }
        .accessibilityHidden(true)
    }
}
