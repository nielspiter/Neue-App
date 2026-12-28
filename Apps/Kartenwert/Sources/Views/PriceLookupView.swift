import SwiftUI
import PhotoCore

/// Marktpreis gratis von Hand nachsehen: ohne Foto, ohne KI, ohne Abo (Scryfall erlaubt keine Bezahlschranke vor seinen
/// Daten; das gilt hier für alle drei Datenbanken).
struct PriceLookupView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var game: CardGame = .magic
    @State private var name = ""
    @State private var setCode = ""
    @State private var number = ""
    @State private var foil = false
    @State private var isLoading = false
    @State private var outcome: Outcome?

    enum Outcome: Equatable {
        case found(LiveQuote)
        case nothing
        /// Mehrere Ausgaben, nur ein gemeinsamer Preis.
        case shared
        case offline
    }

    static let games: [CardGame] = [.magic, .pokemon, .yugioh]

    /// Angaben als Kartendaten für die Abfrage. Der Name gilt als englischer Name, wie in den Datenbanken.
    static func facts(game: CardGame, name: String, setCode: String, number: String, foil: Bool) -> CardFacts {
        func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespaces) }
        return CardFacts(name: clean(name), nameEn: clean(name), game: game.rawValue, setName: "",
                         setCode: game == .magic ? clean(setCode) : "", number: clean(number), rarity: "",
                         variant: foil && game != .yugioh ? "Foil" : "", language: "English", year: "")
    }

    private var facts: CardFacts { Self.facts(game: game, name: name, setCode: setCode, number: number, foil: foil) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("lookup.game"), selection: $game) {
                        ForEach(Self.games) { Text($0.title).tag($0) }
                    }
                    TextField(T("lookup.name"), text: $name)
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
                } footer: {
                    Text(T("lookup.footer"))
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
                    .disabled(facts.name.isEmpty || isLoading)
                }
                .listRowBackground(KWStyle.soft)
                if let outcome {
                    Section {
                        switch outcome {
                        case .found(let quote):
                            VStack(alignment: .leading, spacing: 8) {
                                PriceBlock(basis: .market(unit: quote.trend, quote: quote), currency: quote.currency)
                                PriceNotes(basis: .market(unit: quote.trend, quote: quote), currency: quote.currency,
                                           languageCaveat: T("live.caveat.language"))
                            }
                            .padding(.vertical, 6)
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
        }
    }

    private func search() async {
        let asked = facts
        isLoading = true
        let answer = await LivePrices.fetch(for: asked, currency: "EUR")
        isLoading = false
        guard asked == facts else { return }
        switch answer {
        case .found(let quote):
            outcome = .found(quote)
            Haptics.success()
        case .nothing: outcome = .nothing
        case .shared: outcome = .shared
        case .offline: outcome = .offline
        }
    }
}
