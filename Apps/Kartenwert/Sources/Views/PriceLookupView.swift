import SwiftUI
import PhotoCore

/// Marktpreis gratis von Hand nachsehen: Name, Set, Nummer. Ohne Foto, ohne KI, ohne Abo.
/// Grund: Scryfall erlaubt keine Bezahlschranke vor seinen Daten (SOLL 7c); gilt hier für alle drei Datenbanken.
struct PriceLookupView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    @State private var game: CardGame = .magic
    @State private var name = ""
    @State private var setCode = ""
    @State private var number = ""
    @State private var foil = false
    @State private var loading = false
    @State private var quote: LiveQuote?
    @State private var searched = false

    static let games: [CardGame] = [.magic, .pokemon, .yugioh]

    /// Angaben als Kartendaten für die Abfrage (englischer Name, wie in den Datenbanken).
    static func facts(game: CardGame, name: String, setCode: String, number: String, foil: Bool) -> CardFacts {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return CardFacts(name: trimmed, nameEn: trimmed, game: game.rawValue, setName: "", setCode: setCode.trimmingCharacters(in: .whitespaces),
                         number: number.trimmingCharacters(in: .whitespaces), rarity: "", variant: foil ? "Foil" : "", language: "English", year: "")
    }

    private var canSearch: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && !loading }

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
                    if game != .yugioh {
                        TextField(T("lookup.set"), text: $setCode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                        TextField(T("lookup.number"), text: $number)
                            .autocorrectionDisabled()
                        Toggle(T("lookup.foil"), isOn: $foil)
                    }
                } footer: {
                    Text(T("lookup.footer"))
                }
                Section {
                    Button {
                        Task { await search() }
                    } label: {
                        HStack {
                            Text(T("lookup.search")).font(theme.font(.body, weight: .semibold))
                            Spacer()
                            if loading { ProgressView() }
                        }
                    }
                    .disabled(!canSearch)
                }
                if searched && !loading {
                    Section {
                        LivePriceRow(quote: quote, isLoading: false, isSupported: true)
                        if quote != nil, let caveat = Valuation.liveCaveat(for: Self.facts(game: game, name: name, setCode: setCode, number: number, foil: foil)) {
                            Text(caveat).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        if quote == nil {
                            Text(T("lookup.none")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(T("lookup.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .onChange(of: game) { _, _ in searched = false; quote = nil }
        }
    }

    private func search() async {
        loading = true
        quote = await LivePrices.fetch(for: Self.facts(game: game, name: name, setCode: setCode, number: number, foil: foil), currency: "EUR")
        loading = false
        searched = true
        if quote != nil { Haptics.success() }
    }
}
