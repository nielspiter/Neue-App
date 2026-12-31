import SwiftUI
import PhotoCore

/// Art wählen: zuerst die eigenen Zielfische, dann alle Arten. Den Vorschlag aus dem Foto bestätigt `SpeciesSheet`.
struct SpeciesPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: FishSpecies
    var targets: [FishSpecies] = []
    @State private var search = ""

    private var list: [FishSpecies] {
        let all = FishSpecies.selectable
        guard !search.isEmpty else { return all.filter { !targets.contains($0) } }
        return all.filter { $0.title.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        VStack(spacing: 0) {
            FangHeader(title: T("result.species.edit"), symbol: "xmark", label: T("common.cancel")) { dismiss() }
            FangSearchField(text: $search, prompt: T("species.search"))
                .padding(.horizontal, FangStyle.gutter)
                .padding(.vertical, 8)
            List {
                if search.isEmpty {
                    if !targets.isEmpty {
                        Section(T("profile.section.targets")) {
                            ForEach(targets) { row($0) }
                        }
                    }
                }
                Section {
                    if list.isEmpty {
                        Text(T("species.none"))
                            .font(FangStyle.font(15))
                            .foregroundStyle(FangStyle.sub)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, 12)
                            .listRowInsets(EdgeInsets(top: 0, leading: FangStyle.gutter, bottom: 0, trailing: FangStyle.gutter))
                            .listRowSeparator(.hidden)
                            .listRowBackground(FangStyle.paper)
                    }
                    ForEach(list) { row($0) }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
        }
        .padding(.top, 10)
        .fangBackground()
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

/// Suchfeld auf leiser Fläche (Fangbuch, Artenliste).
struct FangSearchField: View {
    @Binding var text: String
    let prompt: String
    /// Erscheint das Feld erst auf Wunsch, steht die Tastatur gleich bereit.
    var focusesOnAppear = false
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(FangStyle.sub).accessibilityHidden(true)
            TextField(prompt, text: $text)
                .font(FangStyle.text(.body))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isFocused)
                .onAppear { if focusesOnAppear { isFocused = true } }
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(FangStyle.sub)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // Die Tippfläche ist 44 groß, das Feld wächst davon nicht.
                .padding(.vertical, -8)
                .padding(.trailing, -14)
                .accessibilityLabel(T("search.clear"))
            }
        }
        .foregroundStyle(FangStyle.ink)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .background(FangStyle.shade, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// Köder-Auswahl als waagerechte Reihe von Pillen, 48 pt hoch für nasse Hände. Beim Öffnen steht der gewählte Köder ganz im Bild; am rechten
/// Ende läuft die Reihe weich aus: Man sieht, dass sie weitergeht.
struct BaitPicker: View {
    @Binding var selection: Bait
    let baits: [Bait]
    private static let fade: CGFloat = 28
    /// Der beim Öffnen gewählte Köder steht vorn. So ist er ganz zu sehen, und links ragt kein angeschnittenes Wort herein.
    @State private var first: Bait?

    /// Der gewählte zuerst, die anderen in ihrer Reihenfolge (reine Logik, getestet).
    nonisolated static func ordered(_ baits: [Bait], first: Bait) -> [Bait] {
        guard baits.contains(first) else { return baits }
        return [first] + baits.filter { $0 != first }
    }

    var body: some View {
        row
        // Beim Antippen eines anderen bleibt die Reihe stehen.
        .onAppear { if first == nil { first = selection } }
        .mask {
            HStack(spacing: 0) {
                Rectangle()
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: Self.fade)
            }
        }
    }

    private var row: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.ordered(baits, first: first ?? selection)) { bait in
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
            // Der letzte Köder rollt ganz aus dem Auslauf heraus.
            .padding(.trailing, Self.fade)
        }
    }
}
