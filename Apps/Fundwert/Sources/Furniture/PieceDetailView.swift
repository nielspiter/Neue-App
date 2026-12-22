import SwiftUI
import SwiftData
import PhotoCore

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
        .hidesShellScanButton()
        .navigationTitle(T("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("mw.detail.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .onAppear {
            paidInput = piece.purchasePrice > 0 ? Money.plain(piece.purchasePrice) : ""
            costInput = piece.ownCost > 0 ? Money.plain(piece.ownCost) : ""
        }
        .onDisappear(perform: persist)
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
                Reminders.cancel(["listed-" + piece.id.uuidString])
                reminderSet = false
                persist()
            }
        }
        .confirmationDialog(T("mw.detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("mw.detail.delete"), role: .destructive) {
                Reminders.cancel(["listed-" + piece.id.uuidString])
                context.delete(piece)
                try? context.save()
                dismiss()
            }
        }
    }

    private func content(_ analysis: FurnitureAppraisal) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                StueckFoto(image: piece.photo.flatMap(UIImage.init(data:)), height: 260, key: piece.id.uuidString)
                VStack(alignment: .leading, spacing: 6) {
                    Text(piece.title).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    AttributionLine(attribution: analysis.attribution)
                }
                DecisionCard(analysis: analysis, skill: skill, goal: goal, diy: $piece.doItYourself, ownCost: piece.ownCost)
                VStack(spacing: 0) {
                    Rectangle().fill(Inv.line).frame(height: 1)
                    decisionRow
                    InvAbschnitt(title: T("detail.plan")) {
                        RoadmapView(steps: steps(analysis))
                        if reminderSet { StatusPunkt(text: T("mw.reminder.set"), color: Inv.good) }
                    }
                    InvAbschnitt(title: T("mw.detail.measure"), detail: piece.hasMeasurements ? piece.measurements.line : "") { measurements }
                    InvAbschnitt(title: T("mw.detail.own")) { ownFacts(analysis) }
                    Button { showListing = true } label: { InvZeile(title: T("mw.detail.listing")) }.buttonStyle(.plain)
                }
                if Selling.needsAppraiser(analysis) { AppraiserNote() }
                Text(T("mw.result.disclaimer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 28)
        }
    }

    // MARK: Entscheidung

    private var decisionRow: some View {
        Menu {
            ForEach([PieceDecision.keep, .refresh, .restore, .sell, .sold]) { option in
                Button(option.title) {
                    if option == .sold { soldInput = ""; showSold = true } else { piece.decision = option; persist() }
                }
            }
        } label: {
            InvZeile(title: T("mw.detail.decision"), detail: piece.decision.title)
        }
        .buttonStyle(.plain)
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
                RoadmapStep(id: "list", title: T("mw.step.list"), detail: T("mw.step.list.d", channel?.name ?? "Kleinanzeigen"),
                            state: piece.listedAt != nil ? .done : piece.hasMeasurements ? .current : .upcoming,
                            actionTitle: piece.listedAt == nil && channel?.sellLink() != nil ? T("mw.step.list.open") : nil,
                            action: { listNow(channel) }),
                RoadmapStep(id: "sold", title: T("mw.step.sold"), detail: T("mw.step.sold.d"),
                            state: piece.decision == .sold ? .done : piece.listedAt != nil ? .current : .upcoming,
                            actionTitle: piece.decision == .sold ? nil : T("mw.step.sold.action"),
                            action: { showSold = true })
            ]
        }
    }

    private func listNow(_ channel: SaleChannel?) {
        if let analysis = piece.effectiveAnalysis {
            UIPasteboard.general.string = analysis.listing.title + "\n\n" + finalListing(analysis)
        }
        piece.listedAt = .now
        persist()
        if let url = channel?.sellLink() { openURL(url) }
        let title = piece.title
        let id = "listed-" + piece.id.uuidString
        Task {
            if await Reminders.requestPermission() {
                reminderSet = true
                await Reminders.scheduleOnce(id: id, afterDays: 10, title: T("mw.reminder.title"),
                                             body: T("mw.reminder.body", title))
            }
        }
    }

    // MARK: Eigene Angaben

    private func ownFacts(_ analysis: FurnitureAppraisal) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("mw.detail.own.d")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
            field(T("mw.detail.own.maker"), text: $piece.ownMaker)
            field(T("mw.detail.own.era"), text: $piece.ownEra)
            field(T("mw.detail.own.note"), text: $piece.ownNote)
            HStack {
                Text(T("mw.detail.own.condition")).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                Spacer(minLength: 8)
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
            .font(InvFont.text(17))
        }
    }

    private func field(_ label: String, text: Binding<String>) -> some View {
        TextField(label, text: text, axis: .vertical)
            .font(InvFont.text(17))
            .padding(.horizontal, 16).padding(.vertical, 12)
            .background(Inv.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func amount(_ label: String, text: Binding<String>, set: @escaping (String) -> Void) -> some View {
        HStack {
            Text(label).font(InvFont.text(17)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            TextField("0", text: text)
                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                .font(InvFont.text(17)).monospacedDigit()
                .padding(.horizontal, 14).frame(width: 110).frame(minHeight: 44)
                .background(Inv.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityLabel(label)
                .onChange(of: text.wrappedValue) { _, new in set(new) }
        }
    }

    private var measurements: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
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
        Selling.listingText(analysis, measurements: piece.measurements, ownMaker: piece.ownMaker, ownNote: piece.ownNote)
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
                    Text(analysis.listing.title).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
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
                    if !piece.hasMeasurements { StatusPunkt(text: T("mw.detail.listing.measure"), color: Inv.warn) }
                    HStack(spacing: 24) {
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
                    ShareLink(item: analysis.listing.title + "\n\n" + text) { Text(T("mw.detail.share")) }.buttonStyle(.primary)
                    Button(copied ? T("mw.detail.copied") : T("mw.detail.copy")) {
                        UIPasteboard.general.string = analysis.listing.title + "\n\n" + text
                        copied = true
                    }
                    .buttonStyle(.secondary)
                }
            }
        }
    }

    private func persist() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Piece>())) ?? []
        FurnitureAchievements.evaluate(pieces: all, badges: badges)
    }
}
