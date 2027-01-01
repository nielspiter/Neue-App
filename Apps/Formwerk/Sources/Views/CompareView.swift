import SwiftUI
import SwiftData
import PhotoCore

/// Vorher und Nachher: zwei Check-ins als Körperlinien, unter dem Schieber oder nebeneinander.
struct CompareView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case line, slider, pair
        var id: String { rawValue }
        var title: String {
            switch self {
            case .line: return T("compare.mode.line")
            case .slider: return T("compare.mode.slider")
            case .pair: return T("compare.mode.pair")
            }
        }
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]

    let onCheckIn: () -> Void

    @State private var mode = ScreenshotSupport.compareMode ?? Mode.line
    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var split: CGFloat = 0.5
    @State private var shareImage: Image?
    /// Vor dem Teilen zweier Fotos den Kopf verdecken; vorab eingeschaltet.
    @State private var coversHead = true
    /// Der Kopf ließ sich nicht sicher verdecken: Dann gibt es dieses Bild nur, wenn jemand den Schalter selbst ausschaltet.
    @State private var coverFailed = false
    @State private var showImport = false
    /// Ganzer Körper im Schieber.
    @AppStorage("formwerk.compare.full") private var showsWholeBody = false
    @State private var adjusts = false
    /// Welches der beiden Fotos gerade nachgestellt wird.
    @State private var adjustsBefore = false
    @State private var saveFailed = false
    /// Neue Gestaltung, nur in Testversionen wählbar.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Die zwei gewählten Check-ins, der ältere immer links. Ohne Wahl: das neueste Foto und sein Startbild, wie auf Start und Verlauf.
    private var ends: (before: Int, after: Int)? {
        guard checkIns.count >= 2 else { return nil }
        let last = checkIns.count - 1
        let two = checkIns.firstIndex { $0.id == afterID } ?? last
        let one = checkIns.firstIndex { $0.id == beforeID } ?? PhotoSeries(checkIns).reference(for: last) ?? 0
        guard one != two else { return (0, last) }
        return (min(one, two), max(one, two))
    }
    private var care: Care? { Care.needed(plan: planStore.plan, checkIns: checkIns) }
    private var hideNumbers: Bool { planStore.plan?.hidesNumbers == true || care != nil }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            FormPage(title: nil, fold: isLarge ? nil : geo.size.height) {
                if let ends {
                    let measured = care == nil ? PhotoSeries(checkIns).comparison(from: ends.before, to: ends.after) : .hidden
                    comparison(checkIns[ends.before], checkIns[ends.after], measured, height: geo.size.height)
                } else if LookVariant.shown(lookRaw) == .bold {
                    boldEmpty(pageHeight: geo.size.height)
                } else {
                    empty
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if ends != nil, !isLarge {
                shareArea.padding(.horizontal, FormLayout.margin).padding(.vertical, 12).background(Ink.ground).softEdge()
            }
        }
        .sheet(isPresented: $showImport) { ImportPhotosView() }
    }

    // MARK: Leer

    private func boldEmpty(pageHeight: CGFloat) -> some View {
        let last: Date? = checkIns.last?.date
        let next: Date? = planStore.plan?.nextCheckIn(after: last)
        let isLater: Bool = next.map { CheckInMath.daysUntil($0) > 0 } ?? false
        return BoldCompareEmpty(care: care, newest: LineStory(checkIns)?.newest, day: last, next: isLater ? next : nil, pageHeight: pageHeight,
                                onImport: { showImport = true }, onCheckIn: onCheckIn)
    }

    private var empty: some View {
        let story = LineStory(checkIns)
        return VStack(alignment: .leading, spacing: 16) {
            if let care { CareNote(text: care.text) }
            PageTitle(T("compare.empty.title"))
            GeometryReader { geo in
                let place = FigurePlace(height: 620, axisX: geo.size.width / 2, crownY: 6)
                if let story { GapFigure(newest: story.newest, place: place) } else { TemplateFigure(place: place) }
            }
            .frame(height: 270)
            .fadesOut(bottom: 70)
            // Bei einem Schutzhinweis vergleicht die App nichts, also verspricht sie es auch nicht.
            if care == nil { Text(checkIns.isEmpty ? T("compare.empty.none") : T("compare.empty.one")).font(.body).foregroundStyle(Ink.sub) }
            Button(T("import.open")) { showImport = true }.buttonStyle(.formMain)
            Text(T("import.open.d")).font(.footnote).foregroundStyle(Ink.sub)
            if checkIns.isEmpty { Button(T("home.photo.take"), action: onCheckIn).buttonStyle(.formText) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Vergleich

    @ViewBuilder
    private func comparison(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison, height: CGFloat) -> some View {
        let entries = lines(before, after)
        let hasTimeline = mode == .line && bothUsable(before, after) && entries.count >= 2
        if let care { CareNote(text: care.text) }
        Picker(T("compare.mode"), selection: $mode) {
            ForEach(Mode.allCases) { Text($0.title).tag($0) }
        }
        .pickerStyle(.segmented)
        .task(id: "\(before.id)\(after.id)\(mode.rawValue)\(coversHead)") { await renderShare(before, after, measured) }
        VStack(alignment: .leading, spacing: 8) {
            if hasTimeline {
                LineTimeline(entries: entries, comparison: measured, showsNumbers: !hideNumbers,
                             // Figur, Zeitleiste und Satz passen zusammen auf eine Bildschirmhöhe.
                             figureHeight: min(max(height - (ScreenshotSupport.showsExamples ? 226 : 200), 300), 560)) { index in
                    dateMenu(isBefore: index == 0, before, after)
                }
                .id("\(before.id)\(after.id)")
            } else {
                viewer(before, after, measured, height: height)
                if mode != .line, ScreenshotSupport.showsExamples { ExampleNote(hasNumbers: !hideNumbers) }
            }
            if mode == .line, ScreenshotSupport.showsExamples { ExampleValuesNote().frame(maxWidth: .infinity) }
            // Wählbar ist jedes Foto; auf der Zeitleiste stecken die Menüs in den beiden Daten.
            if !hasTimeline || isLarge { pickers(before, after) }
            if mode == .line { notes(measured) }
        }
        if isLarge { shareArea }
        // Bei einem Schutzhinweis bewertet die App nichts: keine Entwicklung, keine Werte.
        if care == nil { changes(before, after, measured) }
    }

    /// Bei zwei Fotos steht über dem Knopf, ob das Gesicht mit hinausgeht. Bei der Linie gibt es kein Gesicht.
    private var shareArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            if mode != .line {
                Toggle(T("share.cover"), isOn: $coversHead).toggleStyle(.form).font(.body).foregroundStyle(Ink.text)
                if !coversHead || coverFailed {
                    Text(coversHead ? T("share.cover.failed") : T("share.cover.off")).font(.footnote).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            shareButton
        }
    }

    @ViewBuilder
    private var shareButton: some View {
        if let shareImage {
            ShareLink(item: shareImage, preview: SharePreview(T("compare.share"), image: shareImage)) { Text(T("compare.share")) }
                .buttonStyle(.formSoft)
        } else {
            Button(T("compare.share")) {}.buttonStyle(.formSoft).disabled(true)
        }
    }

    @ViewBuilder
    private func pickers(_ before: CheckIn, _ after: CheckIn) -> some View {
        if isLarge {
            VStack(alignment: .leading, spacing: 8) {
                picker(title: T("compare.before"), current: before, other: after, isBefore: true)
                picker(title: T("compare.after"), current: after, other: before, isBefore: false)
            }
        } else {
            HStack(alignment: .top) {
                picker(title: T("compare.before"), current: before, other: after, isBefore: true)
                Spacer(minLength: 12)
                picker(title: T("compare.after"), current: after, other: before, isBefore: false)
            }
        }
    }

    private func picker(title: String, current: CheckIn, other: CheckIn, isBefore: Bool) -> some View {
        Menu {
            choices(other: other, isBefore: isBefore)
        } label: {
            VStack(alignment: isBefore || isLarge ? .leading : .trailing, spacing: 0) {
                Text(title).font(.footnote).foregroundStyle(Ink.sub)
                HStack(spacing: 4) {
                    Text(current.date.shortDay).font(.body.weight(.semibold))
                    Image(systemName: "chevron.down").font(.caption2.weight(.bold)).accessibilityHidden(true)
                }
                .foregroundStyle(Ink.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(minHeight: 44)
        }
        .accessibilityLabel("\(title): \(current.date.fullDay)")
    }

    /// Den Check-in der anderen Seite noch einmal zu wählen ergäbe keinen Vergleich, deshalb fehlt er in der Liste.
    private func choices(other: CheckIn, isBefore: Bool) -> some View {
        ForEach(checkIns.filter { $0.id != other.id }) { checkIn in
            Button(checkIn.date.fullDay) {
                beforeID = isBefore ? checkIn.id : other.id
                afterID = isBefore ? other.id : checkIn.id
            }
        }
    }

    /// Datum am Anfang und am Ende der Zeitleiste; ab drei Fotos lässt sich dort ein anderes wählen.
    @ViewBuilder
    private func dateMenu(isBefore: Bool, _ before: CheckIn, _ after: CheckIn) -> some View {
        let current = isBefore ? before : after
        if checkIns.count > 2, !isLarge {
            Menu {
                choices(other: isBefore ? after : before, isBefore: isBefore)
            } label: {
                HStack(spacing: 4) {
                    Text(current.date.shortDay)
                    Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold)).accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel((isBefore ? T("compare.before") : T("compare.after")) + ": " + current.date.fullDay)
        } else {
            Text(current.date.shortDay).frame(minHeight: 44)
        }
    }

    @ViewBuilder
    private func viewer(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison, height: CGFloat) -> some View {
        switch mode {
        case .line:
            // Mindestens eine Linie fehlt: Was da ist, steht grau da, denn es ist kein Vergleich.
            GeometryReader { geo in
                let place = FigurePlace(height: geo.size.height - 8, axisX: geo.size.width / 2, crownY: 4)
                if let line = (after.outline ?? before.outline) {
                    GapFigure(newest: line.points.map(line.inBody), place: place, lineWidth: 1.8, lineColor: Ink.lineOld)
                } else {
                    TemplateFigure(place: place)
                }
            }
            .frame(height: 300)
        case .slider:
            if isLarge {
                slider(before, after, measured)
                    .aspectRatio(AlignedPhoto.wide / (showsWholeBody ? AlignedPhoto.fullTall : AlignedPhoto.tall), contentMode: .fit)
                    .padding(.horizontal, -FormLayout.margin)
            } else {
                // Foto und Daten füllen die Seite genau; die nächste Überschrift beginnt erst beim Scrollen.
                slider(before, after, measured)
                    .frame(height: min(max(height - (ScreenshotSupport.showsExamples ? 212 : 150), 300), 600))
                    // Über die volle Bildschirmbreite.
                    .padding(.horizontal, -FormLayout.margin)
            }
            adjustArea(before, after)
        case .pair:
            HStack(spacing: 6) {
                photo(before)
                photo(after).overlay { photoLine(before, after, measured) }.overlay { photoValues(before, after, measured) }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(before.date.fullDay), \(after.date.fullDay)" + spokenValues(before, after, measured))
        }
    }

    private func photo(_ checkIn: CheckIn) -> some View {
        AlignedPhoto(image: PhotoCache.shared.image(for: checkIn), outline: checkIn.photoLine)
            .aspectRatio(0.56, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func photoStory(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> LineStory? {
        guard bothUsable(before, after), let newest = after.photoLine else { return nil }
        // Die Beispielfotos haben eigene Linien; sonst gilt derselbe bestätigte Vergleich wie auf der ganzen Seite.
        let isExample = ScreenshotSupport.showsExamples && care == nil
        return LineStory(newest: newest.onPhoto, first: (date: before.date, outline: before.photoLine?.onPhoto),
                         comparison: isExample ? OutlineComparison(before: before.photoLine, after: newest) : measured)
    }

    /// Neue Linie und Spalt über dem neueren Foto.
    @ViewBuilder
    private func photoLine(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison, full: Bool = false) -> some View {
        if let story = photoStory(before, after, measured) { AlignedLine(story: story, full: full) }
    }

    /// Die Werte dazu, aus genau dieser Linie.
    @ViewBuilder
    private func photoValues(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison, full: Bool = false) -> some View {
        if !hideNumbers, let story = photoStory(before, after, measured) { AlignedValues(story: story, full: full) }
    }

    /// Dieselben Werte zum Vorlesen, mit Komma davor; leer, wenn nichts gemessen wurde.
    private func spokenValues(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> String {
        guard !hideNumbers, let comparison = photoStory(before, after, measured)?.comparison else { return "" }
        var text = ""
        if let shoulders = comparison.shoulders, !shoulders.isSame { text += ", " + T("measure.shoulders") + " " + shoulders.phrase(.shoulders) }
        if let waist = comparison.waist, !waist.isSame { text += ", " + T("measure.waist") + " " + waist.phrase(.waist) }
        return text
    }

    private func bothUsable(_ before: CheckIn, _ after: CheckIn) -> Bool {
        guard let old = before.outline, let new = after.outline else { return false }
        return !old.isCutOff && !new.isCutOff
    }

    /// Vorher, alles dazwischen und Nachher, älteste zuerst. Angeschnittene Körper liegen nicht sauber übereinander.
    private func lines(_ before: CheckIn, _ after: CheckIn) -> [TimelineEntry] {
        checkIns
            .filter { $0.date >= before.date && $0.date <= after.date }
            .compactMap { checkIn in
                guard let outline = checkIn.outline, !outline.isCutOff else { return nil }
                return TimelineEntry(date: checkIn.date, points: outline.points.map(outline.inBody))
            }
    }

    private func slider(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                AlignedPhoto(image: PhotoCache.shared.image(for: after), outline: after.photoLine, full: showsWholeBody, nudge: after.nudge)
                    .overlay { photoLine(before, after, measured, full: showsWholeBody).nudged(after.nudge, in: geo.size) }
                AlignedPhoto(image: PhotoCache.shared.image(for: before), outline: before.photoLine, full: showsWholeBody, nudge: before.nudge)
                    .mask(alignment: .leading) { Rectangle().frame(width: width * split) }
                Rectangle().fill(.white).frame(width: 2).offset(x: width * split - 1)
                Circle().fill(.white).frame(width: 36, height: 36)
                    .overlay {
                        Image(systemName: "arrow.left.and.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Color(hex: 0x0E1116))
                    }
                    // Unterhalb des Rumpfs, damit der Griff keinen Wert verdeckt.
                    .offset(x: width * split - 18, y: geo.size.height * 0.3)
                photoValues(before, after, measured, full: showsWholeBody).nudged(after.nudge, in: geo.size)
            }
            .clipped()
            .contentShape(Rectangle())
            // Waagerecht ziehen verschiebt, senkrecht scrollt die Seite weiter.
            .gesture(DragGesture(minimumDistance: 8).onChanged { value in
                split = min(max(value.location.x / max(width, 1), 0.02), 0.98)
            })
        }
        .accessibilityElement()
        .accessibilityLabel(T("compare.slider") + spokenValues(before, after, measured))
        .accessibilityValue("\(Int(split * 100)) %")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: split = min(split + 0.1, 0.98)
            case .decrement: split = max(split - 0.1, 0.02)
            @unknown default: break
            }
        }
    }

    // MARK: Ausschnitt

    /// Unter dem Schieber: ganzer Körper an oder aus, und jedes Foto von Hand nachstellen. Bleibt am Check-in gespeichert.
    @ViewBuilder
    private func adjustArea(_ before: CheckIn, _ after: CheckIn) -> some View {
        Toggle(T("compare.full"), isOn: $showsWholeBody).toggleStyle(.form).font(.body).foregroundStyle(Ink.text).frame(minHeight: 44)
        Button(adjusts ? T("compare.adjust.done") : T("compare.adjust")) { adjusts.toggle() }.buttonStyle(.formText)
        if adjusts {
            let target = adjustsBefore ? before : after
            Picker(T("compare.adjust.which"), selection: $adjustsBefore) {
                Text(T("compare.before")).tag(true)
                Text(T("compare.after")).tag(false)
            }
            .pickerStyle(.segmented)
            HStack(spacing: 0) {
                adjustButton("minus.magnifyingglass", T("compare.adjust.smaller")) { set(target.nudge.zoomed(by: -0.03), for: target) }
                adjustButton("plus.magnifyingglass", T("compare.adjust.larger")) { set(target.nudge.zoomed(by: 0.03), for: target) }
                adjustButton("arrow.left", T("compare.adjust.left")) { set(target.nudge.moved(x: -0.01, y: 0), for: target) }
                adjustButton("arrow.right", T("compare.adjust.right")) { set(target.nudge.moved(x: 0.01, y: 0), for: target) }
                adjustButton("arrow.up", T("compare.adjust.up")) { set(target.nudge.moved(x: 0, y: -0.01), for: target) }
                adjustButton("arrow.down", T("compare.adjust.down")) { set(target.nudge.moved(x: 0, y: 0.01), for: target) }
            }
            if target.nudge != PhotoNudge() {
                Button(T("compare.adjust.reset")) { set(PhotoNudge(), for: target) }.buttonStyle(.formText)
            }
            if saveFailed { Text(T("compare.adjust.failed")).font(.footnote).foregroundStyle(Ink.text) }
        }
    }

    private func adjustButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func set(_ nudge: PhotoNudge, for checkIn: CheckIn) {
        checkIn.nudge = nudge
        do {
            try context.save()
            saveFailed = false
        } catch {
            saveFailed = true
        }
    }

    /// Lassen sich die Fotos nicht messen, steht hier der Grund.
    @ViewBuilder
    private func notes(_ measured: OutlineComparison) -> some View {
        if !measured.isComparable {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("align.title")).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                ForEach(measured.issues, id: \.self) { issue in
                    Text(issue.hint).font(.footnote).foregroundStyle(Ink.sub)
                }
                Button(T("compare.toPair")) { mode = .pair }.buttonStyle(.formText)
            }
            .fixedSize(horizontal: false, vertical: true)
        } else if measured.isOpen, !hideNumbers {
            Text(T("measure.waiting")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Was sich verändert hat

    /// Einzelne Blöcke statt eines großen: So schiebt `FoldStack` nur die Zeile weiter, die der feste Knopf anschneiden würde.
    @ViewBuilder
    private func changes(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> some View {
        let deltas: [RegionDelta] = {
            guard let a = before.analysis, let b = after.analysis else { return [] }
            return CheckInMath.regionDeltas(from: a, to: b)
        }()
        VStack(alignment: .leading, spacing: 10) {
            FormHeading(T("compare.changed"))
            if !deltas.isEmpty, !measured.isComparable {
                // Ungleiche Aufnahmen täuschen Entwicklung vor. Dann lieber nichts behaupten.
                Text(T("compare.notComparable")).font(.body).foregroundStyle(Ink.sub)
            } else if let summary = CheckInMath.summary(of: deltas) {
                Text(summary).font(.body).foregroundStyle(Ink.text)
            } else {
                Text(T("compare.noAnalysis")).font(.body).foregroundStyle(Ink.sub)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        ForEach(facts(before, after, measured), id: \.title) { fact in
            VStack(alignment: .leading, spacing: 10) {
                Hairline()
                ViewThatFits(in: .horizontal) {
                    HStack {
                        Text(fact.title).lineLimit(1)
                        Spacer(minLength: 12)
                        Text(fact.value).fontWeight(.semibold).lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(fact.title)
                        Text(fact.value).fontWeight(.semibold)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(Ink.text)
            }
            .fixedSize(horizontal: false, vertical: true)
            .foldGap(10)
        }
        Text(hideNumbers || !measured.isComparable ? T("compare.hint") : T("measure.note") + " " + T("compare.hint"))
            .font(.footnote).foregroundStyle(Ink.sub)
            .fixedSize(horizontal: false, vertical: true)
            .foldGap(10)
    }

    private struct Fact {
        let title: String
        let value: String
    }

    private func facts(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> [Fact] {
        // „Zahlen ausblenden“ meint alle: Körperfett, Gewicht und Maßband.
        guard !hideNumbers else { return [] }
        var result: [Fact] = []
        if measured.isComparable, before.bfHigh > 0, after.bfHigh > 0,
           let one = checkIns.firstIndex(where: { $0.id == before.id }), let two = checkIns.firstIndex(where: { $0.id == after.id }) {
            let verdict = PhotoSeries(checkIns).bodyFat(checkIns.map(\.assessedBodyFat), from: one, to: two)
            result.append(Fact(title: T("result.bodyFat"), value: BodyFatChange.spans(before: before.bodyFat, after: after.bodyFat, verdict)))
        }
        if before.weightKg > 0, after.weightKg > 0 {
            result.append(Fact(title: T("measure.weight"), value: signed(after.weightKg - before.weightKg) + " kg"))
        }
        let waists = measures.filter { $0.waistCm > 0 }
        if let old = nearest(waists, to: before.date), let new = nearest(waists, to: after.date), old.date != new.date {
            result.append(Fact(title: T("measure.waist.tape"), value: signed(new.waistCm - old.waistCm) + " cm"))
        }
        return result
    }

    /// Maßband-Eintrag höchstens eine Woche vom Check-in entfernt.
    private func nearest(_ list: [BodyMeasure], to date: Date) -> BodyMeasure? {
        let best = list.min { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
        guard let best, abs(best.date.timeIntervalSince(date)) <= 7 * 86_400 else { return nil }
        return best
    }

    private func signed(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        if rounded == 0 { return "±0" }
        return (rounded > 0 ? "+" : "−") + abs(rounded).oneDecimal
    }

    // MARK: Teilen

    private func renderShare(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) async {
        // Zuerst weg mit dem alten Bild: Es könnte noch das offene Gesicht zeigen.
        shareImage = nil
        coverFailed = false
        guard before.id != after.id else { return }
        var pictures = [PhotoCache.shared.image(for: before), PhotoCache.shared.image(for: after)]
        if mode != .line, coversHead {
            let ready = await covered(pictures.compactMap { $0 }, [before.photoLine, after.photoLine])
            guard !Task.isCancelled else { return }
            guard let ready, ready.count == 2 else {
                coverFailed = true
                return
            }
            pictures = ready
        }
        let card = CompareShareCard(
            before: pictures[0], after: pictures[1],
            beforeOutline: mode == .line ? before.outline : before.photoLine,
            afterOutline: mode == .line ? after.outline : after.photoLine,
            beforeDate: before.date.shortDay, afterDate: after.date.shortDay,
            showsLines: mode == .line, comparison: measured
        )
        shareImage = ShareImage.render(card).map { Image(uiImage: $0) }
    }

    /// Dieselbe Regel wie vor dem Senden: sicher verdeckt oder gar nicht.
    private func covered(_ pictures: [UIImage], _ lines: [BodyOutline?]) async -> [UIImage]? {
        if ScreenshotSupport.showsExamples { return zip(pictures, lines).map { ScreenshotSupport.covered($0, $1) } }
        guard case .ready(let copies) = await FaceCover.cover(pictures.map { (side: .front, image: $0) }) else { return nil }
        return copies
    }
}

/// Zeile eines Check-ins in der Liste: Datum links, Ergebnis rechts.
struct CheckInRow: View {
    let checkIn: CheckIn
    let hideNumbers: Bool
    let now: Date

    var body: some View {
        HStack(spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    day.lineLimit(1)
                    Spacer(minLength: 0)
                    result.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    day
                    result
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.sub).accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 50)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var day: some View {
        Text(checkIn.date.dayWithYearIfOld(now: now)).font(.body).foregroundStyle(Ink.text)
    }

    private var result: some View {
        Text(detail).font(.subheadline).foregroundStyle(Ink.sub)
    }

    private var detail: String {
        guard checkIn.analysisData != nil else { return T("compare.withoutAI") }
        if !hideNumbers, checkIn.bfHigh > 0 { return T("compare.row.bf", checkIn.bodyFat.text) }
        return T("compare.row.done")
    }
}

/// Eine brauchbare Linie auf der Zeitleiste, Punkte in Körper-Maßen.
struct TimelineEntry {
    let date: Date
    let points: [CGPoint]
}

/// Oberkörper groß, darunter die Zeitleiste: Am Punkt ziehen, und die Linie wandert vom ersten zum letzten Foto.
struct LineTimeline<DateLabel: View>: View {
    /// Älteste zuerst, mindestens zwei.
    let entries: [TimelineEntry]
    let comparison: OutlineComparison
    let showsNumbers: Bool
    let figureHeight: CGFloat
    /// Beschriftung am Anfang (0) und am Ende (letzte Nummer).
    @ViewBuilder let dateLabel: (Int) -> DateLabel

    /// 0 = Vorher, 1 = Nachher.
    @State private var position: Double = ScreenshotSupport.timeline ?? 1

    private var isAtEnd: Bool { position > 0.995 }

    var body: some View {
        let stops = LineMorph.stops(entries.map(\.date))
        let place = LineMorph.segment(at: position, stops: stops)
        let nearest = LineMorph.nearest(to: position, stops: stops)
        return VStack(spacing: 6) {
            figure(place)
            track(stops, nearest: nearest)
            sentence(place)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
        .onChange(of: nearest) { _, _ in Haptics.tick() }
    }

    // MARK: Figur

    private func figure(_ spot: (index: Int, part: Double)) -> some View {
        GeometryReader { geo in
            // Kopf bis Hüfte; auf schmalen Flächen kleiner, damit beide Arme zu sehen sind.
            let height = min((figureHeight - 6) / 0.5364, geo.size.width / 0.392)
            let place = FigurePlace(height: height, axisX: geo.size.width / 2, crownY: 6)
            let line = LineMorph.blend(entries[spot.index].points, entries[spot.index + 1].points, part: CGFloat(spot.part))
            let sides = LineGap.Sides(comparison)
            ZStack(alignment: .topLeading) {
                GapFigure(first: entries[0].points, newest: line, sides: sides, showsFirst: true, place: place, lineWidth: 2.2)
                    .fadesOut(bottom: 60)
                if position > 0.02 { loupe(line, sides: sides, place: place) }
                if isAtEnd, showsNumbers, comparison.isComparable, let newest = entries.last?.points {
                    if let change = comparison.shoulders { measure(newest, .shoulders, at: 0.215, change, T("measure.shoulders"), place) }
                    if let change = comparison.waist { measure(newest, .waist, at: 0.375, change, T("measure.waist"), place) }
                }
            }
        }
        .frame(height: figureHeight)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("contour.a11y", entries.count))
    }

    /// Oben links neben dem Kopf ist immer frei: Dort steht die Schulter vergrößert.
    private func loupe(_ line: [CGPoint], sides: LineGap.Sides, place: FigurePlace) -> some View {
        let free: CGFloat = place.axisX - place.height * 0.06
        let diameter: CGFloat = min(place.height * 0.12, free, 108)
        let center = CGPoint(x: diameter / 2 + 1, y: place.crownY + diameter / 2)
        return ShoulderLoupe(first: entries[0].points, newest: line, sides: sides, place: place, center: center, diameter: diameter)
    }

    /// Gestrichelte Maßlinie quer durch den Körper, der Wert in der Mitte. Groß steht nur die Schulter.
    @ViewBuilder
    private func measure(_ points: [CGPoint], _ part: LineGap.Part, at height: Double, _ change: OutlineComparison.Change,
                         _ title: String, _ place: FigurePlace) -> some View {
        if let left = LineGap.edge(points, part: part, right: false, at: height).map(place.point),
           let right = LineGap.edge(points, part: part, right: true, at: height).map(place.point) {
            let middle = place.axisX
            Path { path in
                if left.x + 4 < middle - 46 {
                    path.move(to: CGPoint(x: left.x + 4, y: left.y))
                    path.addLine(to: CGPoint(x: middle - 46, y: left.y))
                }
                if right.x - 4 > middle + 46 {
                    path.move(to: CGPoint(x: middle + 46, y: right.y))
                    path.addLine(to: CGPoint(x: right.x - 4, y: right.y))
                }
            }
            .stroke(Ink.sub, style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
            .accessibilityHidden(true)
            VStack(spacing: 0) {
                Text(title).font(.subheadline).foregroundStyle(Ink.sub)
                Text(change.amount).font((part == .shoulders ? Font.title2 : .body).weight(.semibold)).monospacedDigit().foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
                if !change.isSame { Text(change.word(part)).font(.footnote).foregroundStyle(Ink.sub) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: 92)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .combine)
            .position(x: middle, y: left.y + 2)
        }
    }

    // MARK: Zeitleiste

    private func track(_ stops: [Double], nearest: Int) -> some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let inset: CGFloat = 14
                let width = max(geo.size.width - inset * 2, 1)
                ZStack {
                    Path { path in
                        path.move(to: CGPoint(x: inset, y: 22))
                        path.addLine(to: CGPoint(x: inset + width, y: 22))
                    }
                    .stroke(Ink.lineOld, lineWidth: 2)
                    ForEach(stops.indices, id: \.self) { index in
                        // Voll wie im Verlauf: Hier gibt es ein Foto. Ein leerer Kreis heißt überall „noch keins“.
                        Circle().fill(Ink.text)
                            .frame(width: 10, height: 10)
                            .position(x: inset + width * CGFloat(stops[index]), y: 22)
                    }
                    Circle().fill(Ink.text)
                        .frame(width: 28, height: 28)
                        .position(x: inset + width * CGFloat(position), y: 22)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in position = min(max(Double((value.location.x - inset) / width), 0), 1) }
                        .onEnded { _ in
                            let target = LineMorph.nearest(to: position, stops: stops)
                            withAnimation(.snappy) { position = stops[target] }
                        }
                )
            }
            .frame(height: 44)
            .accessibilityElement()
            .accessibilityLabel(T("compare.track"))
            .accessibilityValue(entries[nearest].date.longDay)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: position = stops[min(nearest + 1, stops.count - 1)]
                case .decrement: position = stops[max(nearest - 1, 0)]
                @unknown default: break
                }
            }
            dates(stops, nearest: nearest)
        }
    }

    /// Datum an beiden Enden, dazwischen dort, wo Platz ist.
    private func dates(_ stops: [Double], nearest: Int) -> some View {
        HStack(spacing: 0) {
            dateLabel(0).fontWeight(nearest == 0 ? .semibold : .regular)
            Spacer(minLength: 0)
            dateLabel(entries.count - 1).fontWeight(nearest == entries.count - 1 ? .semibold : .regular)
        }
        .overlay {
            GeometryReader { geo in
                let width = max(geo.size.width - 28, 1)
                ForEach(roomy(stops, width: width), id: \.self) { index in
                    Text(entries[index].date.shortDay)
                        .fontWeight(nearest == index ? .semibold : .regular)
                        .fixedSize()
                        .position(x: 14 + width * CGFloat(stops[index]), y: geo.size.height / 2)
                }
            }
            .allowsHitTesting(false)
        }
        .font(.subheadline)
        .foregroundStyle(Ink.text)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .padding(.top, -6)
    }

    /// Termine dazwischen, deren Datum weder die Enden noch ein anderes berührt.
    private func roomy(_ stops: [Double], width: CGFloat) -> [Int] {
        var taken: [CGFloat] = [28, width - 28]
        var result: [Int] = []
        for index in stops.indices.dropFirst().dropLast() {
            let x = width * CGFloat(stops[index])
            guard taken.allSatisfy({ abs($0 - x) >= 78 }) else { continue }
            taken.append(x)
            result.append(index)
        }
        return result
    }

    /// Zwischen zwei Terminen ist die Linie gerechnet, und das steht auch da.
    private func sentence(_ spot: (index: Int, part: Double)) -> Text {
        if spot.part > 0.02, spot.part < 0.98 { return Text(T("compare.between")).foregroundColor(Ink.sub) }
        let hint = Text(T("compare.drag")).foregroundColor(Ink.sub)
        guard !LineGap.Sides(comparison).isEmpty else { return hint }
        return Text(T("compare.since", entries[0].date.dayWithYearIfOld()) + " ").foregroundColor(Ink.sub) + hint
    }
}

/// Gespeicherten Check-in noch einmal ansehen oder löschen.
struct CheckInDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \CheckIn.date, order: .reverse) private var all: [CheckIn]
    let checkIn: CheckIn

    @State private var confirmDelete = false
    @State private var extras: [UIImage] = []
    @State private var dateRefused = false

    private var care: Care? { Care.needed(plan: planStore.plan, checkIns: all) }
    private var hideNumbers: Bool { planStore.plan?.hidesNumbers == true || care != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let care { CareNote(text: care.text) }
                photos
                if ScreenshotSupport.showsExamples { ExampleNote() }
                if care?.pauses == true {
                    // Ältere Auswertungen bleiben gespeichert, werden in dieser Zeit aber nicht gezeigt.
                    EmptyView()
                } else if let analysis = checkIn.analysis { details(analysis) } else {
                    Text(T("compare.withoutAI.d")).font(.body).foregroundStyle(Ink.sub)
                }
                if checkIn.weightKg > 0, !hideNumbers {
                    Text(T("detail.weight", checkIn.weightKg.oneDecimal)).font(.body).foregroundStyle(Ink.text)
                }
                Hairline()
                circumstances
                Hairline()
                Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.red)
                    .frame(minHeight: 44)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FormLayout.margin)
            .padding(.vertical, 16)
        }
        .background(Ink.ground.ignoresSafeArea())
        .navigationTitle(checkIn.date.fullDay)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task {
            guard !checkIn.isGone else { return }
            extras = checkIn.extraPhotoData.compactMap { UIImage(data: $0) }
        }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive, action: delete)
        } message: {
            Text(T("detail.delete.d"))
        }
    }

    // MARK: Tag und Kleidung nachträglich ändern

    private var outfit: String? { checkIn.outline?.capture?.outfit }
    /// Kleidung der anderen Fotos.
    private var outfits: [OutfitOption] {
        OutfitOption.options(from: all.filter { $0.id != checkIn.id }.map(\.bodyPhoto), limit: OutfitOption.longLimit)
    }

    @ViewBuilder
    private var circumstances: some View {
        VStack(alignment: .leading, spacing: 10) {
            DatePicker(T("detail.date"), selection: Binding(get: { checkIn.date }, set: { move(to: $0) }), in: ...Date.now, displayedComponents: .date)
                .font(.body).foregroundStyle(Ink.text)
            if dateRefused { Text(T("import.minor")).font(.footnote).foregroundStyle(Ink.text) }
            if checkIn.outline != nil {
                Text(T("detail.clothes")).font(.headline).foregroundStyle(Ink.text).padding(.top, 6)
                Text(T("detail.clothes.d")).font(.subheadline).foregroundStyle(Ink.sub)
                ForEach(outfits) { option in
                    ChoiceRow(title: T("detail.clothes.same", option.date.dayWithYearIfOld()), isOn: outfit != nil && outfit == option.outfit) {
                        dress(CheckInStore.outfit(for: option, in: all, context: context))
                    }
                }
                ChoiceRow(title: T("detail.clothes.other"), isOn: outfit != nil && !outfits.contains { $0.outfit == outfit }) {
                    // Schon eine eigene Kleidung: nichts zu ändern.
                    guard outfit == nil || outfits.contains(where: { $0.outfit == outfit }) else { return }
                    dress(OutfitOption.newID())
                }
            }
        }
    }

    private func dress(_ outfit: String) {
        checkIn.setOutfit(outfit)
        context.keep()
    }

    private func move(to day: Date) {
        guard day <= .now, !Calendar.current.isDate(day, inSameDayAs: checkIn.date) else { return }
        // Auch auf diesem Weg kommt kein Foto aus der Zeit vor dem 18. Geburtstag in den Verlauf.
        dateRefused = planStore.plan?.mayBeMinor(on: day) != false
        guard !dateRefused else { return }
        checkIn.date = day
        guard context.keep() else { return }
        Task { await CheckInReminder.reschedule(plan: planStore.plan, last: all.map(\.date).max(), asks: false) }
    }

    private var photos: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 10) {
                if let image = PhotoCache.shared.image(for: checkIn) {
                    PhotoWithContour(image: image, outline: checkIn.photoLine).frame(width: 210, height: 280)
                }
                ForEach(extras.indices, id: \.self) { index in
                    Image(uiImage: extras[index]).resizable().scaledToFill()
                        .frame(width: 150, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ViewBuilder
    private func details(_ analysis: PhysiqueAnalysis) -> some View {
        if !hideNumbers {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.bodyFat")).font(.subheadline).foregroundStyle(Ink.sub)
                // Kein großer Wert über Körperfett: die Spanne steht in Textgröße.
                Text(checkIn.bodyFat.text).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                BodyFatScale(range: checkIn.bodyFat)
            }
        }
        if !analysis.summary.isEmpty { Text(analysis.summary).font(.body).foregroundStyle(Ink.text) }
        VStack(alignment: .leading, spacing: 0) {
            FormHeading(T("result.regions")).padding(.bottom, 8)
            ForEach(analysis.visibleRegions) { rating in
                Hairline()
                RegionLine(region: rating.region, score: rating.score, comment: rating.comment)
            }
        }
        if !analysis.focus.isEmpty {
            FormHeading(T("result.focus"))
            ForEach(analysis.focus.prefix(3)) { FocusLine(focus: $0) }
        }
    }

    private func delete() {
        let remaining = all.first { $0.id != checkIn.id }?.date
        let plan = planStore.plan
        dismiss()
        Task { @MainActor in
            // Erst löschen, wenn die Seite weg ist: Sie zeigt diesen Eintrag noch, solange sie hinausgleitet.
            try? await Task.sleep(nanoseconds: 600_000_000)
            if !checkIn.isGone { CheckInStore.delete(checkIn, in: context) }
            await CheckInReminder.reschedule(plan: plan, last: remaining, asks: false)
        }
    }
}

/// Teilen-Bild im Hochformat: zwei Linien oder zwei Fotos. Entsteht nur zum Teilen auf ausdrücklichen Wunsch.
struct CompareShareCard: View {
    let before: UIImage?
    let after: UIImage?
    let beforeOutline: BodyOutline?
    let afterOutline: BodyOutline?
    let beforeDate: String
    let afterDate: String
    let showsLines: Bool
    /// Derselbe bestätigte Vergleich wie auf der Seite.
    let comparison: OutlineComparison

    private var story: LineStory? {
        afterOutline.map { newest in LineStory(newest: newest, first: (date: .now, outline: beforeOutline), comparison: comparison) }
    }

    var body: some View {
        VStack(spacing: 14) {
            if showsLines {
                GeometryReader { geo in
                    let place = FigurePlace(height: geo.size.height - 8, axisX: geo.size.width / 2, crownY: 4)
                    if let story {
                        GapFigure(first: beforeOutline.map { line in line.points.map(line.inBody) } ?? [], newest: story.newest, sides: story.sides,
                                  showsFirst: true, place: place, lineWidth: 2.4)
                    }
                }
                .frame(width: 320, height: 420)
                HStack {
                    Text(beforeDate).foregroundStyle(Color(hex: 0x5A6170))
                    Spacer()
                    Text(afterDate)
                }
                if let sides = story?.sides, !sides.isEmpty { legend(sides) }
            } else {
                HStack(spacing: 8) {
                    photo(before, beforeOutline)
                    photo(after, afterOutline)
                }
                .frame(height: 300)
                HStack {
                    Text(beforeDate).frame(maxWidth: .infinity)
                    Text(afterDate).frame(maxWidth: .infinity)
                }
            }
            Text(verbatim: "Formwerk").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(hex: 0x5A6170))
        }
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(Color(hex: 0x0E1116))
        .padding(20)
        .frame(width: 360, height: 560)
        .background(.white)
        .environment(\.colorScheme, .light)
    }

    /// Nur die Zeichen, die auf dem Bild wirklich vorkommen.
    private func legend(_ sides: LineGap.Sides) -> some View {
        HStack(spacing: 16) {
            if !sides.only(.wider).isEmpty { Text(T("legend.wider")).foregroundStyle(Color(hex: 0x3D3DF5)) }
            if !sides.only(.narrower).isEmpty { Text(T("legend.narrower")) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private func photo(_ image: UIImage?, _ outline: BodyOutline?) -> some View {
        AlignedPhoto(image: image, outline: outline).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
