import SwiftUI
import SwiftData
import PhotoCore

/// Heute: Woche, die eine Frage („Darf ich das essen?“), nächster Termin, die zwei zuletzt benutzten Werkzeuge.
/// Alles Weitere liegt im Reiter Werkzeuge.
struct HomeView: View {
    @Query(sort: \Appointment.date) private var appointments: [Appointment]
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @AppStorage(RecentTools.key) private var recentRaw = ""
    @Environment(DayClock.self) private var day
    @State private var editsDue = false
    @State private var asksEnd = false
    @Environment(\.dynamicTypeSize) private var typeSize

    let onScan: () -> Void
    let onOpenCheck: (FoodCheck) -> Void

    private var due: Date? { CalendarDay.date(dueDay) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let due { header(due) } else { noDue }
                    VStack(spacing: 4) {
                        Button(action: onScan) { Label(T("home.scan.title"), systemImage: "camera") }
                            .buttonStyle(PassButtonStyle())
                        NavigationLink(value: Tool.lexicon) { Text(T("home.lexicon.button")) }
                            .buttonStyle(PassLinkStyle())
                    }
                    if let due, Pregnancy.asksHowToContinue(due: due, now: day.now) { continueHint }
                    PassGroup {
                        NavigationLink(value: Tool.appointments) { appointmentRow }.buttonStyle(.plain)
                        ForEach(recent) { tool in
                            PassRule()
                            NavigationLink(value: tool) { ToolRow(tool: tool) }.buttonStyle(.plain)
                        }
                    }
                    NavigationLink { UrgentView() } label: { Label(T("urgent.title"), systemImage: "phone") }
                        .buttonStyle(PassLinkStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 8).padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
            .passBackground()
            .navigationTitle(T("tab.home"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Tool.self) { ToolDestination(tool: $0, onScan: onScan, onOpenCheck: onOpenCheck) }
        }
        .sheet(isPresented: $editsDue) { DueDateSheet() }
        .sheet(isPresented: $asksEnd) { EndPregnancySheet() }
    }

    private var recent: [Tool] { RecentTools.two(recentRaw, week: due.map { Pregnancy.progress(due: $0, now: day.now).week }) }

    // MARK: Kopf

    private func header(_ due: Date) -> some View {
        let progress = Pregnancy.progress(due: due, now: day.now)
        return HStack(alignment: .center, spacing: 12) {
            Button { editsDue = true } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(progress.week)+\(progress.day)")
                        .font(Pass.number(80))
                        .foregroundStyle(Pass.ink)
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .accessibilityLabel(Pregnancy.label(week: progress.week, day: progress.day))
                    Text(Pregnancy.countdown(due, now: day.now)).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                    Text(T("home.duedate", due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale))))
                        .font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                }
                .multilineTextAlignment(.leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.editdue"))
            Spacer(minLength: 0)
            // Vor Woche 4 gibt es noch nichts zu vergleichen.
            // In den größten Schriften braucht der Text die ganze Breite.
            if progress.week >= WeekInfo.first, !typeSize.isAccessibilitySize {
                FruitDrawing(key: WeekInfo.info(for: progress.week).sizeKey, lineWidth: 2).frame(width: 88, height: 88)
            }
        }
    }

    private var noDue: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("home.nodue.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
            Text(T("home.nodue.sub")).font(Pass.body(16)).foregroundStyle(Pass.mute)
            Button(T("home.nodue.button")) { editsDue = true }.buttonStyle(PassLinkStyle())
        }
    }

    private var continueHint: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("home.after.title")).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink)
            Text(T("home.after.body")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
            Button(T("home.after.button")) { asksEnd = true }.buttonStyle(PassLinkStyle())
        }
    }

    // MARK: Nächster Termin

    private func appointmentDays(_ next: Appointment) -> some View {
        Text(AppointmentText.days(until: next.date, now: day.now)).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
    }

    private var appointmentRow: some View {
        let next = appointments.first { $0.date >= max(day.now, .now) }
        return HStack(spacing: 14) {
            Image(systemName: "calendar").font(.system(size: 20)).foregroundStyle(Pass.stamp).frame(width: 28).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(next?.title ?? T("home.next.none")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                if let next, typeSize.isAccessibilitySize { appointmentDays(next) }
                if let next {
                    Text(next.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().locale(AppLanguage.locale)))
                        .font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                }
            }
            Spacer(minLength: 8)
            if let next, !typeSize.isAccessibilitySize { appointmentDays(next).multilineTextAlignment(.trailing) }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Pass.mute).accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
