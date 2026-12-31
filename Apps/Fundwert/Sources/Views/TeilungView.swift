import SwiftUI
import SwiftData
import PhotoCore

/// „Nachlass aufteilen“: Personen anlegen, Wünsche eintragen, Stücke und Möbel zuteilen, Ausgleich ablesen, Liste teilen.
/// Alles rechnet das iPhone; nichts davon geht an den KI-Dienst.
struct TeilungView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Heir.createdAt) private var heirs: [Heir]
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @Query(sort: \Piece.createdAt, order: .reverse) private var pieces: [Piece]
    let onScan: () -> Void

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var editing: HeirDraft?
    @State private var assigning: Teilung.Item?
    @State private var confirmReset = false
    /// Stück, dessen Wert gerade eingetragen wird.
    @State private var bewerten: Teilung.Item?
    @State private var zeigtWert = false
    /// Zuletzt entfernte Person; die Zeile mit „Rückgängig“ bleibt, bis jemand sie nutzt oder schließt.
    @State private var entfernt: Teilung.Entfernt?

    private var people: [Teilung.Person] { Teilung.people(heirs) }
    private var items: [Teilung.Item] { Teilung.items(finds: finds, pieces: pieces) }
    private var currency: String { Teilung.currency(finds: finds, pieces: pieces) }
    private var istNeu: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        let items = self.items
        let people = self.people
        let currency = self.currency
        let lines = Teilung.lines(items, people)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if people.isEmpty, istNeu {
                        TeilungAnfang(stuecke: items.compactMap { stueck($0.id) }, anzahl: items.count) { editing = HeirDraft() }
                    } else if people.isEmpty { intro } else { overview(lines, Teilung.ohneWert(items, people), currency) }
                    if !people.isEmpty {
                        balance(Teilung.transfers(lines), items: items, people: people, currency: currency)
                        list(items, people)
                    }
                    Text(T("split.note")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Inv.edge)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("split.title"))
            .navigationBarTitleDisplayMode(.inline)
            .solidHeader()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                if !people.isEmpty {
                    ToolbarItem(placement: .primaryAction) { menu(items, people, currency) }
                }
            }
            .safeAreaInset(edge: .bottom) {
                KnopfLeiste {
                    if let entfernt { undoZeile(entfernt) }
                    mainButton(items, people, currency)
                }
            }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotUndo YES` zeigt die Zeile nach „Person entfernen“.
                if UserDefaults.standard.bool(forKey: "shotUndo") {
                    entfernt = Teilung.Entfernt(id: UUID(), createdAt: .now, name: "Carla", weight: 1)
                }
            }
            .sheet(item: $editing) { draft in
                HeirSheet(draft: draft, onSave: save, onDelete: delete)
            }
            .sheet(item: $assigning) { item in
                AssignSheet(item: item, people: people) { heir, wishes in store(item.id, heir: heir, wishes: wishes) }
            }
            .eigenerWert(isPresented: $zeigtWert, wert: 0) { wert in
                if let bewerten { setze(wert, bewerten.id) }
            }
            .confirmationDialog(T("split.reset.confirm"), isPresented: $confirmReset, titleVisibility: .visible) {
                Button(T("split.reset"), role: .destructive, action: reset)
            }
        }
    }

    // MARK: Teile der Seite

    private var intro: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("split.intro.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(T("split.intro.body")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func overview(_ lines: [Teilung.Line], _ ohneWert: [Teilung.Item], _ currency: String) -> some View {
        let top = max(lines.map { max($0.typical, $0.target) }.max() ?? 0, 1)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(lines) { line in
                VStack(alignment: .leading, spacing: 0) {
                    Button { edit(line.person.id) } label: { HeirRow(line: line, top: top, currency: currency) }
                        .buttonStyle(.plain)
                    ForEach(ohneWert.filter { $0.heir == line.person.id }) { item in
                        InvLink(title: T("split.value.enter.for", item.title)) { werteEin(item) }
                    }
                }
                .padding(.bottom, 8)
                .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
            }
            InvLink(title: T("split.person.add")) { editing = HeirDraft() }.padding(.top, 6)
        }
    }

    @ViewBuilder
    private func balance(_ moves: [Teilung.Transfer], items: [Teilung.Item], people: [Teilung.Person], currency: String) -> some View {
        let known = Set(people.map(\.id))
        // Fehlt ein Wert, wäre jeder Betrag falsch: Dann steht nur da, woran es liegt.
        let wartet = !Teilung.ohneWert(items, people).isEmpty
        let given = !wartet && items.contains { known.contains($0.heir) && $0.value != nil }
        let missing = Teilung.openLines(items, people)
        if people.count > 1, given || !missing.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                CatalogHeading(T("split.balance"))
                if wartet {
                    StatusPunkt(text: T("split.wait"), color: Inv.offen)
                } else if !given {
                    EmptyView()
                } else if moves.isEmpty {
                    StatusPunkt(text: Teilung.evenText(items, people), color: Teilung.isComplete(items, people) ? Inv.good : Inv.offen)
                } else {
                    ForEach(moves.indices, id: \.self) { index in
                        Text(Teilung.transferText(moves[index], currency: currency)).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                // Wessen Wert fehlt, steht schon oben bei der Person.
                if !wartet, !missing.isEmpty {
                    Text(T("split.missing.head")).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(missing.indices, id: \.self) { index in StatusPunkt(text: missing[index], color: Inv.offen) }
                }
                if given {
                    Text(Teilung.roundedText(currency: currency)).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func list(_ items: [Teilung.Item], _ people: [Teilung.Person]) -> some View {
        let known = Set(people.map(\.id))
        let open = items.filter { !known.contains($0.heir) }
        let given = items.filter { known.contains($0.heir) }
        return VStack(alignment: .leading, spacing: 20) {
            if items.isEmpty {
                Text(T("split.empty")).font(InvFont.text(17)).foregroundStyle(Inv.blue).fixedSize(horizontal: false, vertical: true)
            }
            if !open.isEmpty { group(T("split.open"), open, people) }
            if !given.isEmpty { group(T("split.given"), given, people) }
        }
    }

    private func group(_ title: String, _ items: [Teilung.Item], _ people: [Teilung.Person]) -> some View {
        VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 28 : 14) {
            CatalogHeading(title)
            ForEach(items) { item in
                Button { assigning = item } label: {
                    SplitRow(item: item, stueck: stueck(item.id), people: people)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Genau ein Hauptknopf: erst Personen, dann Stücke, dann fehlende Werte, dann der Vorschlag, am Ende die Liste zum Teilen.
    @ViewBuilder
    private func mainButton(_ items: [Teilung.Item], _ people: [Teilung.Person], _ currency: String) -> some View {
        let proposal = Teilung.suggestion(items, people)
        if istNeu, people.isEmpty, items.isEmpty {
            // Ohne Stücke gibt es nichts aufzuteilen: Dann führt der Hauptknopf zur Kamera.
            Button(T("inv.start.capture")) { dismiss(); onScan() }.buttonStyle(.haupt)
            Button(T("split.person.add")) { editing = HeirDraft() }.buttonStyle(.leise)
        } else if people.count < 2 {
            Button(T("split.person.add")) { editing = HeirDraft() }.buttonStyle(.haupt)
        } else if items.isEmpty {
            Button(T("inv.start.capture")) { dismiss(); onScan() }.buttonStyle(.haupt)
        } else if let item = Teilung.ohneWert(items, people).first {
            Button(T("split.value.enter")) { werteEin(item) }.buttonStyle(.haupt)
        } else if !proposal.isEmpty {
            Button(T("split.suggest")) { take(proposal) }.buttonStyle(.haupt)
        } else {
            ShareLink(item: Teilung.text(items, people, currency: currency), subject: Text(T("split.title"))) { Text(T("split.share")) }
                .buttonStyle(.haupt)
        }
    }

    private func menu(_ items: [Teilung.Item], _ people: [Teilung.Person], _ currency: String) -> some View {
        Menu {
            // Steht als Hauptknopf gerade „Wert eintragen“, bleibt der Vorschlag hier erreichbar.
            let proposal = Teilung.suggestion(items, people)
            if !proposal.isEmpty, !Teilung.ohneWert(items, people).isEmpty {
                Button { take(proposal) } label: { Label(T("split.suggest"), systemImage: "wand.and.stars") }
            }
            ShareLink(item: Teilung.text(items, people, currency: currency), subject: Text(T("split.title"))) {
                Label(T("split.share"), systemImage: "square.and.arrow.up")
            }
            Button(role: .destructive) { confirmReset = true } label: { Label(T("split.reset"), systemImage: "arrow.uturn.backward") }
        } label: {
            MehrZeichen()
        }
        .accessibilityLabel(T("detail.more"))
    }

    private func undoZeile(_ person: Teilung.Entfernt) -> some View {
        HStack(spacing: 8) {
            Text(T("split.person.removed", person.name)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                Teilung.zurueck(person, finds: finds, pieces: pieces, into: context)
                // Scheitert es, bleibt „Rückgängig“ stehen.
                if context.sichernOderMelden() { entfernt = nil }
            } label: {
                Text(T("undo.action")).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.stamp)
                    .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { entfernt = nil } label: {
                Image(systemName: "xmark").foregroundStyle(Inv.blue).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .onAppear { AccessibilityNotification.Announcement(T("split.person.removed", person.name)).post() }
    }

    // MARK: Speichern

    private func stueck(_ id: UUID) -> Schaustueck? {
        finds.first { $0.id == id }.map { Schaustueck($0) } ?? pieces.first { $0.id == id }.map { Schaustueck($0) }
    }

    private func edit(_ id: String) {
        guard let heir = heirs.first(where: { $0.id.uuidString == id }) else { return }
        editing = HeirDraft(heir: heir.id, name: heir.name, weight: heir.weight)
    }

    /// `false`, wenn das Sichern gescheitert ist; das Blatt bleibt dann mit der Eingabe offen.
    private func save(_ draft: HeirDraft) -> Bool {
        let name = String(draft.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !name.isEmpty else { return true }
        if let heir = heirs.first(where: { $0.id == draft.heir }) {
            heir.name = name
            heir.weight = draft.weight
        } else {
            context.insert(Heir(name: name, weight: draft.weight))
        }
        return context.sichernOderMelden()
    }

    private func delete(_ draft: HeirDraft) {
        guard let heir = heirs.first(where: { $0.id == draft.heir }) else { return }
        let person = Teilung.remove(heir, finds: finds, pieces: pieces, from: context)
        if context.sichernOderMelden() { entfernt = person }
    }

    private func store(_ id: UUID, heir: String, wishes: [String]) -> Bool {
        if let find = finds.first(where: { $0.id == id }) {
            find.heirRaw = heir
            find.wishRaw = wishes.joined(separator: ",")
        } else if let piece = pieces.first(where: { $0.id == id }) {
            piece.heirRaw = heir
            piece.wishRaw = wishes.joined(separator: ",")
        }
        return context.sichernOderMelden()
    }

    private func werteEin(_ item: Teilung.Item) {
        bewerten = item
        zeigtWert = true
    }

    /// Selbst eingetragener Wert, wie im Stück unter „Selbst nachgesehen“; dort lässt er sich ändern und löschen.
    private func setze(_ wert: Double, _ id: UUID) {
        if let find = finds.first(where: { $0.id == id }) { find.checkedValue = wert }
        if let piece = pieces.first(where: { $0.id == id }) { piece.checkedValue = wert }
        context.sichernOderMelden()
    }

    private func take(_ proposal: [UUID: String]) {
        for find in finds { if let heir = proposal[find.id] { find.heirRaw = heir } }
        for piece in pieces { if let heir = proposal[piece.id] { piece.heirRaw = heir } }
        if context.sichernOderMelden() { Haptics.success() }
    }

    /// Nur die Zuteilung zurücknehmen; Personen und Wünsche bleiben.
    private func reset() {
        for find in finds { find.heirRaw = "" }
        for piece in pieces { piece.heirRaw = "" }
        context.sichernOderMelden()
    }
}

extension Teilung {
    /// Alles, was eine entfernte Person ausmachte, für „Rückgängig“.
    struct Entfernt: Equatable {
        let id: UUID
        let createdAt: Date
        let name: String
        let weight: Int
        var bekommt: Set<UUID> = []
        var wuenscht: Set<UUID> = []
    }

    /// Person entfernen: Ihre Stücke sind wieder offen, ihre Wünsche fallen weg. Sichern muss, wer das aufruft.
    @discardableResult
    static func remove(_ heir: Heir, finds: [Find], pieces: [Piece], from context: ModelContext) -> Entfernt {
        let id = heir.id.uuidString
        var alt = Entfernt(id: heir.id, createdAt: heir.createdAt, name: heir.name, weight: heir.weight)
        alt.bekommt = Set(finds.filter { $0.heirRaw == id }.map(\.id)).union(pieces.filter { $0.heirRaw == id }.map(\.id))
        alt.wuenscht = Set(finds.filter { $0.wishRaw.contains(id) }.map(\.id)).union(pieces.filter { $0.wishRaw.contains(id) }.map(\.id))
        for find in finds {
            if find.heirRaw == id { find.heirRaw = "" }
            if find.wishRaw.contains(id) { find.wishRaw = ids(find.wishRaw).filter { $0 != id }.joined(separator: ",") }
        }
        for piece in pieces {
            if piece.heirRaw == id { piece.heirRaw = "" }
            if piece.wishRaw.contains(id) { piece.wishRaw = ids(piece.wishRaw).filter { $0 != id }.joined(separator: ",") }
        }
        context.delete(heir)
        return alt
    }

    /// Die Person kommt mit derselben Kennung und an derselben Stelle zurück. Was inzwischen jemand anderes bekommen hat, bleibt dort.
    /// Sichern muss, wer das aufruft.
    static func zurueck(_ alt: Entfernt, finds: [Find], pieces: [Piece], into context: ModelContext) {
        let heir = Heir(name: alt.name, weight: alt.weight)
        heir.id = alt.id
        heir.createdAt = alt.createdAt
        context.insert(heir)
        let id = alt.id.uuidString
        for find in finds {
            if alt.bekommt.contains(find.id), find.heirRaw.isEmpty { find.heirRaw = id }
            if alt.wuenscht.contains(find.id), !find.wishRaw.contains(id) { find.wishRaw = (ids(find.wishRaw) + [id]).joined(separator: ",") }
        }
        for piece in pieces {
            if alt.bekommt.contains(piece.id), piece.heirRaw.isEmpty { piece.heirRaw = id }
            if alt.wuenscht.contains(piece.id), !piece.wishRaw.contains(id) { piece.wishRaw = (ids(piece.wishRaw) + [id]).joined(separator: ",") }
        }
    }
}

/// Person im Bearbeiten-Blatt (`heir` leer = neu).
struct HeirDraft: Identifiable {
    let id = UUID()
    var heir: UUID?
    var name = ""
    var weight = 1
}

/// Eine Person: Name, was sie bekommt, darunter das Band aus der Wertspanne mit einem Strich beim gerechten Anteil.
private struct HeirRow: View {
    let line: Teilung.Line
    let top: Double
    let currency: String

    private var count: String { line.count == 1 ? T("count.piece") : T("count.pieces", line.count) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Reihe {
                VStack(alignment: .leading, spacing: 2) {
                    Text(line.person.name).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Text(line.person.weight > 1 ? count + " · " + T("split.shares.short", line.person.weight) : count)
                        .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                }
            } trailing: {
                if line.high > 0 {
                    Text(Money.span(Teilung.estimate(line, currency))).font(InvFont.text(17)).foregroundStyle(Inv.ink).monospacedDigit()
                }
                if line.missingCount > 0 {
                    Text(T("split.value.missing")).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.fehlt)
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    if line.missingCount > 0, line.typical <= 0 {
                        Capsule().strokeBorder(Inv.offen.opacity(0.6), style: StrokeStyle(lineWidth: 1, dash: [4, 3])).frame(height: 10)
                    } else {
                        Capsule().fill(Inv.tint).frame(height: 10)
                    }
                    if line.typical > 0 {
                        Capsule().fill(Inv.stamp).frame(width: max(geo.size.width * CGFloat(line.typical / top), 10), height: 10)
                    }
                    if line.target > 0 {
                        Capsule().fill(Inv.ink).overlay(Capsule().stroke(Inv.paper, lineWidth: 1.5)).frame(width: 6, height: 20)
                            .offset(x: min(geo.size.width * CGFloat(line.target / top), geo.size.width) - 3)
                    }
                }
                .frame(height: 20)
            }
            .frame(height: 20)
            .accessibilityHidden(true)
            // Band und Strich in Worten; so braucht die Seite keine Legende.
            if line.target > 0 {
                Text(Teilung.fairText(line, currency: currency))
                    .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue).monospacedDigit()
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 4)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("split.person.edit"))
    }
}

/// Ein Stück auf seinem Brett, direkt daneben die Person, die es bekommt, oder die Wünsche; rechts der Pfeil zum Zuteilen.
/// Hier wird verteilt, nicht verglichen: Das Brett ist keine Preisskala und bleibt deshalb ohne Blau.
private struct SplitRow: View {
    let item: Teilung.Item
    let stueck: Schaustueck?
    let people: [Teilung.Person]

    private var status: String {
        if let heir = people.first(where: { $0.id == item.heir }) { return T("split.gets", heir.name) }
        let names = people.filter { item.wishes.contains($0.id) }.map(\.name)
        return names.isEmpty ? T("split.nobody") : T("split.wished", names.joined(separator: ", "))
    }

    var body: some View {
        HStack(spacing: 10) {
            if let stueck {
                Brettzeile(stueck: stueck, skala: nil) {
                    Text(status).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.stamp).lineLimit(2)
                    Text(item.value.map { Money.span($0) } ?? item.offen ?? "")
                        .font(item.value == nil ? InvFont.text(15, relativeTo: .subheadline) : InvFont.wert(20, relativeTo: .title3))
                        .foregroundStyle(item.wertFehlt ? Inv.fehlt : item.value == nil ? Inv.blue : Inv.ink).monospacedDigit().lineLimit(item.value == nil ? 2 : 1)
                }
            }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue).accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Person anlegen oder ändern: Name und Zahl der Anteile.
private struct HeirSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var draft: HeirDraft
    /// `false`, wenn das Sichern gescheitert ist.
    let onSave: (HeirDraft) -> Bool
    let onDelete: (HeirDraft) -> Void
    @FocusState private var focused: Bool

    init(draft: HeirDraft, onSave: @escaping (HeirDraft) -> Bool, onDelete: @escaping (HeirDraft) -> Void) {
        _draft = State(initialValue: draft)
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("split.person.name"), text: $draft.name).focused($focused).listRowBackground(Inv.card)
                    Stepper(value: $draft.weight, in: 1...12) {
                        HStack {
                            Text(T("split.shares"))
                            Spacer(minLength: 8)
                            Text("\(draft.weight)").foregroundStyle(Inv.blue).monospacedDigit()
                        }
                    }
                    .listRowBackground(Inv.card)
                } footer: {
                    Text(T("split.shares.hint"))
                }
                if draft.heir != nil {
                    Section {
                        Button(T("split.person.delete"), role: .destructive) { onDelete(draft); dismiss() }
                            .listRowBackground(Inv.card)
                    } footer: {
                        Text(T("split.person.delete.hint"))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(draft.heir == nil ? T("split.person.new") : draft.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { if onSave(draft) { dismiss() } }
                        .disabled(draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { if draft.heir == nil { focused = true } }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Zu einem Stück: Wer wünscht es sich, wer bekommt es?
struct AssignSheet: View {
    @Environment(\.dismiss) private var dismiss
    let item: Teilung.Item
    let people: [Teilung.Person]
    /// `false`, wenn das Sichern gescheitert ist; dann bleibt das Blatt mit der Auswahl offen.
    let onSave: (String, [String]) -> Bool
    @State private var heir: String
    @State private var wishes: Set<String>

    init(item: Teilung.Item, people: [Teilung.Person], onSave: @escaping (String, [String]) -> Bool) {
        self.item = item
        self.people = people
        self.onSave = onSave
        let known = Set(people.map(\.id))
        _heir = State(initialValue: known.contains(item.heir) ? item.heir : "")
        _wishes = State(initialValue: Set(item.wishes).intersection(known))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(item.title).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
                }
                Section(T("split.who.wishes")) {
                    ForEach(people) { person in
                        Toggle(person.name, isOn: Binding(
                            get: { wishes.contains(person.id) },
                            set: { on in
                                let id = person.id
                                if on { wishes.insert(id) } else { wishes.remove(id) }
                            }
                        ))
                        .tint(Inv.stamp)
                        .listRowBackground(Inv.card)
                    }
                }
                Section(T("split.who.gets")) {
                    choice("", T("split.nobody"))
                    ForEach(people) { person in choice(person.id, person.name) }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("split.assign"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        let chosen = people.map(\.id).filter { wishes.contains($0) }
                        if onSave(heir, chosen) { dismiss() }
                    }
                }
            }
        }
    }

    private func choice(_ id: String, _ title: String) -> some View {
        Button { heir = id } label: {
            HStack {
                Text(title).foregroundStyle(Inv.ink)
                Spacer(minLength: 8)
                if heir == id { Image(systemName: "checkmark").foregroundStyle(Inv.stamp).accessibilityHidden(true) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Inv.card)
        .accessibilityAddTraits(heir == id ? .isSelected : [])
    }
}
