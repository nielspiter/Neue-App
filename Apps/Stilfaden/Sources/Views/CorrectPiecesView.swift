import SwiftUI
import PhotoCore

/// Erkannte Teile korrigieren (Name, Art, Farbe, Material, „nicht im Bild“) und danach neu auswerten oder nur übernehmen.
struct CorrectPiecesView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    let items: [DetectedItem]
    let rerunsLeft: Int
    let canRerun: Bool
    /// Neu auswerten; gibt bei Fehler einen Hinweis zurück.
    let onRerun: ([PieceEdit], String) async -> String?
    let onApply: ([PieceEdit]) -> Void

    @State private var edits: [PieceEdit] = []
    @State private var note = ""
    @State private var busy = false
    @State private var problem: String?

    private var changed: Bool {
        zip(edits, items).contains { $0.differs(from: $1) } || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(T("correct.intro")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                ForEach($edits) { $edit in
                    Section(T("correct.piece", edit.id + 1)) {
                        Toggle(isOn: $edit.removed) { Label(T("correct.removed"), systemImage: "eye.slash") }
                        if !edit.removed {
                            TextField(T("manual.name.placeholder"), text: $edit.name)
                            Picker(T("detail.category"), selection: $edit.category) {
                                ForEach(GarmentCategory.allCases) { Text($0.title).tag($0) }
                            }
                            shades(for: $edit)
                            TextField(T("correct.material"), text: $edit.material)
                        }
                    }
                }
                Section {
                    TextField(T("correct.note"), text: $note, axis: .vertical).lineLimit(2...4)
                } footer: {
                    Text(T("correct.footer", rerunsLeft))
                }
                if let problem {
                    Section { Label(problem, systemImage: "exclamationmark.triangle").foregroundStyle(.orange) }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("correct.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() }.disabled(busy) }
            }
            .safeAreaInset(edge: .bottom) { actions }
            .interactiveDismissDisabled(busy)
            .onAppear {
                if edits.isEmpty { edits = items.enumerated().map { PieceEdit(index: $0.offset, item: $0.element) } }
            }
        }
    }

    private func shades(for edit: Binding<PieceEdit>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ManualGarmentView.palette, id: \.self) { shade in
                    let chosen = edit.wrappedValue.colorHex.lowercased() == shade.hex.lowercased()
                    Button {
                        edit.wrappedValue.colorHex = shade.hex
                        edit.wrappedValue.colorName = T(shade.key)
                    } label: {
                        Swatch(hex: shade.hex, category: edit.wrappedValue.category, size: 34)
                            .overlay(Circle().strokeBorder(theme.accent, lineWidth: chosen ? 3 : 0).padding(-3))
                            .padding(4)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(shade.key))
                    .accessibilityAddTraits(chosen ? .isSelected : [])
                }
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if canRerun {
                Button {
                    busy = true
                    problem = nil
                    Task {
                        let message = await onRerun(edits, note)
                        busy = false
                        if let message { problem = message } else { dismiss() }
                    }
                } label: {
                    if busy {
                        HStack(spacing: 8) { ProgressView(); Text(T("correct.busy")) }
                    } else {
                        Label(T("correct.rerun"), systemImage: "arrow.triangle.2.circlepath")
                    }
                }
                .buttonStyle(.primary)
                .disabled(!changed || busy || rerunsLeft <= 0)
            }
            Button(T("correct.apply")) {
                onApply(edits)
                dismiss()
            }
            .buttonStyle(.secondary)
            .disabled(busy || !zip(edits, items).contains { $0.differs(from: $1) })
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }
}
