import SwiftUI
import PhotoCore

/// „Fristen“ als senkrechter Zeitstrahl (Platz 1): jede Frist mit Textstelle und Erinnerungsdatum, Lücken sichtbar,
/// nicht Erkanntes ehrlich darunter (SOLL.md P6, Freigabetest „Fristen nie geraten“).
struct DeadlinesView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var promise: Reminders.Promise = .sure

    var body: some View {
        let upcoming = store.upcoming()
        let reminders = upcoming.filter { $0.deadline?.remind == true }.count
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(meta: T("deadlines.meta", upcoming.count, reminders), title: T("tab.deadlines"))
                if promise != .sure && reminders > 0 {
                    Button {
                        Task {
                            _ = await Reminders.requestPermission()
                            promise = await Reminders.promise()
                            await ReminderPlanner.refresh(docs: store.docs)
                        }
                    } label: {
                        Text(promise == .none ? T("deadlines.notifDenied") : T("deadlines.allowNotif"))
                            .font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10).ruled(Palette.tab)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20).padding(.top, 12)
                }

                Text(T("deadlines.today", Date.now.numeric))
                    .font(Typo.mono(12)).foregroundStyle(Palette.tab)
                    .padding(.horizontal, 20).padding(.top, 16)

                if upcoming.isEmpty {
                    Text(T("deadlines.empty")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                        .padding(.horizontal, 20).padding(.top, 10)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(upcoming.enumerated()), id: \.element.id) { i, doc in
                            if i > 0, let gap = gapMonths(upcoming[i - 1], doc), gap >= 3 {
                                Text("· · · " + T("deadlines.gap", gap) + " · · ·")
                                    .font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
                                    .padding(.vertical, 4)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 96)
                            }
                            Button { nav.openDoc = doc } label: { entry(doc, hot: i == 0 && isSoon(doc)) }
                                .buttonStyle(.plain)
                        }
                    }
                    .background(alignment: .topLeading) {
                        Rectangle().fill(Palette.ink).frame(width: Palette.rule).padding(.leading, 94)
                    }
                    .padding(.top, 6)
                }

                let missing = store.missingDeadlines
                if !missing.isEmpty {
                    SectionLabel(title: T("deadlines.notFound")).padding(.top, 22)
                    VStack(spacing: 8) {
                        ForEach(missing) { doc in
                            Button { nav.openDoc = doc } label: {
                                Text("! " + T("deadlines.enter", doc.title) + " ›")
                                    .font(Typo.text(15)).foregroundStyle(Palette.ink)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                                    .ruled(Palette.warn, dashed: true)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20).padding(.top, 8)
                }
            }
            .padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .task { promise = await Reminders.promise() }
    }

    private func isSoon(_ doc: Doc) -> Bool {
        guard let d = doc.deadline?.date else { return false }
        return d.timeIntervalSinceNow < 90 * 86_400
    }

    private func gapMonths(_ a: Doc, _ b: Doc) -> Int? {
        guard let x = a.deadline?.date, let y = b.deadline?.date else { return nil }
        return Calendar.current.dateComponents([.month], from: x, to: y).month
    }

    private func entry(_ doc: Doc, hot: Bool) -> some View {
        let d = doc.deadline
        return HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .trailing, spacing: 0) {
                Text(d?.date.dayMonth ?? "").font(Typo.mono(15, .body)).foregroundStyle(Palette.ink)
                Text(d?.date.yearString ?? "").font(Typo.mono(12.5)).foregroundStyle(Palette.sub)
            }
            .frame(width: 74, alignment: .trailing)
            Rectangle()
                .fill(hot ? Palette.warn : Palette.paper)
                .frame(width: 10, height: 10)
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(hot ? Palette.warn : Palette.hair, lineWidth: 1))
                .rotationEffect(.degrees(45))
                .padding(.top, 5)
                .padding(.leading, 15)
                .padding(.trailing, 12)
            VStack(alignment: .leading, spacing: 3) {
                Text(doc.title + " · " + (d?.kind.label ?? "")).font(Typo.text(17, .bold))
                    .foregroundStyle(hot ? Palette.warn : Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let d {
                    Text(doc.folder.title + " · " + (d.remind ? T("deadlines.reminds", d.reminderDate().numeric) : T("remind.off")))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    if let q = d.quote {
                        Text("„" + q + "“ " + (d.page.map { T("source.page", $0) } ?? ""))
                            .font(Typo.mono(12)).foregroundStyle(Palette.ink)
                            .lineLimit(3)
                            .padding(.leading, 7)
                            .overlay(alignment: .leading) { Rectangle().fill(Palette.tab).frame(width: 3) }
                    } else {
                        Text(T("certainty.manual")).font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
                    }
                }
            }
            .padding(.trailing, 16)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
