import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Ein Stück in der Sammlung: Fahrplan, Merkmal-Checkliste mit Belegfotos, Gutachten, Entscheidung, Mappe zum Teilen.
struct FindDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var find: Find

    /// Gewählter Zustand im Vergleich; leer = Zustand vom Foto.
    @State private var stage = ""
    @State private var showNextText = false
    @State private var checksOpen = UserDefaults.standard.string(forKey: "shotScroll") == "cards"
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
    @State private var showRename = false
    @State private var newTitle = ""
    @State private var showAssign = false
    @State private var exportItem: BackupItem?
    @State private var exportFailed = false
    /// Untere Kante der Seite (Bildschirm-Koordinaten); 0 = noch nicht gemessen.
    @State private var unten: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityVoiceOverEnabled) private var liestVor
    @Query(filter: #Predicate<Find> { $0.inCollection == true }) private var collection: [Find]
    @Query(sort: \Heir.createdAt) private var heirs: [Heir]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    if find.beispiel { BeispielHinweis(text: T("example.note")) }
                    if !find.beispiel, !gefunden.isEmpty {
                        KlaerungBlock(gefunden: gefunden, freigabe: Binding(get: { find.klaerungRaw }, set: { find.klaerungRaw = $0; save() }))
                    }
                    nextStep(proxy: proxy)
                    sections(proxy: proxy)
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 36)
            }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotScroll cards`, `-shotAsk YES`, `-shotInquiry YES`.
                if UserDefaults.standard.string(forKey: "shotScroll") == "cards" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { proxy.scrollTo("checklist", anchor: .top) }
                }
                if UserDefaults.standard.bool(forKey: "shotAsk") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showAsk = true }
                }
                if UserDefaults.standard.bool(forKey: "shotInquiry") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showNextText = true }
                }
            }
        }
        .background {
            GeometryReader { geo in
                let kante = geo.frame(in: .global).maxY
                Color.clear.onChange(of: kante, initial: true) { _, neu in unten = neu }
            }
        }
        // Unten läuft offener Text weich aus; eine Zeile, die nicht mehr ganz passt, fehlt ganz (`zeileDa`).
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [Inv.paper.opacity(0), Inv.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: 14).allowsHitTesting(false)
        }
        .background(Inv.paper.ignoresSafeArea())
        .sheet(isPresented: $showNextText) {
            if let analysis = find.analysis {
                NextStepPreview(analysis: analysis, ownerFacts: find.ownerFacts, klaerung: klaerung, inquiry: Valuation.appraisalAdvised(analysis))
            }
        }
        .solidHeader()
        .navigationTitle(T("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showCatalog = true } label: { Label(T("detail.catalog"), systemImage: "doc.text.magnifyingglass") }
                    ShareLink(item: Valuation.dossier(for: find), subject: Text(find.title)) {
                        Label(T("detail.share"), systemImage: "square.and.arrow.up")
                    }
                    Button {
                        if let url = PDFReport.piece(find) { exportItem = BackupItem(url: url) } else { exportFailed = true }
                    } label: { Label(T("export.pdf"), systemImage: "doc.richtext") }
                    Button { newTitle = find.title; showRename = true } label: { Label(T("detail.rename"), systemImage: "pencil") }
                    Button { showShelf = true } label: { Label(T("shelf.move"), systemImage: "books.vertical") }
                    if !find.inCollection {
                        Button { find.inCollection = true; save() } label: { Label(T("detail.addToCollection"), systemImage: "building.columns") }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    MehrZeichen()
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .sheet(isPresented: $showCatalog) {
            if let analysis = find.analysis {
                NavigationStack {
                    CatalogSheet(analysis: analysis, klaerung: klaerung)
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showCatalog = false } } }
                }
            }
        }
        .sheet(item: $exportItem, onDismiss: Ablage.clear) { item in ShareSheet(items: [item.url]) }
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
        .alert(T("detail.rename"), isPresented: $showRename) {
            TextField(T("detail.rename.field"), text: $newTitle)
            Button(T("common.save")) {
                let name = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { find.title = String(name.prefix(120)); save() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $showAssign) {
            AssignSheet(item: Teilung.item(find), people: Teilung.people(heirs)) { heir, wishes in
                find.heirRaw = heir
                find.wishRaw = wishes.joined(separator: ",")
                return context.sichernOderMelden()
            }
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
                find.paidPrice = SoldItems.parse(paidText)
                save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("acq.enter.message"))
        }
        .alert(T("appraisal.enter.title"), isPresented: $showAppraisal) {
            TextField(T("appraisal.enter.field"), text: $appraisalText).keyboardType(.decimalPad)
            Button(T("common.save")) {
                Valuation.setAppraisal(SoldItems.parse(appraisalText), for: find)
                save()
            }
            if find.appraisedValue > 0 {
                Button(T("appraisal.remove"), role: .destructive) { Valuation.setAppraisal(0, for: find); save() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("appraisal.enter.message"))
        }
        .confirmationDialog(T("decision.title"), isPresented: $showDecision, titleVisibility: .visible) {
            ForEach(FindDecision.allCases) { decision in
                Button(decision.title) {
                    Valuation.setDecision(decision, for: find)
                    save()
                }
            }
            if find.decision != nil {
                Button(T("decision.undo"), role: .destructive) { Valuation.setDecision(nil, for: find); save() }
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(find)
                context.sichernOderMelden()
                dismiss()
            }
        }
    }

    private var gefunden: [Klaerung.Befund] { Klaerung.gefunden(find) }
    private var klaerung: [Klaerung] { find.beispiel ? [] : Klaerung.fuer(find) }

    /// Wert und Stück auf dem Brett wie im Ergebnis. Ein eigener Wert ersetzt die Schätzung.
    @ViewBuilder
    private var header: some View {
        let wert = Stueckwert.von(find)
        if let analysis = find.analysis, !wert.eigen, wert.betrag {
            Wertblock(analysis: analysis, foto: StueckFoto(find: find), titel: find.title, stage: Binding(
                get: { stage.isEmpty ? Valuation.conditionStage(analysis.condition) : stage },
                set: { stage = $0 }
            ))
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Festwert(titel: find.title, wert: wert, foto: StueckFoto(find: find))
                if find.analysis == nil {
                    Text(T("mw.detail.broken")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                }
            }
        }
    }

    /// Genau ein nächster Schritt als Knopf.
    @ViewBuilder
    private func nextStep(proxy: ScrollViewProxy) -> some View {
        if find.beispiel {
            Button(T("refine.run")) { showRefine = true }.buttonStyle(.haupt)
        } else {
            stufenknopf(proxy: proxy)
        }
    }

    @ViewBuilder
    private func stufenknopf(proxy: ScrollViewProxy) -> some View {
        switch Valuation.stage(of: find) {
        case .estimated, .checked:
            let done = Valuation.stage(of: find) == .checked
            Button(done ? T("step.documented.action") : (Valuation.nextCheck(find)?.title ?? T("next.checkAll"))) {
                checksOpen = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { withAnimation { proxy.scrollTo("checklist", anchor: .top) } }
            }
            .buttonStyle(.haupt)
        case .documented:
            Button(T("step.appraised.action"), action: enterAppraisal).buttonStyle(.haupt)
        case .appraised:
            Button(T("step.decided.action")) { showDecision = true }.buttonStyle(.haupt)
        case .decided:
            EmptyView()
        }
    }

    /// Alles Weitere als Zeilen: aufklappen oder öffnen, immer nur ein Thema.
    private func sections(proxy: ScrollViewProxy) -> some View {
        let kante = typeSize.isAccessibilitySize || liestVor ? 0 : unten
        return VStack(spacing: 0) {
            Rectangle().fill(Inv.line).frame(height: 1)
            Group { zeilen(proxy: proxy) }
                .visualEffect { inhalt, geo in inhalt.opacity(Self.zeileDa(geo.frame(in: .global), bis: kante)) }
        }
    }

    /// 1, sobald die Zeile über `kante` ganz zu sehen ist, sonst 0; bei aufgeklapptem Inhalt zählt nur ihr Kopf. `kante` 0 = immer sichtbar.
    nonisolated static func zeileDa(_ zeile: CGRect, bis kante: CGFloat, kopf: CGFloat = 60) -> Double {
        guard kante > 0 else { return 1 }
        let fehlt = zeile.minY + min(zeile.height, kopf) - kante
        return Double(min(max(1 - fehlt / 6, 0), 1))
    }

    @ViewBuilder
    private func zeilen(proxy: ScrollViewProxy) -> some View {
        if let analysis = find.analysis, !find.beispiel {
            InvFach(title: T("detail.checklist"), detail: checkCount(analysis), open: $checksOpen) { checklist(analysis) }
                .id("checklist")
            Button { showAsk = true } label: {
                InvZeile(title: T("ask.card.title"), detail: find.questions.isEmpty ? "" : "\(find.questions.count)")
            }
            .buttonStyle(.plain)
            Button { showRefine = true } label: { InvZeile(title: T("refine.card.title")) }.buttonStyle(.plain)
            if let metall = Valuation.metalHint(analysis) { StatusPunkt(text: metall, color: Inv.stamp).padding(.vertical, 12) }
            InvAbschnitt(title: T("sold.heading")) {
                if find.appraisedValue <= 0, find.checkedValue <= 0, !Valuation.isUndetermined(analysis) {
                    PlausibilityRow(feedback: $find.valueFeedback, onChange: save)
                }
                SoldItemsBox(analysis: analysis, checkedValue: $find.checkedValue, onChange: save, zeigtVerkaeufe: klaerung.isEmpty)
            }
            if !Valuation.isUndetermined(analysis), klaerung.isEmpty {
                Button { showNextText = true } label: {
                    InvZeile(title: Valuation.appraisalAdvised(analysis) ? T("inquiry.button") : T("listing.button"))
                }
                .buttonStyle(.plain)
            }
        }
        if !find.morePhotos.isEmpty {
            InvAbschnitt(title: T("photos.more")) { WeitereFotos(fotos: $find.morePhotos, onChange: save) }
        }
        if !find.beispiel {
            InvAbschnitt(title: T("detail.plan"), detail: Valuation.stageText(find)) { RoadmapView(steps: steps(proxy: proxy)) }
        }
        // Eingetragenes bleibt änderbar: Gutachten und Entscheidung lassen sich berichtigen oder zurücknehmen.
        if find.appraisedValue > 0 {
            Button(action: enterAppraisal) {
                InvZeile(title: T("row.appraised"), detail: Geld.format(find.appraisedValue, currency: currency))
            }
            .buttonStyle(.plain)
        }
        if let decision = find.decision {
            Button { showDecision = true } label: { InvZeile(title: T("decision.row"), detail: decision.title) }.buttonStyle(.plain)
        }
        if !heirs.isEmpty, !find.beispiel, find.inCollection, find.decision != .sold {
            Button { showAssign = true } label: {
                InvZeile(title: T("split.who.gets"), detail: heirs.first { $0.id.uuidString == find.heirRaw }?.name ?? T("split.nobody"))
            }
            .buttonStyle(.plain)
        }
        InvAbschnitt(title: find.isFleaFind ? T("detail.flea") : T("acq.title")) {
            if find.isFleaFind { fleaInfo } else { acquisition }
        }
        InvAbschnitt(title: T("detail.notes"), startsOpen: !find.notes.isEmpty) { notes }
        Button { showShelf = true } label: { InvZeile(title: T("shelf.move"), detail: find.shelf) }.buttonStyle(.plain)
    }

    private func checkCount(_ analysis: AntiqueAnalysis) -> String {
        let done = analysis.checklist.filter { find.checked.contains($0.id) }.count
        return "\(done)/\(analysis.checklist.count)"
    }

    // MARK: Fahrplan

    private func steps(proxy: ScrollViewProxy) -> [RoadmapStep] {
        let stage = Valuation.stage(of: find)
        let scrollToList = {
            checksOpen = true
            withAnimation { proxy.scrollTo("checklist", anchor: .top) }
        }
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
                        actionTitle: T("step.appraised.action"), action: enterAppraisal,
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
        VStack(alignment: .leading, spacing: 0) {
            Text(analysis.checklist.isEmpty ? T("detail.checklist.empty") : T("detail.checklist.hint"))
                .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(analysis.checklist) { item in
                CheckRow(item: item, find: find, onChange: save)
            }
            if !find.looseEvidence.isEmpty {
                Text(T("check.photo.loose")).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                ForEach(find.looseEvidence, id: \.self) { key in EvidencePhoto(find: find, key: key, onChange: save) }
            }
        }
    }

    private var currency: String { find.analysis?.value.normalized.currency ?? "EUR" }

    private var fleaInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            KeyValueRow(T("detail.flea.asking"), value: Geld.format(find.askingPrice, currency: currency))
            KeyValueRow(T("detail.flea.paid"), value: find.paidPrice > 0 ? Geld.format(find.paidPrice, currency: currency) : T("detail.flea.notBought"))
            InvLink(title: find.paidPrice > 0 ? T("acq.change") : T("acq.enter"), action: enterPaid)
        }
    }

    /// Erwerb: Kaufpreis (auch 0 für Erbstücke) und Datum der Erfassung; getrennt von Schätzung und Gutachten.
    private var acquisition: some View {
        VStack(alignment: .leading, spacing: 10) {
            KeyValueRow(T("acq.paid"), value: find.paidPrice > 0 ? Geld.format(find.paidPrice, currency: currency) : T("acq.none"))
            KeyValueRow(T("acq.added"), value: find.createdAt.formatted(Datum.stil.day().month().year()))
            InvLink(title: find.paidPrice > 0 ? T("acq.change") : T("acq.enter"), action: enterPaid)
        }
    }

    private func enterAppraisal() {
        appraisalText = find.appraisedValue > 0 ? Money.plain(find.appraisedValue) : ""
        showAppraisal = true
    }

    private func enterPaid() {
        paidText = find.paidPrice > 0 ? Money.plain(find.paidPrice) : ""
        showPaid = true
    }

    private var notes: some View {
        Notizfeld(platzhalter: T("detail.notes.placeholder"), text: find.notes) { neu in
            guard find.modelContext != nil else { return }
            find.notes = neu
            context.sichernOderMelden(behalten: true)
        }
        .lineLimit(3...8)
        .padding(14)
        .background(Inv.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func save() {
        guard context.sichernOderMelden(behalten: true) else { return }
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
    }
}

/// Ein Merkmal: abhaken, Hinweis lesen, Belegfoto anhängen.
struct CheckRow: View {
    let item: CheckItem
    @Bindable var find: Find
    let onChange: () -> Void

    @State private var pick: PhotosPickerItem?
    @State private var fotoFehlt = false
    @State private var expanded = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isChecked: Bool { find.checked.contains(item.id) }

    /// Haken, Name mit einer Zeile, wo man nachsieht, rechts Kamera oder Belegfoto. Warum es wichtig ist, steht nach einem Tippen darunter.
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 0) {
                haken
                Button { withAnimation(.easeOut(duration: 0.2)) { expanded.toggle() } } label: { text }
                    .buttonStyle(.plain)
                    .accessibilityHint(expanded ? T("check.less") : T("check.why"))
                beleg
            }
            if expanded {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.why).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if find.evidence[item.id] != nil { EvidencePhoto(find: find, key: item.id, onChange: onChange) }
                }
                .padding(.leading, 36)
            }
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .onChange(of: pick) { _, newValue in
            guard let newValue else { return }
            Task {
                let data = try? await newValue.loadTransferable(type: Data.self)
                let image = data.flatMap { ImagePrep.downsampled(data: $0, maxSide: 1600) }
                let jpeg = image.flatMap { ImagePrep.resized($0, maxSide: 1400).jpegData(compressionQuality: 0.75) }
                pick = nil
                // Während des Ladens gelöscht: nichts mehr anhängen.
                guard !find.isDeleted, find.modelContext != nil else { return }
                guard let jpeg else {
                    fotoFehlt = true
                    return
                }
                var all = find.evidence
                all[item.id] = jpeg
                find.evidence = all
                onChange()
            }
        }
        .alert(T("check.photo.failed"), isPresented: $fotoFehlt) { Button(T("common.ok")) {} }
    }

    private var haken: some View {
        Button {
            Haptics.tick()
            var set = find.checked
            if isChecked { set.remove(item.id) } else { set.insert(item.id) }
            find.checked = set
            onChange()
        } label: {
            Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 24))
                .foregroundStyle(isChecked ? Inv.stamp : Inv.blue)
                .frame(width: 24, height: 24)
                // Sichtbar 24 pt mit 12 pt Abstand, zu treffen auf 44 pt Höhe und bis an den Text.
                .frame(width: 36, height: 44, alignment: .topLeading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel((isChecked ? T("check.uncheck") : T("check.check")) + ": " + item.title)
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(isChecked ? Inv.blue : Inv.ink)
            Text(item.place).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
        }
        // Zusammengeklappt höchstens zwei Zeilen je Text, damit alle Merkmale auf einen Bildschirm passen; nach dem Tippen steht alles da.
        .lineLimit(expanded || typeSize.isAccessibilitySize ? nil : 2)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    /// Ein Zeichen je Zeile: Kamera, solange kein Belegfoto da ist, danach das Foto selbst (Tippen zeigt es mit „Foto entfernen“).
    @ViewBuilder
    private var beleg: some View {
        if let data = find.evidence[item.id], let image = UIImage(data: data) {
            Button { withAnimation(.easeOut(duration: 0.2)) { expanded = true } } label: {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("check.photo.saved") + ": " + item.title)
        } else {
            PhotosPicker(selection: $pick, matching: .images) {
                Image(systemName: "camera").font(.system(size: 22)).foregroundStyle(Inv.stamp)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel(T("check.photo.add") + ": " + item.title)
        }
    }
}

/// Mehrzeiliges Feld für eigene Notizen. Der Text gilt erst, wenn das Feld verlassen wird: Beim Tippen soll kein Hinweis aufblitzen, der sich
/// auf ein halbes Wort bezieht. Verlassen heißt auch: Seite zu, Zeile zugeklappt oder App im Hintergrund.
struct Notizfeld: View {
    @Environment(\.scenePhase) private var phase
    let platzhalter: String
    let text: String
    let uebernehmen: (String) -> Void
    @State private var entwurf: String
    /// Zuletzt übernommener Text.
    @State private var stand: String
    @FocusState private var aktiv: Bool

    init(platzhalter: String, text: String, uebernehmen: @escaping (String) -> Void) {
        self.platzhalter = platzhalter
        self.text = text
        self.uebernehmen = uebernehmen
        _entwurf = State(initialValue: text)
        _stand = State(initialValue: text)
    }

    var body: some View {
        TextField(platzhalter, text: $entwurf, axis: .vertical)
            .font(InvFont.text(17))
            .focused($aktiv)
            .onChange(of: aktiv) { _, jetzt in if !jetzt { sichern() } }
            .onChange(of: phase) { _, neu in if neu != .active { sichern() } }
            .onChange(of: text) { _, neu in
                guard !aktiv else { return }
                entwurf = neu
                stand = neu
            }
            .onDisappear(perform: sichern)
    }

    private func sichern() {
        guard entwurf != stand else { return }
        stand = entwurf
        uebernehmen(entwurf)
    }
}

/// Ein Belegfoto mit Knopf zum Entfernen.
struct EvidencePhoto: View {
    @Bindable var find: Find
    let key: String
    let onChange: () -> Void

    var body: some View {
        if let data = find.evidence[key], let image = UIImage(data: data) {
            HStack(spacing: 12) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityLabel(T("check.photo.saved"))
                Button(role: .destructive) {
                    var all = find.evidence
                    all[key] = nil
                    find.evidence = all
                    onChange()
                } label: {
                    Text(T("check.photo.remove")).font(InvFont.text(15, relativeTo: .subheadline))
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 6)
        }
    }
}

/// Die vollständige Einschätzung zum Nachlesen: alles, was im Ergebnis bewusst nicht auf dem ersten Bild steht.
struct CatalogSheet: View {
    let analysis: AntiqueAnalysis
    /// Mit den eigenen Angaben des Besitzers ermittelt; steht etwas darin, gibt es keinen Verkaufsweg.
    var klaerung: [Klaerung] = []

    private var byline: String {
        [analysis.object.maker, analysis.object.style, analysis.object.origin, analysis.object.material]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(analysis.object.title).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !byline.isEmpty {
                        Text(byline).font(InvFont.text(17)).foregroundStyle(Inv.blue).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let identification = analysis.identification { IdentityNote(identification: identification) }
                if !analysis.period.label.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        CatalogHeading(T("result.period"))
                        Text(analysis.period.label).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                        if analysis.period.yearTo > 0 { EraBar(period: analysis.period) }
                        if let reason = analysis.periodReason, !reason.isEmpty {
                            Text(T("period.because", reason)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if let rarity = analysis.rarityTitle {
                            KeyValueRow(T("rarity.title"), value: rarity)
                        }
                    }
                }
                if !Valuation.isUndetermined(analysis) {
                    VStack(alignment: .leading, spacing: 10) {
                        CatalogHeading(T("result.value"))
                        WertZahl(estimate: analysis.value, size: 40)
                        ValueEvidence(analysis: analysis)
                    }
                }
                MarksSection(marks: analysis.marks)
                AuthenticityNote(risk: analysis.reproductionRisk, signals: analysis.authenticitySignals)
                AlternativesNote(alternatives: analysis.alternatives ?? [])
                ConditionNote(condition: analysis.condition)
                VStack(alignment: .leading, spacing: 8) {
                    CatalogHeading(T("result.advice"))
                    if !klaerung.isEmpty {
                        KlaerungBlock(arten: klaerung)
                    } else {
                        VerkaufHinweis()
                        if Valuation.ohneVerkaufsweg(analysis) {
                            paragraph(T("clear.sell.open"))
                        } else {
                            KeyValueRow(T("result.channel"), value: analysis.selling.channelTitle)
                        }
                        if !analysis.selling.note.isEmpty { paragraph(analysis.selling.note) }
                    }
                    if let metall = Valuation.metalHint(analysis) { paragraph(metall) }
                    ForEach(analysis.careTips, id: \.self) { paragraph($0) }
                }
                if Valuation.nenntGutachter(analysis, klaerung: klaerung) { AppraisalNote(appraisal: analysis.appraisal) }
                if !analysis.note.isEmpty { paragraph(analysis.note) }
                Text(T("result.disclaimer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Inv.edge)
        }
        .background(Inv.paper.ignoresSafeArea())
        .solidHeader()
        .navigationTitle(T("detail.catalog"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func paragraph(_ text: String) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Rückfrage „Passt die Spanne?“ wie beim Marktführer, aber nur für den Besitzer selbst: Die Antwort bleibt auf dem iPhone.
struct PlausibilityRow: View {
    @Binding var feedback: String
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch feedback {
            case "yes": answer(T("plaus.yes.done"))
            case "no": answer(T("plaus.no.done"))
            default:
                Text(T("plaus.question")).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                KnopfPaar {
                    Button(T("plaus.yes")) { set("yes") }.buttonStyle(.leise)
                    Button(T("plaus.no")) { set("no") }.buttonStyle(.leise)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private func answer(_ text: String) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func set(_ value: String) {
        feedback = value
        onChange()
    }
}
