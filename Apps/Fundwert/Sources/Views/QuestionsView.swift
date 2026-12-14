import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Fragen“ (Leitbild: eigener Helfer-Reiter). Alle Fragen zu eigenen Stücken an einem Ort; jede Frage gehört zu einem
/// gespeicherten Stück, damit die Antwort sich auf dessen Fotos bezieht (Datenblatt APP.md, „Frage zum Stück“).
struct QuestionsView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    let onScan: () -> Void

    @State private var asking: Find?
    @State private var choosing = false

    /// Stücke mit Fragen, das mit der jüngsten Frage zuerst.
    private var withQuestions: [Find] {
        finds.filter { !$0.questions.isEmpty }
            .sorted { ($0.questions.last?.date ?? .distantPast) > ($1.questions.last?.date ?? .distantPast) }
    }

    private var collection: [Find] { finds.filter(\.inCollection) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("questions.lead"))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if collection.isEmpty {
                        empty
                    } else {
                        Button { choosing = true } label: {
                            Label(T("questions.new"), systemImage: "plus.bubble")
                        }
                        .buttonStyle(.primary)
                        if withQuestions.isEmpty {
                            CatalogHeading(T("questions.suggestions"))
                            FlowChips(keys: AskSheet.suggestions) { _ in choosing = true }
                        } else {
                            CatalogHeading(T("questions.recent"))
                            ForEach(withQuestions) { find in
                                Button { asking = find } label: { row(find) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("tab.questions"))
            .solidHeader()
            .sheet(item: $asking) { AskSheet(find: $0) }
            .sheet(isPresented: $choosing) { chooser }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("questions.empty")).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
            Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                .buttonStyle(.primary)
        }
        .padding(16)
        .cardSurface()
    }

    private func row(_ find: Find) -> some View {
        HStack(spacing: 12) {
            FindThumb(data: find.photo, size: 52)
            VStack(alignment: .leading, spacing: 3) {
                Text(find.questions.last?.question ?? "")
                    .font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                    .lineLimit(2).multilineTextAlignment(.leading)
                Text(T("questions.row.meta", find.title, find.questions.count))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }
        .padding(12)
        .frame(minHeight: 44)
        .cardSurface()
    }

    /// Stück wählen, zu dem die neue Frage gehört.
    private var chooser: some View {
        NavigationStack {
            List(collection) { find in
                Button {
                    choosing = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { asking = find }
                } label: {
                    HStack(spacing: 12) {
                        FindThumb(data: find.photo, size: 44)
                        Text(find.title).foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle(T("questions.choose"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { choosing = false } }
            }
        }
    }
}
