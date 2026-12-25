import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Fragen“ (Leitbild: eigener Helfer-Reiter). Jede Frage gehört zu einem gespeicherten Stück, damit die Antwort sich auf
/// dessen Fotos bezieht (Datenblatt APP.md, „Frage zum Stück“). Darunter die Leitfäden zum Nachlesen, ohne KI und ohne Internet.
struct QuestionsView: View {
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    let onScan: () -> Void

    /// Geöffnetes Gespräch: Stück und, wenn angetippt, eine vorgeschlagene Frage.
    private struct Asking: Identifiable {
        let find: Find
        var question = ""
        var id: UUID { find.id }
    }

    @State private var asking: Asking?
    @State private var choosing = false
    @State private var showGuides = false

    /// Stücke mit Fragen, das mit der jüngsten Frage zuerst.
    private var withQuestions: [Find] {
        finds.filter { !$0.questions.isEmpty }
            .sorted { ($0.questions.last?.date ?? .distantPast) > ($1.questions.last?.date ?? .distantPast) }
    }

    private var collection: [Find] { finds.filter(\.inCollection) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Seitentitel(text: T("tab.questions"))
                    if let current = withQuestions.first ?? collection.first {
                        composer(current)
                        if current.questions.isEmpty {
                            FlowChips(keys: AskSheet.suggestions) { key in asking = Asking(find: current, question: T(key)) }
                        }
                        if !withQuestions.isEmpty {
                            VStack(alignment: .leading, spacing: 0) {
                                CatalogHeading(T("questions.recent"))
                                ForEach(withQuestions) { find in
                                    Button { asking = Asking(find: find) } label: { row(find) }.buttonStyle(.plain)
                                }
                            }
                        }
                    } else {
                        Preisbrett(tiefe: 46, kante: 14).padding(.top, 110).padding(.bottom, 12)
                        Text(T("questions.empty")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("inv.start.capture"), action: onScan).buttonStyle(.haupt)
                    }
                    VStack(spacing: 0) {
                        Rectangle().fill(Inv.line).frame(height: 1)
                        Button { showGuides = true } label: { InvZeile(title: T("guide.list.title")) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.top, 3)
                .padding(.bottom, 24)
            }
            .hauptseite()
            .navigationDestination(isPresented: $showGuides) { AntiqueGuidesView() }
            .sheet(item: $asking) { AskSheet(find: $0.find, question: $0.question) }
            .sheet(isPresented: $choosing) { chooser }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotGuides YES` öffnet die Leitfäden.
                if UserDefaults.standard.bool(forKey: "shotGuides") { showGuides = true }
            }
        }
    }

    /// Foto und Name des Stücks, darunter das Eingabefeld (öffnet das Gespräch mit Tastatur).
    private func composer(_ find: Find) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Kleinbrett(foto: StueckFoto(find: find), art: Stueckwert.von(find).art, breite: 84)
                VStack(alignment: .leading, spacing: 0) {
                    Text(find.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).lineLimit(3)
                    if collection.count > 1 {
                        InvLink(title: T("inv.ask.other")) { choosing = true }
                    }
                }
                Spacer(minLength: 4)
            }
            Button { asking = Asking(find: find) } label: {
                Text(T("inv.ask.field")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 18)
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                    .background(Inv.card, in: Capsule())
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(find.title)
        }
    }

    /// Letzte Frage groß, darunter das Stück.
    private func row(_ find: Find) -> some View {
        HStack(spacing: 14) {
            Kleinbrett(foto: StueckFoto(find: find), art: Stueckwert.von(find).art)
            VStack(alignment: .leading, spacing: 3) {
                Text(find.questions.last?.question ?? "").font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .lineLimit(3).multilineTextAlignment(.leading)
                Text(find.title).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .lineLimit(2).multilineTextAlignment(.leading)
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue).accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    /// Stück wählen, zu dem die neue Frage gehört.
    private var chooser: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(collection) { find in
                        Button {
                            choosing = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { asking = Asking(find: find) }
                        } label: { Regalzeile(stueck: Schaustueck(find)) }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.vertical, 16)
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("questions.choose"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { choosing = false } }
            }
        }
    }
}
