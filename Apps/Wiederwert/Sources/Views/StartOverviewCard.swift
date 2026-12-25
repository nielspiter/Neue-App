import SwiftUI
import PhotoCore

/// WW-0210 (nur mit `NewFlow.isOn`): Startseite nach dem Entwurf „Zahlenreihe mit Schrittliste“ (Platz 1). Oben vier Zahlen
/// mit Wert (nur aus eigenen Angaben, WW-0196), darunter die fünf Schritte (WW-0199); der Schritt, der dran ist, trägt den
/// Knopf und das Wort „Braucht dich“ (nicht nur Farbe). Dünne Ansicht: Daten aus `StandOverview`, `FlowSteps`, `StartNumbers`.
struct StartOverviewCard: View {
    let overview: StandOverview
    let counts: FlowCounts
    let currency: String
    let showValues: Bool
    let onStep: (FlowStep) -> Void
    /// WW-0223: „Aus der Mediathek wählen“ (Fotos sortieren) beim ersten Schritt, auch wenn noch nichts im Bestand ist.
    var onLibrary: (() -> Void)? = nil
    /// WW-0246: Zeile „Ohne Auswertung: N“ führt zur Liste dieser Sachen.
    var onWithoutAnalysis: (() -> Void)? = nil
    /// WW-0261 (Q3, nur mit `PreviewFlag.earnings`): Wert bei „Verkauft“ unabhängig von der Preis-Orientierung.
    var soldValueAlways = false
    /// WW-0263 (N2, nur mit `PreviewFlag.earnings`): Kachel „Verkauft“ führt zu den Einnahmen (`nil` = nicht antippbar).
    var onSold: (() -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    private var current: FlowStep? { FlowSteps.current(counts) }

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        VStack(alignment: .leading, spacing: 16) {
            // WW-0244: Bei den größten Schriften eine Kachel je Zeile (vorher brachen die Wörter mitten durch).
            LazyVGrid(columns: typeSize.isAccessibilitySize
                      ? [GridItem(.flexible(), alignment: .topLeading)]
                      : [GridItem(.adaptive(minimum: 140), spacing: 12, alignment: .topLeading)], alignment: .leading, spacing: 12) {
                ForEach(StartNumbers.tiles(overview, currency: currency, showValues: showValues, soldValueAlways: soldValueAlways)) { tile in
                    if tile.id == "sold", let onSold {
                        // WW-0263 (N2): ganze Kachel ist die Tippfläche, mit Pfeil und Wort, nicht nur Farbe.
                        Button(action: onSold) {
                            tileContent(tile)
                        }
                        .buttonStyle(.plain)
                    } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: tile.count).textRole(.figure)
                        Text(tile.label).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                        if let value = tile.value {
                            Text(verbatim: value).textRole(.bodyStrong).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    }
                }
            }
            Text(T("flow.numbers.source")).textRole(.note).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            Divider()
            VStack(alignment: .leading, spacing: 4) {
                Text(T("flow.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
                Text(current.map { T("flow.progress", $0.rawValue, FlowStep.allCases.count) } ?? T("flow.done"))
                    .textRole(.note).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
            }
            // WW-0246: Sachen ohne brauchbare Auswertung stehen in keinem Schritt; eine Zeile führt zu ihnen (nur mit N > 0).
            if counts.withoutAnalysis > 0, let onWithoutAnalysis {
                TextButton(T("flow.withoutAnalysis", counts.withoutAnalysis), systemImage: "exclamationmark.circle") {
                    onWithoutAnalysis()
                }
            }
            // WW-0241: Alles erledigt: der nächste Schritt ist die nächste Sache (vorher stand dort kein Knopf).
            if current == nil {
                TextButton(T("flow.done.next"), systemImage: "camera") { onStep(.photos) }
            }
            ForEach(FlowStep.allCases, id: \.self) { step in
                row(step)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    /// WW-0263: Inhalt der antippbaren Kachel „Verkauft“ (gleiche Zeilen wie die übrigen Kacheln, dazu „Zu den Einnahmen“).
    private func tileContent(_ tile: StartNumbers.Tile) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: tile.count).textRole(.figure)
            Text(tile.label).textRole(.note).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            if let value = tile.value {
                Text(verbatim: value).textRole(.bodyStrong).fixedSize(horizontal: false, vertical: true)
            }
            Label(T("flow.stand.sold.open"), systemImage: "arrow.right")
                .textRole(.note).foregroundStyle(SurfaceStyle.current.accentText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func row(_ step: FlowStep) -> some View {
        let isCurrent = step == current
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(verbatim: String(step.rawValue)).textRole(.bodyStrong).frame(minWidth: 24, alignment: .leading)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(StartNumbers.title(step)).textRole(isCurrent ? .bodyStrong : .body)
                        .fixedSize(horizontal: false, vertical: true)
                    // WW-0250: Beim Schritt, der dran ist, steht der Erklärsatz immer (vorher verdrängte die Zahl ihn).
                    if isCurrent {
                        Text(StartNumbers.explanation(step)).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // Bei „Fotos machen“ sagt der Erklärsatz dasselbe wie die Zeile darunter: dann nur einmal.
                    if !(isCurrent && step == .photos) {
                        Text(StartNumbers.detail(step, counts: counts)).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if isCurrent {
                        // WW-0244: helle Akzent-Textfarbe der Oberfläche (fester Akzent auf dunkler Karte nur etwa 2,8:1).
                        Text(T("flow.step.now")).textRole(.note).foregroundStyle(SurfaceStyle.current.accentText.color)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            if isCurrent {
                Button { onStep(step) } label: {
                    Text(StartNumbers.action(step)).frame(maxWidth: .infinity)
                }
                .planPrimaryButton()
                if step == .photos, let onLibrary {
                    TextButton(T("flow.step.photos.library"), systemImage: "photo.on.rectangle") { onLibrary() }
                }
            } else if step == .handOver, counts.toHandOver > 0, PreviewFlag.ads.isOn {
                // WW-0218: Geprüfte Anzeigen lassen sich übergeben, auch wenn noch andere zu prüfen sind.
                TextButton(StartNumbers.action(step), systemImage: "arrow.right") { onStep(step) }
            }
        }
    }
}

/// WW-0210 (nur mit `NewFlow.isOn`): „Welche Sache auf welche Börse?“ nach dem Entwurf „Umschalter und Tafel“ (Platz 1),
/// als Liste statt Raster, damit sie bei größter Schrift und mit VoiceOver bedienbar bleibt. Logik: `BoerseAssignment`.
struct AssignmentSheet: View {
    let items: [ClosetItem]
    let boersen: [Boerse.ID]
    @State private var plan: BoerseAssignment
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    /// WW-0236: Börsen ändern, ohne das Blatt zu verlassen.
    @State private var showSetup = false

    init(items: [ClosetItem], boersen: [Boerse.ID]) {
        self.items = items
        self.boersen = boersen
        _plan = State(initialValue: BoerseAssignment.make(items: items, boersen: boersen))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(T("assign.mode"), selection: Binding(get: { plan.mode }, set: { plan.switchTo($0) })) {
                        Text(T("assign.mode.all")).tag(BoerseAssignment.Mode.allOnAll)
                        Text(T("assign.mode.single")).tag(BoerseAssignment.Mode.individual)
                    }
                    .pickerStyle(.inline)
                }
                Section {
                    Button(T("assign.changeBoersen")) { showSetup = true }
                } footer: {
                    Text(T("assign.boersen.now", plan.boersen.map { Boerse.find($0).name }.joined(separator: ", ")))
                        .foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)  // Lauf 48524352531: als abgeschnitten gemeldet
                }
                if plan.mode == .allOnAll {
                    Section {
                        Text(T("assign.all.summary", items.count, plan.boersen.count))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    ForEach(items) { item in
                        Section {
                            ForEach(plan.boersen, id: \.self) { id in
                                let name = Boerse.find(id).name
                                if plan.alreadyOn[item.id]?.contains(id) == true {
                                    Label(T("board.listed", name), systemImage: "checkmark.seal")
                                        .foregroundStyle(Color.quietText)
                                } else {
                                    let cell = BoardCell(itemID: item.id, boerse: id)
                                    Toggle(name, isOn: Binding(get: { plan.cells.contains(cell) }, set: { _ in plan.toggle(cell) }))
                                }
                            }
                        } header: {
                            Text(Selling.safeTitle(of: item)).foregroundStyle(Color.quietText)
                        }
                    }
                }
                if !plan.incompleteItems.isEmpty {
                    Section {
                        Text(T("assign.incomplete", plan.incompleteItems.count)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .navigationTitle(T("assign.title"))
            .sheet(isPresented: $showSetup) {
                NavigationStack {
                    BoerseSetupView(onFinish: {
                        showSetup = false
                        // Neu aufbauen mit den jetzt gewählten Börsen (Auswahl „Alle auf alle“ von vorn).
                        plan = BoerseAssignment.make(items: items, boersen: BoerseSetup.load().chosen)
                    }, onCancel: { showSetup = false })
                }
                .presentationDetents([.large]).solidSheet()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Group { Button { dismiss() } label: { BarCloseLabel(T("common.close")) } }.barInk() }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 4) {
                    Text(T("assign.ok.hint")).textRole(.note).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                    // WW-0217: Gibt es nichts Neues anzulegen, heißt der Knopf „Fertig“ und schließt nur (kein Knopf ohne Wirkung).
                    let nothingNew = plan.adCount == 0
                    Button {
                        if !nothingNew {
                            let created = plan.confirm(on: items, now: .now)
                            try? context.save()
                            Announce.sayAfterTransition(T("assign.done", created))  // WW-0254: „geschafft“ hörbar
                        }
                        dismiss()
                    } label: {
                        Text(nothingNew ? T("common.done") : T("assign.ok", plan.adCount)).frame(maxWidth: .infinity)
                    }
                    .planPrimaryButton()
                    .disabled(!nothingNew && !plan.canConfirm)
                }
                .padding(16)
                .background(Color(uiColor: .systemBackground))
            }
        }
    }
}

/// WW-0250: „So funktioniert Wiederwert“ im Profil: ein Satz je Schritt und was Wiederwert nicht tut.
struct HowItWorksView: View {
    var body: some View {
        List {
            Section {
                ForEach(FlowStep.allCases, id: \.self) { step in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(StartNumbers.title(step)).textRole(.bodyStrong).fixedSize(horizontal: false, vertical: true)
                        Text(StartNumbers.explanation(step)).fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            Section {
                Text(T("howto.honest")).fixedSize(horizontal: false, vertical: true)
            }
        }
        .navigationTitle(T("howto.title"))
    }
}
