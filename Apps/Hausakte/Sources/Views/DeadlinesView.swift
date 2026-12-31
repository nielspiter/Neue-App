import SwiftUI
import PhotoCore

/// „Fristen“: die Zeitübersicht. Oben Abgelaufenes, die nächste Frist groß mit ihrer Originalzeile in der Klammer und die Papiere, denen
/// eine Frist fehlt, dann alle übrigen Fristen nach Jahren, je Zeile Papier, Datum und der Ausschnitt, in dem es steht; Erledigtes
/// zugeklappt am Ende (SOLL.md P6).
struct DeadlinesView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editing: Doc?
    @State private var showDone = false
    @State private var showAllMissing = false
    /// So viele Papiere ohne Frist stehen gleich da; der Rest auf Tippen, damit die Zeitliste sichtbar bleibt.
    private static let missingShown = 2

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let upcoming = store.upcoming(from: nav.today)
        let overdue = store.overdue(from: nav.today)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: T("tab.deadlines"))
                if !overdue.isEmpty { overdueList(overdue) }
                if let next = upcoming.first {
                    nextHead(next).padding(.top, overdue.isEmpty ? 12 : 20)
                    reminders(upcoming)
                } else {
                    Text(overdue.isEmpty && store.doneDeadlines.isEmpty ? T("deadlines.empty") : T("deadlines.noneUpcoming"))
                        .font(Typo.text(16)).foregroundStyle(Palette.quiet)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                }
                missingList
                let years = DeadlineYear.groups(Array(upcoming.dropFirst()))
                let isCrowded = !store.missingDeadlines.isEmpty
                ForEach(years) { group in
                    // Über der Jahreszahl immer 28 Luft; Zeilen bringen davon schon einen Teil mit.
                    head(String(group.year)).padding(.top, group.id == years.first?.id && !isCrowded ? 28 : 19)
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

    @ViewBuilder private func nextHead(_ doc: Doc) -> some View {
        if let d = doc.deadline {
            VStack(alignment: .leading, spacing: 0) {
                Button { nav.openDoc = doc } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        DeadlineHead(doc: doc, deadline: d, today: nav.today, hasTimeLeft: true, hasReckoning: d.quote == nil)
                        proof(doc, d).padding(.top, 12)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .modifier(DeadlineActions(doc: doc) { editing = doc })
                // Sichtbar wie bei Abgelaufenem; wer nur tippt, fände es unter langem Drücken nicht.
                DeadlineStep(doc: doc, deadline: d).padding(.top, 12)
            }
            // Je Papier ein eigener Knopf: Der nächste übernimmt keinen angefangenen Tipp.
            .id(doc.id)
        }
    }

    /// Die Zeile aus dem Papier; das Papier selbst liegt auf dem Start und einen Tipp weiter.
    @ViewBuilder private func proof(_ doc: Doc, _ d: Deadline) -> some View {
        if let quote = d.quote {
            FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, page: d.page ?? 1, frame: .line, width: Typo.contentWidth)
        } else {
            Text(T("certainty.manual").capitalizedFirst).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        }
    }

    /// Nur wenn nicht zu jeder Frist eine Erinnerung kommt. Sind sie aus, steht der Schritt dagegen schon bei der nächsten Frist (`DeadlineStep`).
    @ViewBuilder private func reminders(_ docs: [Doc]) -> some View {
        let active = ReminderPlanner.activeCount(docs: docs, status: .on, ledger: ReminderPlanner.ledger())
        if nav.reminders == .on, let text = Self.remindSentence(active: active, dated: docs.count) {
            ReminderLine(text: text).padding(.top, 14)
        }
    }

    /// Gezählt wird nur, was wirklich geplant ist. Kommt zu jeder Frist eine Erinnerung, braucht es keinen Satz.
    static func remindSentence(active: Int, dated: Int) -> String? {
        active < dated ? T("deadlines.someRemind", active, dated) : nil
    }

    private func head(_ title: String) -> some View {
        Text(title).font(Typo.section).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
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
            let title = doc.deadline?.kind.doneButton ?? T("deadline.markDone")
            // „Als gekündigt markieren“ ist zu lang für einen Platz neben dem Namen.
            let isLong = doc.deadline?.kind == .cancelBy
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                : isLong ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 0)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button { nav.openDoc = doc } label: { DeadlineRow(doc: doc, today: nav.today, isOverdue: true) }.buttonStyle(.plain)
                Button(title) { store.finish(doc) }.buttonStyle(.pill).padding(.bottom, isLarge ? 16 : isLong ? 12 : 0)
                    .fixedSize(horizontal: !isLarge, vertical: false)
            }
            .modifier(DeadlineActions(doc: doc) { editing = doc })
            .overlay(alignment: .top) { if i > 0 { Hairline() } }
        }
    }

    /// Nicht erkannt: eintragen oder „Hat keine Frist“.
    @ViewBuilder private var missingList: some View {
        let missing = store.missingDeadlines
        let shown = showAllMissing ? missing : Array(missing.prefix(Self.missingShown))
        if !missing.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(shown.enumerated()), id: \.element.id) { i, doc in
                    MissingDeadlineRow(doc: doc) { editing = doc }
                        .overlay(alignment: .top) { if i > 0 { Hairline() } }
                }
                if shown.count < missing.count {
                    Button { withAnimation(.easeOut(duration: 0.2)) { showAllMissing = true } } label: {
                        Text(T("archive.all", missing.count)).font(Typo.text(16, .medium)).foregroundStyle(Palette.quiet)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("archive.all", missing.count) + ", " + T("deadline.missing"))
                }
            }
            .padding(.top, 19)
        }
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

/// Unter der nächsten Frist in einer Zeile: links, wann erinnert wird (sind Erinnerungen aus, der Schritt dagegen), rechts der Knopf zum
/// Abhaken, benannt wie auf dem Papier. Wo beides nicht nebeneinander passt, steht der Knopf darunter.
struct DeadlineStep: View {
    let doc: Doc
    let deadline: Deadline
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let title = deadline.kind.doneButton
        let sentence = reminderText(deadline, docID: doc.id, status: .on)
        let left = nav.reminders.map { $0 == .on ? sentence : ReminderSwitch.title($0) } ?? sentence
        let isRow = !isLarge && Typo.fits(left, beside: title, width: Typo.contentWidth)
        let layout = isRow ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(alignment: .leading, spacing: isLarge ? 12 : 4))
        layout {
            reminder(sentence).frame(maxWidth: .infinity, alignment: .leading)
            Button(title) { store.finish(doc) }
                .buttonStyle(.pill)
                .fixedSize(horizontal: !isLarge, vertical: false)
                .accessibilityLabel(title + ": " + doc.title)
                .accessibilityIdentifier("nextDone")
                .frame(maxWidth: isRow || isLarge ? nil : .infinity, alignment: .trailing)
        }
    }

    @ViewBuilder private func reminder(_ sentence: String) -> some View {
        if let status = nav.reminders, status != .on {
            ReminderSwitch(status: status)
        } else {
            Text(sentence).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(nav.reminders == nil ? 0 : 1)
        }
    }
}

/// Ein Papier, auf dem keine Frist erkannt wurde: eintragen oder (langes Drücken) „Hat keine Frist“.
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
                    Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: isLarge ? 40 : 235)).foregroundStyle(Palette.ink)
                    Text(T("deadline.missing")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            Button(T("deadline.add"), action: onEnter)
                .buttonStyle(.textLink)
                .fixedSize(horizontal: !isLarge, vertical: false)
                .accessibilityLabel(T("deadline.add") + ": " + doc.title)
        }
        .padding(.vertical, isLarge ? 14 : 9)
        .frame(minHeight: 62)
        .contextMenu {
            Button(action: onEnter) { Label(T("deadline.add"), systemImage: "calendar") }
            Button(action: setNone) { Label(T("deadline.none"), systemImage: "minus.circle") }
        }
        .accessibilityAction(named: T("deadline.none"), setNone)
    }

    private func setNone() {
        var d = doc
        d.setDeadline(nil)
        withAnimation(.easeOut(duration: 0.25)) { _ = store.update(d) }
    }
}

/// Fristen eines Jahres in der Liste.
struct DeadlineYear: Identifiable {
    let year: Int
    var docs: [Doc]
    var id: Int { year }

    /// `docs` ist nach Datum sortiert.
    static func groups(_ docs: [Doc], calendar: Calendar = DateScan.calendar) -> [DeadlineYear] {
        var out: [DeadlineYear] = []
        for doc in docs {
            guard let date = doc.deadline?.date else { continue }
            let year = calendar.component(.year, from: date)
            if out.last?.year == year { out[out.count - 1].docs.append(doc) } else { out.append(DeadlineYear(year: year, docs: [doc])) }
        }
        return out
    }
}

/// Eine Frist als Zeile: Papier und Art, darunter das Datum; rechts die Stelle im Papier in der Klammer und der Pfeil dorthin. Abgelaufenes nennt
/// statt der Vorschau, seit wann.
struct DeadlineRow: View {
    let doc: Doc
    let today: Date
    var isOverdue = false
    @Environment(DocStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let d = doc.deadline {
            let isLarge = typeSize.isAccessibilitySize
            HStack(spacing: 12) {
                texts(d, isLarge)
                if !isLarge, !isOverdue { PaperPreview(url: store.pdfURL(for: doc), width: 104, radius: 6, quote: d.quote, page: d.page ?? 1) }
                if isLarge || !isOverdue { Chevron() }
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, isLarge ? 18 : 11)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
    }

    private func texts(_ d: Deadline, _ isLarge: Bool) -> some View {
        let days = daysUntil(d.date, from: today)
        // Was rechts neben dem Text steht, samt Rändern der Seite.
        let taken: CGFloat = isLarge ? 80 : isOverdue ? 170 : 182
        let day = isOverdue ? d.date.shortDate : d.date.shortDay
        return VStack(alignment: .leading, spacing: isLarge ? 8 : 4) {
            headline(d, inset: taken)
            BigText(text: day, size: 25, limit: 48, width: Typo.contentWidth + 40 - taken, color: isUrgent(days) ? Palette.warn : Palette.ink)
                .accessibilityLabel(d.date.numeric)
            // Nennt das Papier ein anderes Datum, steht die Rechnung dabei.
            if let sum = d.reckoning?.sum(from: today) {
                Text(sum).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            if isOverdue {
                Text(daysLeftText(days)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            // Unklar gelesen: Das steht auch in der Liste, nicht erst auf dem Papier.
            if d.certainty == .likely {
                Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func headline(_ d: Deadline, inset: CGFloat) -> Text {
        let name = doc.listTitle(among: store.docs)
        let title = Text(name).font(Typo.fitting(name, 17, .medium, inset: inset)).foregroundColor(Palette.ink)
        return title + Text(" " + d.kind.shortLabel).font(Typo.text(16)).foregroundColor(Palette.sub)
    }
}

/// Erledigen und Ändern über langes Drücken und VoiceOver.
struct DeadlineActions: ViewModifier {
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
    /// Kleiner Knopf in „Fristen“: bei Verträgen mit demselben Wort wie auf dem Papier, sonst kurz „Erledigt“.
    var doneButton: String { self == .cancelBy ? T("deadline.setCancelled") : T("deadline.markDone") }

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
    /// Danach rückt sofort die nächste Frist an dieselbe Stelle: Der zweite Tipp eines Doppeltipps (`pause` Sekunden) zählt nicht.
    func finish(_ doc: Doc, at time: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        if let lastFinish, time - lastFinish < Self.pause { return }
        lastFinish = time
        Haptics.success()
        withAnimation(.easeOut(duration: 0.25)) { setDone(doc, true) }
    }

    static let pause: TimeInterval = 0.8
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
                guard store.update(current) else {
                    // Das Blatt sagt es selbst; darunter käme der Hinweis nicht durch.
                    store.saveFailed = false
                    return false
                }
                if new?.remind == true { Task { await nav.askForReminders(store: store) } }
                return true
            }
            .holdsIncoming()
        }
    }
}

extension View {
    func deadlineEditor(_ doc: Binding<Doc?>) -> some View { modifier(DeadlineEditing(doc: doc)) }
}
