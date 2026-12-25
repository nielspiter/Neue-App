import SwiftUI
import PhotoCore

/// Laufender Ansitz als Zeile auf Karte und Ansitz: „Ansitz seit 15:40“, darunter der Sitz. Tipp öffnet den Sitz.
struct RunningSittingRow: View {
    let sitting: Sitting
    let action: () -> Void

    var body: some View {
        Button { Haptics.tap(); action() } label: {
            HStack(spacing: 10) {
                SeatIcon(size: 22, line: 2).foregroundStyle(AppRecipe.onInk)
                    .frame(width: 34, height: 34)
                    .background(AppRecipe.ink, in: Circle())
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("sitting.since", sitting.startText())).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
                    Text(sitting.seatName).jk(13).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right").jk(13, .semibold).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .padding(.leading, 6)
            .padding(.trailing, 14)
            .padding(.vertical, 5)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Beginn und Ende eines Ansitzes ändern oder ihn löschen. Auch für einen vergessenen: Dann fragt die Seite nach dem Ende.
struct SittingSheet: View {
    let sitting: Sitting
    let onSave: (Date, Date) -> Void
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var start: Date
    @State private var end: Date
    @State private var confirmDelete = false

    init(sitting: Sitting, onSave: @escaping (Date, Date) -> Void, onDelete: @escaping () -> Void) {
        self.sitting = sitting
        self.onSave = onSave
        self.onDelete = onDelete
        _start = State(initialValue: sitting.start)
        // Vergessen: nichts vermuten, das Ende steht zuerst auf dem Beginn und muss gewählt werden.
        _end = State(initialValue: sitting.end ?? sitting.start)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("sitting.start"), selection: $start, in: entryDates())
                    DatePicker(T("sitting.end"), selection: $end, in: start...max(start, entryDates().upperBound))
                } header: {
                    Text(sitting.seatName)
                } footer: {
                    if sitting.end == nil { Text(T("sitting.forgotten")) }
                }
                Button(role: .destructive) { confirmDelete = true } label: { Text(T("sitting.delete")).foregroundStyle(AppRecipe.bad) }
            }
            .scrollContentBackground(.hidden)
            .background(AppRecipe.page)
            .navigationTitle(T("tab.sit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { onSave(start, end); dismiss() }.disabled(end <= start)
                }
            }
            .onChange(of: start) { _, new in if end < new { end = new } }
            .confirmationDialog(T("form.delete.named", sitting.seatName), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) { onDelete(); dismiss() }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
        .tint(AppRecipe.ink)
        .presentationDetents([.medium, .large])
        .presentationBackground(AppRecipe.page)
    }
}
