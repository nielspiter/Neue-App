import SwiftUI
import PhotoCore

/// „Fristen“: die Zeitübersicht. Oben, was noch zu tun ist (Abgelaufenes und Papiere, denen eine Frist fehlt), dann alle Fristen nach
/// Jahren, je Zeile das Datum, das Papier und seine echte Seite mit der hinterlegten Stelle, Erledigtes zugeklappt am Ende (SOLL.md P6).
/// Die nächste Frist groß mit ihrer Fundstelle steht nur auf dem Start.
struct DeadlinesView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editing: Doc?
    @State private var showDone = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let upcoming = store.upcoming(from: nav.today)
        let overdue = store.overdue(from: nav.today)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: T("tab.deadlines"))
                if !overdue.isEmpty { overdueList(overdue) }
                missingList
                if !upcoming.isEmpty { ReminderLine(text: remindSentence(upcoming)).padding(.top, store.missingDeadlines.isEmpty ? 2 : 16) }
                if upcoming.isEmpty {
                    Text(overdue.isEmpty && store.doneDeadlines.isEmpty ? T("deadlines.empty") : T("deadlines.noneUpcoming"))
                        .font(Typo.text(16)).foregroundStyle(Palette.quiet)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 20)
                }
                ForEach(DeadlineYear.groups(upcoming)) { group in
                    head(String(group.year)).padding(.top, 16)
                    rows(group.docs)
                }
                doneList
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .deadlineEditor($editing)
    }

    /// Gezählt wird nur, was wirklich geplant ist. Papiere ohne Frist zählen mit: „Zu allen“ wäre sonst eine falsche Beruhigung.
    private func remindSentence(_ docs: [Doc]) -> String {
        let active = ReminderPlanner.activeCount(docs: docs, status: .on, ledger: ReminderPlanner.ledger())
        return Self.remindSentence(active: active, dated: docs.count, missing: store.missingDeadlines.count)
    }

    static func remindSentence(active: Int, dated: Int, missing: Int) -> String {
        active == dated && missing == 0 ? T("deadlines.allRemind", count: dated) : T("deadlines.someRemind", active, dated + missing)
    }

    private func head(_ title: String) -> some View {
        Text(title).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.bottom, 2)
    }

    private func rows(_ docs: [Doc]) -> some View {
        ForEach(Array(docs.enumerated()), id: \.element.id) { i, doc in
            Button { nav.openDoc = doc } label: { DeadlineRow(doc: doc, today: nav.today) }
                .buttonStyle(.plain)
                .modifier(DeadlineActions(doc: doc) { editing = doc })
                .overlay(alignment: .top) { if i > 0 { Hairline() } }
        }
    }

    /// Vorbei und nicht abgehakt: bleibt oben stehen, bis jemand „Erledigt“ tippt oder das neue Datum einträgt.
    @ViewBuilder private func overdueList(_ docs: [Doc]) -> some View {
        head(T("deadlines.overdue")).padding(.top, 20)
        ForEach(Array(docs.enumerated()), id: \.element.id) { i, doc in
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button { nav.openDoc = doc } label: { DeadlineRow(doc: doc, today: nav.today, hasMini: false) }.buttonStyle(.plain)
                Button(T("deadline.markDone")) { store.finish(doc) }.buttonStyle(.pill).padding(.bottom, isLarge ? 16 : 0)
                    .fixedSize(horizontal: !isLarge, vertical: false)
            }
            .modifier(DeadlineActions(doc: doc) { editing = doc })
            .overlay(alignment: .top) { if i > 0 { Hairline() } }
        }
        Hairline()
    }

    /// Nicht erkannt: eintragen oder „Hat keine Frist“.
    @ViewBuilder private var missingList: some View {
        let missing = store.missingDeadlines
        ForEach(Array(missing.enumerated()), id: \.element.id) { i, doc in
            MissingDeadlineRow(doc: doc) { editing = doc }
                .overlay(alignment: .top) { if i > 0 { Hairline() } }
        }
        if !missing.isEmpty { Hairline() }
    }

    /// Abgehakt, zugeklappt; jede Frist lässt sich zurückholen.
    @ViewBuilder private var doneList: some View {
        let done = store.doneDeadlines
        if !done.isEmpty {
            Hairline().padding(.top, 4)
            Button { withAnimation(.easeOut(duration: 0.2)) { showDone.toggle() } } label: {
                HStack {
                    Text(T("deadlines.done", done.count)).font(Typo.text(17, .medium)).foregroundStyle(Palette.quiet)
                    Spacer()
                    Chevron().rotationEffect(.degrees(showDone ? 270 : 90))
                }
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showDone {
                ForEach(done) { doc in
                    let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                    layout {
                        Button { nav.openDoc = doc } label: {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: isLarge ? 40 : 190)).foregroundStyle(Palette.ink)
                                if let d = doc.deadline {
                                    Text(d.doneText).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                                }
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Button(T("deadline.undoDone")) { withAnimation(.easeOut(duration: 0.25)) { store.setDone(doc, false) } }
                            .buttonStyle(.pill)
                            .fixedSize(horizontal: !isLarge, vertical: false)
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .top) { Hairline() }
                }
            }
        }
    }
}

/// Ein Papier, auf dem keine Frist erkannt wurde: eintragen oder (langes Drücken) „Hat keine Frist“. Gleich auf Start und in „Fristen“.
struct MissingDeadlineRow: View {
    let doc: Doc
    let onEnter: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            Button { nav.openDoc = doc } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: isLarge ? 40 : 190)).foregroundStyle(Palette.ink)
                    Text(T("deadline.missing")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            Button(T("deadline.enter"), action: onEnter)
                .buttonStyle(.pill)
                .fixedSize(horizontal: !isLarge, vertical: false)
                .accessibilityLabel(T("deadline.enter") + ": " + doc.title)
        }
        .padding(.vertical, 12)
        .frame(minHeight: 70)
        .contextMenu {
            Button(action: onEnter) { Label(T("deadline.add"), systemImage: "calendar") }
            Button(action: setNone) { Label(T("deadline.none"), systemImage: "minus.circle") }
        }
        .accessibilityAction(named: T("deadline.none"), setNone)
    }

    private func setNone() {
        var d = doc
        d.setDeadline(nil)
        withAnimation(.easeOut(duration: 0.25)) { store.update(d) }
    }
}

/// Fristen eines Jahres in der Liste.
struct DeadlineYear: Identifiable {
    let year: Int
    var docs: [Doc]
    var id: Int { year }

    /// `docs` ist nach Datum sortiert.
    static func groups(_ docs: [Doc], calendar: Calendar = .current) -> [DeadlineYear] {
        var out: [DeadlineYear] = []
        for doc in docs {
            guard let date = doc.deadline?.date else { continue }
            let year = calendar.component(.year, from: date)
            if out.last?.year == year { out[out.count - 1].docs.append(doc) } else { out.append(DeadlineYear(year: year, docs: [doc])) }
        }
        return out
    }
}

/// Eine Frist: links das Datum, dann Titel und Art mit den Resttagen, rechts die echte Seite mit der hinterlegten Stelle.
struct DeadlineRow: View {
    let doc: Doc
    let today: Date
    var hasMini = true
    @Environment(DocStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let d = doc.deadline {
            let days = daysUntil(d.date, from: today)
            Group {
                if typeSize.isAccessibilitySize { stacked(d, days) } else { row(d, days) }
            }
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
    }

    private func date(_ d: Deadline, _ days: Int, size: CGFloat, width: CGFloat) -> some View {
        BigText(text: d.date.shortDay, size: size, limit: 52, width: width, color: isUrgent(days) ? Palette.warn : Palette.ink)
            .accessibilityLabel(d.date.numeric)
    }

    @ViewBuilder private func mini(_ d: Deadline, width: CGFloat) -> some View {
        if hasMini {
            PageMini(url: store.pdfURL(for: doc), width: width, quote: (d.page ?? 1) == 1 ? d.quote : nil)
        }
    }

    private func row(_ d: Deadline, _ days: Int) -> some View {
        HStack(spacing: 10) {
            date(d, days, size: 27, width: 100).frame(width: 104, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: hasMini ? 220 : 290)).foregroundStyle(Palette.ink)
                detail(d, days)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            mini(d, width: 46)
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 8)
        .frame(minHeight: 82)
    }

    private func stacked(_ d: Deadline, _ days: Int) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    date(d, days, size: 37, width: Typo.contentWidth - 70)
                    Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: hasMini ? 110 : 40)).foregroundStyle(Palette.ink)
                }
                Spacer(minLength: 0)
                mini(d, width: 52)
            }
            detail(d, days)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 18)
    }

    @ViewBuilder private func detail(_ d: Deadline, _ days: Int) -> some View {
        Text(d.kind.listLabel + ", " + daysLeftText(days)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        // Unklar gelesen: Das steht auch in der Liste, nicht erst auf dem Papier.
        if d.certainty == .likely {
            Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
        }
    }
}

/// Erledigen und Ändern über langes Drücken und VoiceOver.
private struct DeadlineActions: ViewModifier {
    let doc: Doc
    let onEdit: () -> Void
    @Environment(DocStore.self) private var store

    func body(content: Content) -> some View {
        let title = doc.deadline?.kind.doneTitle ?? T("deadline.markDone")
        content
            .contextMenu {
                Button { store.finish(doc) } label: { Label(title, systemImage: "checkmark.circle") }
                Button(action: onEdit) { Label(T("doc.editDeadline"), systemImage: "calendar") }
            }
            .accessibilityAction(named: title) { store.finish(doc) }
            .accessibilityAction(named: T("doc.editDeadline"), onEdit)
    }
}

extension Deadline.Kind {
    /// Hauptknopf auf dem Papier: „Als gekündigt markieren“ bei Verträgen, sonst „Als erledigt markieren“.
    var doneTitle: String { self == .cancelBy ? T("deadline.setCancelled") : T("deadline.setDone") }
}

extension Deadline {
    /// „Gekündigt am 11.01.2027“ oder „Erledigt am …“.
    var doneText: String {
        let day = (doneAt ?? AppClock.now).numeric
        return kind == .cancelBy ? T("deadline.cancelledOn", day) : T("deadline.doneOn", day)
    }
}

extension DocStore {
    /// Frist abhaken: verschwindet aus Start und Fristen, die Erinnerung auch. Zurückholen geht auf dem Papier und unter „Erledigt“.
    func finish(_ doc: Doc) {
        Haptics.success()
        withAnimation(.easeOut(duration: 0.25)) { setDone(doc, true) }
    }
}

/// Das Fristen-Blatt für ein abgelegtes Papier: speichert und plant die Erinnerung.
private struct DeadlineEditing: ViewModifier {
    @Binding var doc: Doc?
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    func body(content: Content) -> some View {
        content.sheet(item: $doc) { doc in
            DeadlineEditor(deadline: doc.deadline, suggestedKind: doc.kind.usualDeadline) { new in
                // Der Stand von jetzt, nicht der beim Öffnen des Blatts.
                var current = store.docs.first { $0.id == doc.id } ?? doc
                current.setDeadline(new)
                store.update(current)
                if new?.remind == true { Task { await nav.askForReminders(store: store) } }
            }
        }
    }
}

extension View {
    func deadlineEditor(_ doc: Binding<Doc?>) -> some View { modifier(DeadlineEditing(doc: doc)) }
}
