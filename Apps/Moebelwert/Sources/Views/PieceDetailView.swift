import SwiftUI
import SwiftData
import PhotoCore

/// Ein Stück in der Werkbank: Entscheidung treffen, Rechnung anpassen, Maße eintragen, Anzeige fertig machen.
struct PieceDetailView: View {
    @Environment(\.theme) private var theme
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

    private let answers = OnboardingStore.load()
    private var skill: Skill { Skill(answers: answers) }
    private var goal: Goal { Goal(rawValue: answers["goal"] ?? "") ?? .decide }

    var body: some View {
        Group {
            if let analysis = piece.effectiveAnalysis {
                content(analysis)
            } else {
                EmptyStateView(systemImage: "exclamationmark.triangle", title: T("detail.broken"), message: T("detail.broken.body"))
            }
        }
        .screenBackground()
        .navigationTitle(piece.title)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear(perform: persist)
        .alert(T("detail.sold.title"), isPresented: $showSold) {
            TextField(T("detail.sold.placeholder"), text: $soldInput).keyboardType(.decimalPad)
            Button(T("common.cancel"), role: .cancel) {}
            Button(T("common.save")) {
                piece.soldPrice = Double(soldInput.replacingOccurrences(of: ",", with: ".")) ?? 0
                piece.soldAt = .now
                piece.decision = .sold
                persist()
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(piece)
                try? context.save()
                dismiss()
            }
        }
    }

    private func content(_ analysis: FurnitureAppraisal) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top, spacing: 14) {
                    PieceThumb(data: piece.photo, size: 96)
                    VStack(alignment: .leading, spacing: 8) {
                        AttributionStamp(attribution: analysis.attribution)
                        Text(Money.range(analysis.value.asIs.normalized))
                            .font(theme.heading(.title2)).monospacedDigit()
                        Text(T("detail.valueNow")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }

                decisionPicker
                DecisionCard(analysis: analysis, skill: skill, goal: goal, diy: $piece.doItYourself, ownCost: piece.ownCost)
                ownCostRow
                if Selling.needsAppraiser(analysis) { AppraiserNote() }

                SectionHeader(T("detail.next"))
                RoadmapView(steps: steps(analysis))

                ownFacts(analysis)
                measurementsCard
                if piece.decision == .sell || piece.decision == .sold || goal == .sell { listingCard(analysis) }

                Button(role: .destructive) { confirmDelete = true } label: {
                    Label(T("detail.delete"), systemImage: "trash")
                }
                .font(theme.font(.subheadline))
                .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
    }

    // MARK: Entscheidung

    private var decisionPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("detail.decision")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([Decision.keep, .refresh, .restore, .sell, .sold]) { option in
                        Button {
                            if option == .sold { showSold = true } else { piece.decision = option; persist() }
                        } label: {
                            Label(option.title, systemImage: option.symbol)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .foregroundStyle(piece.decision == option ? theme.onAccent : theme.accent)
                                .background(piece.decision == option ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.1)),
                                            in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(piece.decision == option ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var ownCostRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("detail.ownCost")).font(theme.font(.subheadline, weight: .semibold))
                Text(T("detail.ownCost.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer()
            TextField("0", value: $piece.ownCost, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
                .textFieldStyle(.roundedBorder)
        }
        .padding(14)
        .cardSurface()
    }

    // MARK: Fahrplan je Entscheidung

    private func steps(_ analysis: FurnitureAppraisal) -> [RoadmapStep] {
        switch piece.decision {
        case .open:
            return [
                RoadmapStep(id: "photos", title: T("step.photos"), detail: T("step.photos.d"),
                            state: piece.photoCount >= 3 ? .done : .current),
                RoadmapStep(id: "decide", title: T("step.decide"), detail: T("step.decide.d"),
                            state: piece.photoCount >= 3 ? .current : .upcoming)
            ]
        case .keep:
            return [
                RoadmapStep(id: "care", title: T("step.care"), detail: T("step.care.d"), state: .current),
                RoadmapStep(id: "record", title: T("step.record"), detail: T("step.record.d"), state: piece.hasMeasurements ? .done : .upcoming)
            ]
        case .refresh, .restore:
            let tasks = RestoreMath.tasks(analysis.work, for: piece.decision == .refresh ? .refresh : .restore)
            return [
                RoadmapStep(id: "work", title: T("step.work"),
                            detail: tasks.isEmpty ? T("step.work.none") : tasks.map(\.task).joined(separator: " · "),
                            state: piece.workDone ? .done : .current,
                            actionTitle: piece.workDone ? nil : T("step.work.done"),
                            action: { piece.workDone = true; persist() }),
                RoadmapStep(id: "again", title: T("step.again"), detail: T("step.again.d"), state: piece.workDone ? .current : .upcoming)
            ]
        case .sell, .sold:
            let channel = SaleChannel.find(piece.channel.isEmpty ? analysis.bestChannel : piece.channel)
            return [
                RoadmapStep(id: "measure", title: T("step.measure"), detail: T("step.measure.d"),
                            state: piece.hasMeasurements ? .done : .current),
                RoadmapStep(id: "list", title: T("step.list"), detail: T("step.list.d", channel?.name ?? "Kleinanzeigen"),
                            state: piece.listedAt != nil ? .done : piece.hasMeasurements ? .current : .upcoming,
                            actionTitle: piece.listedAt == nil && channel?.sellURL != nil ? T("step.list.open") : nil,
                            action: { listNow(channel) }),
                RoadmapStep(id: "sold", title: T("step.sold"), detail: T("step.sold.d"),
                            state: piece.decision == .sold ? .done : piece.listedAt != nil ? .current : .upcoming,
                            actionTitle: piece.decision == .sold ? nil : T("step.sold.action"),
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
        if let url = channel?.sellURL { openURL(url) }
        let title = piece.title
        let id = "listed-" + piece.id.uuidString
        Task {
            if await Reminders.requestPermission() {
                await Reminders.scheduleOnce(id: id, afterDays: 10, title: T("reminder.title"),
                                             body: T("reminder.body", title))
            }
        }
    }

    // MARK: Eigene Angaben

    private func ownFacts(_ analysis: FurnitureAppraisal) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("detail.own")).font(theme.font(.headline, weight: .bold))
                Text(T("detail.own.d")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                TextField(T("detail.own.maker"), text: $piece.ownMaker).textFieldStyle(.roundedBorder)
                TextField(T("detail.own.era"), text: $piece.ownEra).textFieldStyle(.roundedBorder)
                Picker(T("detail.own.condition"), selection: $piece.ownCondition) {
                    Text(T("detail.own.condition.ai", piece.analysis?.condition.title ?? "")).tag("")
                    ForEach(ConditionAdjust.grades, id: \.self) { grade in
                        Text(T("condition.\(grade)")).tag(grade)
                    }
                }
                .onChange(of: piece.ownCondition) { _, _ in persist() }
                HStack {
                    Text(T("detail.own.paid"))
                    Spacer()
                    TextField("0", value: $piece.purchasePrice, format: .number.precision(.fractionLength(0)))
                        .keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 90)
                        .textFieldStyle(.roundedBorder)
                }
                DatePicker(T("detail.own.paidOn"), selection: Binding(
                    get: { piece.purchaseDate ?? piece.createdAt },
                    set: { piece.purchaseDate = $0 }
                ), displayedComponents: .date)
                TextField(T("detail.own.note"), text: $piece.ownNote, axis: .vertical)
                    .lineLimit(2...4).textFieldStyle(.roundedBorder)
                if !piece.ownMaker.isEmpty || !piece.ownCondition.isEmpty {
                    Label(T("detail.own.marked"), systemImage: "person.fill.checkmark")
                        .font(theme.font(.caption)).foregroundStyle(theme.accent)
                }
            }
        }
    }

    private var measurementsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("detail.measure"), systemImage: "ruler").font(theme.font(.headline, weight: .bold))
                HStack(spacing: 10) {
                    measureField(T("measure.w"), value: $piece.width)
                    measureField(T("measure.h"), value: $piece.height)
                    measureField(T("measure.d"), value: $piece.depth)
                }
                Text(T("detail.measure.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }

    private func measureField(_ label: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            TextField("0", value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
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

    private func listingCard(_ analysis: FurnitureAppraisal) -> some View {
        let text = finalListing(analysis)
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("detail.listing"))
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Text(analysis.listing.title).font(theme.font(.headline, weight: .bold))
                    if editingListing {
                        TextEditor(text: $piece.listingEdited)
                            .font(theme.font(.subheadline))
                            .frame(minHeight: 200)
                            .scrollContentBackground(.hidden)
                            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                            .accessibilityLabel(T("detail.listing"))
                    } else {
                        Text(text).font(theme.font(.subheadline)).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    HStack(spacing: 16) {
                        Button(editingListing ? T("detail.listing.done") : T("detail.listing.edit")) {
                            if !editingListing && piece.listingEdited.isEmpty { piece.listingEdited = generatedListing(analysis) }
                            if editingListing { persist() }
                            editingListing.toggle()
                        }
                        if !piece.listingEdited.isEmpty {
                            Button(T("detail.listing.reset"), role: .destructive) {
                                piece.listingEdited = ""
                                editingListing = false
                                persist()
                            }
                        }
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                    if !piece.hasMeasurements {
                        Label(T("detail.listing.measure"), systemImage: "ruler").font(theme.font(.caption)).foregroundStyle(.orange)
                    }
                    HStack {
                        Button {
                            UIPasteboard.general.string = analysis.listing.title + "\n\n" + text
                            copied = true
                        } label: {
                            Label(copied ? T("detail.copied") : T("detail.copy"), systemImage: copied ? "checkmark" : "doc.on.doc")
                        }
                        .buttonStyle(.secondary)
                        ShareLink(item: analysis.listing.title + "\n\n" + text) {
                            Label(T("detail.share"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.secondary)
                    }
                }
            }
        }
    }

    private func persist() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Piece>())) ?? []
        Achievements.evaluate(pieces: all, badges: badges)
    }
}
