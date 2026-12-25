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
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let output: LetterAnalysis
    let isDemo: Bool
    let captureID: UUID
    let session: ResultSession
    let onRetake: () -> Void
    /// Rückfrage, die in diesem Ergebnis beantwortet ist.
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    let onClose: () -> Void

    @State private var item: LetterCase?
    @State private var isSaved = false
    @State private var saveFailed = false
    @State private var reminder: ReminderState?

    var body: some View {
        Group {
            if !output.isUsable {
                notRecognised
            } else if let item, let analysis = item.analysis {
                VStack(spacing: 0) {
                    header
                    page(item, analysis)
                    footer(item)
                }
            } else {
                Color.clear
            }
        }
        .background(Palette.surface.ignoresSafeArea())
        .onAppear(perform: prepare)
    }

    /// Deckende Kopfzeile: Text rollt darunter durch, nie hinter der Uhr.
    private var header: some View {
        VStack(spacing: 0) {
            HStack {
                Button(T("common.close"), action: onClose).buttonStyle(.textLink)
                Spacer(minLength: 12)
                Text(saveFailed ? T("result.notSaved") : isSaved ? T("result.saved") : T("result.example")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 52)
            Perforation()
        }
    }

    private func page(_ item: LetterCase, _ analysis: LetterAnalysis) -> some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if question != nil, output.answer.isEmpty {
                        Text(T("ask.noAnswer")).font(.post(.body)).foregroundStyle(Palette.urgent)
                    }
                    LetterPage(item: item, analysis: analysis, images: images, isSaved: isSaved, onReminderState: { reminder = $0 },
                               onCompleteStep: { item.completeStep(); try? context.save(); finishIfClosed(item) },
                               onUndoStep: { item.undoStep(); try? context.save() })
                    if !isDemo || ScreenshotSupport.showsAsk {
                        AskBlock(asksLeft: max(asksLeft, ScreenshotSupport.showsAsk ? 2 : 0),
                                 suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
                            .id("ask")
                    }
                    LegalNote()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .task {
                // Nur für Bildschirmfotos (`-shotFocus ask|facts`).
                guard let focus = ScreenshotSupport.focus else { return }
                try? await Task.sleep(for: .milliseconds(900))
                reader.scrollTo(focus, anchor: .top)
            }
        }
    }

    /// Ein Hauptknopf: Beispiel übernehmen, sonst erinnern lassen (solange noch nicht gefragt), sonst fertig.
    private func footer(_ item: LetterCase) -> some View {
        VStack(spacing: 0) {
            Perforation()
            if saveFailed {
                Text(T("result.saveFailed"))
                    .font(.post(.subheadline))
                    .foregroundStyle(Palette.urgent)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
            }
            Group {
                if saveFailed {
                    Button(T("result.retry")) { store(item) }
                } else if !isSaved {
                    Button(T("result.save")) { store(item) }
                } else if reminder == .ask {
                    Button(T("remind.ask")) { Task { reminder = await ReminderPlan.enable(item) } }
                } else {
                    Button(T("result.done"), action: onClose)
                }
            }
            .buttonStyle(.ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let first = images.first {
                        Image(uiImage: first).resizable().scaledToFit().frame(maxHeight: 260)
                            .clipShape(TornPaper(bottom: true))
                            .accessibilityHidden(true)
                    }
                    Text(T("result.none.title")).font(.post(.title2, strong: true))
                    Text(output.note.isEmpty ? T("result.none.body") : output.note).font(.post(.body)).readingDirection(of: output.note)
                    Text(T("result.none.free")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.ink).padding(.horizontal, 20)
            Button(T("common.close"), action: onClose).buttonStyle(.textLink).padding(.vertical, 8)
        }
    }

    private func prepare() {
        guard output.isUsable, item == nil else { return }
        if let known = session.item(for: captureID) {
            // Rückfrage: Fristen und Erklärung bleiben, wie sie waren; nur die Antwort kommt dazu.
            item = known
            isSaved = known.modelContext != nil
            if let question, !output.answer.isEmpty {
                known.add(question: question, answer: output.answer)
                try? context.save()
            }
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

    private func finishIfClosed(_ item: LetterCase) {
        guard item.isClosed else { return }
        ReminderPlan.remove(item.id)
        core.notePositiveMoment()
        Achievements.evaluate(cases: (try? context.fetch(FetchDescriptor<LetterCase>())) ?? [], badges: badges)
    }
}
