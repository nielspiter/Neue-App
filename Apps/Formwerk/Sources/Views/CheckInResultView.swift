import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Check-ins: die Schulter nah herangeholt, die Veränderung steht im Körper. Darunter Taille, Körperfett und
/// was als Nächstes dran ist; Übungen, Muskelgruppen, Gewicht und Erinnerung klappen auf.
struct CheckInResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    let images: [UIImage]
    let analysis: PhysiqueAnalysis
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void
    let onSaveOnly: () -> Void
    /// Tag des Fotos: heute oder das Aufnahmedatum aus der Mediathek. Verglichen wird nur mit älteren.
    var date = Date.now
    /// Schon nach der Aufnahme berechnete Linie, mit Neigung und Kleidung.
    var knownOutline: BodyOutline?
    var canReanalyze = false
    var reanalyze: ([String: String]) -> Void = { _ in }

    /// Neue Gestaltung, nur in Testversionen wählbar.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    @State private var outline: BodyOutline?
    @State private var outlineReady = false
    @State private var weightText = ""
    @State private var confirmDiscard = false
    @State private var isSaving = false
    @State private var saved = false
    @State private var saveFailed = false
    @State private var showCorrection = false
    /// Das eigene Foto statt der Linie zeigen.
    @State private var showsPhoto = false
    @State private var showsDetails = false
    /// Höhe von Werten und Hinweis, solange nichts aufgeklappt ist.
    @State private var restHeight: CGFloat = 0
    @AppStorage(CheckInReminder.storageKey) private var remindNext = false
    /// Die Frage nach der Erinnerung nur zeigen, solange sie noch aus ist (beim ersten Speichern anbieten).
    @State private var offerReminder = !CheckInReminder.isOn

    private var plan: BodyPlan? { planStore.plan }
    private var hideNumbers: Bool { plan?.hidesNumbers == true || care != nil }
    private var care: Care? { Care.needed(plan: plan, analysis: analysis) }
    /// Letzter Check-in mit Auswertung: Nur damit lässt sich eine Stufe vergleichen.
    private var previous: CheckIn? { checkIns.first { $0.analysisData != nil && $0.date < date } }
    /// Ältere Check-ins, ältester zuerst.
    private var earlier: [CheckIn] { checkIns.reversed().filter { $0.date < date } }
    private var series: PhotoSeries { PhotoSeries(photos: earlier.map(\.bodyPhoto) + [BodyPhoto(date: date, outline: outline)]) }
    /// Startbild dieses Fotos: Damit wird überall in der App verglichen.
    private var start: CheckIn? {
        let earlier = self.earlier
        return series.reference(for: earlier.count).map { earlier[$0] }
    }
    private var story: LineStory? {
        let series = self.series
        let found = LineStory(series, at: series.photos.count - 1)
        return care == nil ? found : found?.lineOnly
    }
    /// Eine Entwicklung nennt die App nur, wenn beide Fotos gleich aufgenommen sind.
    private var isComparable: Bool { outlineReady && CheckInMath.areComparable(previous?.outline, outline) }
    private var weightIsWrong: Bool {
        !NumberInput.isEmpty(weightText) && NumberInput.value(weightText, in: NumberInput.weight) == nil
    }
    private var careText: String? { care.map { $0.pauses ? $0.text : T("care.result") } }

    var body: some View {
        Group {
            if analysis.isUsable {
                content
            } else if LookVariant.shown(lookRaw) == .bold, let steps = RetakeStep.steps(for: analysis.issue) {
                UnusablePhotoPage(title: issueTitle, note: analysis.note, steps: steps, onRetake: onRetake,
                                  onSaveOnly: canSaveWithoutAI ? onSaveOnly : nil, onClose: onDone)
            } else {
                unusable
            }
        }
        .background(Ink.ground.ignoresSafeArea())
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(
                title: T("correct.title"),
                fields: [
                    CorrectionField(label: T("correct.hidden"), placeholder: T("correct.hidden.ph")),
                    CorrectionField(label: T("correct.training"), placeholder: T("correct.training.ph"))
                ]
            ) { changes in
                reanalyze(changes)
            }
        }
        .confirmationDialog(T("result.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("result.save")) { Task { await save() } }
            Button(T("result.discard"), role: .destructive, action: onDone)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("result.discard.d"))
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        .task {
            if ScreenshotSupport.opensAnalysis {
                outline = ScreenshotSupport.liveOutline
            } else if let knownOutline {
                outline = knownOutline
            } else {
                outline = await OutlineVision.outline(from: images[0])
            }
            outlineReady = true
        }
    }

    // MARK: Unbrauchbares Foto

    private var unusable: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(uiImage: images[0]).resizable().scaledToFill()
                    .frame(width: 150, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)
                Text(issueTitle).font(.title2.weight(.semibold)).foregroundStyle(Ink.text)
                Text(issueText)
                    .font(.body).foregroundStyle(Ink.sub)
                if !analysis.note.isEmpty {
                    Text(analysis.note).font(.subheadline).foregroundStyle(Ink.sub)
                }
                Text(T("result.notCounted")).font(.footnote).foregroundStyle(Ink.sub)
                if !["looks_underage", "pregnancy"].contains(analysis.issue) {
                    Button(T("result.retake"), action: onRetake).buttonStyle(.formMain).padding(.top, 8)
                }
                if canSaveWithoutAI {
                    Button(T("camera.saveOnly"), action: onSaveOnly).buttonStyle(.formText)
                }
                Button(T("common.close"), action: onDone).buttonStyle(.formQuiet)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
    }

    /// Zu dunkel, falsche Haltung, weite Kleidung: Als Erinnerungsfoto taugt es trotzdem.
    private var canSaveWithoutAI: Bool { !["looks_underage", "no_person", "several_people"].contains(analysis.issue) }

    private var issueText: String {
        switch analysis.issue {
        case "looks_underage": return T("issue.looks_underage.d")
        case "pregnancy": return T("issue.pregnancy.d")
        default: return T("issue.generic.d")
        }
    }

    private var issueTitle: String {
        switch analysis.issue {
        case "pregnancy": return T("issue.pregnancy")
        case "no_person": return T("issue.no_person")
        case "several_people": return T("issue.several_people")
        case "looks_underage": return T("issue.looks_underage")
        case "too_dark": return T("issue.too_dark")
        case "clothing_hides_body": return T("issue.clothing")
        default: return T("issue.pose")
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        GeometryReader { geo in page(height: geo.size.height) }
            .safeAreaInset(edge: .bottom, spacing: 0) { actions }
    }

    private func page(height: CGFloat) -> some View {
        ScrollView {
            if typeSize.isAccessibilitySize { largePage } else { normalPage(height: height) }
        }
        .scrollDismissesKeyboard(.interactively)
        .coversStatusBar()
    }

    /// Größte Schrift: Statt eines angeschnittenen Rests steht die ganze Figur unter den Werten.
    private var largePage: some View {
        FoldStack(spacing: 0) {
            headline(story)
            photoTile.foldGap(16)
            if showsPhoto { photos.padding(.horizontal, -FormLayout.margin).foldGap(16) }
            if let careText { CareNote(text: careText).foldGap(12) }
            facts(story)
            if showsDetails { details }
            if !showsPhoto, let story { wholeFigure(story) }
            footnotes.foldGap(14)
        }
        .padding(.horizontal, FormLayout.margin)
        .padding(.top, 9)
        .padding(.bottom, 24)
    }

    private func normalPage(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            hero(story, height: heroHeight(height))
            VStack(alignment: .leading, spacing: 0) {
                // Der Hinweis auf Hilfe steht vor allen Werten.
                if let careText { CareNote(text: careText).padding(.vertical, 12) }
                facts(story)
                if showsDetails { details }
                footnotes.padding(.top, 14)
            }
            .padding(.horizontal, FormLayout.margin)
            .background {
                GeometryReader { inner in
                    Color.clear
                        .onAppear { keepRest(inner.size.height) }
                        .onChange(of: inner.size.height) { _, new in keepRest(new) }
                }
            }
        }
        .padding(.bottom, 24)
    }

    private func keepRest(_ height: CGFloat) {
        if !showsDetails { restHeight = height }
    }

    /// Die Figur nimmt, was Werte und Hinweis übrig lassen: So endet die Seite über den Knöpfen nie mitten in einer Zeile.
    private func heroHeight(_ page: CGFloat) -> CGFloat {
        guard restHeight > 0 else { return 432 }
        return min(max(page - restHeight - 32, 360), 432)
    }

    /// Größte Schrift: Die Figur steht ganz da, unter den Werten.
    private func wholeFigure(_ story: LineStory) -> some View {
        GeometryReader { geo in
            GapFigure(first: story.first, newest: story.newest, sides: story.sides,
                      place: FigurePlace(height: geo.size.height - 8, axisX: geo.size.width / 2, crownY: 4), lineWidth: 2.4)
        }
        .frame(height: 460)
        .padding(.top, 20)
    }

    // MARK: Schulter und große Zahl

    @ViewBuilder
    private func hero(_ story: LineStory?, height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if showsPhoto {
                photos.padding(.top, 9)
            } else {
                shoulder(story).fadesOut(top: 44, bottom: 90)
                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 0)
                    headline(story)
                }
                .frame(maxWidth: 250, alignment: .leading)
                .padding(.leading, FormLayout.margin)
                .padding(.bottom, 44)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: height)
        .overlay(alignment: .topTrailing) {
            photoTile.padding(.trailing, FormLayout.margin).padding(.top, 9)
        }
    }

    /// Rechte Schulter, weit über den Bildschirm hinaus vergrößert.
    @ViewBuilder
    private func shoulder(_ story: LineStory?) -> some View {
        let place = FigurePlace(height: 2480, axisX: -14, crownY: -330)
        if let story {
            GrowingGap(id: "\(date.timeIntervalSince1970)", storageKey: "formwerk.shown.result", ticks: story.showsGap) { part in
                GapFigure(first: story.first, newest: story.newest, sides: story.sides, place: place, lineWidth: 3.4, oldWidth: 1.6, part: part)
            }
        } else if outlineReady {
            TemplateFigure(place: place)
        } else {
            Color.clear
        }
    }

    @ViewBuilder
    private func headline(_ story: LineStory?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Nur im Prüfbetrieb ohne eingerichteten Dienst. Direkt über der Zahl, sonst hielte man sie für echt.
            // Leise und mit begrenzter Größe: Er soll auch bei größter Schrift nicht wie die Überschrift aussehen.
            if isDemo || ScreenshotSupport.opensAnalysis {
                Text(T("result.demo")).font(.footnote).foregroundStyle(Ink.sub)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .frame(maxWidth: textWidth(210), alignment: .leading)
                    .padding(.bottom, 4)
            }
            if !outlineReady {
                ProgressView()
            } else if let story {
                if !hideNumbers, let change = story.comparison?.shoulders, !change.isOpen {
                    BigFigure(change.amount, size: change.isSame ? 64 : 92, weight: .light)
                        .accessibilityLabel(T("measure.shoulders") + " " + change.phrase(.shoulders))
                }
                Text(sentence(story))
                    .font(.title3.weight(.semibold)).foregroundStyle(Ink.text)
                    .frame(maxWidth: textWidth(210), alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                if story.showsGap, let since = story.since {
                    Text(T("gap.since", since.dayWithYearIfOld()))
                        .font(.subheadline).foregroundStyle(Ink.sub)
                        .frame(maxWidth: textWidth(190), alignment: .leading)
                        .padding(.top, 6)
                }
                if let comparison = story.comparison, !comparison.isComparable {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(comparison.issues.prefix(2), id: \.self) { issue in
                            Text(issue.hint).font(.subheadline).foregroundStyle(Ink.sub)
                        }
                    }
                    .frame(maxWidth: textWidth(210), alignment: .leading)
                    .padding(.top, 8)
                }
            } else {
                Text(T("result.noLine")).font(.title3.weight(.semibold)).foregroundStyle(Ink.text).frame(maxWidth: textWidth(230), alignment: .leading)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Neben der Figur bleibt der Text schmal; bei größter Schrift steht er darüber und nutzt die ganze Breite.
    private func textWidth(_ width: CGFloat) -> CGFloat { typeSize.isAccessibilitySize ? .infinity : width }

    /// Nur die Schultern stehen als Überschrift da, nie Taille oder Körperfett.
    private func sentence(_ story: LineStory) -> String {
        guard let comparison = story.comparison else { return care == nil ? T("result.line.first") : T("result.line.new") }
        guard !hideNumbers, let change = comparison.shoulders else { return T("result.line.new") }
        if change.isOpen { return T("measure.waiting") }
        if ScreenshotSupport.showsExamples { return change.exampleSentence() }
        if change.isSame { return T("result.shoulders.same") }
        return change.percent > 0 ? T("result.shoulders.wider") : T("result.shoulders.narrower")
    }

    /// Das gerade gemachte Foto; Antippen wechselt zwischen Foto und Linie.
    private var photoTile: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) { showsPhoto.toggle() }
        } label: {
            VStack(alignment: tileEdge, spacing: 4) {
                Group {
                    if showsPhoto, let outline {
                        ContourShape(outline: outline).stroke(Ink.text, style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))
                            .padding(6)
                            .frame(width: 72, height: 96)
                            .background(Ink.soft)
                    } else {
                        Image(uiImage: images[0]).resizable().scaledToFill()
                            .frame(width: 72, height: 96)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                Text(tileTitle).font(.footnote).foregroundStyle(Ink.sub)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .frame(width: 72, alignment: Alignment(horizontal: tileEdge, vertical: .center))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(showsPhoto ? T("result.show.line") : T("result.show.photo"))
    }

    /// Bündig mit dem Seitenrand: rechts neben der Figur, bei größter Schrift links unter dem Text.
    private var tileEdge: HorizontalAlignment { typeSize.isAccessibilitySize ? .leading : .trailing }

    private var tileTitle: String {
        showsPhoto ? T("compare.mode.line") : T("home.photo")
    }

    private var photos: some View {
        VStack(alignment: .leading, spacing: 6) {
            photoRow
            if ScreenshotSupport.opensAnalysis { ExampleNote().padding(.horizontal, FormLayout.margin) }
        }
    }

    private var photoRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                PhotoWithContour(image: images[0], outline: ScreenshotSupport.opensAnalysis ? ScreenshotSupport.livePhotoLine : outline)
                    .frame(width: 262, height: 349)
                ForEach(images.indices.dropFirst(), id: \.self) { index in
                    Image(uiImage: images[index]).resizable().scaledToFill()
                        .frame(width: 262, height: 349)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityLabel(index == 1 ? T("photo.side") : T("photo.back"))
                }
            }
            .padding(.horizontal, FormLayout.margin)
        }
    }

    // MARK: Werte

    @ViewBuilder
    private func facts(_ story: LineStory?) -> some View {
        if !hideNumbers, let waist = story?.comparison?.waist {
            fact(T("measure.waist"), waistText(waist))
            Hairline()
        }
        if hideNumbers, care == nil {
            // Ohne Körperfett-Zahl: Stärken in Worten statt einer Note für den Körper.
            fact(T("result.strengths.title"), Text(strongest.isEmpty ? T("result.strengths.none") : strongest).fontWeight(.semibold))
        } else if !hideNumbers {
            fact(T("progress.metric.bf"), bodyFat(story))
        }
        Hairline()
        if !analysis.focus.isEmpty {
            let names = analysis.focus.prefix(2).map { BodyRegion.title(for: $0.region) }.joined(separator: ", ")
            fact(T("result.next"), Text(names).fontWeight(.semibold))
            Hairline()
        }
        Button { withAnimation(.easeInOut(duration: 0.2)) { showsDetails.toggle() } } label: {
            HStack {
                Text(T("result.details")).multilineTextAlignment(.leading)
                Spacer(minLength: 12)
                Image(systemName: "chevron.down").font(.system(size: 14, weight: .semibold)).foregroundStyle(Ink.sub)
                    .rotationEffect(.degrees(showsDetails ? 180 : 0))
                    .accessibilityHidden(true)
            }
            .font(.body)
            .foregroundStyle(Ink.text)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(showsDetails ? T("a11y.open") : T("a11y.closed"))
    }

    /// „6 % schmaler“.
    private func waistText(_ change: OutlineComparison.Change) -> Text {
        let value = Text(change.amount).fontWeight(.semibold)
        guard !change.isSame else { return value }
        return value + Text(" " + change.word(.waist)).foregroundColor(Ink.sub)
    }

    /// „19–23 % → 16–20 %“. Den alten Wert nennt die App nur, wenn beide Fotos gleich aufgenommen sind und der Unterschied
    /// größer ist als die Schwankung, sonst „16–20 %, etwa gleich“.
    private func bodyFat(_ story: LineStory?) -> Text {
        let now = Text(analysis.bodyFat.text).fontWeight(.semibold)
        guard story?.comparison?.isComparable == true, let start, start.bfHigh > 0 else { return now }
        let found = verdict(since: start)
        guard found.isChange else { return now + Text(", " + found.text).foregroundColor(Ink.sub) }
        return Text(start.bodyFat.text + " → ").foregroundColor(Ink.sub) + now
    }

    /// Körperfett gegenüber einem früheren Check-in; eine Veränderung braucht ein zweites Foto.
    private func verdict(since old: CheckIn) -> BodyFatChange.Verdict {
        let earlier = self.earlier
        guard let index = earlier.firstIndex(where: { $0.id == old.id }) else { return .same }
        return series.bodyFat(earlier.map(\.assessedBodyFat) + [analysis.bodyFat], from: index, to: earlier.count)
    }

    private func fact(_ title: String, _ value: Text) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(title).lineLimit(1)
                Spacer(minLength: 0)
                value.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(Ink.sub)
                value
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
        .font(.body)
        .foregroundStyle(Ink.text)
        .frame(minHeight: 46)
        .accessibilityElement(children: .combine)
    }

    // MARK: Übungen und alle Muskeln

    private var details: some View {
        VStack(alignment: .leading, spacing: 20) {
            focusBlock
            regions
            if !analysis.summary.isEmpty {
                Text(analysis.summary).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            }
            if !hideNumbers {
                VStack(alignment: .leading, spacing: 10) {
                    BodyFatScale(range: analysis.bodyFat)
                    Text(accuracy).font(.footnote).foregroundStyle(Ink.sub)
                    if let change { Text(change).font(.footnote.weight(.semibold)).foregroundStyle(Ink.text) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            options
        }
        .padding(.top, 8)
    }

    private var strongest: String {
        analysis.visibleRegions.filter { RegionLevel(score: $0.score) == .ahead }.map { BodyRegion.title(for: $0.region) }.joined(separator: ", ")
    }

    private var confidenceText: String {
        switch analysis.confidence {
        case "high": return T("confidence.high")
        case "medium": return T("confidence.medium")
        default: return T("confidence.low")
        }
    }

    private var change: String? {
        guard care == nil, isComparable, let previous, previous.bfHigh > 0 else { return nil }
        return T("result.since", previous.date.shortDay, verdict(since: previous).text)
    }

    private var regions: some View {
        VStack(alignment: .leading, spacing: 0) {
            FormHeading(T("result.regions")).padding(.bottom, 8)
            if previous != nil, outlineReady, !isComparable {
                Text(T("compare.notComparable")).font(.footnote).foregroundStyle(Ink.sub).padding(.bottom, 10)
            }
            ForEach(analysis.visibleRegions) { rating in
                Hairline()
                RegionLine(region: rating.region, score: rating.score,
                           previous: isComparable && care == nil ? previous?.score(for: rating.region) : nil, comment: rating.comment)
            }
            Hairline()
            Text(T("result.regions.d")).font(.footnote).foregroundStyle(Ink.sub).padding(.top, 8)
            if canReanalyze, !saved {
                Button(T("correct.open")) { showCorrection = true }.buttonStyle(.formText)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var focusBlock: some View {
        if !analysis.focus.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                FormHeading(care != nil ? T("result.focus.care") : T("result.focus"))
                ForEach(analysis.focus.prefix(3)) { FocusLine(focus: $0) }
            }
        }
    }

    /// Gewicht dazu und Erinnerung an den nächsten Termin im eigenen Rhythmus.
    private var options: some View {
        VStack(alignment: .leading, spacing: 12) {
            Hairline()
            if !hideNumbers {
                // Der letzte Wert steht nur blass im Feld: Gespeichert wird, was heute eingetragen ist.
                NumberField(title: T("result.weight.toggle"), unit: "kg", placeholder: lastWeight.oneDecimal,
                            range: NumberInput.weight, text: $weightText)
            }
            if offerReminder, let plan {
                Toggle(T("result.remind", CheckInReminder.date(plan: plan, last: newestDate).weekdayDay), isOn: $remindNext)
            }
        }
        .foregroundStyle(Ink.text)
        .toggleStyle(.form)
    }

    /// Ein altes Foto aus der Mediathek verschiebt den nächsten Termin nicht.
    private var newestDate: Date { max(date, checkIns.first?.date ?? date) }

    private var lastWeight: Double { checkIns.first { $0.weightKg > 0 }?.weightKg ?? plan?.weightKg ?? 75 }

    private var footnotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("result.estimate")).font(.footnote).foregroundStyle(Ink.sub)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Was die Zahlen genau macht und was nicht; steht aufgeklappt unter der Skala.
    private var accuracy: String {
        var parts: [String] = []
        if story?.comparison?.isComparable == true { parts.append(T("result.width.note")) }
        parts.append(T("result.bf.note", confidenceText.lowercasedFirst) + " " + T("result.why"))
        return parts.joined(separator: "\n")
    }

    private var actions: some View {
        HStack(spacing: 10) {
            if !saved {
                Button(T("result.discard")) { confirmDiscard = true }
                    .buttonStyle(.formSoft)
                    .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: false)
            }
            Button(saved ? T("result.saved") : T("result.save")) { Task { await save() } }
                .buttonStyle(.formMain)
                .disabled(saved || isSaving || weightIsWrong)
        }
        .padding(.horizontal, FormLayout.margin)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Ink.ground)
        .softEdge(isFirm: typeSize.isAccessibilitySize)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func save() async {
        guard !isSaving, !saved, !weightIsWrong else { return }
        isSaving = true
        defer { isSaving = false }
        let hadOne = previous != nil
        let line: BodyOutline?
        if outlineReady { line = outline } else { line = await OutlineVision.outline(from: images[0]) }
        let kilos = NumberInput.value(weightText, in: NumberInput.weight) ?? 0
        do {
            try CheckInStore.add(images: images, date: date, outline: line, analysis: analysis, weightKg: kilos, in: context)
        } catch {
            saveFailed = true
            return
        }
        if kilos > 0, Calendar.current.isDateInToday(date) { planStore.plan?.weightKg = kilos }
        Haptics.success()
        withAnimation { saved = true }
        if hadOne { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        // Nächster Termin ab heute; fragt nur nach der Erlaubnis, wenn der Nutzer die Erinnerung eingeschaltet hat.
        if !(await CheckInReminder.reschedule(plan: planStore.plan, last: newestDate)) { remindNext = false }
        try? await Task.sleep(nanoseconds: 700_000_000)
        onDone()
    }
}
