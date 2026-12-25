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

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Bindable var find: Find

    @State private var question = ""
    @State private var isWorking = false
    @State private var errorText: String?
    @FocusState private var focused: Bool

    static let suggestions = ["ask.s.clean", "ask.s.sell", "ask.s.copy", "ask.s.history", "ask.s.appraiser"]

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(T("ask.lead")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(find.questions) { item in
                            QuestionBubble(item: item).id(item.id)
                        }
                        if find.questions.isEmpty {
                            FlowChips(keys: Self.suggestions) { key in question = T(key); focused = true }
                        }
                        if let errorText {
                            Label(errorText, systemImage: "exclamationmark.triangle.fill")
                                .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.orange)
                        }
                    }
                    .padding(20)
                }
                .onChange(of: find.questions.count) {
                    if let last = find.questions.last { withAnimation { proxy.scrollTo(last.id, anchor: .top) } }
                }
            }
            .safeAreaInset(edge: .bottom) { composer }
            .screenBackground()
            .navigationTitle(T("ask.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() }.disabled(isWorking) }
            }
            .interactiveDismissDisabled(isWorking)
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField(T("ask.placeholder"), text: $question, axis: .vertical)
                .lineLimit(1...4)
                .focused($focused)
                .padding(10)
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            Button {
                Task { await send() }
            } label: {
                if isWorking { ProgressView().frame(width: 36, height: 36) }
                else { Image(systemName: "arrow.up.circle.fill").font(.system(size: 34)).foregroundStyle(theme.accent) }
            }
            .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isWorking || find.photo == nil)
            .accessibilityLabel(T("ask.send"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func send() async {
        guard core.gate.canScan else {
            dismiss()
            core.isPaywallPresented = true
            return
        }
        if let message = FairUse.blockedMessage(core) {
            errorText = message
            return
        }
        guard let photo = find.photo else { return }
        let text = question.trimmingCharacters(in: .whitespacesAndNewlines)
        isWorking = true
        errorText = nil
        defer { isWorking = false }
        let images = [photo] + find.evidence.sorted { $0.key < $1.key }.map(\.value).prefix(3)
        do {
            let result = try await core.analysis.analyze(AntiqueAnalysis.self, imagesJPEG: Array(images),
                                                         context: Self.requestContext(question: text, ownerFacts: find.ownerFacts))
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

private struct QuestionBubble: View {
    @Environment(\.theme) private var theme
    let item: PieceQuestion

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Spacer(minLength: 40)
                Text(item.question)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            Text(item.answer)
                .font(theme.font(.subheadline))
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            ShareLink(item: "\(item.question)\n\n\(item.answer)") {
                Label(T("ask.share"), systemImage: "square.and.arrow.up").font(theme.font(.caption, weight: .semibold))
            }
        }
        .accessibilityElement(children: .contain)
    }
}

/// Vorschläge als Knöpfe, die umbrechen.
private struct FlowChips: View {
    @Environment(\.theme) private var theme
    let keys: [String]
    let onPick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(keys, id: \.self) { key in
                Button { onPick(key) } label: {
                    Label(T(key), systemImage: "text.bubble")
                        .font(theme.font(.subheadline))
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(theme.accent.opacity(0.1), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
