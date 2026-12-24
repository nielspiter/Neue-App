import SwiftUI
import PhotoCore

/// „Fristen“ im Stil „Klammer“: oben die eine Hauptkarte mit der nächsten Frist (Tage, Datum groß, Ausschnitt aus dem
/// Papier mit der Fundstelle in der Klammer, Knöpfe; ein Tipp auf den Ausschnitt öffnet das Papier), darunter ein Filter nach Fristart und alle weiteren Fristen mit Datum, Art, Erinnerung und
/// Textstelle; nicht Erkanntes ehrlich darunter (SOLL.md P6, Freigabetest „Fristen nie geraten“).
struct DeadlinesView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    /// `nil` = noch nicht bekannt: Dann steht weder ein Hinweis noch eine Zahl da.
    @State private var status: ReminderStatus?
    @State private var kindFilter: Deadline.Kind?
    @State private var editing: Doc?
    @State private var showDone = false
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Nebeneinander, bei sehr großer Schrift untereinander.
    private var pair: AnyLayout {
        typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
    }

    var body: some View {
        let upcoming = store.upcoming(from: nav.today)
        let overdue = store.overdue(from: nav.today)
        // „Aktiv“ ist eine Erinnerung erst, wenn der Schalter an ist und das iPhone Mitteilungen erlaubt.
        let active = ReminderPlanner.activeCount(docs: upcoming, status: status ?? .off, ledger: ReminderPlanner.ledger())
        let rest = Array(upcoming.dropFirst())
        let kinds = Deadline.Kind.allCases.filter { k in rest.contains { $0.deadline?.kind == k } }
        let filter: Deadline.Kind? = (kinds.count > 1 && kinds.contains(where: { $0 == kindFilter })) ? kindFilter : nil
        let shown = rest.filter { filter == nil || $0.deadline?.kind == filter }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(meta: T("deadlines.meta", upcoming.count, active), title: T("tab.deadlines"))
                if let status, status != .on, !upcoming.isEmpty {
                    remindersOff(status).padding(.horizontal, 20).padding(.top, 12)
                }

                if !overdue.isEmpty { overdueList(overdue) }

                if let next = upcoming.first {
                    hero(next).padding(.horizontal, 20).padding(.top, 16)
                } else {
                    Text(overdue.isEmpty && store.doneDeadlines.isEmpty ? T("deadlines.empty") : T("deadlines.noneUpcoming"))
                        .font(Typo.text(15)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16).surfaceBox()
                        .padding(.horizontal, 20).padding(.top, 16)
                }

                if kinds.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            filterChip(T("deadlines.all"), on: filter == nil) { kindFilter = nil }
                            ForEach(kinds, id: \.self) { k in
                                filterChip(capitalized(k.label), on: filter == k) { kindFilter = k }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 12)
                }

                if !shown.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(shown.enumerated()), id: \.element.id) { i, doc in
                            if i > 0, let gap = gapMonths(shown[i - 1], doc), gap >= 3 {
                                Text("· · · " + T("deadlines.gap", gap) + " · · ·")
                                    .font(Typo.text(12.5, .regular, .caption)).foregroundStyle(Palette.sub)
                                    .padding(.vertical, 6)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 78)
                            }
                            Button { nav.openDoc = doc } label: { entry(doc, last: i == shown.count - 1) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button { markDone(doc) } label: {
                                        Label(T("deadline.markDone"), systemImage: "checkmark.circle")
                                    }
                                    Button { editing = doc } label: {
                                        Label(T("doc.editDeadline"), systemImage: "calendar")
                                    }
                                }
                                .accessibilityAction(named: T("deadline.markDone")) { markDone(doc) }
                        }
                    }
                    .surfaceBox()
                    .padding(.horizontal, 20).padding(.top, kinds.count > 1 ? 4 : 12)
                }

                missingList
                doneList
            }
            .padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .task(id: scenePhase) { status = await ReminderStatus.current() }
        .sheet(item: $editing) { doc in
            DeadlineEditor(deadline: doc.deadline, suggestedKind: doc.kind.usualDeadline) { new in
                var d = doc
                d.setDeadline(new)
                store.update(d)
                if new?.remind == true { Task { await ReminderPlanner.askAndPlan(store: store); status = await ReminderStatus.current() } }
            }
        }
    }

    /// Nicht erkannt: eintragen oder „Hat keine Frist“.
    @ViewBuilder private var missingList: some View {
        let missing = store.missingDeadlines
        if !missing.isEmpty {
            SectionLabel(title: T("deadlines.notFound")).padding(.top, 24)
            VStack(spacing: 0) {
                ForEach(Array(missing.enumerated()), id: \.element.id) { i, doc in
                    Button { nav.openDoc = doc } label: {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(doc.title).font(Typo.fitting(doc.title, 16, inset: 96)).foregroundStyle(Palette.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(T("deadline.enter")).font(Typo.text(14, .semibold, .subheadline))
                                    .foregroundStyle(Palette.warn)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                                .foregroundStyle(Palette.sub)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        .contentShape(Rectangle())
                        .overlay(alignment: .top) {
                            if i > 0 { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(T("deadlines.enter", doc.title))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button { editing = doc } label: { Label(T("deadline.add"), systemImage: "calendar") }
                        Button { noDeadline(doc) } label: { Label(T("deadline.none"), systemImage: "minus.circle") }
                    }
                    .accessibilityAction(named: T("deadline.none")) { noDeadline(doc) }
                }
            }
            .surfaceBox()
            .padding(.horizontal, 20).padding(.top, 10)
        }
    }

    /// Abgehakt, zugeklappt.
    @ViewBuilder private var doneList: some View {
        let done = store.doneDeadlines
        if !done.isEmpty {
            Button { withAnimation(.easeOut(duration: 0.2)) { showDone.toggle() } } label: {
                HStack {
                    Text(T("deadlines.done", done.count)).font(Typo.text(15, .semibold)).foregroundStyle(Palette.sub)
                    Spacer()
                    Image(systemName: showDone ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
                }
                .padding(.horizontal, 20).padding(.top, 24)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showDone {
                VStack(spacing: 0) {
                    ForEach(Array(done.enumerated()), id: \.element.id) { i, doc in
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.ok)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(doc.title).font(Typo.fitting(doc.title, 16, inset: 200)).foregroundStyle(Palette.ink)
                                    .strikethrough(true, color: Palette.sub)
                                Text(capitalized(doc.deadline?.kind.label ?? "") + " · " + (doc.deadline?.date.numeric ?? ""))
                                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                            }
                            Spacer()
                            Button { store.setDone(doc, false) } label: {
                                Text(T("deadline.undoDone")).font(Typo.text(14, .semibold)).foregroundStyle(Palette.quiet)
                                    .lineLimit(1).minimumScaleFactor(0.7)
                                    .tapArea()
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        .overlay(alignment: .top) {
                            if i > 0 { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
                        }
                    }
                }
                .surfaceBox()
                .padding(.horizontal, 20).padding(.top, 10)
            }
        }
    }

    /// Vorbei und nicht abgehakt: bleibt oben stehen, bis jemand „Erledigt“ tippt oder das neue Datum einträgt.
    @ViewBuilder private func overdueList(_ docs: [Doc]) -> some View {
        SectionLabel(title: T("deadlines.overdue")).padding(.top, 20)
        VStack(spacing: 0) {
            ForEach(Array(docs.enumerated()), id: \.element.id) { i, doc in
                pair {
                    Button { nav.openDoc = doc } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(doc.title).font(Typo.fitting(doc.title, 16, inset: typeSize.isAccessibilitySize ? 72 : 200))
                                .foregroundStyle(Palette.ink)
                            if let d = doc.deadline {
                                Text(capitalized(d.kind.label) + " · " + d.date.numeric)
                                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                                Text(daysLeftText(daysUntil(d.date, from: nav.today)).capitalizedFirst)
                                    .font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.warn)
                            }
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    Button { markDone(doc) } label: {
                        Text(T("deadline.markDone")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.quiet)
                            .lineLimit(1).fixedSize()
                            .tapArea()
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
                .overlay(alignment: .top) {
                    if i > 0 { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
                }
            }
        }
        .surfaceBox()
        .padding(.horizontal, 20).padding(.top, 10)
    }

    private func noDeadline(_ doc: Doc) {
        var d = doc
        d.setDeadline(nil)
        withAnimation(.easeOut(duration: 0.25)) { store.update(d) }
    }

    /// Deutlich, dass keine Erinnerung kommt, und der eine Schritt dagegen.
    private func remindersOff(_ status: ReminderStatus) -> some View {
        pair {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("deadlines.off")).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                if status == .denied {
                    Text(T("deadlines.notifDenied")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                Task {
                    switch status {
                    case .denied:
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    case .off:
                        UserDefaults.standard.set(true, forKey: Prefs.remindersKey)
                        await ReminderPlanner.askAndPlan(store: store)
                    default:
                        await ReminderPlanner.askAndPlan(store: store)
                    }
                    self.status = await ReminderStatus.current()
                }
            } label: {
                Text(status == .denied ? T("camera.settings") : status == .off ? T("deadlines.turnOn") : T("deadlines.allow"))
                    .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.onInk)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 16).frame(minHeight: 40)
                    .background(Palette.ink, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: false)
        }
        .padding(.leading, 18).padding(.trailing, 10).padding(.vertical, 8)
        .surfaceBox(16)
    }

    /// Hauptkarte: „noch 3 Tage“ (dringend in Fristrot), Art rechts, Datum groß, Titel · Person, Textstelle, Knöpfe.
    private func hero(_ doc: Doc) -> some View {
        let d = doc.deadline
        let days = d.map { daysUntil($0.date, from: nav.today) } ?? 0
        let urgent = isSoon(doc)
        let person = store.person(doc.personID)?.name
        return VStack(alignment: .leading, spacing: 8) {
            pair {
                TagChip(text: daysLeftText(days), color: urgent ? Palette.warn : Palette.quiet)
                if !typeSize.isAccessibilitySize { Spacer() }
                Text(capitalized(d?.kind.label ?? "")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            Text(d?.date.dayMonthShort ?? "")
                .font(Typo.hero(56))
                .foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.4)
            Text(person.map { doc.title + " · " + $0 } ?? doc.title)
                .font(Typo.fitting(doc.title, 16, inset: 76)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let d {
                if let status {
                    Text(reminderText(d, docID: doc.id, status: status, "deadlines.reminds").capitalizedFirst)
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                Button { nav.openDoc = doc } label: {
                    DeadlineProof(deadline: d, pdfURL: store.pdfURL(for: doc)).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("doc.original"))
                .padding(.top, 4)
                if d.certainty == .likely { checkHint }
            }
            pair {
                Button(T("doc.editDeadline")) { editing = doc }
                Button(T("deadline.markDone")) { markDone(doc) }
            }
            .buttonStyle(.slabOutline)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.top, 4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
    }

    /// Unklar gelesen: Das steht auch in der Liste, nicht erst auf dem Papier.
    private var checkHint: some View {
        Text(T("certainty.check").capitalizedFirst).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.warn)
    }

    private func markDone(_ doc: Doc) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.easeOut(duration: 0.25)) { store.setDone(doc, true) }
    }

    private func filterChip(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(13.5, .medium, .subheadline)).lineLimit(1)
                .foregroundStyle(on ? Palette.onInk : Palette.ink)
                .padding(.horizontal, 11).padding(.vertical, 6)
                .background(on ? Palette.ink : Palette.card, in: Capsule())
                .overlay { if !on { Capsule().stroke(Palette.hair, lineWidth: 1) } }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func isSoon(_ doc: Doc) -> Bool {
        guard let d = doc.deadline?.date else { return false }
        return daysUntil(d, from: nav.today) <= 30
    }

    private func gapMonths(_ a: Doc, _ b: Doc) -> Int? {
        guard let x = a.deadline?.date, let y = b.deadline?.date else { return nil }
        return Calendar.current.dateComponents([.month], from: x, to: y).month
    }

    private func capitalized(_ s: String) -> String {
        s.prefix(1).uppercased() + String(s.dropFirst())
    }

    /// Eine Frist: links Tag groß und leicht mit Monat (und Jahr, wenn nicht dieses), rechts Titel, Art, Erinnerung
    /// als eigene Zeile und die Textstelle in der Klammer.
    private func entry(_ doc: Doc, last: Bool) -> some View {
        let d = doc.deadline
        let otherYear = d.map { !Calendar.current.isDate($0.date, equalTo: nav.today, toGranularity: .year) } ?? false
        return HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .center, spacing: 0) {
                Text(d?.date.dayNumber ?? "").font(Typo.hero(30)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                Text(d?.date.monthShort ?? "").font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .lineLimit(1).minimumScaleFactor(0.6)
                if otherYear {
                    Text(d?.date.yearString ?? "").font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
            }
            .frame(width: typeSize.isAccessibilitySize ? 72 : 48)
            VStack(alignment: .leading, spacing: 3) {
                Text(doc.title).font(Typo.fitting(doc.title, 17, inset: typeSize.isAccessibilitySize ? 158 : 134)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let d {
                    Text(capitalized(d.kind.label) + " · " + doc.folder.title)
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    if let status {
                        Text(reminderText(d, docID: doc.id, status: status, "deadlines.reminds").capitalizedFirst)
                            .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    }
                    if let q = d.quote {
                        QuoteBracket(text: q).lineLimit(3).padding(.top, 4)
                        if d.certainty == .likely { checkHint }
                    } else {
                        Text(T("certainty.manual")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if !last { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
        }
        .accessibilityElement(children: .combine)
    }
}
