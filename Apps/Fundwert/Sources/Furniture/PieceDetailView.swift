import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

/// Ein Stück unter „Meine Möbel“: Entscheidung treffen, Rechnung anpassen, Maße eintragen, Anzeige fertig machen.
struct PieceDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var piece: Piece

    @State private var showSold = false
    @State private var soldInput = ""
    @State private var copied = false
    @State private var confirmDelete = false
    @State private var editingListing = false
    @State private var showListing = false
    @State private var paidInput = ""
    @State private var costInput = ""
    /// Text und Termin der Erinnerung nur, wenn iOS sie wirklich geplant hat.
    @State private var reminderSet = false
    @State private var showAssign = false
    @State private var showValue = false
    @Query(sort: \Heir.createdAt) private var heirs: [Heir]

    private let answers = OnboardingStore.load()
    private var skill: Skill { Skill(answers: answers) }
    private var goal: Goal { Goal(rawValue: answers["goal"] ?? "") ?? .decide }

    var body: some View {
        Group {
            if let analysis = piece.effectiveAnalysis {
                content(analysis)
            } else {
                EmptyStateView(systemImage: "exclamationmark.triangle", title: T("mw.detail.broken"), message: T("mw.detail.broken.body"))
                    .frame(maxHeight: .infinity)
            }
        }
        .background(Inv.paper.ignoresSafeArea())
        .solidHeader()
        .navigationTitle(T("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("mw.detail.delete"), systemImage: "trash") }
                } label: {
                    MehrZeichen()
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .onAppear {
            paidInput = piece.purchasePrice > 0 ? Money.plain(piece.purchasePrice) : ""
            costInput = piece.ownCost > 0 ? Money.plain(piece.ownCost) : ""
        }
        .onDisappear(perform: persist)
        .task { await checkReminder() }
        .sheet(isPresented: $showListing) {
            if let analysis = piece.effectiveAnalysis { listingSheet(analysis) }
        }
        .alert(T("mw.detail.sold.title"), isPresented: $showSold) {
            TextField(T("mw.detail.sold.placeholder"), text: $soldInput).keyboardType(.decimalPad)
            Button(T("mw.common.cancel"), role: .cancel) {}
            Button(T("mw.common.save")) {
                piece.soldPrice = SoldItems.parse(soldInput)
                piece.soldAt = .now
                piece.decision = .sold
                cancelReminder()
                persist()
            }
        }
        .sheet(isPresented: $showAssign) {
            AssignSheet(item: Teilung.item(piece), people: Teilung.people(heirs)) { heir, wishes in
                piece.heirRaw = heir
                piece.wishRaw = wishes.joined(separator: ",")
                return context.sichernOderMelden()
            }
        }
        .eigenerWert(isPresented: $showValue, wert: piece.checkedValue) { piece.checkedValue = $0; persist() }
        .confirmationDialog(T("mw.detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("mw.detail.delete"), role: .destructive) {
                let reminder = "listed-" + piece.id.uuidString
                context.delete(piece)
                if context.sichernOderMelden() { Reminders.cancel([reminder]) }
                dismiss()
            }
        }
    }

    private func content(_ analysis: FurnitureAppraisal) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if piece.beispiel || piece.decision == .sold {
                    Festwert(titel: piece.title, wert: .von(piece), foto: StueckFoto(piece: piece))
                } else {
                    DecisionCard(foto: StueckFoto(piece: piece), titel: piece.title, analysis: analysis, photoCount: piece.photoCount,
                                 skill: skill, goal: goal, diy: $piece.doItYourself, ownCost: piece.ownCost)
                }
                if piece.beispiel { BeispielHinweis(text: T("example.note.furniture")) }
                if !piece.beispiel, !gefunden.isEmpty {
                    KlaerungBlock(gefunden: gefunden, freigabe: Binding(get: { piece.klaerungRaw }, set: { piece.klaerungRaw = $0; persist() }))
                }
                VStack(spacing: 0) {
                    Rectangle().fill(Inv.line).frame(height: 1)
                    if !piece.beispiel { decisionRow }
                    if !piece.beispiel, piece.decision != .sold, piece.checkedValue > 0 || Selling.isUnclear(piece) {
                        // Ohne sichere Schätzung trägt der Mensch selbst ein, was es wert ist; ein eigener Wert bleibt änderbar.
                        Button { showValue = true } label: {
                            InvZeile(title: piece.checkedValue > 0 ? T("export.source.checked") : T("split.value.enter"),
                                     detail: piece.checkedValue > 0 ? Geld.format(piece.checkedValue, currency: analysis.currency) : "")
                        }
                        .buttonStyle(.plain)
                    }
                    if !heirs.isEmpty, !piece.beispiel, piece.decision != .sold {
                        Button { showAssign = true } label: {
                            InvZeile(title: T("split.who.gets"), detail: heirs.first { $0.id.uuidString == piece.heirRaw }?.name ?? T("split.nobody"))
                        }
                        .buttonStyle(.plain)
                    }
                    if !piece.morePhotos.isEmpty {
                        InvAbschnitt(title: T("photos.more")) { WeitereFotos(fotos: $piece.morePhotos, onChange: persist) }
                    }
                    if !piece.beispiel {
                        InvAbschnitt(title: T("detail.plan")) {
                            RoadmapView(steps: steps(analysis))
                            if reminderSet { StatusPunkt(text: T("mw.reminder.set"), color: Inv.good) }
                        }
                    }
                    InvAbschnitt(title: T("mw.detail.measure"), detail: piece.hasMeasurements ? piece.measurements.line : "") { measurements }
                    InvAbschnitt(title: T("mw.detail.own")) { ownFacts(analysis) }
                    if !piece.beispiel, klaerung.isEmpty {
                        Button { showListing = true } label: { InvZeile(title: T("mw.detail.listing")) }.buttonStyle(.plain)
                    }
                }
                if klaerung.isEmpty, Selling.needsAppraiser(analysis) { AppraiserNote() }
                Text(T("mw.result.disclaimer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 28)
        }
    }

    /// Was vor einem Verkauf mit einer Behörde zu klären ist; dann gibt es keinen Anzeigentext.
    private var gefunden: [Klaerung.Befund] { Klaerung.gefunden(piece) }
    private var klaerung: [Klaerung] { piece.beispiel ? [] : Klaerung.fuer(piece) }

    // MARK: Entscheidung

    private var decisionRow: some View {
        Menu {
            ForEach([PieceDecision.keep, .refresh, .restore, .sell, .sold]) { option in
                Button(option.title) {
                    if option == .sold { enterSold() } else { decide(option) }
                }
            }
        } label: {
            InvZeile(title: T("mw.detail.decision"), detail: piece.decision.title)
        }
        .buttonStyle(.plain)
    }

    /// Ändern geht immer, auch nach „Verkauft“: Dann fallen Verkaufspreis und Verkaufsdatum weg. Die Erinnerung ans Inserat bleibt
    /// nur, solange das Möbel verkauft werden soll.
    private func decide(_ option: PieceDecision) {
        Selling.decide(option, for: piece)
        if option != .sell { cancelReminder() }
        persist()
    }

    private func enterSold() {
        soldInput = piece.soldPrice > 0 ? Money.plain(piece.soldPrice) : ""
        showSold = true
    }

    private func cancelReminder() {
        Reminders.cancel(["listed-" + piece.id.uuidString])
        reminderSet = false
    }

    // MARK: Fahrplan je Entscheidung

    private func steps(_ analysis: FurnitureAppraisal) -> [RoadmapStep] {
        switch piece.decision {
        case .open:
            return [
                RoadmapStep(id: "photos", title: T("mw.step.photos"), detail: T("mw.step.photos.d"),
                            state: piece.photoCount >= 3 ? .done : .current),
                RoadmapStep(id: "decide", title: T("mw.step.decide"), detail: T("mw.step.decide.d"),
                            state: piece.photoCount >= 3 ? .current : .upcoming)
            ]
        case .keep:
            return [
                RoadmapStep(id: "care", title: T("mw.step.care"), detail: T("mw.step.care.d"), state: .current),
                RoadmapStep(id: "record", title: T("mw.step.record"), detail: T("mw.step.record.d"), state: piece.hasMeasurements ? .done : .upcoming)
            ]
        case .refresh, .restore:
            let tasks = RestoreMath.tasks(analysis.work, for: piece.decision == .refresh ? .refresh : .restore)
            return [
                RoadmapStep(id: "work", title: T("mw.step.work"),
                            detail: tasks.isEmpty ? T("mw.step.work.none") : tasks.map(\.task).joined(separator: " · "),
                            state: piece.workDone ? .done : .current,
                            actionTitle: piece.workDone ? nil : T("mw.step.work.done"),
                            action: { piece.workDone = true; persist() }),
                RoadmapStep(id: "again", title: T("mw.step.again"), detail: T("mw.step.again.d"), state: piece.workDone ? .current : .upcoming)
            ]
        case .sell, .sold:
            let channel = SaleChannel.find(piece.channel.isEmpty ? analysis.bestChannel : piece.channel)
            return [
                RoadmapStep(id: "measure", title: T("mw.step.measure"), detail: T("mw.step.measure.d"),
                            state: piece.hasMeasurements ? .done : .current),
                listStep(channel),
                RoadmapStep(id: "sold", title: T("mw.step.sold"), detail: T("mw.step.sold.d"),
                            state: piece.decision == .sold ? .done : piece.listedAt != nil ? .current : .upcoming,
                            actionTitle: piece.decision == .sold ? nil : T("mw.step.sold.action"),
                            action: enterSold)
            ]
        }
    }

    /// Inserieren; solange etwas mit einer Behörde zu klären ist, steht dieser Schritt an seiner Stelle.
    private func listStep(_ channel: SaleChannel?) -> RoadmapStep {
        guard klaerung.isEmpty else {
            return RoadmapStep(id: "list", title: T("clear.title"), detail: T("clear.lead"), state: .current)
        }
        let listed = piece.listedAt != nil
        let action = channel?.sellLink() != nil ? T("mw.step.list.open") : T("mw.step.list.done")
        return RoadmapStep(id: "list", title: T("mw.step.list"), detail: T("mw.step.list.d", channel?.name ?? T("mw.channel.local")) + "\n\n" + T("clear.always"),
                           state: listed ? .done : piece.hasMeasurements ? .current : .upcoming,
                           actionTitle: listed ? nil : action, action: { listNow(channel) })
    }

    private func listNow(_ channel: SaleChannel?) {
        if let analysis = piece.effectiveAnalysis {
            UIPasteboard.general.string = listingTitle(analysis) + "\n\n" + finalListing(analysis)
        }
        piece.listedAt = .now
        persist()
        if let url = channel?.sellLink() { openURL(url) }
        let title = piece.title
        let id = "listed-" + piece.id.uuidString
        Task {
            guard await Reminders.requestPermission() else { return }
            await Reminders.scheduleOnce(id: id, afterDays: 10, title: T("mw.reminder.title"), body: T("mw.reminder.body", title))
            // Erst nachsehen, ob iOS die Erinnerung wirklich geplant hat; dann steht der Satz dazu da.
            await checkReminder()
        }
    }

    private func checkReminder() async {
        let id = "listed-" + piece.id.uuidString
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        reminderSet = pending.contains { $0.identifier == id }
    }

    // MARK: Eigene Angaben

    private func ownFacts(_ analysis: FurnitureAppraisal) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("mw.detail.own.d")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
            field(T("mw.detail.own.maker"), text: piece.ownMaker) { piece.ownMaker = $0 }
            field(T("mw.detail.own.era"), text: piece.ownEra) { piece.ownEra = $0 }
            field(T("mw.detail.own.note"), text: piece.ownNote) { piece.ownNote = $0 }
            Reihe(alignment: .center) {
                Text(T("mw.detail.own.condition")).font(InvFont.text(17)).foregroundStyle(Inv.ink)
            } trailing: {
                Picker(T("mw.detail.own.condition"), selection: $piece.ownCondition) {
                    Text(T("mw.detail.own.condition.ai", piece.analysis?.condition.title ?? "")).tag("")
                    ForEach(ConditionAdjust.grades, id: \.self) { grade in
                        Text(T("mw.condition.\(grade)")).tag(grade)
                    }
                }
                .labelsHidden()
                .onChange(of: piece.ownCondition) { _, _ in persist() }
            }
            amount(T("mw.detail.own.paid"), text: $paidInput) { piece.purchasePrice = SoldItems.parse($0) }
            amount(T("mw.detail.ownCost"), text: $costInput) { piece.ownCost = SoldItems.parse($0) }
            DatePicker(T("mw.detail.own.paidOn"), selection: Binding(
                get: { piece.purchaseDate ?? piece.createdAt },
                set: { piece.purchaseDate = $0 }
            ), displayedComponents: .date)
            .environment(\.calendar, TextLanguage.calendar)
            .font(InvFont.text(17))
        }
    }

    private func field(_ label: String, text: String, set: @escaping (String) -> Void) -> some View {
        Notizfeld(platzhalter: label, text: text) { neu in
            guard piece.modelContext != nil else { return }
            set(neu)
            persist()
        }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .background(Inv.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func amount(_ label: String, text: Binding<String>, set: @escaping (String) -> Void) -> some View {
        Reihe(alignment: .center) {
            Text(label).font(InvFont.text(17)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
        } trailing: {
            TextField("0", text: text)
                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                .font(InvFont.text(17)).monospacedDigit()
                .padding(.horizontal, 14).frame(minWidth: 110, maxWidth: 160).frame(minHeight: 44)
                .background(Inv.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityLabel(label)
                .onChange(of: text.wrappedValue) { _, new in set(new) }
        }
    }

    private var measurements: some View {
        VStack(alignment: .leading, spacing: 10) {
            KnopfPaar {
                measureField(T("mw.measure.w"), value: $piece.width)
                measureField(T("mw.measure.h"), value: $piece.height)
                measureField(T("mw.measure.d"), value: $piece.depth)
            }
            Text(T("mw.detail.measure.d")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func measureField(_ label: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .font(InvFont.text(17)).monospacedDigit()
                .padding(.horizontal, 14).frame(minHeight: 44)
                .background(Inv.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityLabel(label)
        }
    }

    private func generatedListing(_ analysis: FurnitureAppraisal) -> String {
        Selling.listingText(analysis, measurements: piece.measurements, ownMaker: piece.ownMaker, ownNote: piece.ownNote, klaerung: klaerung)
    }

    /// Bei einem Hinweis schreibt die KI keinen Titel; nach dem Aufheben steht dort der Name des Stücks.
    private func listingTitle(_ analysis: FurnitureAppraisal) -> String {
        analysis.listing.title.isEmpty ? piece.title : analysis.listing.title
    }

    /// Selbst geänderter Text hat Vorrang vor dem erzeugten.
    private func finalListing(_ analysis: FurnitureAppraisal) -> String {
        piece.listingEdited.isEmpty ? generatedListing(analysis) : piece.listingEdited
    }

    /// Anzeigentext als eigenes Blatt: lesen, ändern, kopieren oder teilen.
    private func listingSheet(_ analysis: FurnitureAppraisal) -> some View {
        let text = finalListing(analysis)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VerkaufHinweis()
                    Text(listingTitle(analysis)).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if editingListing {
                        TextEditor(text: $piece.listingEdited)
                            .font(InvFont.text(17))
                            .frame(minHeight: 260)
                            .scrollContentBackground(.hidden)
                            .padding(10)
                            .background(Inv.card, in: RoundedRectangle.invCard)
                            .accessibilityLabel(T("mw.detail.listing"))
                    } else {
                        Text(text).font(InvFont.text(17)).foregroundStyle(Inv.ink).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !piece.hasMeasurements { StatusPunkt(text: T("mw.detail.listing.measure"), color: Inv.offen) }
                    KnopfPaar {
                        InvLink(title: editingListing ? T("mw.detail.listing.done") : T("mw.detail.listing.edit")) {
                            if !editingListing && piece.listingEdited.isEmpty { piece.listingEdited = generatedListing(analysis) }
                            if editingListing { persist() }
                            editingListing.toggle()
                        }
                        if !piece.listingEdited.isEmpty {
                            InvLink(title: T("mw.detail.listing.reset")) {
                                piece.listingEdited = ""
                                editingListing = false
                                persist()
                            }
                        }
                    }
                }
                .padding(Inv.edge)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("mw.detail.listing"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { showListing = false } }
            }
            .safeAreaInset(edge: .bottom) {
                KnopfLeiste {
                    ShareLink(item: listingTitle(analysis) + "\n\n" + text) { Text(T("mw.detail.share")) }.buttonStyle(.haupt)
                    Button(copied ? T("mw.detail.copied") : T("mw.detail.copy")) {
                        UIPasteboard.general.string = listingTitle(analysis) + "\n\n" + text
                        copied = true
                    }
                    .buttonStyle(.leise)
                }
            }
        }
    }

    private func persist() {
        guard context.sichernOderMelden(behalten: true) else { return }
        let all = (try? context.fetch(FetchDescriptor<Piece>())) ?? []
        FurnitureAchievements.evaluate(pieces: all, badges: badges)
    }
}
