import SwiftUI
import SwiftData
import PhotoCore

/// Marktpreis gratis von Hand nachsehen: ohne Foto, ohne KI, ohne Abo (Scryfall erlaubt keine Bezahlschranke vor seinen
/// Daten; das gilt hier für alle drei Datenbanken). Die gefundene Karte kommt mit einem Tipp in die Sammlung.
struct PriceLookupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    @State private var game: CardGame = .magic
    @State private var name = ""
    @State private var setCode = ""
    @State private var number = ""
    @State private var foil = false
    /// Bleibt gemerkt: Wer deutsche Karten sammelt, stellt es einmal ein.
    @AppStorage(PriceLookupView.germanKey) private var isGerman = false
    @State private var isLoading = false
    @State private var outcome: LookupAnswer?
    /// Die gezeigte Karte liegt schon in der Sammlung.
    @State private var isAdded = false

    static let games: [CardGame] = [.magic, .pokemon, .yugioh]
    nonisolated static let germanKey = "kartenwert.lookup.german"

    /// Angaben als Kartendaten für die Abfrage. Der Name gilt als englischer Name; bei Pokémon sucht `LivePrices.lookup` auch in der Sprache der App.
    nonisolated static func facts(game: CardGame, name: String, setCode: String, number: String, foil: Bool) -> CardFacts {
        func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespaces) }
        return CardFacts(name: clean(name), nameEn: clean(name), game: game.rawValue, setName: "",
                         setCode: game == .magic ? clean(setCode) : "", number: clean(number), rarity: "",
                         variant: foil && game != .yugioh ? "Foil" : "", language: "English", year: "")
    }

    /// Gesucht wird mit dem Namen oder allein mit der aufgedruckten Nummer.
    nonisolated static func canSearch(_ facts: CardFacts) -> Bool {
        !facts.name.isEmpty || LivePrices.canSearchByNumber(facts)
    }

    private var facts: CardFacts { Self.facts(game: game, name: name, setCode: setCode, number: number, foil: foil) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("lookup.game"), selection: $game) {
                        ForEach(Self.games) { Text($0.title).tag($0) }
                    }
                    TextField(game == .pokemon ? T("lookup.name.pokemon") : T("lookup.name"), text: $name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                    if game == .magic {
                        TextField(T("lookup.set"), text: $setCode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                    }
                    TextField(T("lookup.number.\(game.rawValue)"), text: $number)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                    if game != .yugioh { Toggle(T("lookup.foil"), isOn: $foil).tint(KWStyle.gain) }
                    if game == .pokemon { Toggle(T("lookup.german"), isOn: $isGerman).tint(KWStyle.gain) }
                } footer: {
                    Text(T("lookup.footer") + " " + T("lookup.byNumber.\(game.rawValue)"))
                }
                .listRowBackground(KWStyle.soft)
                Section {
                    Button {
                        Task { await search() }
                    } label: {
                        HStack {
                            Text(T("lookup.search")).fontWeight(.semibold)
                            Spacer()
                            if isLoading { ProgressView() }
                        }
                    }
                    .tint(KWStyle.fg)
                    .disabled(!Self.canSearch(facts) || isLoading)
                }
                .listRowBackground(KWStyle.soft)
                if let outcome {
                    Section {
                        switch outcome {
                        case .found(let hit):
                            found(hit)
                        case .several(let hits):
                            Text(T("lookup.several")).font(.subheadline).foregroundStyle(KWStyle.mute)
                            ForEach(hits) { hit in
                                Button { choose(hit) } label: { title(hit.facts).contentShape(Rectangle()) }
                                    .tint(KWStyle.fg)
                            }
                        case .tooMany:
                            Text(T("lookup.many")).font(.subheadline).foregroundStyle(KWStyle.mute)
                        case .nothing:
                            Text(T("lookup.none")).font(.subheadline).foregroundStyle(KWStyle.mute)
                        case .shared:
                            Text(T("price.unknown.yugioh")).font(.subheadline).foregroundStyle(KWStyle.mute)
                        case .offline:
                            Text(T("price.offline")).font(.subheadline).foregroundStyle(KWStyle.mute)
                        }
                    }
                    .listRowBackground(KWStyle.soft)
                }
            }
            .scrollContentBackground(.hidden)
            .kwScreen()
            .navigationTitle(T("lookup.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } }
            }
            // Ein Preis gilt nur für die Angaben, mit denen gefragt wurde.
            .onChange(of: facts) { _, _ in outcome = nil }
            .onChange(of: isGerman) { _, _ in outcome = nil }
        }
    }

    /// Name und Ausgabe, damit klar ist, zu welcher Karte der Preis gehört.
    private func title(_ facts: CardFacts) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(facts.name).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            Text(facts.parts.joined(separator: ", "))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func found(_ hit: LookupHit) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            title(hit.facts)
            if let quote = hit.quote {
                PriceBlock(basis: .market(unit: quote.trend, quote: quote), currency: quote.currency,
                           isOtherLanguage: Valuation.languageCaveat(hit.facts) != nil)
                PriceNotes(basis: .market(unit: quote.trend, quote: quote), currency: quote.currency,
                           languageCaveat: Valuation.languageCaveat(hit.facts) ?? T("live.caveat.language"))
            } else {
                Text(T("price.unknown.database")).font(.subheadline).foregroundStyle(KWStyle.mute)
            }
            if isAdded {
                Text(T("result.added")).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                    .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                Button(T("result.add")) { add(hit) }.buttonStyle(.kwFilled)
            }
        }
        .padding(.vertical, 6)
    }

    private func choose(_ hit: LookupHit) {
        Haptics.tap()
        isAdded = false
        outcome = .found(hit)
    }

    private func add(_ hit: LookupHit) {
        guard !isAdded else { return }
        Self.collect(hit, in: context, badges: badges)
        Haptics.success()
        withAnimation { isAdded = true }
    }

    /// Legt die Karte mit Preis, Quelle und Datum der Abfrage ab, ohne Foto und ohne Aussage zum Zustand (getestet).
    @MainActor @discardableResult
    static func collect(_ hit: LookupHit, in context: ModelContext, badges: BadgeStore, now: Date = .now) -> CollectedCard {
        let card = CollectedCard(analysis: .manual(facts: hit.facts), photo: nil)
        card.note(hit.quote.map { LiveAnswer.found($0) } ?? .nothing, now: now)
        context.insert(card)
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
        return card
    }

    private func search() async {
        let asked = facts
        let askedGerman = game == .pokemon && isGerman
        isLoading = true
        let answer = await LivePrices.lookup(asked, isGerman: askedGerman)
        isLoading = false
        guard asked == facts, askedGerman == (game == .pokemon && isGerman) else { return }
        isAdded = false
        outcome = answer
        if case .found = answer { Haptics.success() }
    }
}
