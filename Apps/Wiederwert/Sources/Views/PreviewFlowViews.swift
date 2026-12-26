import SwiftUI
import SwiftData
import PhotoCore

// WW-0212: Ansichten der Vorschau-Punkte (ab Werk aus). Dünn: Daten aus BoerseDrafts, AfterEditList, EarningsLedger.

/// Liste der Sachen mit vorbereiteten Anzeigen; Tipp öffnet „Anzeige je Börse“. WW-0218: oben „Der Reihe nach prüfen“
/// (`AdQueue.check`, „Anzeige 2 von 6“, „Bestätigen und weiter“), am Ende „Jetzt übergeben“ (`onHandOver`).
struct AdReviewListSheet: View {
    let items: [ClosetItem]
    var onHandOver: (() -> Void)? = nil
    /// WW-0241: Ohne vorbereitete Anzeige weiter zu „Börsen wählen“ (vorher Sackgasse).
    var onAssign: (() -> Void)? = nil
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dismiss) private var dismiss

    /// WW-0218: nur Sachen mit noch nicht übergebener Anzeige (vorher blieben übergebene für immer in der Liste).
    private var withAds: [ClosetItem] {
        items.filter { item in
            !item.stage.isSold && item.listings.contains { $0.status == .prepared && $0.draft != nil }
        }
    }

    private func checkQueue() -> [BoardCell] {
        let setup = BoerseSetup.load()
        let price = showPrice
        return AdQueue.make(.check, items: items) { item, id in
            item.adIsChecked(boerse: Boerse.find(id), setup: setup, showPrice: price)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if withAds.isEmpty {
                    Text(T("ads.none")).fixedSize(horizontal: false, vertical: true)
                    if let onAssign {
                        Button(T("flow.step.assign.action")) { onAssign() }
                    }
                } else {
                    let queue = checkQueue()
                    // WW-0241: Übergeben geht, sobald eine Anzeige geprüft ist (auch nach „Anzeige bestätigen“ einzeln).
                    let ready = AdQueue.make(.handOver, items: items, isChecked: AdQueue.checkedNow(showPrice: showPrice)).count
                    Section {
                        if queue.isEmpty {
                            Text(T("ads.queue.allChecked")).fixedSize(horizontal: false, vertical: true)
                        } else {
                            NavigationLink {
                                CheckQueueView(queue: queue, items: items, onHandOver: onHandOver)
                            } label: {
                                Text(T("ads.queue.start", queue.count)).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        if ready > 0, let onHandOver {
                            Button(T("ads.queue.handOverCount", ready)) { onHandOver() }
                        }
                    }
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
                ToolbarItem(placement: .cancellationAction) { Group { Button { dismiss() } label: { BarCloseLabel(T("common.close")) } }.barInk() }
            }
        }
    }
}

/// WW-0218: Anzeigen der Reihe nach prüfen. Reihenfolge beim Öffnen festgelegt; „Bestätigen und weiter“ springt zur nächsten.
struct CheckQueueView: View {
    let queue: [BoardCell]
    let items: [ClosetItem]
    var onHandOver: (() -> Void)?
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dismiss) private var dismiss
    @State private var position = 0

    var body: some View {
        if queue.indices.contains(position), let item = items.first(where: { $0.id == queue[position].itemID }) {
            let progress = AdQueue.progress(.check, position: position, total: queue.count)
            AdReviewView(item: item, start: queue[position].boerse, only: true) {
                position += 1
            }
            .id(queue[position])
            .onAppear { Announce.sayAfterTransition(progress) }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 4) {
                    Text(progress).textRole(.note).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
                    TextButton(T("ads.queue.skip"), systemImage: "forward") { position += 1 }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(ToneContrast.barBackground(surfaceOn: true))
            }
        } else {
            // WW-0241: „Jetzt übergeben“ nur, wenn eine geprüfte Anzeige wartet; sonst zurück zur Liste (vorher ins Leere).
            let ready = AdQueue.make(.handOver, items: items, isChecked: AdQueue.checkedNow(showPrice: showPrice)).count
            List {
                Text(T("ads.queue.done")).fixedSize(horizontal: false, vertical: true)
                if ready > 0, let onHandOver {
                    Button(T("ads.queue.handOver")) { onHandOver() }
                } else {
                    Text(T("ads.queue.noneChecked")).fixedSize(horizontal: false, vertical: true)
                    Button(T("ads.queue.back")) { dismiss() }
                }
            }
            .navigationTitle(T("ads.title"))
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
    /// WW-0218: nur die Börse `start` zeigen (Durchlauf „Der Reihe nach prüfen“).
    var only = false
    /// WW-0218: nach „Bestätigen“ weiter (Durchlauf); dann heißt der Knopf „Bestätigen und weiter“.
    var onConfirmed: (() -> Void)? = nil
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.modelContext) private var context
    @State private var selected: Boerse.ID?
    @State private var editing: BoerseField?
    @State private var editText = ""
    /// WW-0220: Änderung für alle Börsen dieser Sache übernehmen (je Börse als eigener Wert dieser Anzeige).
    @State private var editAll = false
    /// WW-0231: Postleitzahl als feste Angabe der Börse merken (dann fragt keine weitere Anzeige dieser Börse danach).
    @State private var rememberAsDefault = true
    @State private var tick = 0

    /// WW-0230: alle Börsen mit Anzeige dieser Sache (Ziel von „Für alle Börsen übernehmen“, auch im Durchlauf).
    private var editTargets: [Boerse.ID] { Boerse.ID.allCases.filter { item.draft(on: $0) != nil } }

    /// WW-0220: Felder, deren Wert aus den festen Angaben (je Börse oder gemeinsam) kommt.
    static let fromPreferences: Set<BoerseField> = [.shipping, .parcelSize, .location, .priceKind]

    /// WW-0218: nur Börsen, für die es eine Anzeige gibt (vorher auch alle gewählten; „Bestätigen“ legte dort ungewollt neue an).
    private var boersen: [Boerse.ID] {
        if only, let start { return [start] }
        let withDraft = Boerse.ID.allCases.filter { item.draft(on: $0) != nil || $0 == start }
        return withDraft.isEmpty ? BoerseSetup.load().chosen : withDraft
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
        let shown = BoerseDrafts.applying(base, draft: draft, boerse: Boerse.find(id))
        let checked = BoerseDrafts.isChecked(shown, draft: draft)
        // Dieselbe Regel wie in der Liste „Inserate“ (ohne Marke, ohne Größe, Abholung zählen nicht als fehlend).
        let missing = NewSurface.isOn && only ? Video12Offer.missing(item, boerse: id, showPrice: showPrice)
            : BoerseDrafts.missing(shown, boerse: Boerse.find(id))
        Group {
        if NewSurface.isOn, only, onConfirmed == nil {
            AdFieldList(boerse: Boerse.find(id), shown: shown, missing: missing, part: MissingFlow.categoryPart(item), currency: item.analysis?.price.normalized.currency ?? "EUR") { field, value in
                editText = value
                editAll = false
                rememberAsDefault = true
                editing = field
            }
            .subpageBar(Boerse.find(id).name)
        } else {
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
                        // WW-0270: mit „Empfehlung zeigen“ (Vorschau) als Empfehlung benannt; ab Werk die Orientierung.
                        if step.field == .price, showPrice, let orientation = PriceRecommendation.orientationLine(of: item, recommend: PriceRecommendation.isOn) {
                            Text(orientation).textRole(.note).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if draft?.overrides[step.field.rawValue] != nil {
                            Text(T("ads.own")).textRole(.note).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        } else if AdReviewView.fromPreferences.contains(step.field) {
                            // WW-0220: feste Angaben je Börse sind die eine Quelle; hier ändert man nur diese Anzeige.
                            Text(T("ads.fromPrefs")).textRole(.note).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Button {
                            editText = step.value
                            editAll = false
                            rememberAsDefault = true
                            editing = step.field
                        } label: {
                            Label(T("ads.edit"), systemImage: "pencil")
                        }
                        .accessibilityLabel(T("ads.edit.a11y", BoerseAssistant.fieldName(step.field)))
                    }
                    .padding(.vertical, 4)
                }
            }
            // WW-0220: Felder des Formulars, die noch fehlen (z. B. Preis, Postleitzahl): hier eintragen statt zurück zur Sache.
            if !missing.isEmpty {
                Section {
                    ForEach(missing, id: \.self) { field in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(field == .price ? T("ads.price.yours") : BoerseAssistant.fieldName(field))
                                .textRole(.note).foregroundStyle(Color.quietText)
                            Text(T("ads.missing")).fixedSize(horizontal: false, vertical: true)
                            // WW-0231: Auch ohne Preis die grobe Orientierung zeigen (sonst fehlt sie gerade dort).
                            if field == .price, showPrice, let orientation = PriceRecommendation.orientationLine(of: item, recommend: PriceRecommendation.isOn) {
                                Text(orientation).textRole(.note).foregroundStyle(Color.quietText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Button {
                                editText = ""
                                editAll = false
                                rememberAsDefault = true
                                editing = field
                            } label: {
                                Label(T("ads.fill"), systemImage: "plus")
                            }
                            .accessibilityLabel(T("ads.fill.a11y", BoerseAssistant.fieldName(field)))
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text(T("ads.missing.header")).foregroundStyle(Color.quietText)
                }
            }
            Section {
                Button {
                    item.setDraft(BoerseDrafts.checking(draft, steps: shown, now: .now), on: id, now: .now)
                    try? context.save()
                    Announce.say(T("ads.checked"))
                    tick += 1
                    onConfirmed?()
                } label: {
                    Text(onConfirmed == nil ? T("ads.confirm") : T("ads.confirm.next")).frame(maxWidth: .infinity)
                }
                .disabled(checked || shown.isEmpty)
            } footer: {
                Text(T("ads.confirm.note")).foregroundStyle(Color.quietText)
            }
        }
        }
        }
        .toolbar(NewSurface.isOn && only && onConfirmed == nil ? .hidden : .visible, for: .navigationBar)
        .navigationTitle(NewSurface.isOn && only ? Boerse.find(id).name : Selling.safeTitle(of: item))
        .navigationBarTitleDisplayMode(NewSurface.isOn && only ? .inline : .automatic)
        .sheet(item: $editing) { field in
            NavigationStack {
                Form {
                    TextField(BoerseAssistant.fieldName(field), text: $editText, axis: .vertical).lineLimit(1...8)
                        .keyboardType(field == .price ? .decimalPad : field == .location ? .numberPad : .default)
                    if field == .price, !editText.isEmpty, !AdEdit.canSave(.price, text: editText, hasOwn: false) {
                        Text(T("sold.reason.notNumber")).font(.footnote).foregroundStyle(Color.openText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // WW-0230: auch beim Prüfen der Reihe nach (dort ist nur eine Börse sichtbar) alle Anzeigen der Sache.
                    if editTargets.count > 1 {
                        Toggle(isOn: $editAll) {
                            Text(T("ads.editAll")).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if field == .location {
                        Toggle(isOn: $rememberAsDefault) {
                            Text(T("ads.rememberZip")).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .navigationTitle(BoerseAssistant.fieldName(field))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Group { Button { editing = nil } label: { BarCloseLabel(T("common.cancel")) } }.barInk() }
                    ToolbarItem(placement: .confirmationAction) {
                        Group {
                            Button(T("prefs.save")) {
                                // WW-0220: dieselbe Änderung in den Anzeigen der anderen Börsen (nur wo das Formular das Feld hat).
                                // Nur vorhandene Anzeigen (keine neuen anlegen) und kein Titel, wo die Börse ihn selbst setzt.
                                let others: [Boerse.ID] = editAll ? editTargets.filter { other in
                                    other != id && Boerse.find(other).fields.contains(field)
                                        && !(field == .title && Boerse.find(other).setsTitleItself)
                                } : []
                                for target in [id] + others {
                                    // WW-0231: Postleitzahl als feste Angabe der Börse; der Vorschlag nimmt sie dann selbst auf
                                    // („Aus deinen festen Angaben“), ein eigener Wert in der Anzeige entfällt.
                                    // Leere oder ziffernlose Eingabe löscht nie die feste Postleitzahl der Börse.
                                    if field == .location, rememberAsDefault, !BoerseSetup.cleanZip(editText).isEmpty {
                                        var prefs = BoersePreferences.load(for: target)
                                        prefs.zip = editText
                                        BoersePreferences.save(prefs, for: target)
                                    }
                                    let value = field == .location && rememberAsDefault && !BoerseSetup.cleanZip(editText).isEmpty
                                        ? BoerseSetup.cleanZip(editText)
                                        : BoerseDrafts.shared(AdEdit.value(field, text: editText), field: field, shown: shown)
                                    let changed = BoerseDrafts.overriding(item.draft(on: target), field: field, value: value,
                                                                          proposal: proposal(target))
                                    item.setDraft(changed, on: target, now: .now)
                                }
                                try? context.save()
                                editing = nil
                                tick += 1
                            }
                            .disabled(!AdEdit.canSave(field, text: editText, hasOwn: draft?.overrides[field.rawValue] != nil))
                        }
                        .barInk()
                    }
                }
            }
        }
    }
}

/// Angaben eines Inserats in der Sprache der Startseite: erst was fehlt, dann was dasteht; ein Tipp ändert die Zeile.
struct AdFieldList: View {
    let boerse: Boerse
    let shown: [BoerseStep]
    let missing: [BoerseField]
    /// Kategorie: nur diese Hälfte ist offen.
    var part: MissingFlow.CategoryPart? = nil
    var currency = "EUR"
    let onEdit: (BoerseField, String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(missing) { field in
                    row(BoerseAssistant.fieldName(field), value: field == .category ? part?.question ?? T("show.field.missing") : T("show.field.missing"), open: true) { onEdit(field, "") }
                        .accessibilityIdentifier("adField." + field.rawValue)
                    RowLine()
                }
                ForEach(shown) { step in
                    row(BoerseAssistant.fieldName(step.field), value: Self.shownValue(step, boerse: boerse, currency: currency), open: false) { onEdit(step.field, step.value) }
                        .accessibilityIdentifier("adField." + step.field.rawValue)
                    RowLine()
                }
                Text(T("show.fields.note", boerse.name)).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .pageGround()
    }

    /// Die Preisart heißt überall „Verhandelbar“; „VB“ steht nur im Formular der Börse. Der Preis steht mit Währung da, ins Formular
    /// kommt weiter die bloße Zahl.
    static func shownValue(_ step: BoerseStep, boerse: Boerse, currency: String = "EUR") -> String {
        if step.field == .price, let amount = Selling.parsePrice(step.value, locale: Locale(identifier: "de_DE")) { return Money.exact(amount, currency: currency) }
        guard step.field == .priceKind else { return step.value }
        let same = step.value == PriceKind.negotiable.label || step.value == boerse.words.priceWord(.negotiable)
        return same ? PriceKind.negotiable.shownLabel : step.value
    }

    /// Kurze Werte rechts, lange (Beschreibung) unter dem Namen, höchstens vier Zeilen.
    @ViewBuilder
    private func row(_ title: String, value: String, open: Bool, action: @escaping () -> Void) -> some View {
        let style = SurfaceStyle.current
        Button(action: action) {
            if value.count > 40 {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.body).foregroundStyle(style.primaryText.color)
                        // Leere Zeilen der Beschreibung kosten hier nur Platz.
                        Text(value.split(whereSeparator: \.isNewline).joined(separator: "\n")).font(.subheadline).foregroundStyle(style.secondaryText.color).lineLimit(4)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            } else {
                ShowcaseRow(title: title, value: value, open: open)
            }
        }
        .buttonStyle(.plain)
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
    @Environment(\.modelContext) private var context

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        // WW-0232: nur Börsen mit Anzeige (vorher alle gewählten, mit „Übergeben“ am Prüfen vorbei).
        let rows = AfterEditList.rows(for: item, boersen: [], photos: item.photoFingerprint) { id in
            BoerseDrafts.applying(BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(),
                                                        preferences: BoersePreferences.load(for: id), showPrice: showPrice,
                                                        confirmed: item.confirmedFacts),
                                  draft: item.draft(on: id), boerse: Boerse.find(id))  // WW-0220: wie die Einstell-Hilfe
        }
        // WW-0232: Ohne Anzeige bei einer Börse keine leere Karte.
        if !rows.isEmpty {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("after.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
            ForEach(rows) { row in
                VStack(alignment: .leading, spacing: 4) {
                    Text(row.name).textRole(.bodyStrong)
                    Text(row.standText).textRole(.note).fixedSize(horizontal: false, vertical: true)
                    if !row.detail.isEmpty {
                        Text(row.detail).textRole(.note).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
                    }
                    // WW-0228: Verkauft, aber bei dieser Börse noch übergeben oder online: dort löschen (Doppelverkauf).
                    // Im Verkaufsblatt als „nicht mehr online“ abgewählt: nicht noch einmal bitten (beide Stellen gleich).
                    if item.stage.isSold, AfterEditCard.mustDelete(item.stand(on: row.boerse).kind),
                       AfterEditCard.stillOnlineAfterSale(item, row.boerse) {
                        // Im Verkaufsblatt nicht als „noch online“ gewählt (Verkäufe vor dem 22.12.2026 kannten dort nur drei
                        // Börsen): vorsichtiger Satz, vielleicht wurde genau dort verkauft.
                        let sure = SoldElsewhere.others(of: item).contains(row.boerse)
                        // WW-0260 (N-4, nur Vorschau): Bei nur übergebenen Anzeigen „Falls die Anzeige dort steht …“.
                        let kind = item.stand(on: row.boerse).kind
                        Text(!sure ? T("after.sold.deleteMaybe", row.name)
                             : SaleHonest.deleteText(kind: kind, name: row.name, on: PreviewFlag.after.isOn))
                            .textRole(.bodyStrong).foregroundStyle(Color.openText)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("after.sold.deleted")) {
                            // Auch im Verkaufsblatt als gelöscht führen (beide Stellen gleich).
                            if !SoldElsewhere.platforms(item.removedPlatformsRaw).contains(row.boerse) {
                                item.removedPlatformsRaw = SoldElsewhere.toggled(item.removedPlatformsRaw, row.boerse)
                            }
                            item.recordRemoved(row.boerse, now: .now)
                            try? context.save()
                            Announce.say(T("after.sold.deleted.done", row.name))
                        }
                    } else if !item.stage.isSold {
                        // WW-0235: Anzeige dieser Börse ändern (auch nach dem Übergeben, auch unverändert), nur mit Vorschau
                        // „Anzeige je Börse“.
                        if PreviewFlag.ads.isOn, item.draft(on: row.boerse) != nil {
                            NavigationLink {
                                AdReviewView(item: item, start: row.boerse)
                            } label: {
                                Text(T("after.editAd"))
                            }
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

    /// WW-0228: Stände, bei denen nach einem Verkauf woanders noch eine Anzeige stehen kann.
    static func mustDelete(_ kind: BoerseStand.Kind) -> Bool { kind == .handedOver || kind == .online }

    /// Nach dem Verkauf: Steht die Börse im Verkaufsblatt noch als „online“? Bei Börsen ohne eigene Verkaufs-Plattform bleibt
    /// die (vorsichtige) Bitte auch ohne Auswahl: Ältere Verkäufe konnten sie dort nicht festhalten.
    static func stillOnlineAfterSale(_ item: ClosetItem, _ boerse: Boerse.ID) -> Bool {
        if SoldElsewhere.others(of: item).contains(boerse) { return true }
        return ListingPlatform(rawValue: boerse.rawValue) == nil && item.soldPlatformRaw != boerse.rawValue
    }
}

/// „Einnahmen neu“ (Entwurf „Drei Töpfe“, Teil Erlös): Rechnung aus eigenen Angaben, je Börse mit Herkunft, schnellster
/// Verkauf nur mit beiden Zeitpunkten. Der Sparziel-Ring darüber bleibt (Entscheidung des Inhabers steht aus).
/// WW-0261/0262: Beträge mit Cent (eine Rundung für die Seite), Währung aus `EarningsOne.currency`; ohne gespeichertes Ziel
/// steht die Karte oben.
struct EarningsLedgerCard: View {
    let ledger: EarningsLedger
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("earn2.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
            Text(T("earn2.total", ledger.soldCount, EarningsOne.money(ledger.revenue, code: currency)))
                .fixedSize(horizontal: false, vertical: true)
            if let average = ledger.averagePerItem {
                Text(T("earn2.average", EarningsOne.money(average, code: currency))).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(ledger.perBoerse, id: \.boerse) { row in
                let name = Boerse.ID(rawValue: row.boerse).map { Boerse.find($0).name } ?? T("earn2.unknownBoerse")
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("earn2.boerse", name, EarningsOne.money(row.revenue, code: currency)))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(row.fromBoerse == row.count ? T("earn2.source.boerse", name)
                         : row.fromBoerse > 0 ? T("earn2.source.mixed", name) : T("earn2.source.user"))
                        .textRole(.note).foregroundStyle(Color.quietText)
                }
                .accessibilityElement(children: .combine)
            }
            // WW-0264 (Soll D): kein „Schnellster Verkauf: nach n Tagen“ mehr. Das war nur die Zeit zwischen zwei Eingaben,
            // keine Verkaufsdauer; die Karte „Deine Verkäufe in Zahlen“ sagt das ehrlich und mit Anzahl.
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
    /// WW-0241: Ist nichts bereit, weiter zu „Anzeigen prüfen“ bzw. „Börsen wählen“ (vorher Sackgasse).
    var onCheck: (() -> Void)? = nil
    var onAssign: (() -> Void)? = nil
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
                                    if let next = AdQueue.next(after: position, total: queue.count) { position = next } else {
                                        Announce.sayAfterTransition(AdQueue.handOverEnd(queue: queue, items: items))  // WW-0244/0254
                                        dismiss()
                                    }
                                } label: {
                                    Text(position + 1 < queue.count ? T("board.next") : T("board.finish"))
                                }
                                .buttonStyle(SurfacePrimaryButtonStyle())
                            }
                            .padding(16)
                            .background(ToneContrast.barBackground(surfaceOn: true))
                        }
                } else if queue != nil {
                    let toCheck = AdQueue.make(.check, items: items, isChecked: AdQueue.checkedNow(showPrice: showPrice)).count
                    List {
                        Text(T("handover.queue.none")).fixedSize(horizontal: false, vertical: true)
                        if toCheck > 0, let onCheck {
                            Button(T("flow.step.check.action")) { onCheck() }
                        } else if toCheck == 0, let onAssign {
                            Button(T("flow.step.assign.action")) { onAssign() }
                        }
                    }
                }
            }
            .navigationTitle(T("handover.queue.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Group { Button { dismiss() } label: { BarCloseLabel(T("common.close")) } }.barInk() }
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

/// WW-0246: Sachen ohne brauchbare Auswertung (`FlowSteps.withoutAnalysis`). Tipp öffnet die Sache; „Neu fotografieren“
/// geht über den normalen Weg des Kerns (Kamera, Zustimmung, Grenze).
struct WithoutAnalysisSheet: View {
    let items: [ClosetItem]
    let onOpen: (ClosetItem) -> Void
    let onScan: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("withoutAnalysis.lead")).fixedSize(horizontal: false, vertical: true)
                    Button(T("withoutAnalysis.scan")) { onScan() }
                }
                Section {
                    ForEach(items) { item in
                        Button { onOpen(item) } label: {
                            Text(verbatim: Selling.safeTitle(of: item)).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .navigationTitle(T("withoutAnalysis.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Group { Button { dismiss() } label: { BarCloseLabel(T("common.close")) } }.barInk() }
            }
        }
    }
}
