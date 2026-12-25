import SwiftUI
import PhotoCore

/// Art bestätigen oder berichtigen: oben auf Wunsch der Vorschlag aus dem Foto, dann die eigenen Zielfische, dann alle Arten.
struct SpeciesPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: FishSpecies
    var targets: [FishSpecies] = []
    /// Name des Vorschlags und was „Art stimmt“ tut; `nil` = nichts zu bestätigen.
    var suggestion: (name: String, confirm: () -> Void)? = nil
    @State private var search = ""

    private var list: [FishSpecies] {
        let all = FishSpecies.selectable
        guard !search.isEmpty else { return all.filter { !targets.contains($0) } }
        return all.filter { $0.title.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            List {
                if search.isEmpty {
                    if let suggestion {
                        Button(T("result.species.confirm.named", suggestion.name)) {
                            suggestion.confirm()
                            dismiss()
                        }
                        .buttonStyle(FangPrimaryButtonStyle())
                        .listRowSeparator(.hidden)
                        .listRowBackground(FangStyle.paper)
                    }
                    if !targets.isEmpty {
                        Section(T("profile.section.targets")) {
                            ForEach(targets) { row($0) }
                        }
                    }
                }
                Section {
                    ForEach(list) { row($0) }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .fangBackground()
            .searchable(text: $search)
            .navigationTitle(T("result.species.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
        }
    }

    private func row(_ species: FishSpecies) -> some View {
        Button {
            selection = species
            dismiss()
        } label: {
            HStack(spacing: 12) {
                FishThumb(picture: .drawing(.of(species)))
                Text(species.title)
                    .font(FangStyle.font(17, species == selection ? .semibold : .regular))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(species.title)
                Spacer(minLength: 0)
                if species == selection {
                    Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(FangStyle.chartreuse)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(species == selection ? .isSelected : [])
        .listRowInsets(EdgeInsets(top: 10, leading: FangStyle.gutter, bottom: 10, trailing: FangStyle.gutter))
        .listRowSeparatorTint(FangStyle.hairline)
        .listRowBackground(FangStyle.paper)
    }
}

/// Köder-Auswahl als waagerechte Reihe von Pillen, 48 pt hoch für nasse Hände.
struct BaitPicker: View {
    @Binding var selection: Bait
    let baits: [Bait]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(baits) { bait in
                    let selected = bait == selection
                    Button {
                        Haptics.tick()
                        selection = bait
                    } label: {
                        Text(bait.title)
                            .font(FangStyle.text(.subheadline, bold: selected))
                            .lineLimit(1)
                            .foregroundStyle(selected ? FangStyle.onChartreuse : FangStyle.ink)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 48)
                            .background(Capsule().fill(selected ? FangStyle.chartreuse : FangStyle.shade))
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
    }
}
