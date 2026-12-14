import SwiftUI
import PhotoCore

/// „Meine Zettel“: alle Zettel, neueste zuerst, nur auf diesem iPhone. Jeder Zettel lässt sich löschen.
struct NotesView: View {
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @State private var toDelete: Zettel? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("notes.local"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
                if store.notes.isEmpty {
                    // Links ausgerichtet, mit klarem nächsten Schritt (keine zentrierte Leere).
                    VStack(alignment: .leading, spacing: Look.tight) {
                        Text(T("notes.empty.title"))
                            .font(Look.sectionTitle)
                            .foregroundStyle(Look.ink)
                        Text(T("notes.empty.text"))
                            .font(Look.body)
                            .foregroundStyle(Look.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .boxed()
                } else {
                    ForEach(store.notes) { zettel in
                        VStack(alignment: .leading, spacing: 6) {
                            NoteRow(zettel: zettel) { asker.path = [.note(zettel.id)] }
                            Button(T("notes.delete")) { toDelete = zettel }
                                .font(Look.small)
                                .foregroundStyle(Look.caution)
                                .frame(minHeight: 44)
                        }
                    }
                }
            }
            .padding(.horizontal, Look.gutter)
            .padding(.bottom, Look.gap * 2)
        }
        .confirmationDialog(
            T("notes.delete.confirm"),
            isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
            titleVisibility: .visible,
            presenting: toDelete
        ) { zettel in
            Button(T("notes.delete"), role: .destructive) { store.delete(id: zettel.id) }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}

/// Eine Zeile mit Datum, Art und Überschrift eines Zettels; ganze Zeile antippbar.
struct NoteRow: View {
    let zettel: Zettel
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: Look.tight) {
                    Text(zettel.date.noteStamp)
                        .font(Look.small)
                        .foregroundStyle(Look.mute)
                    if zettel.mode == .scam {
                        Text(VerdictStamp.title(zettel.note.verdict))
                            .font(Look.small.weight(.bold))
                            .textCase(.uppercase)
                            .foregroundStyle(VerdictStamp.color(zettel.note.verdict))
                    }
                }
                Text(zettel.note.title.isEmpty ? zettel.question : zettel.note.title)
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("notes.open"))
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .boxed()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
