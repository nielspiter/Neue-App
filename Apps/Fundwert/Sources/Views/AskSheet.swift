import SwiftUI
import PhotoCore

/// Frage zum Stück: wie im Gespräch mit einem Händler. Nutzt das gespeicherte Foto, die Belegfotos und die eigenen
/// Angaben; die Einschätzung selbst bleibt unverändert, gespeichert wird nur Frage und Antwort (auf dem Gerät).
struct AskSheet: View {
    /// Was eine Frage zum Stück mitschickt (Datenblatt APP.md): nur die Frage und eingetragene eigene Angaben.
    static func requestContext(question: String, ownerFacts: String) -> [String: String] {
        var context = ["user_question": question]
        if !ownerFacts.isEmpty { context["owner_facts"] = ownerFacts }
        return context
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Bindable var find: Find

    @State private var question: String
    @State private var isWorking = false
    @State private var showPaywall = false
    @State private var errorText: String?
    @FocusState private var focused: Bool

    /// `question`: Vorschlag, der schon im Eingabefeld steht.
    init(find: Find, question: String = "") {
        self.find = find
        _question = State(initialValue: question)
    }

    /// Vorschläge: zuerst Fragen zu Stellen an genau diesem Stück, dann allgemeine; höchstens fünf.
    private var suggestions: [String] {
        let places = find.analysis.map { Stellenfrage.zu($0).map(\.text) } ?? []
        // Keine Frage nach dem Verkauf vorschlagen, wenn vorher etwas mit einer Behörde zu klären ist.
        let sell = Klaerung.fuer(find).isEmpty ? ["ask.s.sell"] : []
        return Array((places + (["ask.s.clean"] + sell + ["ask.s.copy", "ask.s.history", "ask.s.appraiser"]).map { T($0) }).prefix(5))
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(T("ask.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(find.questions) { item in
                            QuestionBubble(item: item).id(item.id)
                        }
                        if find.questions.isEmpty {
                            FlowChips(texte: suggestions) { text in question = text; focused = true }
                        }
                        if let errorText {
                            StatusPunkt(text: errorText, color: Inv.bad)
                        }
                    }
                    .padding(20)
                }
                .onChange(of: find.questions.count) {
                    if let last = find.questions.last { withAnimation { proxy.scrollTo(last.id, anchor: .top) } }
                }
            }
            .safeAreaInset(edge: .bottom) { composer }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("ask.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() }.disabled(isWorking) }
            }
            // Eine getippte, noch nicht gesendete Frage geht nicht durch Wegwischen verloren; „Schließen“ bleibt.
            .interactiveDismissDisabled(isWorking || !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            // Hier im Blatt zeigen: Aus dem Ergebnis heraus läge die Bezahlseite der App sonst unsichtbar hinter dem Ergebnis.
            .fullScreenCover(isPresented: $showPaywall) {
                FundPaywall { showPaywall = false }.environment(core)
            }
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField(T("ask.placeholder"), text: $question, axis: .vertical)
                .lineLimit(1...4)
                .focused($focused)
                .font(InvFont.text(17))
                .padding(.horizontal, 16).padding(.vertical, 11)
                .background(Inv.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            Button {
                Task { await send() }
            } label: {
                if isWorking { ProgressView().frame(width: 44, height: 44) }
                else { Image(systemName: "arrow.up.circle.fill").font(.system(size: 36)).foregroundStyle(Inv.stamp).frame(width: 44, height: 44) }
            }
            .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isWorking || find.photo == nil)
            .accessibilityLabel(T("ask.send"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Inv.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Inv.line).frame(height: 1) }
    }

    private func send() async {
        guard !core.analysis.isDemo else {
            errorText = T("core.error.notConfigured")
            return
        }
        guard core.gate.canScan else {
            showPaywall = true
            return
        }
        if let message = FairUse.blockedMessage(core) {
            errorText = message
            return
        }
        let images = find.sendefotos
        guard !images.isEmpty else { return }
        let text = question.trimmingCharacters(in: .whitespacesAndNewlines)
        isWorking = true
        errorText = nil
        defer { isWorking = false }
        do {
            let result = try await core.analysis.analyze(AntiqueAnalysis.self, imagesJPEG: images,
                                                         context: Self.requestContext(question: text, ownerFacts: find.ownerFacts))
            Klaerung.ergaenze(find, aus: result)
            let answer = (result.answer ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !answer.isEmpty else {
                errorText = result.note.isEmpty ? T("ask.empty") : result.note
                return
            }
            FairUse.recordIfSubscribed(core)
            find.questions.append(PieceQuestion(question: text, answer: answer, date: .now))
            question = ""
            Haptics.success()
        } catch {
            errorText = (error as? LocalizedError)?.errorDescription ?? T("refine.failed")
        }
    }
}

/// Eine Frage, die an einer Stelle des Stücks hängt: ein sichtbarer Schaden (mit Ort im Foto) oder eine Stelle, die das Foto nicht zeigt.
struct Stellenfrage: Identifiable, Equatable {
    let id: String
    /// Wo am Stück, z. B. „Kleine Abplatzung am oberen Rand“.
    let ort: String
    let frage: String
    /// Ort im Foto; `nil` = auf dem Foto nicht zu sehen.
    var punkt: DamageSpot?

    /// So wird die Frage gestellt.
    var text: String { ort + ": " + frage }

    /// Höchstens drei: zuerst die sichtbaren Stellen in der Reihenfolge der Ziffern am Bild, dann Stellen aus der Prüfliste.
    static func zu(_ analysis: AntiqueAnalysis) -> [Stellenfrage] {
        let fragen = ["ask.at.repair", "ask.at.value", "ask.at.age"]
        var found = analysis.visibleSpots.enumerated().filter { !$0.element.label.isEmpty }.map { index, spot in
            Stellenfrage(id: "spot-\(index)", ort: spot.label, frage: T(fragen[min(index, 2)]), punkt: spot)
        }
        for item in analysis.checklist where item.status == "not_visible" {
            // Nur die Stelle selbst, ohne den Nachsatz hinter dem Komma.
            let ort = (item.place.split(whereSeparator: { ",;:".contains($0) }).first.map(String.init) ?? "").trimmingCharacters(in: .whitespaces)
            guard !ort.isEmpty, !found.contains(where: { $0.ort == ort }) else { continue }
            found.append(Stellenfrage(id: "check-" + item.id, ort: ort, frage: T("ask.at.hidden")))
        }
        return Array(found.prefix(3))
    }
}

/// Frage rechts als ruhige Fläche, Antwort darunter als Text ohne Kasten.
private struct QuestionBubble: View {
    let item: PieceQuestion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(item.question)
                .font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16).padding(.vertical, 12)
                .background(Inv.card, in: RoundedRectangle.invCard)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(item.answer)
                .font(InvFont.text(17)).foregroundStyle(Inv.ink)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            VerkaufHinweis()
            ShareLink(item: "\(item.question)\n\n\(item.answer)") {
                Text(T("ask.share")).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold))
                    .foregroundStyle(Inv.stamp).frame(minHeight: 44)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

/// Vorschläge als Zeilen zum Antippen.
struct FlowChips: View {
    let texte: [String]
    let onPick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(texte, id: \.self) { text in
                Button { onPick(text) } label: {
                    Text(text)
                        .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .frame(minHeight: 44)
                        .background(Inv.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
