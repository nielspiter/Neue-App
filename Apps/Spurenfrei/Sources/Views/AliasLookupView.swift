import SwiftUI
import PhotoCore

/// Nachschlagen ohne Foto: unter welchen Namen ein Allergen oder eine Unverträglichkeit in Zutatenlisten steht.
/// Dieselbe Liste, mit der Spurenfrei auf dem iPhone abgleicht. Frei, ohne Abo.
struct AliasLookupView: View {
    @State private var search = ""

    private func names(of allergen: Allergen) -> [String] {
        guard let entry = AllergenTable.entries[allergen] else { return [] }
        return Self.pretty(entry.anywhere + entry.wordStart + entry.exact)
    }

    private func unsure(of allergen: Allergen) -> [String] {
        Self.unsureNames(AllergenTable.entries[allergen] ?? AllergenTable.Entry())
    }

    private func notCounted(of allergen: Allergen) -> [String] {
        Self.notCountedNames(AllergenTable.entries[allergen] ?? AllergenTable.Entry())
    }

    /// Lauf 13 (Z4): „möglich“ samt `unsureDespite` („Buchweizennudel“).
    static func unsureNames(_ entry: AllergenTable.Entry) -> [String] {
        pretty(entry.unsure + entry.unsureDespite + entry.unsureExact)
    }

    /// Lauf 13 (Z4): „zählt nicht“ ohne die Wörter, die „möglich trotz Ausnahme“ sind („Buchweizennudel“ steht unter
    /// „möglich“; „Buchweizen“ allein zählt weiter nicht).
    static func notCountedNames(_ entry: AllergenTable.Entry) -> [String] {
        let despite = Set(entry.unsureDespite.map { Detector.normalize($0) })
        let kept: [String] = entry.excluded.filter { !despite.contains(Detector.normalize($0)) }
        return pretty(kept)
    }

    /// Ohne Dopplungen, mit großem Anfangsbuchstaben, sortiert.
    static func pretty(_ list: [String]) -> [String] {
        var seen = Set<String>()
        return list.compactMap { term -> String? in
            let key = Matching.key(term)
            guard !key.isEmpty, !seen.contains(key) else { return nil }
            seen.insert(key)
            return term.prefix(1).uppercased() + term.dropFirst()
        }
        .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    private func matches(_ title: String, _ terms: [String]) -> Bool {
        let q = Matching.key(search)
        guard !q.isEmpty else { return true }
        return Matching.key(title).contains(q) || terms.contains { Matching.key($0).contains(q) }
    }

    var body: some View {
        List {
            Section {
                Text(T("lookup.intro", AllergenTable.stand)).font(.footnote).foregroundStyle(.secondary)
            }
            Section(T("lookup.allergens")) {
                ForEach(Allergen.allCases.filter { matches($0.title, names(of: $0)) }) { allergen in
                    DisclosureGroup {
                        Text(names(of: allergen).joined(separator: " · ")).font(.subheadline)
                        if !unsure(of: allergen).isEmpty {
                            Text(T("lookup.unsure", unsure(of: allergen).joined(separator: ", ")))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        if !notCounted(of: allergen).isEmpty {
                            Text(T("lookup.excluded", notCounted(of: allergen).joined(separator: ", ")))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            AllergenLetter(allergen: allergen, tint: AppRecipe.theme.accent)
                            Text(allergen.title)
                            Spacer()
                            Text("\(names(of: allergen).count)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Section {
                ForEach(IntoleranceGroup.all.filter { matches($0.title, $0.terms) }) { group in
                    DisclosureGroup {
                        Text(Self.pretty(group.terms).joined(separator: " · ")).font(.subheadline)
                        // Lauf 18 (G2): Wörter, die nur „möglich“ ergeben (Fruktose: Fruchtsaft, Trockenfrüchte).
                        if !group.unsure.isEmpty {
                            Text(T("lookup.unsure", Self.pretty(group.unsure).joined(separator: ", ")))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        if !group.excluded.isEmpty {
                            Text(T("lookup.excluded", Self.pretty(group.excluded).joined(separator: ", ")))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    } label: {
                        Text(group.title)
                    }
                }
            } header: {
                Text(T("lookup.groups"))
            } footer: {
                Text(T("lookup.footer"))
            }
        }
        .searchable(text: $search, prompt: T("lookup.search"))
        .navigationTitle(T("lookup.title"))
    }
}
