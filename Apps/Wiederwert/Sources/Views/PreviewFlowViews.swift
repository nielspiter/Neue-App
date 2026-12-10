import SwiftUI
import SwiftData
import PhotoCore

// WW-0212: Ansichten der Vorschau-Punkte (ab Werk aus). Dünn: Daten aus BoerseDrafts, AfterEditList, EarningsLedger.

/// Liste der Sachen mit vorbereiteten Anzeigen; Tipp öffnet „Anzeige je Börse“.
struct AdReviewListSheet: View {
    let items: [ClosetItem]
    @Environment(\.dismiss) private var dismiss

    private var withAds: [ClosetItem] {
        items.filter { item in !item.stage.isSold && Boerse.ID.allCases.contains { item.draft(on: $0) != nil } }
    }

    var body: some View {
        NavigationStack {
            List {
                if withAds.isEmpty {
                    Text(T("ads.none")).fixedSize(horizontal: false, vertical: true)
                }
                ForEach(withAds) { item in
                    NavigationLink {
                        AdReviewView(item: item)
                    } label: {
                        Text(verbatim: Selling.safeTitle(of: item)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .navigationTitle(T("ads.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
    }
}

/// „Anzeige je Börse prüfen und ändern“ nach dem Entwurf „Reiter und Formular“ (Platz 1): oben die Börsen, darunter die Felder
/// wie im Formular der Börse, je Feld „Ändern“. Preis heißt „Dein Preis“ mit der groben Orientierung darunter, nie
/// „empfohlen“. „Anzeige bestätigen“ vermerkt die gezeigten Werte als geprüft (WW-0198).
struct AdReviewView: View {
    @Bindable var item: ClosetItem
    /// WW-0213: aus der Einstell-Hilfe geöffnet: diese Börse vorgewählt.
    var start: Boerse.ID? = nil
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.modelContext) private var context
    @State private var selected: Boerse.ID?
    @State private var editing: BoerseField?
    @State private var editText = ""
    @State private var tick = 0

    private var boersen: [Boerse.ID] {
        Boerse.ID.allCases.filter { item.draft(on: $0) != nil || BoerseSetup.load().chosen.contains($0) }
    }

    private func proposal(_ id: Boerse.ID) -> [BoerseStep] {
        BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(),
                              preferences: BoersePreferences.load(for: id), showPrice: showPrice, confirmed: item.confirmedFacts)
    }

    var body: some View {
        let _ = tick
        let available: [Boerse.ID] = boersen
        let preset: Boerse.ID? = start.flatMap { (wanted: Boerse.ID) -> Boerse.ID? in available.contains(wanted) ? wanted : nil }
        let id: Boerse.ID = selected ?? preset ?? available.first ?? Boerse.ID.kleinanzeigen
        let base = proposal(id)
        let draft = item.draft(on: id)
        let shown = BoerseDrafts.applying(base, draft: draft)
        let checked = BoerseDrafts.isChecked(shown, draft: draft)
        List {
            Section {
                Picker(T("ads.boerse"), selection: Binding(get: { id }, set: { selected = $0 })) {
                    ForEach(boersen, id: \.self) { Text(Boerse.find($0).name).tag($0) }
                }
                .adaptiveSegments()
                Label(checked ? T("ads.checked") : T("ads.unchecked"), systemImage: checked ? "checkmark.circle.fill" : "circle")
                    .fixedSize(horizontal: false, vertical: true)
            }
            Section {
                ForEach(shown) { step in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.field == .price ? T("ads.price.yours") : BoerseAssistant.fieldName(step.field))
                            .textRole(.note).foregroundStyle(Color.quietText)
                        Text(step.value).fixedSize(horizontal: false, vertical: true)
                        if step.field == .price, showPrice, let orientation = Selling.orientationRangeText(of: item) {
                            Text(orientation).textRole(.note).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if draft?.overrides[step.field.rawValue] != nil {
                            Text(T("ads.own")).textRole(.note).foregroundStyle(Color.quietText)
                        }
                        Button {
                            editText = step.value
                            editing = step.field
                        } label: {
                            Label(T("ads.edit"), systemImage: "pencil")
                        }
                        .accessibilityLabel(T("ads.edit.a11y", BoerseAssistant.fieldName(step.field)))
                    }
                    .padding(.vertical, 4)
                }
            }
            Section {
                Button {
                    item.setDraft(BoerseDrafts.checking(draft, steps: shown, now: .now), on: id, now: .now)
                    try? context.save()
                    Announce.say(T("ads.checked"))
                    tick += 1
                } label: {
                    Text(T("ads.confirm")).frame(maxWidth: .infinity)
                }
                .disabled(checked || shown.isEmpty)
            } footer: {
                Text(T("ads.confirm.note")).foregroundStyle(Color.quietText)
            }
        }
        .navigationTitle(Selling.safeTitle(of: item))
        .sheet(item: $editing) { field in
            NavigationStack {
                Form {
                    TextField(BoerseAssistant.fieldName(field), text: $editText, axis: .vertical).lineLimit(1...8)
                }
                .navigationTitle(BoerseAssistant.fieldName(field))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { editing = nil } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("prefs.save")) {
                            let updated = BoerseDrafts.overriding(draft, field: field, value: editText, proposal: base)
                            item.setDraft(updated, on: id, now: .now)
                            try? context.save()
                            editing = nil
                            tick += 1
                        }
                    }
                }
            }
        }
    }
}

extension BoerseField: Identifiable {
    var id: String { rawValue }
}

/// „Nach dem Übergeben“ (Entwurf „Liste mit Knopf je Börse“, Platz 1): je Börse Stand mit Herkunft, was sich geändert hat
/// und der Knopf. „Änderung übernehmen“ öffnet die Einstell-Hilfe dieser Börse; „Bei eBay aktualisieren“ nur verbunden.
struct AfterEditCard: View {
    @Bindable var item: ClosetItem
    @AppStorage(Selling.showPriceKey) private var showPrice = true

    var body: some View {
        let rows = AfterEditList.rows(for: item, boersen: BoerseSetup.load().chosen) { id in
            BoerseDrafts.applying(BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(),
                                                        preferences: BoersePreferences.load(for: id), showPrice: showPrice,
                                                        confirmed: item.confirmedFacts),
                                  draft: item.draft(on: id))
        }
        VStack(alignment: .leading, spacing: 12) {
            Text(T("after.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
            ForEach(rows) { row in
                VStack(alignment: .leading, spacing: 4) {
                    Text(row.name).textRole(.bodyStrong)
                    Text(row.standText).textRole(.note).fixedSize(horizontal: false, vertical: true)
                    if !row.detail.isEmpty {
                        Text(row.detail).textRole(.note).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
                    }
                    if let title = row.actionTitle, row.action != .updateViaBoerse {
                        NavigationLink {
                            BoerseAssistantView(boerse: Boerse.find(row.boerse), item: item, confirmed: item.confirmedFacts,
                                                edits: [:], editsOwner: item.id, onlyChanges: row.action == .applyChange)
                        } label: {
                            Text(title)
                        }
                    }
                }
                .accessibilityElement(children: .contain)
                if row.id != rows.last?.id { Divider() }
            }
            Text(T("after.note")).textRole(.note).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

/// „Einnahmen neu“ (Entwurf „Drei Töpfe“, Teil Erlös): Rechnung aus eigenen Angaben, je Börse mit Herkunft, schnellster
/// Verkauf nur mit beiden Zeitpunkten. Der Sparziel-Ring darüber bleibt (Entscheidung des Inhabers steht aus).
struct EarningsLedgerCard: View {
    let ledger: EarningsLedger
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("earn2.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
            Text(T("earn2.total", ledger.soldCount, Money.format(ledger.revenue, currency: currency)))
                .fixedSize(horizontal: false, vertical: true)
            if let average = ledger.averagePerItem {
                Text(T("earn2.average", Money.format(average, currency: currency))).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(ledger.perBoerse, id: \.boerse) { row in
                let name = Boerse.ID(rawValue: row.boerse).map { Boerse.find($0).name } ?? T("earn2.unknownBoerse")
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("earn2.boerse", name, Money.format(row.revenue, currency: currency)))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(row.fromBoerse == row.count ? T("earn2.source.boerse", name)
                         : row.fromBoerse > 0 ? T("earn2.source.mixed", name) : T("earn2.source.user"))
                        .textRole(.note).foregroundStyle(Color.quietText)
                }
                .accessibilityElement(children: .combine)
            }
            if let fastest = ledger.fastest {
                Text(fastest.days == 0 ? T("earn2.fastest.sameDay") : T("earn2.fastest", fastest.days)).fixedSize(horizontal: false, vertical: true)
            }
            Text(T("earn2.note")).textRole(.note).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

/// WW-0214 (Vorschau „Anzeige je Börse“): Schritt „Übergeben“ als Durchlauf über die geprüften, noch nicht übergebenen
/// Anzeigen (`AdQueue.handOver`), eine nach der anderen in der Einstell-Hilfe der Börse, mit „2 von 5“. Die Reihenfolge wird
/// beim Öffnen festgelegt, damit sie sich beim Übergeben nicht verschiebt.
struct HandOverQueueSheet: View {
    let items: [ClosetItem]
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dismiss) private var dismiss
    @State private var queue: [BoardCell]?
    @State private var position = 0

    var body: some View {
        NavigationStack {
            Group {
                if let queue, queue.indices.contains(position),
                   let item = items.first(where: { $0.id == queue[position].itemID }) {
                    let progress = AdQueue.progress(.handOver, position: position, total: queue.count)
                    BoerseAssistantView(boerse: Boerse.find(queue[position].boerse), item: item, confirmed: item.confirmedFacts,
                                        edits: [:], editsOwner: item.id, remembersChoice: false)
                        .id(queue[position])
                        .onAppear { Announce.sayAfterTransition(progress) }
                        .safeAreaInset(edge: .bottom) {
                            VStack(spacing: 4) {
                                Text(progress).textRole(.note).foregroundStyle(Color.quietText)
                                Button {
                                    if let next = AdQueue.next(after: position, total: queue.count) { position = next } else { dismiss() }
                                } label: {
                                    Text(position + 1 < queue.count ? T("board.next") : T("board.finish"))
                                }
                                .buttonStyle(SurfacePrimaryButtonStyle())
                            }
                            .padding(16)
                            .background(ToneContrast.barBackground(surfaceOn: true))
                        }
                } else if queue != nil {
                    List {
                        Text(T("handover.queue.none")).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .navigationTitle(T("handover.queue.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .onAppear {
            guard queue == nil else { return }
            let setup = BoerseSetup.load()
            queue = AdQueue.make(.handOver, items: items) { item, id in
                item.adIsChecked(boerse: Boerse.find(id), setup: setup, showPrice: showPrice)
            }
        }
    }
}
