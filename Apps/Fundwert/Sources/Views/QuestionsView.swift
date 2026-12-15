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
                        // Platz 1 nach Abstimmung mit Astra: Anfragezettel je Stück, freie Eingabe sofort erreichbar.
                        if let current = withQuestions.first ?? collection.first {
                            zettel(current)
                        }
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
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("tab.questions"))
            .solidHeader()
            .sheet(item: $asking) { AskSheet(find: $0) }
            .sheet(isPresented: $choosing) { chooser }
        }
    }

    /// Anfragezettel: Foto und Name des Stücks, darunter das Eingabefeld (öffnet das Gespräch mit Tastatur).
    private func zettel(_ find: Find) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 64)
                VStack(alignment: .leading, spacing: 2) {
                    Text(find.title).font(InvFont.head(19, relativeTo: .title3)).foregroundStyle(Inv.ink).lineLimit(2)
                    if let period = find.analysis?.period.label, !period.isEmpty { Text(period).font(InvFont.text(14, relativeTo: .footnote)).foregroundStyle(.secondary).lineLimit(1) }
                }
                Spacer(minLength: 4)
            }
            Button { asking = find } label: {
                HStack {
                    Text(T("inv.ask.field")).font(InvFont.text(16)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Image(systemName: "square.and.pencil").foregroundStyle(Inv.ink)
                }
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .background(Inv.paper, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle.invCard.strokeBorder(Inv.line, lineWidth: 1))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("inv.ask.field"))
            .accessibilityHint(find.title)
            if collection.count > 1 {
                Button { choosing = true } label: {
                    Text(T("inv.ask.other")).font(InvFont.text(15, weight: .semibold)).foregroundStyle(Inv.ink)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(Inv.card, in: RoundedRectangle.invCard)
        .overlay(RoundedRectangle.invCard.strokeBorder(Inv.line, lineWidth: 1))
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

    /// Gespräch je Stück als Karteikarte: Inventarnummer und Zahl der Fragen in Mono, letzte Frage als Titel.
    private func row(_ find: Find) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(find.title).lineLimit(1)
                Spacer(minLength: 8)
                Text(T("questions.count", find.questions.count))
            }
            .font(InvFont.text(13, relativeTo: .footnote, weight: .semibold))
            .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 52)
                Text(find.questions.last?.question ?? "")
                    .font(InvFont.text(16, weight: .semibold)).foregroundStyle(Inv.ink)
                    .lineLimit(2).multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .frame(minHeight: 44)
        .background(Inv.card, in: RoundedRectangle.invCard)
        .overlay(RoundedRectangle.invCard.strokeBorder(Inv.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("questions.row.meta", find.title, find.questions.count) + ". " + (find.questions.last?.question ?? ""))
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
