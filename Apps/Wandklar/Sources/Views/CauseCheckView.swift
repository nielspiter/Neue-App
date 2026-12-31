import PDFKit
import SwiftUI
import PhotoCore

/// Ursachen-Check: neun kurze Fragen, das Ergebnis ändert sich live mit.
struct CauseCheckView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Bindable var spot: Spot
    /// Geöffnet, um eine falsche Antwort zu berichtigen.
    var correcting = false
    /// Sagt, ob es gespeichert ist. Wenn nicht, bleibt die Seite mit allen Antworten offen.
    let onSave: () -> Bool

    @State private var answers: [String: CauseCheck.Answer] = [:]
    /// Gespeicherte Antworten, die der Nutzer als falsch bezeichnet hat.
    @State private var corrected: Set<String> = []
    @State private var causeFixed = false
    @State private var change: AnswerChange?

    private var hasChanges: Bool { answers != spot.causeAnswers || causeFixed || !corrected.isEmpty }

    private struct AnswerChange {
        var id: String
        var value: CauseCheck.Answer?
    }

    /// Antwort, die für Wasser aus dem Bau zählt und noch nicht berichtigt ist.
    private func countedForWater(_ id: String) -> CauseCheck.Answer? {
        causeFixed || corrected.contains(id) ? nil : spot.waterHintAnswer(id)
    }

    private func changeMessage(_ id: String) -> String {
        guard let question = CauseCheck.questions.first(where: { $0.id == id }), let counted = countedForWater(id) else { return T("cc.change.message") }
        return T("cc.change.question", question.title, T("cc.answer.\(counted.rawValue)")) + "\n\n" + T("cc.change.message")
    }

    private var ranked: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: spot.latestAnalysis?.causes ?? [], answers: answers)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(T("cc.intro")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(Array(CauseCheck.questions.enumerated()), id: \.element.id) { index, question in
                            questionCard(index: index, question: question)
                        }
                        if ranked.isEmpty, !answers.isEmpty {
                            ReportCard(title: T("cc.result")) {
                                Text(T("spot.causes.none")).font(theme.font(.subheadline)).foregroundStyle(Style.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        if !ranked.isEmpty {
                            ReportCard(title: T("cc.result")) {
                                CauseBars(ranked: ranked)
                                if let top = ranked.first {
                                    Text(top.cause.fix).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
                .onAppear {
                    // „Meine Antwort war falsch“: gleich zur ersten Frage, deren Antwort für Wasser spricht.
                    guard correcting, let first = CauseCheck.questions.first(where: { countedForWater($0.id) != nil }) else { return }
                    DispatchQueue.main.async { proxy.scrollTo(first.id, anchor: .top) }
                }
            }
            .wandBackground()
            .navigationTitle(T("cc.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: hasChanges) }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        spot.saveAnswers(answers, corrected: corrected, causeFixed: causeFixed)
                        guard onSave() else { return }
                        Haptics.success()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
            .onAppear {
                answers = spot.causeAnswers
                guard ScreenshotSupport.openSheet == "wrong" else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { change = AnswerChange(id: "after_rain", value: .no) }
            }
            // Die alte Antwort hat auf Wasser gedeutet: Warum sie sich ändert, entscheidet, was mit dem Hinweis geschieht.
            .confirmationDialog(T("cc.change.title"), isPresented: Binding(get: { change != nil }, set: { if !$0 { change = nil } }),
                                titleVisibility: .visible, presenting: change) { change in
                Button(T("cc.change.wrong")) {
                    answers[change.id] = change.value
                    corrected.insert(change.id)
                }
                Button(T("water.fixed.cta")) {
                    answers = answers.filter { !CauseCheck.waterQuestions.contains($0.key) }
                    answers[change.id] = change.value
                    causeFixed = true
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { change in Text(changeMessage(change.id)) }
            // Ein Wisch nach unten soll beantwortete Fragen nicht still verwerfen.
            .interactiveDismissDisabled(hasChanges)
        }
    }

    private func questionCard(index: Int, question: CauseCheck.Question) -> some View {
        Group {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: question.systemImage)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Style.mute)
                        .frame(width: 26)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(index + 1). \(question.title)").font(theme.font(.subheadline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(question.hint).font(theme.font(.caption)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                AdaptiveRow(spacing: 6) {
                    option(.yes, question: question)
                    option(.no, question: question)
                    option(.unknown, question: question)
                }
                if let counted = countedForWater(question.id) {
                    Label(T("cc.water.counts", T("cc.answer.\(counted.rawValue)")), systemImage: "drop.fill")
                        .font(theme.font(.caption)).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.bottom, 14)
        .overlay(alignment: .bottom) { Hairline() }
    }

    private func option(_ answer: CauseCheck.Answer, question: CauseCheck.Question) -> some View {
        let selected = answers[question.id] == answer
        return Button {
            Haptics.tick()
            let value = selected ? nil : answer
            if !causeFixed, !corrected.contains(question.id), spot.waterHintUses(question.id, changingTo: value) {
                change = AnswerChange(id: question.id, value: value)
            } else {
                answers[question.id] = value
            }
        } label: {
            Text(T("cc.answer.\(answer.rawValue)"))
                .font(theme.font(.subheadline, weight: selected ? .bold : .regular))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Style.ink)
                // Gewählt = eingekringelt, wie auf einem Fragebogen aus Papier.
                .background {
                    if selected { HandRing(fullness: 3).fill(Style.kringel) } else { Capsule().fill(Style.soft) }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Mängelanzeige an den Vermieter: fertiger Text zum Anpassen und Teilen.
struct LetterView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let spot: Spot
    /// Sagt, ob es gespeichert ist.
    let onSent: () -> Bool
    @State private var confirmRebuild = false

    @State private var text = ""
    @State private var deadlineDays = 14
    @State private var pdf: URL?
    @State private var showPreview = false
    @State private var pdfFailed = false
    @AppStorage(DefectPDF.senderNameKey) private var senderName = ""
    @AppStorage(DefectPDF.senderAddressKey) private var senderAddress = ""
    @AppStorage(DefectPDF.recipientKey) private var recipient = ""
    /// Sprache des Briefs; Beschriftungen der Seite bleiben in der Sprache der App.
    @State private var language = ""
    /// Sprache, in der der Text gerade steht.
    @State private var written = ""
    /// Trotz fehlender Angaben weiter: Der Nutzer hat die Warnung gesehen.
    @State private var acceptsGaps = false
    @State private var warnFor: Share?

    private enum Share: String, Identifiable { case pdf, text; var id: String { rawValue } }

    private var isWater: Bool { spot.kind == .waterDamage }
    private var missing: [String] {
        AppLanguage.with(language) { DefectLetter.missingFields(name: senderName, address: senderAddress, recipient: recipient, text: text) }
    }
    private var mustWarn: Bool { !missing.isEmpty && !acceptsGaps }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("letter.intro.sub")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    options
                    TextEditor(text: $text)
                        .font(Style.text(16))
                        .foregroundStyle(Style.ink)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 380)
                        .softCard(padding: 12)
                    if !spot.letterDraft.isEmpty {
                        Button { confirmRebuild = true } label: { TextLink(text: T("letter.rebuild")) }
                            .buttonStyle(.plain)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        SmallHeading(text: T("letter.sender"))
                        TextField(T("letter.sender.name"), text: $senderName)
                            .textContentType(.name).textFieldStyle(.roundedBorder)
                        TextField(T("letter.sender.address"), text: $senderAddress, axis: .vertical)
                            .lineLimit(2...4).textContentType(.fullStreetAddress).textFieldStyle(.roundedBorder)
                        TextField(T("letter.recipient"), text: $recipient, axis: .vertical)
                            .lineLimit(2...5).textFieldStyle(.roundedBorder)
                        Text(T("letter.sender.note")).font(theme.font(.caption)).foregroundStyle(Style.mute)
                    }
                    if let pdf {
                        Button { showPreview = true } label: {
                            Label(T("letter.pdf.view"), systemImage: "doc.text.magnifyingglass")
                        }
                        .buttonStyle(.chalkPrimary)
                        ShareLink(item: pdf) {
                            Label(T("letter.pdf.share"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.chalkOutline)
                    } else {
                        Button {
                            if mustWarn { warnFor = .pdf } else { createPDF() }
                        } label: {
                            Text(spot.checks.count == 1 ? T("letter.pdf.one") : T("letter.pdf", spot.checks.count))
                        }
                        .buttonStyle(.chalkPrimary)
                        if pdfFailed { hint(T("letter.pdf.failed")) }
                    }
                    if mustWarn {
                        Button { warnFor = .text } label: { Label(T("letter.share"), systemImage: "text.alignleft") }
                            .buttonStyle(.chalkOutline)
                    } else {
                        ShareLink(item: text) {
                            Label(T("letter.share"), systemImage: "text.alignleft")
                        }
                        .buttonStyle(.chalkOutline)
                    }
                    if let photo = spot.latest?.photo, let image = UIImage(data: photo) {
                        ShareLink(item: Image(uiImage: image), preview: SharePreview(spot.title, image: Image(uiImage: image))) {
                            Label(T("letter.photo"), systemImage: "photo")
                        }
                        .buttonStyle(.chalkOutline)
                    }
                    Button(T("letter.markSent")) {
                        // Nicht gespeichert: Der Brief bleibt offen, und sein Text wird wieder gemerkt.
                        guard onSent() else { keep(); return }
                        Haptics.success()
                        dismiss()
                    }
                    .buttonStyle(.chalkOutline)
                    Text(T("letter.legal")).font(theme.font(.caption)).foregroundStyle(Style.mute)
                }
                .padding(20)
            }
            .wandBackground()
            .navigationTitle(T("letter.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
            .onAppear {
                if text.isEmpty { open() }
                // Nur für Bildschirmfotos: PDF gleich erzeugen und zeigen.
                if ScreenshotSupport.openSheet == "pdf", pdf == nil {
                    DispatchQueue.main.async { pdf = makePDF(); showPreview = pdf != nil }
                }
            }
            .sheet(isPresented: $showPreview) {
                if let pdf { PDFPreview(url: pdf, title: T("letter.title")) }
            }
            .onChange(of: text) { _, _ in pdf = nil; keep() }
            .onChange(of: senderName) { old, new in
                AppLanguage.with(language) {
                    text = DefectLetter.replacingLine(DefectLetter.signature(old), with: DefectLetter.signature(new), in: text)
                }
                pdf = nil
            }
            .onChange(of: recipient) { _, _ in pdf = nil }
            .onChange(of: language) { old, new in
                guard !old.isEmpty, new != written else { return }
                // Ein eigener Text wird nur nach Rückfrage durch die Fassung in der neuen Sprache ersetzt.
                if text == build(in: written) { rebuild() } else { confirmRebuild = true }
            }
            .confirmationDialog(T("letter.gaps.title"), isPresented: Binding(get: { warnFor != nil }, set: { if !$0 { warnFor = nil } }),
                                titleVisibility: .visible, presenting: warnFor) { share in
                Button(share == .pdf ? T("letter.gaps.pdf") : T("letter.gaps.text")) {
                    acceptsGaps = true
                    if share == .pdf { createPDF() }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { _ in Text(T("letter.gaps.message", missing.map { T($0) }.joined(separator: ", "))) }
            .onDisappear {
                DefectPDF.removeFiles()
                spot.modelContext?.keep(keepsEdits: true)
            }
            .confirmationDialog(T("letter.rebuild"), isPresented: $confirmRebuild, titleVisibility: .visible) {
                Button(T("letter.rebuild"), role: .destructive) { rebuild() }
                Button(T("common.cancel"), role: .cancel) { language = written }
            } message: { Text(T("letter.rebuild.message")) }
            .onChange(of: senderAddress) { _, _ in pdf = nil }
        }
    }

    /// Sprache und Frist, dazu Hinweise, die den Text betreffen.
    @ViewBuilder private var options: some View {
        if isWater { hint(T("letter.water")) }
        Picker(T("letter.language"), selection: $language) {
            ForEach(AppLanguage.codes, id: \.self) { Text(AppLanguage.nativeName($0)).tag($0) }
        }
        .tint(Style.ink)
        if isMixed { hint(T("letter.mixed")) }
        if spot.checks.contains(where: { !$0.isDateConfirmed }) { hint(T("letter.dates")) }
        Picker(T("letter.deadline"), selection: $deadlineDays) {
            ForEach(DefectLetter.deadlineChoices(water: isWater), id: \.self) { Text(T("letter.days", "\($0)")).tag($0) }
        }
        .pickerStyle(.segmented)
        .onChange(of: deadlineDays) { old, new in
            text = DefectLetter.replacing(deadlineText(old), with: deadlineText(new), in: text)
        }
    }

    /// Eigene Fassung wieder zeigen, mit neuer Frist ab heute; sonst der fertige Text zum Stand der Stelle.
    private func open() {
        language = spot.letterLanguage.isEmpty ? AppLanguage.currentCode : spot.letterLanguage
        written = language
        deadlineDays = DefectLetter.suggestedDays(water: isWater)
        guard !spot.letterDraft.isEmpty else { text = build(); return }
        if DefectLetter.deadlineChoices(water: isWater).contains(spot.letterDays) { deadlineDays = spot.letterDays }
        let draft = DefectLetter.replacing(spot.letterDeadline, with: deadlineText(deadlineDays), in: spot.letterDraft)
        text = AppLanguage.with(written) {
            DefectLetter.refreshingPhotos(in: draft, firstSeen: spot.first?.date ?? spot.createdAt,
                                          confirmed: spot.first?.isDateConfirmed ?? false, count: spot.checks.count)
        }
    }

    private func rebuild() {
        written = language
        text = build()
    }

    private func createPDF() {
        pdf = makePDF()
        pdfFailed = pdf == nil
        if pdfFailed { Haptics.warning() } else { Haptics.success() }
    }

    /// Die Beschreibung stammt von der KI und bleibt in ihrer Sprache; steht der Brief in einer anderen, sagt die App das.
    private var isMixed: Bool {
        guard let analysis = spot.latestAnalysis else { return false }
        return (analysis.languageRaw ?? AppLanguage.currentCode) != language
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading).softCard(padding: 12)
    }

    /// Nur eigene Änderungen aufheben: Der unveränderte Text entsteht jedes Mal frisch aus den Fotos.
    private func keep() {
        spot.letterDraft = text == build() ? "" : text
        spot.letterDays = deadlineDays
        spot.letterLanguage = written
        spot.letterDeadline = deadlineText(deadlineDays)
    }

    private func makePDF() -> URL? {
        let photos = spot.timeline.compactMap { check -> DefectPDF.Photo? in
            guard let data = check.photo, let image = UIImage(data: data) else { return nil }
            return DefectPDF.Photo(image: image, date: check.date, areaCm2: check.areaCm2, measured: check.isMeasured,
                                   dateConfirmed: check.isDateConfirmed)
        }
        return AppLanguage.with(written) {
            DefectPDF.make(senderName: senderName, senderAddress: senderAddress, recipient: recipient, text: text, photos: photos,
                           fileName: T("pdf.filename"))
        }
    }

    private func deadlineText(_ days: Int) -> String {
        AppLanguage.with(written) { DefectLetter.deadline(from: .now, days: days).longDay }
    }

    private func build() -> String { build(in: written) }

    private func build(in code: String) -> String { AppLanguage.with(code) { letterText() } }

    private func letterText() -> String {
        let analysis = spot.latestAnalysis
        let description = (analysis?.defectDescription.isEmpty == false ? analysis?.defectDescription : analysis?.finding.summary) ?? ""
        return DefectLetter.text(DefectLetter.Input(
            roomTitle: spot.room.title,
            label: spot.label,
            description: description,
            firstSeen: spot.first?.date ?? spot.createdAt,
            photoCount: spot.checks.count,
            comparison: spot.trendSinceFirst,
            lastSeen: spot.latest?.date ?? spot.createdAt,
            firstSeenConfirmed: spot.first?.isDateConfirmed ?? false,
            lastSeenConfirmed: spot.latest?.isDateConfirmed ?? false,
            returned: spot.isReturned,
            areaCm2: spot.latestRated?.areaCm2 ?? 0,
            areaMeasured: spot.latestRated?.isMeasured ?? false,
            deadlineDays: deadlineDays,
            senderName: senderName,
            moldSuspected: analysis.map(Rules.moldSuspected) ?? false
        ))
    }
}

/// Vorschau der Mängelanzeige, so wie sie gedruckt oder verschickt wird.
struct PDFPreview: View {
    @Environment(\.dismiss) private var dismiss
    let url: URL
    let title: String

    var body: some View {
        NavigationStack {
            PDFKitView(url: url)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: url) { Image(systemName: "square.and.arrow.up").accessibilityLabel(T("letter.pdf.share")) }
                    }
                }
        }
    }
}

private struct PDFKitView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .secondarySystemBackground
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}
