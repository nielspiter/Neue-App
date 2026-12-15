import SwiftUI
import PhotoCore

/// Vorsorge-Fahrplan (Bildschirm-Katalog: Zeitleiste der üblichen Untersuchungen bei Pregnancy+, What to Expect, BabyCenter;
/// hier im Stil des Vorsorgehefts als Tabelle Woche → Untersuchung mit Stand). Texte aus den Meilensteinen der Wochen.
struct CarePlanView: View {
    @AppStorage(Pregnancy.dueKey) private var dueRaw: Double = 0

    struct Step: Identifiable {
        let weeks: ClosedRange<Int>
        let key: String
        var id: String { key }
    }

    static let steps: [Step] = [
        Step(weeks: 9...12, key: "ms.us1"),
        Step(weeks: 13...13, key: "ms.tri2"),
        Step(weeks: 19...22, key: "ms.us2"),
        Step(weeks: 24...27, key: "ms.glucose"),
        Step(weeks: 28...28, key: "ms.tri3"),
        Step(weeks: 29...32, key: "ms.us3"),
        Step(weeks: 34...34, key: "ms.leave"),
        Step(weeks: 37...37, key: "ms.term"),
        Step(weeks: 40...40, key: "ms.due")
    ]

    private var current: Int? {
        dueRaw > 0 ? Pregnancy.progress(due: Date(timeIntervalSince1970: dueRaw)).week : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("care.footer"))
                    .font(Pass.body(14))
                    .foregroundStyle(Pass.mute)
                    .padding(.bottom, 12)
                PassRule()
                ForEach(Self.steps) { step in
                    row(step)
                    PassRule(strong: false)
                }
                NavigationLink { AppointmentsView() } label: {
                    PassRow(number: "calendar", title: T("tool.appointments"))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 100)
        }
        .background(Pass.background.ignoresSafeArea())
        .navigationTitle(T("tool.care"))
    }

    private func row(_ step: Step) -> some View {
        let week = current ?? 0
        let done = current != nil && week > step.weeks.upperBound
        let now = current != nil && step.weeks.contains(week)
        let range = step.weeks.lowerBound == step.weeks.upperBound
            ? "\(step.weeks.lowerBound)" : "\(step.weeks.lowerBound)–\(step.weeks.upperBound)"
        return HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(range)
                .font(Pass.head(17, relativeTo: .headline))
                .foregroundStyle(now ? Pass.stamp : Pass.ink)
                .frame(minWidth: 54, alignment: .leading)
                .monospacedDigit()
            Text(T(step.key))
                .font(Pass.body(16, bold: now))
                .foregroundStyle(done ? Pass.mute : Pass.ink)
                .strikethrough(false)
                .frame(maxWidth: .infinity, alignment: .leading)
            if now {
                PassStamp(T("week.now"), angle: 0)
            } else if done {
                Image(systemName: "checkmark").font(.system(size: 14, weight: .bold)).foregroundStyle(Pass.mute)
                    .accessibilityLabel(T("care.done"))
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
