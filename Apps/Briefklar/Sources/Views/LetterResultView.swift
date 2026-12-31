import SwiftUI
import SwiftData
import PhotoCore

/// Merkt sich über Rückfragen hinweg, welcher gespeicherte Brief zur laufenden Aufnahme gehört.
/// Eine Rückfrage baut die Ergebnis-Ansicht neu auf; ohne dieses Gedächtnis entstünde der Brief doppelt.
@MainActor
final class ResultSession {
    private var captureID: UUID?
    private var item: LetterCase?

    func item(for id: UUID) -> LetterCase? { captureID == id ? item : nil }

    func remember(_ item: LetterCase, for id: UUID) {
        self.item = item
        captureID = id
    }
}

/// Ergebnis nach dem Foto. Ein echter Brief ist sofort gespeichert, damit er beim Schließen nicht verloren geht.
struct LetterResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let output: LetterAnalysis
    let isDemo: Bool
    let captureID: UUID
    let session: ResultSession
    let onRetake: () -> Void
    /// Ablauf schließen und ein PDF wählen.
    let onPDF: () -> Void
    /// Rückfrage, die in diesem Ergebnis beantwortet ist.
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    let onClose: () -> Void

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var item: LetterCase?
    @State private var isSaved = false
    @State private var saveFailed = false
    @State private var reminder: ReminderState?
    @State private var path: [Stop] = ScreenshotSupport.firstStops

    var body: some View {
        Group {
            if !output.isUsable, LookVariant.shown(lookRaw) == .bold {
                KeinBriefPage(image: images.first, note: output.note, onRetake: onRetake, onPDF: onPDF, onClose: onClose)
            } else if !output.isUsable {
                notRecognised
            } else if let item, let analysis = item.analysis {
                NavigationStack(path: $path) {
                    page(item, analysis)
                        .navigationDestination(for: Stop.self) { stop in
                            LetterPartView(item: item, analysis: analysis, hasPhoto: !images.isEmpty, isSaved: isSaved, stop: stop,
                                           asksLeft: max(asksLeft, ScreenshotSupport.showsAsk ? 2 : 0), onAsk: onAsk,
                                           onOpen: { path.append($0) }, onBack: { if !path.isEmpty { path.removeLast() } },
                                           onCompleteStep: { item.completeStep(); LetterClosing.save(item, context: context, keep: keep, core: core, badges: badges) },
                                           onUndoStep: { item.undoStep(); keep(context) })
                        }
                }
                .task(id: "\(item.reminderKey)|\(isSaved)|\(path.count)") { await checkReminder(item) }
            } else {
                Color.clear
            }
        }
        .background(Palette.surface.ignoresSafeArea())
        .onAppear(perform: prepare)
    }

    private func page(_ item: LetterCase, _ analysis: LetterAnalysis) -> some View {
        LetterPage(
            item: item, analysis: analysis, images: images,
            barTitle: analysis.sender.name.isEmpty ? Letters.senderLabel(analysis.sender.kind) : analysis.sender.name,
            barSubtitle: saveFailed ? T("result.notSaved") : isSaved ? T("result.saved") : T("result.example"),
            barSymbol: "xmark", onBack: onClose,
            warning: question != nil && output.answer.isEmpty ? T("ask.noAnswer") : "",
            showsAsk: !isDemo || ScreenshotSupport.showsAsk,
            reminder: reminder, onOpen: { path.append($0) }
        ) {
            EmptyView()
        } foot: {
            foot(item, analysis)
        }
    }

    /// Ein Hauptknopf: erst sichern, dann das, was zu diesem Brief passt.
    private func foot(_ item: LetterCase, _ analysis: LetterAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if saveFailed {
                WarningText(T("result.saveFailed"))
                Button(T("result.retry")) { store(item) }.buttonStyle(.ink)
            } else if !isSaved {
                Button(T("result.save")) { store(item) }.buttonStyle(.ink)
            } else {
                MainButton(item: item, analysis: analysis, reminder: $reminder, onOpen: { path.append($0) }, onFinish: onClose)
            }
        }
    }

    private func checkReminder(_ item: LetterCase) async {
        guard isSaved else { return }
        // Eine neue Angabe kann die Reihenfolge ändern. Nur solange keine Unterseite offen ist: Sie zählt die weiteren Fristen.
        if path.isEmpty, item.arrange() { try? context.save() }
        let state = await ReminderPlan.sync(item)
        if !Task.isCancelled { reminder = state }
    }

    private var notRecognised: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let first = images.first {
                    Image(uiImage: first).resizable().scaledToFit().frame(maxHeight: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(Palette.line, lineWidth: 1) }
                        .accessibilityHidden(true)
                }
                Text(T("result.none.title")).font(.post(size: 32, strong: true, like: .title)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 8)
                Text(output.note.isEmpty ? T("result.none.body") : output.note).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                    .readingDirection(of: output.note)
                Text(T("result.none.free")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Post.margin)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            TopBar(symbol: "xmark", label: T("common.close"), action: onClose)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FootBar { Button(T("result.none.retake"), action: onRetake).buttonStyle(.ink) }
        }
    }

    private func prepare() {
        guard output.isUsable, item == nil else { return }
        if let known = session.item(for: captureID) {
            // Rückfrage: Fristen und Erklärung bleiben, wie sie waren; nur die Antwort kommt dazu.
            item = known
            if let question, !output.answer.isEmpty { known.add(question: question, answer: output.answer) }
            // Ein Beispiel ist nicht übernommen. Beim echten Brief zählt nur das Sichern: Es kann vor der Rückfrage gescheitert sein.
            if known.modelContext != nil { store(known) }
            return
        }
        let pages = images.compactMap { ImagePrep.uploadJPEG(ImagePrep.resized($0, maxSide: 1400)) }
        let new = LetterCase(analysis: output, pages: pages)
        session.remember(new, for: captureID)
        item = new
        if !isDemo { store(new) }
    }

    private func store(_ item: LetterCase) {
        context.insert(item)
        do {
            try context.save()
            isSaved = true
            saveFailed = false
        } catch {
            // Brief bleibt auf dem Schirm, mit ehrlichem Hinweis und neuem Versuch.
            isSaved = false
            saveFailed = true
            return
        }
        let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
        Achievements.evaluate(cases: all, badges: badges)
    }
}
