import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: der eigene Rasenplan mit den nächsten Schritten.
struct LawnPlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var profile: LawnProfile { LawnProfile(answers: answers) }
    private var tasks: [CareTask] { CareCalendar.tasks(profile: profile, problems: [], southern: Hemisphere.isSouthern()) }
    private var agenda: MonthAgenda { MonthAgenda.make(month: Heute.month, year: Heute.year, tasks: tasks, marks: [], preferred: nil) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if isLarge { page } else { page.bottomBar(fade: 12) { button } }
        }
        .rasenPage()
        .onAppear { Haptics.success() }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TitleText(T("plan.title"))
                Text(T("plan.sub", Int(profile.area), T("use.\(profile.use.rawValue)"), T("sun.\(profile.sun.rawValue)").lowercased(), tasks.count))
                    .font(.body).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                YearField(current: Heute.month, progress: CGFloat(agenda.progress), shares: YearShares.make(tasks: tasks, marks: [], year: Heute.year, first: Heute.month),
                          first: Heute.month,
                          height: isLarge ? 130 : 190, wide: 72, deck: isLarge ? 38 : 50)
                    .accessibilityHidden(true)
                    .padding(.top, 14)
                if isLarge { button.padding(.top, 16) }
                SectionTitle(T("plan.next")).wholeLine().padding(.top, 22)
                months
                photoStep.wholeLine().padding(.top, 14)
                if !profile.worries.isEmpty { focus.padding(.top, 26) }
                promises.padding(.top, 26)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 16)
        }
    }

    private var months: some View {
        let lines = MonthLine.upcoming(from: Heute.month, year: Heute.year, tasks: tasks, marks: [], limit: 3)
        return VStack(spacing: 0) {
            ForEach(lines) { line in
                VStack(spacing: 0) {
                    if line.id != lines.first?.id { Hairline() }
                    MonthRow(line: line, showsChevron: false)
                }
                .wholeLine()
            }
        }
    }

    private var photoStep: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("plan.step.photo")).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
            Text(T("plan.step.photo.d")).font(.subheadline).foregroundStyle(Rasen.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var focus: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("plan.focus")).wholeLine()
            ForEach(profile.worries, id: \.self) { worry in
                VStack(alignment: .leading, spacing: 0) {
                    if worry != profile.worries.first { Hairline() }
                    Text(T("plan.focus.\(worry)")).font(.body).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 10)
                }
                .wholeLine()
            }
        }
    }

    /// Was Rasenrat zusagt, statt einer eigenen Seite im Fragebogen.
    private var promises: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("q.promise.title")).wholeLine()
            ForEach(AppRecipe.promises, id: \.self) { promise in
                VStack(alignment: .leading, spacing: 0) {
                    if promise != AppRecipe.promises.first { Hairline() }
                    Text(promise).font(.body).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 10)
                }
                .wholeLine()
            }
        }
    }

    private var button: some View {
        Button(action: onContinue) { Text(T("plan.cta")) }.buttonStyle(PillStyle())
    }
}

/// Monat links, seine offenen Schritte rechts untereinander.
struct MonthRow: View {
    let line: MonthLine
    /// Namen der Arbeiten, wenn sie nach einem Befund genauer sind als die Schritte („Moos ausrechen“).
    var titles: [String]?
    var showsChevron = true
    @Environment(\.dynamicTypeSize) private var typeSize

    private var names: [String] { titles ?? line.tasks.map { T($0.titleKey) } }

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        HStack(spacing: 12) {
            layout {
                Text(MonthName.long(line.month)).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(width: typeSize.isAccessibilitySize ? nil : 104, alignment: .leading)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(names, id: \.self) { name in Text(name).font(.body).foregroundStyle(Rasen.ink) }
                    if line.tasks.isEmpty { Text(T("calendar.pause")).font(.body).foregroundStyle(Rasen.mute) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if showsChevron { Chevron() }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 10)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
