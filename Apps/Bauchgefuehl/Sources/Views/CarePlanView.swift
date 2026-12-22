import SwiftUI
import PhotoCore

/// Vorsorge-Fahrplan: übliche Untersuchungen in Deutschland mit Zeitraum. Abhaken tut nur sie selbst.
struct CarePlanView: View {
    @Environment(DayClock.self) private var day
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @AppStorage(CareStep.doneKey) private var doneRaw = ""

    private var week: Int? { CalendarDay.date(dueDay).map { Pregnancy.progress(due: $0, now: day.now).week } }

    var body: some View {
        List {
            Section {
                ForEach(CareStep.all) { step in
                    let state = step.state(week: week, done: CareStep.done(doneRaw))
                    if step.isVisit {
                        Button { doneRaw = CareStep.toggled(step.id, in: doneRaw) } label: { row(step, state) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(state == .done ? .isSelected : [])
                            .accessibilityHint(T("care.toggle"))
                    } else {
                        row(step, state)
                    }
                }
            } footer: {
                Text(T("care.footer"))
            }
            Section {
                NavigationLink { AppointmentsView() } label: { Label(T("tool.appointments"), systemImage: "calendar").foregroundStyle(Pass.ink) }
            }
        }
        .passBackground()
        .navigationTitle(T("tool.care"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ step: CareStep, _ state: CareStep.State) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Group {
                if step.isVisit {
                    Image(systemName: state == .done ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(Pass.stamp)
                } else {
                    Circle().fill(Pass.rule).frame(width: 8, height: 8)
                }
            }
            .frame(width: 28)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title).font(Pass.body(17, bold: state == .now)).foregroundStyle(state == .past ? Pass.mute : Pass.ink)
                Text(step.range + note(step, state)).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute).monospacedDigit()
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func note(_ step: CareStep, _ state: CareStep.State) -> String {
        switch state {
        case .now: return " · " + T("week.now")
        case .done: return " · " + T("care.done")
        case .past: return step.isVisit ? " · " + T("care.past") : ""
        case .upcoming: return ""
        }
    }
}
