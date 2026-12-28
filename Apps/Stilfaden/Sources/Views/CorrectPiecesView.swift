import SwiftUI
import PhotoCore

/// Erkannte Teile korrigieren (Name, Art, Farbe, Material, „nicht im Bild“) und danach neu auswerten oder nur übernehmen.
struct CorrectPiecesView: View {
    @Environment(\.dismiss) private var dismiss

    let items: [DetectedItem]
    /// Der ganze Schrank: Hier lässt sich ein erkanntes Teil einem eigenen zuordnen.
    let garments: [Garment]
    let rerunsLeft: Int
    let canRerun: Bool
    /// Neu auswerten; gibt bei Fehler einen Hinweis zurück.
    let onRerun: ([PieceEdit], String) async -> String?
    let onApply: ([PieceEdit]) -> Void

    @State private var edits: [PieceEdit] = []
    @State private var note = ""
    @State private var busy = false
    @State private var problem: String?

    private var piecesChanged: Bool { zip(edits, items).contains { $0.differs(from: $1) } }
    private var changed: Bool { piecesChanged || !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    /// Alles weggenommen: Dann bliebe kein Teil übrig, das man speichern könnte.
    private var nothingLeft: Bool { !edits.isEmpty && edits.allSatisfy(\.removed) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(canRerun ? T("correct.intro") : T("correct.intro.apply")).font(Face.body).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach($edits) { $edit in piece($edit).padding(.top, 28) }
                    if canRerun {
                        TextField(T("correct.note"), text: $note, axis: .vertical).lineLimit(1...4).font(Face.body)
                            .padding(16).background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous)).padding(.top, 28)
                        Text(T("correct.footer", rerunsLeft)).font(Face.small).foregroundStyle(Tone.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                    }
                    if let problem {
                        Text(problem).font(Face.body).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                    }
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .pageGround()
            .navigationTitle(T("correct.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { CloseMark(label: T("common.cancel")) { dismiss() }.disabled(busy) }
            }
            .safeAreaInset(edge: .bottom) { actions }
            .interactiveDismissDisabled(busy)
            .onAppear {
                if edits.isEmpty { edits = items.enumerated().map { PieceEdit(index: $0.offset, item: $0.element) } }
            }
        }
        .presentationBackground(Tone.page)
    }

    private func piece(_ edit: Binding<PieceEdit>) -> some View {
        let value = edit.wrappedValue
        let item = items.indices.contains(value.id) ? items[value.id] : nil
        let cut = GarmentCut.best(category: value.category, name: value.name, warmth: Warmth(rawValue: item?.warmth ?? "") ?? .medium,
                                  formality: item?.formality ?? 3)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                GarmentFigure(cut: cut, hex: value.colorHex).frame(width: 64, height: 74)
                    .opacity(value.removed ? 0.35 : 1)
                TextField(T("manual.name.placeholder"), text: edit.name, axis: .vertical).font(Face.strong).foregroundStyle(Tone.ink)
                    .disabled(value.removed)
            }
            .padding(.bottom, 6)
            if !value.removed {
                Menu {
                    Picker(T("detail.category"), selection: edit.category) {
                        ForEach(GarmentCategory.allCases) { Text($0.title).tag($0) }
                    }
                } label: { TapRow(title: value.category.title, symbol: "chevron.up.chevron.down") }
                let mine = garments.filter { $0.category == value.category }.map(\.name).sorted()
                if !mine.isEmpty || !value.owned.isEmpty {
                    Menu {
                        Picker(T("correct.owned"), selection: edit.owned) {
                            Text(T("correct.owned.none")).tag("")
                            if !value.owned.isEmpty && !mine.contains(value.owned) { Text(value.owned).tag(value.owned) }
                            ForEach(mine, id: \.self) { Text($0).tag($0) }
                        }
                    } label: {
                        TapRow(title: T("correct.owned"), detail: value.owned.isEmpty ? T("correct.owned.none") : value.owned,
                               symbol: "chevron.up.chevron.down")
                    }
                }
                ShadeLine(hex: value.colorHex) { shade in
                    edit.wrappedValue.colorHex = shade.hex
                    edit.wrappedValue.colorName = T(shade.key)
                }
                .padding(.vertical, 12).overlay(alignment: .bottom) { Hairline() }
                TextField(T("correct.material"), text: edit.material).font(Face.body).frame(minHeight: 56)
                    .overlay(alignment: .bottom) { Hairline() }
            }
            Toggle(T("correct.removed"), isOn: edit.removed).font(Face.body).tint(Tone.ink).frame(minHeight: 56)
                .overlay(alignment: .bottom) { Hairline() }
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if canRerun {
                Button {
                    busy = true
                    problem = nil
                    Task { @MainActor in
                        let message = await onRerun(edits, note)
                        busy = false
                        if let message { problem = message } else { dismiss() }
                    }
                } label: {
                    if busy {
                        HStack(spacing: 10) { ProgressView().tint(Tone.ink); Text(T("correct.busy")) }
                    } else {
                        Text(T("correct.rerun"))
                    }
                }
                .buttonStyle(.ink)
                .disabled(!changed || busy || rerunsLeft <= 0 || nothingLeft)
            }
            Button(T("correct.apply")) {
                onApply(edits)
                dismiss()
            }
            .buttonStyle(.quietInk)
            .disabled(busy || !piecesChanged || nothingLeft)
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .background(Tone.page)
    }
}
