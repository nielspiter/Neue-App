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

    @State private var editing: HeirDraft?
    @State private var assigning: Teilung.Item?
    @State private var confirmReset = false

    private var people: [Teilung.Person] { Teilung.people(heirs) }
    private var items: [Teilung.Item] { Teilung.items(finds: finds, pieces: pieces) }
    private var currency: String { Teilung.currency(finds: finds, pieces: pieces) }

    var body: some View {
        let items = self.items
        let people = self.people
        let currency = self.currency
        let lines = Teilung.lines(items, people)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if people.isEmpty { intro } else { overview(lines, items, currency) }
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
            .safeAreaInset(edge: .bottom) { KnopfLeiste { mainButton(items, people, currency) } }
            .sheet(item: $editing) { draft in
                HeirSheet(draft: draft, onSave: save, onDelete: delete)
            }
            .sheet(item: $assigning) { item in
                AssignSheet(item: item, people: people) { heir, wishes in store(item.id, heir: heir, wishes: wishes) }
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

    private func overview(_ lines: [Teilung.Line], _ items: [Teilung.Item], _ currency: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lines) { line in
                Button { edit(line.person.id) } label: {
                    HeirRow(line: line, stuecke: stuecke(line.person.id, items), currency: currency)
                }
                    .buttonStyle(.plain)
            }
            InvLink(title: T("split.person.add")) { editing = HeirDraft() }.padding(.top, 6)
        }
    }

    @ViewBuilder
    private func balance(_ moves: [Teilung.Transfer], items: [Teilung.Item], people: [Teilung.Person], currency: String) -> some View {
        let known = Set(people.map(\.id))
        let given = items.contains { known.contains($0.heir) && $0.value != nil }
        if people.count > 1, given {
            VStack(alignment: .leading, spacing: 8) {
                CatalogHeading(T("split.balance"))
                if moves.isEmpty {
                    StatusPunkt(text: T("split.even"), color: Inv.good)
                } else {
                    ForEach(moves.indices, id: \.self) { index in
                        Text(Teilung.transferText(moves[index], currency: currency)).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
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

    /// Genau ein Hauptknopf: erst Personen, dann Stücke, dann der Vorschlag, am Ende die Liste zum Teilen.
    @ViewBuilder
    private func mainButton(_ items: [Teilung.Item], _ people: [Teilung.Person], _ currency: String) -> some View {
        let proposal = Teilung.suggestion(items, people)
        if people.count < 2 {
            Button(T("split.person.add")) { editing = HeirDraft() }.buttonStyle(.haupt)
        } else if items.isEmpty {
            Button(T("inv.start.capture")) { dismiss(); onScan() }.buttonStyle(.haupt)
        } else if !proposal.isEmpty {
            Button(T("split.suggest")) { take(proposal) }.buttonStyle(.haupt)
        } else {
            ShareLink(item: Teilung.text(items, people, currency: currency), subject: Text(T("split.title"))) { Text(T("split.share")) }
                .buttonStyle(.haupt)
        }
    }

    private func menu(_ items: [Teilung.Item], _ people: [Teilung.Person], _ currency: String) -> some View {
        Menu {
            ShareLink(item: Teilung.text(items, people, currency: currency), subject: Text(T("split.title"))) {
                Label(T("split.share"), systemImage: "square.and.arrow.up")
            }
            Button(role: .destructive) { confirmReset = true } label: { Label(T("split.reset"), systemImage: "arrow.uturn.backward") }
        } label: {
            MehrZeichen()
        }
        .accessibilityLabel(T("detail.more"))
    }

    // MARK: Speichern

    private func stueck(_ id: UUID) -> Schaustueck? {
        finds.first { $0.id == id }.map { Schaustueck($0) } ?? pieces.first { $0.id == id }.map { Schaustueck($0) }
    }

    /// Was eine Person bekommt, in der Reihenfolge der Liste.
    private func stuecke(_ person: String, _ items: [Teilung.Item]) -> [Schaustueck] {
        let eigene = items.filter { $0.heir == person }
        return eigene.compactMap { stueck($0.id) }
    }

    private func edit(_ id: String) {
        guard let heir = heirs.first(where: { $0.id.uuidString == id }) else { return }
        editing = HeirDraft(heir: heir.id, name: heir.name, weight: heir.weight)
    }

    private func save(_ draft: HeirDraft) {
        let name = String(draft.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !name.isEmpty else { return }
        if let heir = heirs.first(where: { $0.id == draft.heir }) {
            heir.name = name
            heir.weight = draft.weight
        } else {
            context.insert(Heir(name: name, weight: draft.weight))
        }
        try? context.save()
    }

    private func delete(_ draft: HeirDraft) {
        guard let heir = heirs.first(where: { $0.id == draft.heir }) else { return }
        Teilung.remove(heir, finds: finds, pieces: pieces, from: context)
    }

    private func store(_ id: UUID, heir: String, wishes: [String]) {
        if let find = finds.first(where: { $0.id == id }) {
            find.heirRaw = heir
            find.wishRaw = wishes.joined(separator: ",")
        } else if let piece = pieces.first(where: { $0.id == id }) {
            piece.heirRaw = heir
            piece.wishRaw = wishes.joined(separator: ",")
        }
        try? context.save()
    }

    private func take(_ proposal: [UUID: String]) {
        Haptics.success()
        for find in finds { if let heir = proposal[find.id] { find.heirRaw = heir } }
        for piece in pieces { if let heir = proposal[piece.id] { piece.heirRaw = heir } }
        try? context.save()
    }

    /// Nur die Zuteilung zurücknehmen; Personen und Wünsche bleiben.
    private func reset() {
        for find in finds { find.heirRaw = "" }
        for piece in pieces { piece.heirRaw = "" }
        try? context.save()
    }
}

extension Teilung {
    /// Person entfernen: Ihre Stücke sind wieder offen, ihre Wünsche fallen weg.
    static func remove(_ heir: Heir, finds: [Find], pieces: [Piece], from context: ModelContext) {
        let id = heir.id.uuidString
        for find in finds {
            if find.heirRaw == id { find.heirRaw = "" }
            if find.wishRaw.contains(id) { find.wishRaw = ids(find.wishRaw).filter { $0 != id }.joined(separator: ",") }
        }
        for piece in pieces {
            if piece.heirRaw == id { piece.heirRaw = "" }
            if piece.wishRaw.contains(id) { piece.wishRaw = ids(piece.wishRaw).filter { $0 != id }.joined(separator: ",") }
        }
        context.delete(heir)
        try? context.save()
    }
}

/// Person im Bearbeiten-Blatt (`heir` leer = neu).
struct HeirDraft: Identifiable {
    let id = UUID()
    var heir: UUID?
    var name = ""
    var weight = 1
}

/// Eine Person: Name und Wert, darunter ihr Brett mit den Stücken, die sie bekommt, und der gerechte Anteil in Worten.
private struct HeirRow: View {
    let line: Teilung.Line
    let stuecke: [Schaustueck]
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
            }
            Personenbrett(stuecke: stuecke)
            if line.target > 0 {
                Text(T("split.fair", Geld.format(line.typical, currency: currency), Geld.format(line.target, currency: currency)))
                    .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue).monospacedDigit()
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("split.person.edit"))
    }
}

/// Das Brett einer Person: ihre Stücke nebeneinander, bei vielen kleiner. Es zeigt keine Preise und bleibt deshalb ohne Blau; leer = noch nichts.
private struct Personenbrett: View {
    let stuecke: [Schaustueck]

    private static let tiefe: CGFloat = 16
    private static let kante: CGFloat = 7
    private static let hoehe: CGFloat = 66
    /// Mehr Stücke wären zu klein; die ganze Zahl steht unter dem Namen.
    private static let hoechstens = 7

    private var gezeigt: [Schaustueck] { Array(stuecke.prefix(Self.hoechstens)) }
    private var uebrig: Int { stuecke.count - gezeigt.count }

    var body: some View {
        ZStack(alignment: .bottom) {
            Preisbrett(tiefe: Self.tiefe, kante: Self.kante)
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(gezeigt) { stueck in
                    StueckAufBrett(foto: stueck.foto, brett: false, hoehe: Self.hoehe, breite: 84, mass: stueck.mass)
                }
                if uebrig > 0 {
                    Text(verbatim: "+\(uebrig)").font(.system(size: 15, weight: .semibold)).foregroundStyle(Inv.blue).monospacedDigit()
                        .fixedSize()
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, Self.kante + Self.tiefe * 0.4)
        }
        .frame(height: stuecke.isEmpty ? Self.tiefe + Self.kante : StueckAufBrett.hoehe(Self.hoehe, tiefe: Self.tiefe, kante: Self.kante), alignment: .bottom)
        .accessibilityHidden(true)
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
                    Text(item.value.map { Money.span($0) } ?? T("split.novalue"))
                        .font(item.value == nil ? InvFont.text(15, relativeTo: .subheadline) : InvFont.wert(20, relativeTo: .title3))
                        .foregroundStyle(item.value == nil ? Inv.blue : Inv.ink).monospacedDigit().lineLimit(1)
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
    let onSave: (HeirDraft) -> Void
    let onDelete: (HeirDraft) -> Void
    @FocusState private var focused: Bool

    init(draft: HeirDraft, onSave: @escaping (HeirDraft) -> Void, onDelete: @escaping (HeirDraft) -> Void) {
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
                    Button(T("common.save")) { onSave(draft); dismiss() }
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
    let onSave: (String, [String]) -> Void
    @State private var heir: String
    @State private var wishes: Set<String>

    init(item: Teilung.Item, people: [Teilung.Person], onSave: @escaping (String, [String]) -> Void) {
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
                        onSave(heir, people.map(\.id).filter { wishes.contains($0) })
                        dismiss()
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
