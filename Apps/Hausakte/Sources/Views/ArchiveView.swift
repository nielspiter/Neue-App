import SwiftUI
import PhotoCore

/// „Akte“ (Start): die Suche, die nächste Frist mit großem Datum und der Fundstelle in der Klammer, dann alle Mappen, je
/// zwei nebeneinander mit dem Merkmal ihres neuesten Papiers und ihrer nächsten Frist. Bei sehr großer Schrift steht die Frist vor der Suche. Fehlt in
/// einer Mappe eine Frist, steht dort der Schritt dagegen.
struct ArchiveView: View {
    /// Der sichtbare Bereich der Seite; oben beginnt er unter der Statusleiste.
    nonisolated static let space = "archive.page"

    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Nur für Bildschirmfotos der CI: `-shotSearch <Wort>` und `-shotScreen mappe` (mit `-shotFolder <Mappe>`).
    @State private var query = UserDefaults.standard.string(forKey: "shotSearch") ?? ""
    @State private var path: [Folder] = UserDefaults.standard.string(forKey: "shotScreen") == "mappe"
        ? [UserDefaults.standard.string(forKey: "shotFolder").flatMap(Folder.init(rawValue:)) ?? .home] : []
    /// Neue Gestaltung zum Testen: ohne Klammerkasten, Fehlendes gleich unter der Frist, flachere Mappen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var confirmRebuild = false
    @State private var editing: Doc?
    @Environment(\.accessibilityVoiceOverEnabled) private var isSpoken
    /// Noch nicht gerollt: Dann liegt in der neuen Gestaltung keine Reihe Mappen halb unter der Leiste.
    @State private var isAtTop = true

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(title: T("tab.archive")) {
                        if !store.docs.isEmpty, !isLarge {
                            HStack(spacing: 8) {
                                if let status = reminderBell { ReminderSwitch(status: status, look: .bell) }
                                importMenu
                            }
                        }
                    }
                    if store.isUnreadable {
                        unreadable
                    } else if store.docs.isEmpty {
                        FirstPaper().padding(.top, 12)
                    } else {
                        let isSearching = !query.trimmingCharacters(in: .whitespaces).isEmpty
                        // Die Suche bleibt dieselbe Ansicht, auch wenn die Frist verschwindet: So bleibt die Tastatur offen.
                        if isLarge { VStack(alignment: .leading, spacing: 0) { if !isSearching { next } } }
                        searchField.padding(.top, isLarge ? 22 : isBold ? 8 : 14)
                        if !isLarge, !isSearching { next }
                        if isSearching {
                            SearchResults(query: query)
                        } else {
                            folders
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
                .background {
                    GeometryReader { geo in
                        let isResting: Bool = geo.frame(in: .named(Self.space)).minY > -4
                        Color.clear.onChange(of: isResting, initial: true) { _, resting in isAtTop = resting }
                    }
                }
            }
            .coordinateSpace(.named(Self.space))
            // Nur für Bildschirmfotos der CI: `-shotScreen mappen` zeigt das Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScreen") == "mappen" ? .bottom : nil)
            .background(Palette.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Folder.self) { FolderView(folder: $0) }
        }
        .deadlineEditor($editing)
    }

    private var searchField: some View {
        HStack(spacing: isLarge ? 12 : 9) {
            GlyphView(glyph: .search, size: isLarge ? 30 : 19, weight: 2).foregroundStyle(Palette.quiet)
            TextField("", text: $query, prompt: Text(isLarge ? T("search.short") : T("search.placeholder", count: store.docs.count))
                .foregroundStyle(Palette.quiet))
                .font(Typo.text(16))
                .foregroundStyle(Palette.ink)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .accessibilityLabel(T("search.short"))
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").font(.body).tapArea() }
                    .buttonStyle(.plain).foregroundStyle(Palette.sub)
                    .accessibilityLabel(T("common.clear"))
            }
        }
        .padding(.horizontal, isLarge ? 20 : 14)
        .frame(minHeight: isLarge ? 66 : 44)
        .background(Palette.surface, in: Capsule())
    }

    /// Vorhandenes übernehmen: Foto oder PDF, ohne neu zu scannen.
    private var importMenu: some View {
        Menu {
            Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
            Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
        } label: {
            ImportLabel()
        }
        .accessibilityLabel(T("import.title"))
        .accessibilityIdentifier("importButton")
    }

    /// Das Verzeichnis lässt sich nicht lesen: ehrlich sagen, nichts überschreiben, zwei Wege anbieten.
    private var unreadable: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("store.unreadable.title")).font(Typo.text(19, .semibold, .title3)).foregroundStyle(Palette.ink)
            Text(T("store.unreadable.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
            Button(T("store.retry")) { store.reload() }.buttonStyle(.slab).padding(.top, 8)
            Button { confirmRebuild = true } label: { QuietLabel(title: T("store.rebuild")) }.buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
        .holdsIncoming(when: confirmRebuild)
        .alert(T("store.rebuild"), isPresented: $confirmRebuild) {
            Button(T("store.rebuild")) {
                do {
                    try store.rebuild()
                    Task { await store.recognizePending() }
                } catch {
                    store.saveFailed = true
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("store.rebuildConfirm"))
        }
    }

    @ViewBuilder private var next: some View {
        let overdue = store.overdue(from: nav.today)
        if let doc = overdue.first, let d = doc.deadline {
            OverdueHead(doc: doc, deadline: d, today: nav.today, more: overdue.count - 1, isCalm: isBold, onEdit: { editing = doc })
                // Je Papier ein eigener Knopf: Der nächste übernimmt keinen angefangenen Tipp.
                .id(doc.id)
                .padding(.top, isBold && !isLarge ? 10 : 18)
        }
        if isBold, !overdue.isEmpty {
            // Nur eine Frist führt: Alles Übrige steht in höchstens einer Zeile darunter.
            rest(overdue: overdue.count - 1).padding(.top, 8)
        } else if let next = store.upcoming(from: nav.today).first {
            if isLarge {
                NextDeadline(doc: next, today: nav.today, isCalm: isBold) { editing = next }.padding(.top, overdue.isEmpty ? 12 : 26)
            } else {
                // Steht darüber Abgelaufenes groß, tritt die nächste Frist zurück.
                CompactDeadline(doc: next, today: nav.today, size: overdue.isEmpty ? 60 : 36, isCalm: isBold) { editing = next }
                    .padding(.top, isBold ? 12 : overdue.count > 1 ? 10 : 18)
            }
        } else {
            Text(overdue.isEmpty && store.doneDeadlines.isEmpty ? T("archive.noDeadlines") : T("deadlines.noneUpcoming"))
                .font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
        if isBold, overdue.isEmpty, !store.missingDeadlines.isEmpty {
            OpenPoint(missing: store.missingDeadlines) { enter(store.missingDeadlines) }.padding(.top, isLarge ? 14 : 8)
        }
        if let status = reminderRow { ReminderSwitch(status: status, look: .row).padding(.top, isLarge ? 0 : 8) }
    }

    /// Neue Gestaltung, unter einer abgelaufenen Frist: Ist nur noch eine andere da, steht sie mit Namen da, sonst alle gebündelt.
    @ViewBuilder private func rest(overdue: Int) -> some View {
        let upcoming = store.upcoming(from: nav.today), missing = store.missingDeadlines
        let count: Int = overdue + upcoming.count + missing.count
        if count == 0 {
            Text(T("deadlines.noneUpcoming")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
        } else if count == 1, let next = upcoming.first {
            NextLine(doc: next, today: nav.today) { editing = next }
        } else if overdue == 0, upcoming.isEmpty {
            OpenPoint(missing: missing) { enter(missing) }
        } else {
            OtherDeadlines(overdue: overdue, upcoming: upcoming, missing: missing, today: nav.today)
        }
    }

    /// Neue Gestaltung: Erinnerungen sind aus, und es gibt etwas zu erinnern.
    private var mutedReminders: ReminderStatus? {
        guard isBold, let status = nav.reminders, status != .on, !store.upcoming(from: nav.today).isEmpty else { return nil }
        return status
    }

    /// Der Platz der einen Zeile unter der großen Frist ist frei.
    private var hasFreeLine: Bool { store.overdue(from: nav.today).isEmpty && store.missingDeadlines.isEmpty }

    /// Ist die Zeile unter der Frist frei, steht „Erinnerungen einschalten“ dort; sonst ist es die Glocke oben (`reminderBell`). Bei sehr großer Schrift
    /// gibt es keine Glocke: Ohne Abgelaufenes sagt es schon `NextDeadline`, mit ihm steht die Zeile unter den übrigen Fristen.
    private var reminderRow: ReminderStatus? {
        let isHere: Bool = isLarge ? !store.overdue(from: nav.today).isEmpty : hasFreeLine
        return isHere ? mutedReminders : nil
    }

    private var reminderBell: ReminderStatus? { isLarge || hasFreeLine ? nil : mutedReminders }

    @ViewBuilder private var folders: some View {
        let isTight = isBold && (!hasFreeLine || reminderRow != nil)
        let space: CGFloat = isTight ? 10 : isBold ? 20 : 28
        FolderGrid(onEnter: enter, isCalm: isBold, showsWholeRows: isBold && isAtTop && !isSpoken).padding(.top, isLarge ? 10 : space)
        if isLarge { importMenu.padding(.top, 20) }
    }

    /// Eine fehlende Frist gleich eintragen; fehlen mehrere, zeigt „Fristen“ sie untereinander.
    private func enter(_ missing: [Doc]) {
        if missing.count == 1 { editing = missing.first } else { nav.tab = .deadlines }
    }
}

/// Leere Akte: am Beispiel, was Folenda findet, die beiden Wege zum ersten Papier und darunter alle Mappen. Ein Tipp auf eine Mappe
/// öffnet sie; dort steht an jedem Platz „Scannen“.
struct FirstPaper: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge { SampleStage(height: 220, isCentered: false) }
            Text(T("archive.empty.title")).font(Typo.fitting(T("archive.empty.title"), 24, .semibold, .title2, inset: 40))
                .tracking(-0.3)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, isLarge ? 0 : 26)
            Text(T("archive.empty.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet).lineSpacing(2)
                .padding(.top, 7)
            Button { nav.request = .scan } label: {
                HStack(spacing: 9) {
                    GlyphView(glyph: .scan, size: 20, weight: 2.1)
                    Text(T("archive.empty.scan"))
                }
            }
            .buttonStyle(.slab)
            .padding(.top, 20)
            Menu {
                Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
                Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
            } label: {
                QuietLabel(title: T("archive.empty.import"))
            }
            .padding(.top, 2)
            // Bei sehr großer Schrift zuerst beide Wege, dann das Beispiel als Zeile in der Klammer.
            if isLarge { SampleStage(height: 220, isCentered: false).padding(.top, 20) }
            SectionLabel(title: T("archive.folders")).padding(.top, 20)
            FolderGrid(onEnter: { _ in }).padding(.top, isLarge ? 0 : 12)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Die nächste Frist auf dem Start: Restzeit wie in „Fristen“, das Datum groß, gleich darunter die Originalzeile in der Klammer, die
/// es erklärt. Der Erinnerungstag steht in „Fristen“ und auf dem Papier; sind Erinnerungen aus, steht hier der Schritt dagegen.
struct CompactDeadline: View {
    let doc: Doc
    let today: Date
    /// Größe des Datums bei normaler Schrift.
    var size: CGFloat = 60
    /// Neue Gestaltung: nur Datum und Rechnung. Die Zeile im Papier steht nach dem Antippen in der Klammer (`DocumentView`).
    var isCalm = false
    let onEdit: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        if let d = doc.deadline {
            VStack(alignment: .leading, spacing: 0) {
                Button { nav.openDoc = doc } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        DeadlineHead(doc: doc, deadline: d, today: today, hasTimeLeft: true, isCompact: true, size: size, hasReckoning: d.quote == nil)
                        DeadlineOrigin(deadline: d, today: today, isCalm: isCalm).padding(.top, 6)
                        if !isCalm || d.quote == nil { proof(d).padding(.top, 8) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .modifier(DeadlineActions(doc: doc, onEdit: onEdit))
                if !isCalm, let status = nav.reminders, status != .on { ReminderLine(text: "").padding(.top, 6) }
            }
        }
    }

    @ViewBuilder private func proof(_ d: Deadline) -> some View {
        if let quote = d.quote {
            FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, page: d.page ?? 1, frame: .line, width: Typo.contentWidth)
                // Beim Rollen verblasst die Klammer, bevor sie die Uhrzeit erreicht: Sonst bliebe darunter ein violetter Rest stehen.
                .visualEffect { view, place in
                    let top = Double(place.frame(in: .named(ArchiveView.space)).minY)
                    let shown: Double = min(max(top / 28, 0), 1)
                    return view.opacity(shown)
                }
        } else {
            Text(T("certainty.manual").capitalizedFirst).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        }
    }
}

/// Die nächste Frist bei sehr großer Schrift: Titel und Art, das Datum groß, die Fundstelle im echten Papier und die Erinnerung.
struct NextDeadline: View {
    let doc: Doc
    let today: Date
    /// Wie in `CompactDeadline`.
    var isCalm = false
    let onEdit: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        if let d = doc.deadline {
            VStack(alignment: .leading, spacing: 0) {
                Button { nav.openDoc = doc } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        DeadlineHead(doc: doc, deadline: d, today: today, hasTimeLeft: true, hasReckoning: d.quote == nil)
                        DeadlineOrigin(deadline: d, today: today, isCalm: isCalm).padding(.top, 8)
                        if !isCalm || d.quote == nil { proof(d).padding(.top, 10) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .modifier(DeadlineActions(doc: doc, onEdit: onEdit))
                ReminderLine(text: reminderText(d, docID: doc.id, status: .on)).padding(.top, 9)
            }
        }
    }

    @ViewBuilder private func proof(_ d: Deadline) -> some View {
        if let quote = d.quote {
            FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, page: d.page ?? 1, width: Typo.contentWidth)
        } else {
            Text(T("certainty.manual").capitalizedFirst).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        }
    }
}

/// Erklärt über der Zeile aus dem Papier, wie das große Datum und das Datum darin zusammengehören (`Deadline.origin`).
struct DeadlineOrigin: View {
    let deadline: Deadline
    let today: Date
    /// Ohne die Zeile aus dem Papier darunter steht hier nur eine Rechnung, die stimmt, nie „Im Papier:“.
    var isCalm = false

    var body: some View {
        if let text = isCalm ? deadline.plainExplanation(from: today) : deadline.origin {
            Text(text).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Kopf der nächsten Frist, auf Start und in „Fristen“ gleich: „Hausrat kündbar bis“ und das Datum groß.
struct DeadlineHead: View {
    let doc: Doc
    let deadline: Deadline
    let today: Date
    /// In „Fristen“ steht die Restzeit rechts in der Titelzeile.
    var hasTimeLeft = false
    /// Auf dem Start bleibt die Titelzeile einzeilig: Passt die Restzeit nicht daneben, steht sie neben dem Datum, sonst darunter.
    var isCompact = false
    /// Größe des Datums bei normaler Schrift.
    var size: CGFloat = 68
    /// Auf dem Start steht die Rechnung nicht: Direkt unter dem Datum folgt die Zeile aus dem Papier und sagt dasselbe.
    var hasReckoning = true
    @Environment(DocStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let days = daysUntil(deadline.date, from: today)
        let color = isUrgent(days) ? Palette.warn : Palette.ink
        VStack(alignment: .leading, spacing: 0) {
            if isCompact, !isLarge, hasTimeLeft {
                ViewThatFits(in: .horizontal) {
                    VStack(alignment: .leading, spacing: 4) {
                        titleRow(days, hasTime: true)
                        dateRow(color)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        headline
                        dateRow(color, time: days)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        headline
                        dateRow(color)
                        timeLeft(days).padding(.top, 2)
                    }
                }
            } else {
                titleRow(days, hasTime: hasTimeLeft && !isLarge)
                dateRow(color).padding(.top, isLarge ? 8 : 4)
            }
            // Im Papier steht ein anderes Datum: Die Rechnung dazwischen erklärt beide.
            if hasReckoning, let sum = deadline.reckoning?.sum(from: today) {
                Text(sum).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isLarge ? 8 : 5)
            }
            if hasTimeLeft, isLarge { timeLeft(days).padding(.top, 8) }
            // Unklar gelesen: Das steht schon hier, nicht erst auf dem Papier.
            if deadline.certainty == .likely {
                Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Das große Datum mit Pfeil; `time`: Resttage rechts davor, auf seiner Grundlinie.
    private func dateRow(_ color: Color, time: Int? = nil) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let day = isLarge ? deadline.date.plainShortDay(from: today) : deadline.date.plainDay(from: today)
        return HStack(spacing: 8) {
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                BigText(text: day, size: size, limit: 94, width: Typo.contentWidth - (isLarge ? 32 : 24), color: color)
                if let time {
                    Spacer(minLength: 0)
                    timeLeft(time).fixedSize()
                }
            }
            Spacer(minLength: 0)
            Chevron()
        }
    }

    private func titleRow(_ days: Int, hasTime: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            headline
            if hasTime {
                Spacer(minLength: 0)
                timeLeft(days).fixedSize()
            }
        }
    }

    private var headline: some View {
        let name = doc.listTitle(among: store.docs)
        let title = Text(name).font(Typo.fitting(name, 19, .semibold, .title3, inset: 40)).foregroundColor(Palette.ink)
        let kind = Text(" " + deadline.kind.shortLabel).font(Typo.text(19, .regular, .title3)).foregroundColor(Palette.quiet)
        return (title + kind).fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
    }

    private func timeLeft(_ days: Int) -> some View {
        Text(timeLeftText(days)).font(Typo.text(16)).foregroundStyle(Palette.quiet)
    }
}

/// Nächste Frist unter einer Mappe. Die Art steht immer dabei: Ein Tag allein sagt nicht, was an ihm geschieht. Passt beides nicht in eine
/// Zeile („Résiliable jusqu’au 15 févr“), rückt der Tag als Ganzes in die zweite.
struct TileDeadline: View {
    let kind: String
    let day: String

    var body: some View {
        Text(kind.capitalizedFirst + " " + day.replacingOccurrences(of: " ", with: "\u{00A0}"))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Rote Zeile unter einer Mappe: welchem Papier die Frist fehlt („Kfz-Versicherung: Frist fehlt“); bei mehreren, wie vielen.
enum MissingLine {
    static func text(_ missing: [Doc]) -> String {
        guard missing.count == 1, let doc = missing.first else {
            return T("deadline.missingFor", T("me.papers", count: missing.count))
        }
        return T("deadline.missingFor", short(doc.shortTitle))
    }

    /// Neue Gestaltung: sagt, was zu tun ist, statt nur, was fehlt („Kfz-Versicherung: Frist ergänzen“).
    static func action(_ missing: [Doc]) -> String {
        guard missing.count == 1, let doc = missing.first else {
            return T("deadline.addFor", T("me.papers", count: missing.count))
        }
        return T("deadline.addFor", short(doc.shortTitle))
    }

    /// Ein sehr langer Name wird gekürzt, damit das Ende der Zeile immer zu lesen ist.
    static func short(_ name: String, limit: Int = 28) -> String {
        name.count <= limit ? name : name.prefix(limit - 1).trimmingCharacters(in: .whitespaces) + "…"
    }
}

/// Neue Gestaltung: was noch fehlt, als ruhige Zeile gleich unter der großen Frist. Fehlt eine Frist, öffnet der Tipp ihr Eingabefeld, bei
/// mehreren „Fristen“.
struct OpenPoint: View {
    let missing: [Doc]
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Text(MissingLine.action(missing)).font(Typo.text(16, .medium)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) { Hairline() }
        .accessibilityHint(missing.count == 1 ? T("deadline.add") : T("tab.deadlines"))
        .accessibilityIdentifier("openPoint")
    }
}

/// Neue Gestaltung: alles, was unter einer abgelaufenen Frist noch ansteht, in einer Zeile: „Noch 1 abgelaufen, 5 weitere“ und rechts der
/// nächste Tag. Der Tipp führt zu „Fristen“; vorgelesen wird auch, welchem Papier eine Frist fehlt.
struct OtherDeadlines: View {
    /// Weitere abgelaufene, ohne die große darüber.
    let overdue: Int
    let upcoming: [Doc]
    let missing: [Doc]
    let today: Date
    @Environment(AppNav.self) private var nav

    /// Abgelaufenes zuerst und für sich, damit es rot stehen kann.
    static func words(overdue: Int, others: Int) -> (late: String, rest: String) {
        guard overdue > 0 else { return ("", T("archive.otherDeadlines", count: others)) }
        guard others > 0 else { return (T("archive.stillOverdue", count: overdue), "") }
        return (T("archive.moreLate", count: overdue), ", " + T("archive.others", count: others))
    }

    private var words: (late: String, rest: String) { Self.words(overdue: overdue, others: upcoming.count + (showsMissing ? 0 : missing.count)) }
    private var nextDate: Date? { upcoming.first?.deadline?.date }
    private var isNextSoon: Bool { nextDate.map { isUrgent(daysUntil($0, from: today)) } ?? false }
    /// Papiere ohne Frist stehen sichtbar da, außer die nächste Frist drängt: Dann geht sie vor, und die Zahl links zählt sie mit.
    private var showsMissing: Bool { !missing.isEmpty && !isNextSoon }

    var body: some View {
        Button { nav.tab = .deadlines } label: {
            HStack(spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        sentence.fixedSize()
                        Spacer(minLength: 0)
                        next.fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        sentence
                        next
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                Chevron()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) { Hairline() }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(spoken)
        .accessibilityHint(T("tab.deadlines"))
        .accessibilityIdentifier("otherDeadlines")
    }

    private var sentence: Text {
        let late = Text(words.late).font(Typo.text(16, .medium)).foregroundColor(Palette.warn)
        let rest = Text(words.rest).font(Typo.text(16, .medium)).foregroundColor(Palette.ink)
        return late + rest
    }

    @ViewBuilder private var next: some View {
        if showsMissing {
            Text(T("archive.withoutDate", missing.count)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
        } else if let date = nextDate {
            Text(T("archive.nextOn", date.plainShortDay(from: today))).font(Typo.text(15, .regular, .subheadline))
                .foregroundStyle(isNextSoon ? Palette.warn : Palette.quiet)
        }
    }

    private var spoken: String {
        var parts: [String] = [words.late + words.rest]
        if let date = nextDate { parts.append(T("archive.nextOn", date.plainDay(from: today))) }
        if !missing.isEmpty { parts.append(MissingLine.action(missing)) }
        return parts.joined(separator: ", ")
    }
}

/// Neue Gestaltung: die nächste Frist, solange darüber eine abgelaufene steht und sonst nichts ansteht. Eine Zeile wie `OpenPoint`: „Hausrat kündbar bis 15. Februar“.
struct NextLine: View {
    let doc: Doc
    let today: Date
    let onEdit: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        if let d = doc.deadline {
            VStack(alignment: .leading, spacing: 0) {
                Button { nav.openDoc = doc } label: {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            sentence(d)
                            // Unklar gelesen: Das steht schon hier, nicht erst auf dem Papier.
                            if d.certainty == .likely {
                                Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                            }
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Chevron()
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(spoken(d))
                .accessibilityIdentifier("nextLine")
                .modifier(DeadlineActions(doc: doc, onEdit: onEdit))
            }
            .overlay(alignment: .top) { Hairline() }
        }
    }

    private func sentence(_ d: Deadline) -> Text {
        let isSoon = isUrgent(daysUntil(d.date, from: today))
        let name = Text(MissingLine.short(doc.listTitle(among: store.docs))).font(Typo.text(16, .medium)).foregroundColor(Palette.ink)
        let kind = Text(" " + d.kind.shortLabel + " ").font(Typo.text(16)).foregroundColor(Palette.quiet)
        let day = Text(d.date.plainDay(from: today)).font(Typo.text(16, .medium)).foregroundColor(isSoon ? Palette.warn : Palette.ink)
        return name + kind + day
    }

    private func spoken(_ d: Deadline) -> String {
        let name = doc.listTitle(among: store.docs) + " " + d.kind.shortLabel
        var parts = [name, d.date.plainDay(from: today), timeLeftText(daysUntil(d.date, from: today))]
        if d.certainty == .likely { parts.append(T("certainty.check")) }
        return parts.joined(separator: ", ")
    }
}

/// Alle Mappen in fester Reihenfolge, je zwei nebeneinander; bei sehr großer Schrift als Zeilen.
struct FolderGrid: View {
    /// Tipp auf die rote Zeile unter einer Mappe, mit ihren Papieren ohne Frist.
    let onEnter: ([Doc]) -> Void
    /// Neue Gestaltung: der obere Ausschnitt des obersten Papiers (`PaperTile`); was fehlt, steht schon oben (`OpenPoint`).
    var isCalm = false
    /// Eine Reihe, die nicht ganz über die Leiste passt, erscheint erst beim Rollen.
    var showsWholeRows = false
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    private static let gap: CGFloat = 16

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Folder.allCases) { folder in
                    row(folder).overlay(alignment: .top) { if folder != Folder.allCases.first { Hairline() } }
                }
            }
        } else {
            let width = ((Typo.contentWidth - Self.gap) / 2).rounded(.down)
            let all = Folder.allCases
            let rowGuard: CGFloat = isCalm ? 16 : 0
            VStack(alignment: .leading, spacing: isCalm ? 16 : 20) {
                ForEach(Array(stride(from: 0, to: all.count, by: 2)), id: \.self) { start in
                    HStack(alignment: .top, spacing: Self.gap) {
                        ForEach(Array(all[start..<min(start + 2, all.count)])) { tile($0, width: width) }
                    }
                    .padding(.bottom, rowGuard).wholeOnly(showsWholeRows).padding(.bottom, -rowGuard)
                }
            }
        }
    }

    /// Das Merkmal des neuesten Papiers, darunter Name und nächste Frist; ohne Frist die Zahl der Papiere.
    private func tile(_ folder: Folder, width: CGFloat) -> some View {
        let docs = store.docs(in: folder), missing = isCalm ? [] : docs.filter(\.missingDeadline)
        let guardLine: CGFloat = isCalm ? 16 : 0
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: folder) {
                VStack(alignment: .leading, spacing: 0) {
                    face(docs.first, width: width)
                    Text(folder.title).font(Typo.inColumn(folder.title, 17, .medium, columns: 2)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, guardLine).wholeOnly(isCalm).padding(.bottom, -guardLine)
                        .padding(.top, 8)
                    status(folder, count: docs.count, isNamed: !missing.isEmpty)
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .padding(.bottom, guardLine).wholeOnly(isCalm).padding(.bottom, -guardLine)
                }
                .frame(width: width, alignment: .leading)
                .contentShape(Rectangle())
                .modifier(FolderSpoken(folder: folder))
            }
            .buttonStyle(.plain)
            if !missing.isEmpty {
                enterButton(missing, folder, font: Typo.inColumn(MissingLine.text(missing), 13, .medium, columns: 2))
                    .multilineTextAlignment(.leading)
                    // Mit einer abgelaufenen Frist darüber lag die Leiste mitten auf dieser Zeile.
                    .hidesHalfLines()
            }
        }
        .frame(width: width, alignment: .leading)
    }

    /// `isNamed`: Darunter fehlt einem anderen Papier die Frist. Dann nennt auch diese Zeile ihr Papier („TÜV Familienauto fällig 30. Apr“).
    @ViewBuilder private func status(_ folder: Folder, count: Int, isNamed: Bool) -> some View {
        if let doc = store.upcoming(from: nav.today).first(where: { $0.folder == folder }), let next = doc.deadline {
            TileDeadline(kind: (isNamed ? MissingLine.short(doc.shortTitle) + " " : "") + next.kind.shortLabel,
                         day: isCalm ? next.date.plainDay(from: nav.today) : next.date.plainShortDay(from: nav.today))
        } else {
            Text(count == 0 ? T("folder.empty") : T("me.papers", count: count)).fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private func face(_ doc: Doc?, width: CGFloat) -> some View {
        if isCalm {
            PaperTile(url: doc.map { store.pdfURL(for: $0) }, width: width)
        } else if let doc {
            PaperPreview(url: store.pdfURL(for: doc), width: width, radius: 10)
        } else {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Palette.empty, style: StrokeStyle(lineWidth: 1.25, dash: [3.5, 3]))
                .frame(width: width, height: width * PaperHead.ratio)
                .accessibilityHidden(true)
        }
    }

    private func row(_ folder: Folder) -> some View {
        let missing = isCalm ? [] : store.docs(in: folder).filter(\.missingDeadline)
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: folder) {
                HStack(spacing: 10) {
                    Text(folder.title).font(Typo.fitting(folder.title, 17, .medium, inset: 80)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .frame(minHeight: 66)
                .contentShape(Rectangle())
                .modifier(FolderSpoken(folder: folder))
            }
            .buttonStyle(.plain)
            if !missing.isEmpty {
                enterButton(missing, folder, font: Typo.text(15, .medium, .subheadline)).padding(.bottom, 16)
            }
        }
    }

    private func enterButton(_ missing: [Doc], _ folder: Folder, font: Font) -> some View {
        Button { onEnter(missing) } label: {
            Text(MissingLine.text(missing)).font(font).foregroundStyle(Palette.warn)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6).padding(.bottom, 22)
                .contentShape(Rectangle())
                // Größere Tippfläche, ohne die Reihe zu dehnen.
                .padding(.top, -5).padding(.bottom, -22)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(MissingLine.text(missing) + ", " + folder.title)
        .accessibilityHint(T("deadline.add"))
    }
}

/// VoiceOver nennt zur Mappe auch, was darin liegt und was fehlt.
struct FolderSpoken: ViewModifier {
    let folder: Folder
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    /// Die nächste Frist, wie sie unter der Mappe steht.
    private var next: String? {
        guard let d = store.upcoming(from: nav.today).first(where: { $0.folder == folder })?.deadline else { return nil }
        return d.kind.shortLabel + " " + d.date.plainDay(from: nav.today)
    }

    private func spoken(_ state: DocStore.FolderState) -> String {
        guard state.count > 0 else { return state.text }
        let parts = [T("me.papers", count: state.count), state.text, next]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }

    func body(content: Content) -> some View {
        let state = store.state(of: folder)
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(folder.title)
            .accessibilityValue(spoken(state))
    }
}

/// Treffer der Suche im erkannten Text (SOLL.md P4).
struct SearchResults: View {
    let query: String
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let hits = store.search(query)
        // Nur was zu sehen ist, lädt seine Seite.
        LazyVStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: T("search.results", count: hits.count)).padding(.top, 24).padding(.bottom, 6)
            if hits.isEmpty {
                Text(T("search.none")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            ForEach(hits) { doc in
                Button { nav.openDoc = doc } label: { row(doc) }.buttonStyle(.plain)
            }
        }
    }

    /// Kleine Seite, Titel, Mappe mit Person und die gefundene Zeile. Violett ist nur das gesuchte Wort; steht es allein im Titel, dort.
    private func row(_ doc: Doc) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let place = [doc.folder.title, store.person(doc.personID)?.name].compactMap { $0 }.joined(separator: ", ")
        let line = store.hit(in: doc, for: query)?.line
        let titleFont = Typo.fitting(doc.title, 17, .medium, inset: isLarge ? 40 : 94)
        return HStack(spacing: 14) {
            if !isLarge { PageMini(url: store.pdfURL(for: doc), width: 40) }
            VStack(alignment: .leading, spacing: 1) {
                if line == nil {
                    marked(doc.title, titleFont, titleFont, Palette.ink)
                } else {
                    Text(doc.title).font(titleFont).foregroundStyle(Palette.ink)
                }
                Text(place).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                if let line {
                    marked(isLarge ? line : SearchMark.excerpt(line, query: query), Typo.text(15, .regular, .subheadline),
                           Typo.text(15, .semibold, .subheadline), Palette.ink)
                        .lineLimit(isLarge ? 3 : 1)
                        .accessibilityLabel(T("found.spoken", line))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, isLarge ? 16 : 9)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func marked(_ text: String, _ font: Font, _ hitFont: Font, _ color: Color) -> Text {
        SearchMark.pieces(text, query: query).reduce(Text("")) { out, piece in
            out + Text(piece.text).font(piece.isHit ? hitFont : font).foregroundColor(piece.isHit ? Palette.mark : color)
        }
    }
}
