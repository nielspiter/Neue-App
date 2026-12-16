import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Ein Stück in der Sammlung: Fahrplan, Merkmal-Checkliste mit Belegfotos, Gutachten, Entscheidung, Mappe zum Teilen.
struct FindDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var find: Find

    @State private var showAppraisal = false
    @State private var appraisalText = ""
    @State private var showDecision = false
    @State private var showCatalog = false
    @State private var confirmDelete = false
    @State private var showRefine = false
    @State private var showAsk = false
    @State private var showPaid = false
    @State private var paidText = ""
    @State private var showShelf = false
    @State private var showNewShelf = false
    @State private var newShelf = ""
    @State private var exportItem: BackupItem?
    @State private var exportFailed = false
    @Query(filter: #Predicate<Find> { $0.inCollection == true }) private var collection: [Find]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    if let analysis = find.analysis, find.appraisedValue <= 0, find.checkedValue <= 0, !Valuation.isUndetermined(analysis) {
                        PlausibilityRow(feedback: $find.valueFeedback, onChange: save) {
                            withAnimation { proxy.scrollTo("cards", anchor: .top) }
                        }
                    }
                    RoadmapView(steps: steps(proxy: proxy))
                    if let analysis = find.analysis {
                        checklist(analysis).id("checklist")
                        Card {
                            VStack(alignment: .leading, spacing: 8) {
                                CatalogHeading(T("sold.heading"))
                                SoldItemsBox(analysis: analysis, checkedValue: $find.checkedValue, onChange: save)
                            }
                        }
                        askCard.id("cards")
                        refineCard
                        if Valuation.appraisalAdvised(analysis) { AppraisalCard(appraisal: analysis.appraisal) }
                    }
                    if find.isFleaFind { fleaInfo } else { acquisition }
                    notes
                    if let analysis = find.analysis, !Valuation.isUndetermined(analysis) {
                        NextStepShare(analysis: analysis, ownerFacts: find.ownerFacts)
                    }
                    ShareLink(item: Valuation.dossier(for: find), subject: Text(find.title)) {
                        Label(T("detail.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.secondary)
                    Text(T("detail.share.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotScroll cards` bzw. `-shotAsk YES`.
                if UserDefaults.standard.string(forKey: "shotScroll") == "cards" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { proxy.scrollTo("cards", anchor: .top) }
                }
                if UserDefaults.standard.bool(forKey: "shotAsk") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showAsk = true }
                }
            }
        }
        .screenBackground()
        .solidHeader()
        // Im Stück gibt es eigene Schritte; der schwebende Aufnahme-Knopf würde Karten verdecken.
        .hidesShellScanButton()
        .navigationTitle(T("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showCatalog = true } label: { Label(T("detail.catalog"), systemImage: "doc.text.magnifyingglass") }
                    Button {
                        if let url = PDFReport.piece(find) { exportItem = BackupItem(url: url) } else { exportFailed = true }
                    } label: { Label(T("export.pdf"), systemImage: "doc.richtext") }
                    Button { showShelf = true } label: { Label(T("shelf.move"), systemImage: "books.vertical") }
                    if !find.inCollection {
                        Button { find.inCollection = true; save() } label: { Label(T("detail.addToCollection"), systemImage: "building.columns") }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .sheet(isPresented: $showCatalog) {
            if let analysis = find.analysis {
                NavigationStack {
                    CatalogSheet(analysis: analysis)
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showCatalog = false } } }
                }
            }
        }
        .sheet(item: $exportItem) { item in ShareSheet(items: [item.url]) }
        .alert(T("export.failed"), isPresented: $exportFailed) { Button(T("common.ok")) {} }
        .confirmationDialog(T("shelf.move"), isPresented: $showShelf, titleVisibility: .visible) {
            ForEach(Valuation.shelves(of: collection).filter { $0 != find.shelf }, id: \.self) { name in
                Button(name) { find.shelf = name; save() }
            }
            Button(T("shelf.new")) { newShelf = ""; showNewShelf = true }
            if !find.shelf.isEmpty {
                Button(T("shelf.remove"), role: .destructive) { find.shelf = ""; save() }
            }
        }
        .alert(T("shelf.new.title"), isPresented: $showNewShelf) {
            TextField(T("shelf.new.field"), text: $newShelf)
            Button(T("common.save")) {
                let name = newShelf.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { find.shelf = String(name.prefix(40)); save() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("shelf.new.message"))
        }
        .sheet(isPresented: $showRefine) {
            RefineSheet(find: find) { save() }
        }
        .sheet(isPresented: $showAsk, onDismiss: save) {
            AskSheet(find: find)
        }
        .alert(T("acq.enter.title"), isPresented: $showPaid) {
            TextField(T("acq.enter.field"), text: $paidText).keyboardType(.decimalPad)
            Button(T("common.save")) {
                find.paidPrice = max(Double(paidText.replacingOccurrences(of: ",", with: ".")) ?? 0, 0)
                save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("acq.enter.message"))
        }
        .alert(T("appraisal.enter.title"), isPresented: $showAppraisal) {
            TextField(T("appraisal.enter.field"), text: $appraisalText).keyboardType(.decimalPad)
            Button(T("common.save")) {
                find.appraisedValue = max(Double(appraisalText.replacingOccurrences(of: ",", with: ".")) ?? 0, 0)
                if find.appraisedValue > 0 { find.stage = max(find.stage, .appraised) }
                save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("appraisal.enter.message"))
        }
        .confirmationDialog(T("decision.title"), isPresented: $showDecision, titleVisibility: .visible) {
            ForEach(FindDecision.allCases) { decision in
                Button(decision.title) {
                    find.decision = decision
                    find.stage = .decided
                    save()
                }
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(find)
                try? context.save()
                dismiss()
            }
        }
    }

    /// Frage zum Stück stellen (Pflege, Verkauf, Marke, Nachbau …), mit Verlauf.
    private var askCard: some View {
        Button { showAsk = true } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "bubble.left.and.text.bubble.right.fill")
                    .font(.title2).foregroundStyle(theme.accent).frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("ask.card.title")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                    Text(find.questions.last.map { T("ask.card.last", $0.question) } ?? T("ask.card.body"))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading).lineLimit(2)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .padding(16)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("ask.card.body"))
    }

    /// Eigenes Wissen eintragen und neu einschätzen (z. B. Marke auf dem Boden gelesen, Maße gemessen).
    private var refineCard: some View {
        Button { showRefine = true } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "pencil.and.list.clipboard")
                    .font(.title2).foregroundStyle(AppRecipe.brass).frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("refine.card.title")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.primary)
                    Text(find.ownerFacts.isEmpty ? T("refine.card.body") : T("refine.card.done", find.ownerFacts))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .padding(16)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("refine.card.body"))
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 96)
            VStack(alignment: .leading, spacing: 6) {
                Text(find.title).font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
                if let analysis = find.analysis {
                    Text(analysis.period.label).font(theme.font(.subheadline)).italic().foregroundStyle(.secondary)
                    if find.appraisedValue > 0 {
                        Text(T("detail.appraised", Money.format(find.appraisedValue, currency: analysis.value.normalized.currency)))
                            .font(theme.font(.headline, weight: .bold)).foregroundStyle(theme.accent)
                    } else if find.checkedValue > 0 {
                        Text(T("detail.checked", Money.format(find.checkedValue, currency: analysis.value.normalized.currency)))
                            .font(theme.font(.headline, weight: .bold)).foregroundStyle(theme.accent)
                    } else if Valuation.isUndetermined(analysis) {
                        Label(T("row.undetermined"), systemImage: "questionmark.circle.fill")
                            .font(theme.font(.headline, weight: .semibold)).foregroundStyle(.orange)
                    } else {
                        ValueRange(estimate: analysis.value, large: false)
                    }
                }
                StageLabel(find: find)
                if !find.shelf.isEmpty {
                    Label(T("shelf.label", find.shelf), systemImage: "books.vertical")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: Fahrplan

    private func steps(proxy: ScrollViewProxy) -> [RoadmapStep] {
        let stage = Valuation.stage(of: find)
        let scrollToList = { withAnimation { proxy.scrollTo("checklist", anchor: .top) } }
        let checks = find.analysis?.checklist.count ?? 0
        let done = find.analysis?.checklist.filter { find.checked.contains($0.id) }.count ?? 0
        return [
            RoadmapStep(id: "estimated", title: T("step.estimated"), detail: T("step.estimated.d"), state: .done),
            RoadmapStep(id: "checked", title: T("step.checked"), detail: T("step.checked.d", done, checks),
                        state: stageState(.checked, stage),
                        actionTitle: T("step.checked.action"), action: scrollToList),
            RoadmapStep(id: "documented", title: T("step.documented"),
                        detail: T("step.documented.d", find.evidence.count, Valuation.evidenceNeeded(find)),
                        state: stageState(.documented, stage),
                        actionTitle: T("step.documented.action"), action: scrollToList,
                        secondaryTitle: T("step.skip"), secondaryAction: { find.stage = max(find.stage, .documented); save() }),
            RoadmapStep(id: "appraised", title: T("step.appraised"), detail: T("step.appraised.d"),
                        state: stageState(.appraised, stage),
                        actionTitle: T("step.appraised.action"), action: {
                            appraisalText = ""
                            showAppraisal = true
                        },
                        secondaryTitle: T("step.skip"), secondaryAction: { find.stage = max(find.stage, .appraised); save() }),
            RoadmapStep(id: "decided", title: find.decision?.title ?? T("step.decided"), detail: T("step.decided.d"),
                        state: stageState(.decided, stage),
                        actionTitle: T("step.decided.action"), action: { showDecision = true })
        ]
    }

    /// Ein Schritt ist "aktuell", wenn die vorige Stufe erreicht ist; erledigt, wenn die Stufe selbst erreicht ist.
    private func stageState(_ step: FindStage, _ stage: FindStage) -> RoadmapStep.Status {
        if stage >= step { return .done }
        if stage.rawValue == step.rawValue - 1 { return .current }
        return .upcoming
    }

    // MARK: Merkmal-Checkliste

    private func checklist(_ analysis: AntiqueAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            CatalogHeading(T("detail.checklist"))
            Text(T("detail.checklist.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            ForEach(analysis.checklist) { item in
                CheckRow(item: item, find: find, onChange: save)
            }
            if analysis.checklist.isEmpty {
                Text(T("detail.checklist.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
        }
    }

    private var fleaInfo: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("detail.flea"), systemImage: "cart.fill").font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
                let currency = find.analysis?.value.normalized.currency ?? "EUR"
                KeyValueRow(T("detail.flea.asking"), value: Money.format(find.askingPrice, currency: currency))
                KeyValueRow(T("detail.flea.paid"), value: find.paidPrice > 0 ? Money.format(find.paidPrice, currency: currency) : T("detail.flea.notBought"))
            }
        }
    }

    /// Erwerb: Kaufpreis (auch 0 für Erbstücke) und Datum der Erfassung; getrennt von Schätzung und Gutachten.
    private var acquisition: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("acq.title"), systemImage: "doc.text.fill")
                    .font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
                let currency = find.analysis?.value.normalized.currency ?? "EUR"
                KeyValueRow(T("acq.paid"), value: find.paidPrice > 0 ? Money.format(find.paidPrice, currency: currency) : T("acq.none"))
                KeyValueRow(T("acq.added"), value: find.createdAt.formatted(date: .abbreviated, time: .omitted))
                Button(find.paidPrice > 0 ? T("acq.change") : T("acq.enter")) {
                    paidText = find.paidPrice > 0 ? String(Int(find.paidPrice.rounded())) : ""
                    showPaid = true
                }
                .font(theme.font(.subheadline, weight: .semibold))
            }
        }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 8) {
            CatalogHeading(T("detail.notes"))
            TextField(T("detail.notes.placeholder"), text: $find.notes, axis: .vertical)
                .lineLimit(2...6)
                .font(theme.font(.body))
                .padding(12)
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .onSubmit(save)
        }
    }

    private func save() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
    }
}

/// Ein Merkmal: abhaken, Hinweis lesen, Belegfoto anhängen.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let item: CheckItem
    @Bindable var find: Find
    let onChange: () -> Void

    @State private var pick: PhotosPickerItem?
    @State private var expanded = false

    private var isChecked: Bool { find.checked.contains(item.id) }

    var body: some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    Button {
                        Haptics.tick()
                        var set = find.checked
                        if isChecked { set.remove(item.id) } else { set.insert(item.id) }
                        find.checked = set
                        onChange()
                    } label: {
                        Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                            .font(.title2)
                            .foregroundStyle(isChecked ? theme.accent : .secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isChecked ? T("check.uncheck") : T("check.check"))
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.title).font(theme.font(.headline, weight: .semibold))
                                .strikethrough(isChecked, color: .secondary)
                            Spacer(minLength: 4)
                            CheckStatusIcon(status: item.status)
                        }
                        Label(item.place, systemImage: "location.magnifyingglass")
                            .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if expanded {
                            Text(item.why).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                        }
                        Button(expanded ? T("check.less") : T("check.why")) { withAnimation { expanded.toggle() } }
                            .font(theme.font(.footnote, weight: .semibold))
                            .tint(theme.accent)
                    }
                }
                evidence
            }
        }
        .onChange(of: pick) { _, newValue in
            guard let newValue else { return }
            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self),
                   let image = ImagePrep.downsampled(data: data, maxSide: 1600),
                   let jpeg = ImagePrep.resized(image, maxSide: 1400).jpegData(compressionQuality: 0.75) {
                    var all = find.evidence
                    all[item.id] = jpeg
                    find.evidence = all
                    onChange()
                }
                pick = nil
            }
        }
    }

    @ViewBuilder
    private var evidence: some View {
        HStack(spacing: 12) {
            if let data = find.evidence[item.id], let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityLabel(T("check.photo.saved"))
                Button(role: .destructive) {
                    var all = find.evidence
                    all[item.id] = nil
                    find.evidence = all
                    onChange()
                } label: {
                    Label(T("check.photo.remove"), systemImage: "trash").font(theme.font(.footnote))
                }
            } else {
                PhotosPicker(selection: $pick, matching: .images) {
                    Label(T("check.photo.add"), systemImage: "camera.on.rectangle")
                        .font(theme.font(.footnote, weight: .semibold))
                }
                .tint(theme.accent)
            }
            Spacer()
        }
        .padding(.leading, 40)
    }
}

/// Die vollständige Einschätzung zum Nachlesen (wie direkt nach dem Foto).
struct CatalogSheet: View {
    @Environment(\.theme) private var theme
    let analysis: AntiqueAnalysis

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(analysis.object.title).font(theme.heading(.title2))
                Text(analysis.period.label).font(theme.font(.headline)).italic().foregroundStyle(.secondary)
                if analysis.period.yearTo > 0 { EraBar(period: analysis.period) }
                if let identification = analysis.identification { IdentityNote(identification: identification) }
                AlternativesNote(alternatives: analysis.alternatives ?? [])
                CatalogHeading(T("result.value"))
                ValueRange(estimate: analysis.value)
                ValueEvidence(analysis: analysis)
                MarksSection(marks: analysis.marks)
                AuthenticityCard(risk: analysis.reproductionRisk, signals: analysis.authenticitySignals)
                ConditionCard(condition: analysis.condition)
                CatalogHeading(T("result.advice"))
                KeyValueRow(T("result.channel"), value: analysis.selling.channelTitle, systemImage: "arrow.triangle.branch")
                ForEach(analysis.careTips, id: \.self) { tip in
                    Label(tip, systemImage: "hand.raised.fill").font(theme.font(.subheadline))
                }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .screenBackground()
        .navigationTitle(T("detail.catalog"))
        .navigationBarTitleDisplayMode(.inline)
    }
}


/// Leitbild-Abgleich 16.12.2026: Rückfrage „Passt die Spanne?“ wie beim Marktführer, aber nur für den Besitzer selbst:
/// die Antwort bleibt auf dem iPhone und wird nirgends hingeschickt. Bei „Nein“ führt sie zu den verkauften Vergleichsstücken.
struct PlausibilityRow: View {
    @Environment(\.theme) private var theme
    @Binding var feedback: String
    let onChange: () -> Void
    let onCompare: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch feedback {
            case "yes":
                Label(T("plaus.yes.done"), systemImage: "checkmark.circle")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            case "no":
                Text(T("plaus.no.done")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plaus.compare"), action: onCompare).font(theme.font(.footnote, weight: .semibold))
            default:
                Text(T("plaus.question")).font(theme.font(.subheadline, weight: .semibold))
                HStack(spacing: 10) {
                    Button(T("plaus.yes")) { set("yes") }.buttonStyle(.bordered)
                    Button(T("plaus.no")) { set("no") }.buttonStyle(.bordered)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private func set(_ value: String) {
        feedback = value
        onChange()
    }
}
