import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Fragen“ (Leitbild: eigener Helfer-Reiter). Jede Frage gehört zu einem gespeicherten Stück, damit die Antwort sich auf
/// dessen Fotos bezieht (Datenblatt APP.md, „Frage zum Stück“). Darunter die Leitfäden zum Nachlesen, ohne KI und ohne Internet.
struct QuestionsView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @Query private var pieces: [Piece]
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
                    if let current = withQuestions.first ?? collection.first(where: { !offene($0).isEmpty }) ?? collection.first {
                        stellen(current)
                        eingabe(current)
                        if !withQuestions.isEmpty {
                            VStack(alignment: .leading, spacing: 0) {
                                CatalogHeading(T("questions.recent"))
                                ForEach(withQuestions) { find in
                                    Button { asking = Asking(find: find) } label: { row(find) }.buttonStyle(.plain)
                                }
                            }
                        }
                    } else {
                        Preisbrett(tiefe: 30, kante: 11).padding(.top, 110).padding(.bottom, 12)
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

    /// Fragen zu Stellen am Stück, die noch nicht gestellt sind.
    private func offene(_ find: Find) -> [Stellenfrage] {
        guard let analysis = find.analysis else { return [] }
        let asked = Set(find.questions.map(\.question))
        return Stellenfrage.zu(analysis).filter { !asked.contains($0.text) }
    }

    /// Das Stück mit Ziffern neben den Stellen, darunter zu jeder Stelle die Frage.
    private func stellen(_ find: Find) -> some View {
        let fragen = offene(find)
        return VStack(alignment: .leading, spacing: 14) {
            if typeSize.isAccessibilitySize {
                bild(find, fragen, stelle: nil)
                name(find)
            } else {
                GeometryReader { geo in
                    ZStack(alignment: .bottomTrailing) {
                        bild(find, fragen, stelle: 112 / max(geo.size.width, 1))
                        name(find)
                            .frame(width: max(geo.size.width - 216, 0), alignment: .leading)
                            .padding(.bottom, 44)
                    }
                }
                .frame(height: StueckAufBrett.hoehe(Self.hoehe, tiefe: 28, kante: 11))
            }
            VStack(spacing: 0) {
                ForEach(Array(fragen.enumerated()), id: \.element.id) { index, item in
                    Button { asking = Asking(find: find, question: item.text) } label: { zeile(item, index + 1) }.buttonStyle(.plain)
                }
            }
        }
    }

    private static let hoehe: CGFloat = 214

    private func bild(_ find: Find, _ fragen: [Stellenfrage], stelle: CGFloat?) -> some View {
        StueckAufBrett(foto: StueckFoto(find: find), stelle: stelle, hoehe: Self.hoehe, breite: 172, tiefe: 28, kante: 11,
                       punkte: fragen.compactMap(\.punkt))
    }

    private func name(_ find: Find) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(find.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).lineLimit(3)
            if let zeit = find.analysis?.period.label, !zeit.isEmpty {
                Text(zeit).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(2)
            }
            if collection.count > 1 {
                InvLink(title: T("inv.ask.other")) { choosing = true }
            }
        }
        .minimumScaleFactor(0.8)
        .multilineTextAlignment(.leading)
    }

    /// Links die Ziffer vom Bild; ein leerer Kreis heißt: Diese Stelle ist auf dem Foto nicht zu sehen.
    private func zeile(_ item: Stellenfrage, _ zahl: Int) -> some View {
        HStack(spacing: 14) {
            if item.punkt != nil {
                Ziffer(zahl: zahl)
            } else {
                Circle().strokeBorder(Inv.blue, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])).frame(width: 26, height: 26).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(item.ort).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                Text(item.frage).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue).accessibilityHidden(true)
        }
        .padding(.vertical, 10)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    /// Eigene Frage: öffnet das Gespräch mit Tastatur.
    private func eingabe(_ find: Find) -> some View {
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

    /// Letzte Frage groß, darunter das Stück.
    private func row(_ find: Find) -> some View {
        HStack(spacing: 14) {
            Kleinbild(foto: StueckFoto(find: find))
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
        let skala = Preisskala.gemeinsam(collection.map { Stueckwert.von($0) }, sammlung: Stueckwert.sammlung(finds, pieces))
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(collection) { find in
                        Button {
                            choosing = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { asking = Asking(find: find) }
                        } label: { Fundreihe(stueck: Schaustueck(find), skala: skala, hoehe: typeSize.isAccessibilitySize ? 160 : 86) }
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
