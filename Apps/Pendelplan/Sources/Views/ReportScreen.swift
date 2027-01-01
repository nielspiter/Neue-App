import SwiftUI
import PhotoCore

/// Bericht: Zeitraum wählen, die Seite sehen, teilen. Er geht an Dritte, darum stehen darin nur Namen, nie „mir“ oder „dir“.
/// Bereiche, Text zur Prüfsumme und die Ausgabe als Text liegen hinter „Was steht drin“.
struct ReportSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    /// nil = der vorige Monat (oder der laufende, wenn es davor noch keinen Plan gab).
    @State private var picked: DayRange?
    @State private var sections: Set<CareReport.Section> = Set(CareReport.Section.allCases)
    /// Notizen gehen nur nach bewusster Auswahl hinaus, jedes Mal neu.
    @State private var handoverNotes = false
    @State private var swapNotes = false
    @State private var shareItems: ShareItems?
    @State private var isCustom = false
    @State private var showPlus = false
    @State private var showPreview = false
    @State private var showSections = false
    @State private var asksName = false
    @State private var nameText = ""
    @State private var problem: String?

    private var today: CivilDay { store.today }
    private var range: DayRange { picked ?? defaultRange }

    private var defaultRange: DayRange {
        let previous = today.firstOfMonth.previousMonth
        let hasPlan = store.calculator.map { $0.coveredShare(in: .month(previous.year, previous.month)).total > 0 } ?? false
        return hasPlan ? .month(previous.year, previous.month) : .month(today.year, today.month)
    }

    private var handovers: [Changeover] {
        store.calculator.flatMap { calc in calc.covered(range).map { calc.changeovers(in: $0) } } ?? []
    }

    var body: some View {
        // Erstellt am: bis auf den Tag genau, damit die Prüfsumme während des Ansehens gleich bleibt.
        let report = CareReport(range: range, sections: sections, data: store.data, calculator: store.calculator,
                                names: store.publicNames, created: today.date(minutes: store.nowMinutes),
                                includesHandoverNotes: handoverNotes, includesSwapNotes: swapNotes)
        let pages = CareReport.paginate(report.lines())
        VStack(spacing: 0) {
            FlowBar(trailing: T("common.done"), onTrailing: { dismiss() }).padding(.top, 8)
            FooterPage {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(T("report.screen.title"))
                    rangeChips.padding(.top, 12)
                    if isCustom { customRange.padding(.top, 8) }
                    Button { showPreview = true } label: { page(pages) }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("report.preview.enlarge"))
                        .padding(.top, 16)
                    rows
                }
                .padding(.horizontal, Style.gutter)
            } footer: {
                Button {
                    if core.purchases.hasAccess { sharePDF(report) } else { showPlus = true }
                } label: {
                    Text(core.purchases.hasAccess ? T("report.pdf") : T("report.plus", Brand.plusName))
                }
                .buttonStyle(.ink)
                .disabled(sections.isEmpty)
            }
        }
        .pageBackground()
        .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
        .sheet(isPresented: $showPreview) { enlarged(pages) }
        .sheet(isPresented: $showSections) {
            ReportSectionsSheet(sections: $sections, handoverNotes: $handoverNotes, swapNotes: $swapNotes, range: range, handovers: handovers.count, hasAccess: core.purchases.hasAccess) {
                shareText(report)
            }
        }
        .alert(T("report.name.title"), isPresented: $asksName) {
            TextField(T("child.name"), text: $nameText)
            Button(T("common.save")) {
                let name = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
                store.update { $0.ownName = name.isEmpty ? nil : name }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("wizard.own.hint"))
        }
        .tellsProblem($problem)
        .plusPage(isPresented: $showPlus)
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            if store.ownName.isEmpty {
                AddRow(text: T("report.name.add")) { asksName = true }.rowRule()
            }
            ArrowRow(text: T("report.sections.title"), value: T("report.sections.count", "\(sections.count)", "4")) { showSections = true }
                .rowRule()
            ArrowRow(text: T("report.ics"), detail: T("ics.update.note"), action: shareICS).disabled(handovers.isEmpty).opacity(handovers.isEmpty ? 0.5 : 1)
            Text(T("report.decide") + " " + T("report.decide.rest"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
        .padding(.top, 8)
    }

    private func enlarged(_ pages: [[CareReport.Line]]) -> some View {
        NavigationStack {
            ScrollView {
                // Wort für Wort, was als PDF oder Text hinausgeht, alle Seiten.
                VStack(alignment: .leading, spacing: 28) {
                    ForEach(pages.indices, id: \.self) { index in fullPage(pages[index], number: index + 1, of: pages.count) }
                }
                .dynamicTypeSize(DynamicTypeSize.xLarge...)
                .padding(Style.gutter)
            }
            .pageBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showPreview = false } }
            }
        }
    }

    private func fullPage(_ lines: [CareReport.Line], number: Int, of count: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(lines.indices, id: \.self) { index in
                if let share = lines[index].share {
                    ShareHouses(share: share, names: store.publicNames, height: 82, roof: 26, isFullWidth: false)
                } else {
                    Text(lines[index].text)
                        .font(font(lines[index].style))
                        .foregroundStyle(lines[index].style == .small ? Style.mute : Style.ink)
                        .padding(.top, lines[index].style == .heading ? 10 : 0)
                }
            }
            Rectangle().fill(Style.hairline).frame(height: 1)
            Text(CareReport.footer(lines, number: number, of: count)).font(Style.text(.caption)).foregroundStyle(Style.mute)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func font(_ style: CareReport.Line.Style) -> Font {
        switch style {
        case .title: return Style.head(.title3)
        case .heading: return Style.text(.body, weight: .semibold)
        case .body, .houses: return Style.text(.subheadline)
        case .small: return Style.text(.footnote)
        }
    }

    // MARK: Zeitraum

    private struct QuickRange: Identifiable {
        let id: String
        let range: DayRange
    }

    /// Vormonat, dieser Monat, die letzten drei Monate, dieses Jahr.
    private var quickRanges: [QuickRange] {
        let month = today.firstOfMonth
        let previous = month.previousMonth
        let threeBack = previous.previousMonth
        return [
            QuickRange(id: Fmt.monthShort(previous), range: DayRange(previous, previous.lastOfMonth)),
            QuickRange(id: Fmt.monthShort(month), range: DayRange(month, month.lastOfMonth)),
            QuickRange(id: "\(Fmt.monthShort(threeBack)) – \(Fmt.monthShort(month))", range: DayRange(threeBack, month.lastOfMonth)),
            QuickRange(id: "\(today.year)", range: .year(today.year))
        ]
    }

    private var rangeChips: some View {
        // Umbrechen statt seitlich schieben: Sonst steht der letzte Knopf angeschnitten am Rand.
        FlowLayout(spacing: 6) {
            ForEach(quickRanges) { option in
                chip(option.id, isOn: option.range == range && !isCustom) {
                    isCustom = false
                    picked = option.range
                }
            }
            chip(T("report.range.custom"), isOn: isCustom) {
                picked = range
                isCustom = true
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func chip(_ text: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(text)
                .font(Style.text(.subheadline, weight: isOn ? .semibold : .regular))
                .foregroundStyle(isOn ? Style.onInk : Style.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 14)
                .frame(minHeight: Style.tap)
                .background(isOn ? Style.ink : Style.soft, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var customRange: some View {
        VStack(spacing: 0) {
            DayPicker(title: T("report.from"), day: Binding(get: { range.start }, set: { picked = DayRange($0, max($0, range.end)) }))
            DayPicker(title: T("report.to"), day: Binding(get: { range.end }, set: { picked = DayRange(min(range.start, $0), $0) }))
        }
        .font(Style.text(.body))
        .tint(Style.ink)
    }

    // MARK: Vorschau

    private func page(_ pages: [[CareReport.Line]]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.childNames.isEmpty ? T("report.title") : T("report.care.of", Fmt.list(store.childNames)))
                    .font(Style.text(.footnote)).foregroundStyle(Style.mute)
                Text(Fmt.rangeLong(range)).font(Style.head(.title3))
            }
            if sections.contains(.plan), let calculator = store.calculator {
                let share = calculator.coveredShare(in: range)
                if share.total > 0 {
                    ShareHouses(share: share, names: store.publicNames, height: 82, roof: 26, isFullWidth: false)
                } else {
                    Text(T("plan.month.before"))
                }
            }
            if sections.contains(.handovers) { handoverPreview }
            if sections.contains(.expenses) { expensePreview }
            if sections.contains(.agreements) { agreementPreview }
            pageFoot(pages)
        }
        .font(Style.text(.subheadline))
        .foregroundStyle(Style.ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Style.hairline, lineWidth: 1))
        .contentShape(Rectangle())
    }

    /// Prüfsumme genau einmal, gekürzt auf zwölf Zeichen; im PDF steht sie voll.
    private func pageFoot(_ pages: [[CareReport.Line]]) -> some View {
        let checksum = pages.first.map(CareReport.checksum) ?? ""
        return VStack(alignment: .leading, spacing: 8) {
            Rectangle().fill(Style.hairline).frame(height: 1)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("report.checksum", Fmt.checksumShort(checksum))).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 0)
                Text(T("report.page", "1", "\(max(pages.count, 1))")).lineLimit(1).minimumScaleFactor(0.6)
            }
            .font(Style.number(.footnote))
            .foregroundStyle(Style.mute)
        }
    }

    private func head(_ text: String) -> some View { Text(text).font(Style.text(.subheadline, weight: .semibold)) }

    /// „8 Übergaben, 16:30, Haustür“, darunter zweispaltig Tag und Ziel.
    private var handoverPreview: some View {
        let list = handovers
        let shown = Array(list.prefix(12))
        let times = Set(list.map(\.minutes))
        var title = [TN("report.handovers", list.count)]
        if times.count == 1, let time = times.first { title.append(Fmt.time(time)) }
        if let first = list.first, let place = store.calculator?.plan(on: first.day).handoverPlace, !place.isEmpty, !list.isEmpty { title.append(place) }
        let half = (shown.count + 1) / 2
        return VStack(alignment: .leading, spacing: 6) {
            head(title.joined(separator: ", "))
            HandoverColumns(first: Array(shown.prefix(half)), second: Array(shown.dropFirst(half)), names: store.publicNames)
            if list.count > shown.count { more(list.count - shown.count) }
            if handoverNotes {
                let notes = store.data.handoverNotes.filter { range.contains($0.day) }.sorted { $0.day < $1.day }
                ForEach(notes.prefix(4)) { note in
                    Text([Fmt.dayShort(note.day), Fmt.outcome(note), note.text].filter { !$0.isEmpty }.joined(separator: ", "))
                }
                if notes.count > 4 { more(notes.count - 4) }
            }
        }
    }

    private func more(_ count: Int) -> some View {
        Text(T("report.more.count", "\(count)")).foregroundStyle(Style.mute)
    }

    private var expensePreview: some View {
        let list = store.data.expenses.filter { range.contains($0.day) }.sorted { $0.day < $1.day }
        return VStack(alignment: .leading, spacing: 4) {
            head(TN("report.expenses", list.count))
            ForEach(list.prefix(4)) { expense in
                Text([store.data.title(of: expense), Money2.format(expense.amountCents),
                      T("report.paidby", store.publicNames(expense.paidBy)), state(expense)].joined(separator: ", "))
            }
            if list.count > 4 { more(list.count - 4) }
        }
    }

    /// „erledigt“ statt „bezahlt“, denn „bezahlt von Jana“ steht schon davor.
    private func state(_ expense: Expense) -> String {
        guard expense.status == .paid else { return T("status.\(expense.status.rawValue)") }
        return T("expenses.settled").lowercased(with: LanguageSettings.locale)
    }

    private var agreementPreview: some View {
        let names = store.publicNames
        let list = store.data.swaps.filter { swap in swap.ranges.contains { range.intersection($0) != nil } }.sorted { $0.day < $1.day }
        return VStack(alignment: .leading, spacing: 4) {
            head(T("report.section.agreements"))
            if list.isEmpty { Text(T("report.none")) }
            ForEach(list.prefix(4)) { swap in
                Text(T("report.swap", Fmt.days(swap.range), names(swap.newCaretaker), names(swap.requestedBy),
                       T("swap.\(swap.response.rawValue)")))
                if let back = swap.returnRange {
                    Text(T("report.swap.return", Fmt.days(back), names(swap.newCaretaker.opposite)))
                }
                if swapNotes, !swap.note.isEmpty { Text(swap.note) }
            }
            if list.count > 4 { more(list.count - 4) }
        }
    }

    // MARK: Teilen

    private func sharePDF(_ report: CareReport) {
        share(report.writeFile())
    }

    private func shareText(_ report: CareReport) {
        shareItems = ShareItems(items: [report.lines().map(\.text).joined(separator: "\n")])
    }

    private func shareICS() {
        guard let calculator = store.calculator else { return }
        let text = CalendarExport.ics(changeovers: handovers, names: store.publicNames, place: calculator.plan.handoverPlace,
                                      placeOn: { calculator.plan(on: $0).handoverPlace }, children: store.data.children)
        share(CalendarExport.writeFile(text))
    }

    private func share(_ file: URL?) {
        if let file { shareItems = ShareItems(items: [file]) } else { problem = T("export.failed") }
    }
}

/// Übergaben in zwei Spalten, bei großer Schrift untereinander. Beide Spalten teilen sich die Zeilen, damit sie auf einer
/// Höhe bleiben, auch wenn ein Eintrag umbricht.
private struct HandoverColumns: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let first: [Changeover]
    let second: [Changeover]
    let names: ParentNames

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if typeSize >= .xxLarge {
                ForEach(first + second) { entry($0) }
            } else {
                ForEach(Array(first.enumerated()), id: \.offset) { index, change in
                    HStack(alignment: .top, spacing: 12) {
                        entry(change)
                        if index < second.count {
                            entry(second[index])
                        } else {
                            Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                        }
                    }
                }
            }
        }
    }

    private func entry(_ change: Changeover) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            HouseBody(role: change.to, roof: 5, edge: 1.8, overhang: 0).frame(width: 12, height: 12)
            Text(Fmt.dayShort(change.day) + " " + T("to.other", names(change.to)))
                .font(Style.number(.footnote))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// „Was steht drin“: Bereiche an- und abwählen, Ausgabe als Text, was die Prüfsumme sagt und was nicht.
private struct ReportSectionsSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Binding var sections: Set<CareReport.Section>
    @Binding var handoverNotes: Bool
    @Binding var swapNotes: Bool
    let range: DayRange
    let handovers: Int
    let hasAccess: Bool
    let onShareText: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(CareReport.Section.allCases) { sectionRow($0) }
                    if sections.contains(.handovers), noteCount > 0 {
                        noteToggle(T("report.notes.handovers"), count: noteCount, isOn: $handoverNotes)
                    }
                    if sections.contains(.agreements), swapNoteCount > 0 {
                        noteToggle(T("report.notes.swaps"), count: swapNoteCount, isOn: $swapNotes)
                    }
                    if noteCount + swapNoteCount > 0 {
                        Text(T("report.notes.hint"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, 8)
                    }
                    if hasAccess {
                        ArrowRow(text: T("report.text")) {
                            dismiss()
                            // Erst schließen, dann das Teilen-Menü der Berichtsseite öffnen.
                            Task {
                                try? await Task.sleep(nanoseconds: 600_000_000)
                                onShareText()
                            }
                        }
                        .disabled(sections.isEmpty)
                    }
                    Text(T("report.checksum.note"))
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 8)
            }
            .pageBackground()
            .navigationTitle(T("report.sections.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }

    private var noteCount: Int { store.data.handoverNotes.filter { range.contains($0.day) }.count }
    private var swapNoteCount: Int {
        store.data.swaps.filter { swap in !swap.note.isEmpty && swap.ranges.contains { range.intersection($0) != nil } }.count
    }

    private func noteToggle(_ title: String, count: Int, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title + " (\(count))").font(Style.text(.body)).foregroundStyle(Style.ink)
        }
        .tint(Style.toggleOn)
        .padding(.trailing, 2)
        .frame(minHeight: Style.rowHeight)
        .rowRule()
    }

    private func count(_ section: CareReport.Section) -> String {
        switch section {
        case .plan: return TN("count.nights", store.calculator?.covered(range)?.count ?? 0)
        case .handovers: return "\(handovers)"
        case .expenses: return "\(store.data.expenses.filter { range.contains($0.day) }.count)"
        case .agreements: return "\(store.data.swaps.filter { swap in swap.ranges.contains { range.intersection($0) != nil } }.count)"
        }
    }

    private func sectionRow(_ section: CareReport.Section) -> some View {
        let isOn = sections.contains(section)
        return Button {
            if isOn { sections.remove(section) } else { sections.insert(section) }
        } label: {
            HStack(spacing: 14) {
                CheckMark(isOn: isOn)
                RowFace(text: T("report.section.\(section.rawValue)"), value: count(section), showsArrow: false)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .rowRule()
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

struct ShareItems: Identifiable {
    let id = UUID()
    let items: [Any]
}
