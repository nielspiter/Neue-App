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

    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]

    let onCheckIn: () -> Void

    @State private var mode = ScreenshotSupport.compareMode ?? Mode.line
    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var split: CGFloat = 0.5
    @State private var shareImage: Image?
    @State private var showImport = false

    /// Die zwei gewählten Check-ins, der ältere immer links. Ohne Wahl: der erste und der neueste.
    private var ends: (before: CheckIn, after: CheckIn)? {
        guard checkIns.count >= 2 else { return nil }
        let one = checkIns.firstIndex { $0.id == beforeID } ?? 0
        let two = checkIns.firstIndex { $0.id == afterID } ?? checkIns.count - 1
        guard one != two else { return (checkIns[0], checkIns[checkIns.count - 1]) }
        return (checkIns[min(one, two)], checkIns[max(one, two)])
    }
    private var hideNumbers: Bool { planStore.plan?.hideBodyFat ?? false }

    var body: some View {
        NavigationStack {
            FormPage(title: T("tab.compare")) {
                if let ends {
                    comparison(ends.before, ends.after)
                } else {
                    empty
                }
                if !checkIns.isEmpty { list }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let checkIn = checkIns.first(where: { $0.id == id }) { CheckInDetailView(checkIn: checkIn) }
            }
            .sheet(isPresented: $showImport) { ImportPhotosView() }
        }
    }

    // MARK: Leer

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            ContourStack(outlines: checkIns.compactMap(\.outline)).frame(height: 240).frame(maxWidth: .infinity)
            Text(T("compare.empty.title")).font(.wide(.title2)).foregroundStyle(Ink.text)
            Text(checkIns.isEmpty ? T("compare.empty.none") : T("compare.empty.one")).font(.body).foregroundStyle(Ink.sub)
            Button(T("import.open")) { showImport = true }.buttonStyle(.formMain)
            Text(T("import.open.d")).font(.footnote).foregroundStyle(Ink.sub)
            if checkIns.isEmpty { Button(T("home.first.cta"), action: onCheckIn).buttonStyle(.formText) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Vergleich

    @ViewBuilder
    private func comparison(_ before: CheckIn, _ after: CheckIn) -> some View {
        let measured = OutlineComparison(before: before.outline, after: after.outline)
        Picker(T("compare.mode"), selection: $mode) {
            ForEach(Mode.allCases) { Text($0.title).tag($0) }
        }
        .pickerStyle(.segmented)
        VStack(alignment: .leading, spacing: 8) {
            viewer(before, after, measured)
            pickers(before, after)
            if mode == .line { notes(measured) }
        }
        changes(before, after, measured)
            .task(id: "\(before.id)\(after.id)\(mode.rawValue)") { renderShare(before, after) }
        if let shareImage {
            ShareLink(item: shareImage, preview: SharePreview(T("compare.share"), image: shareImage)) {
                Text(T("compare.share")).font(.body.weight(.semibold)).foregroundStyle(theme.accent).frame(minHeight: 44)
            }
        }
    }

    @ViewBuilder
    private func pickers(_ before: CheckIn, _ after: CheckIn) -> some View {
        if typeSize.isAccessibilitySize {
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

    /// Den Check-in der anderen Seite noch einmal zu wählen ergäbe keinen Vergleich, deshalb fehlt er in der Liste.
    private func picker(title: String, current: CheckIn, other: CheckIn, isBefore: Bool) -> some View {
        Menu {
            ForEach(checkIns.filter { $0.id != other.id }) { checkIn in
                Button(checkIn.date.fullDay) {
                    beforeID = isBefore ? checkIn.id : other.id
                    afterID = isBefore ? other.id : checkIn.id
                }
            }
        } label: {
            VStack(alignment: isBefore || typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 0) {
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

    @ViewBuilder
    private func viewer(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> some View {
        switch mode {
        case .line:
            let entries = lines(before, after)
            if bothUsable(before, after), entries.count >= 2 {
                LineTimeline(entries: entries, comparison: measured, showsNumbers: !hideNumbers)
                    .id("\(before.id)\(after.id)")
            } else {
                // Fehlt eine der beiden Linien, steht keine hervor: Sie wäre nicht die von „Nachher“.
                ContourStack(outlines: entries.map(\.outline), highlightsNewest: false).frame(height: 300)
            }
        case .slider:
            slider(before, after).frame(height: 430)
        case .pair:
            HStack(spacing: 4) {
                AlignedPhoto(image: PhotoCache.shared.image(for: before), outline: before.outline)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                AlignedPhoto(image: PhotoCache.shared.image(for: after), outline: after.outline)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .frame(height: 340)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(before.date.fullDay), \(after.date.fullDay)")
        }
    }

    private func bothUsable(_ before: CheckIn, _ after: CheckIn) -> Bool {
        guard let old = before.outline, let new = after.outline else { return false }
        return !old.isCutOff && !new.isCutOff
    }

    /// Vorher, alles dazwischen und Nachher, älteste zuerst. Angeschnittene Körper liegen nicht sauber übereinander.
    private func lines(_ before: CheckIn, _ after: CheckIn) -> [LineTimeline.Entry] {
        checkIns
            .filter { $0.date >= before.date && $0.date <= after.date }
            .compactMap { checkIn in checkIn.outline.map { LineTimeline.Entry(date: checkIn.date, outline: $0) } }
            .filter { !$0.outline.isCutOff }
    }

    private func slider(_ before: CheckIn, _ after: CheckIn) -> some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                AlignedPhoto(image: PhotoCache.shared.image(for: after), outline: after.outline)
                AlignedPhoto(image: PhotoCache.shared.image(for: before), outline: before.outline)
                    .mask(alignment: .leading) { Rectangle().frame(width: width * split) }
                Rectangle().fill(.white).frame(width: 2).offset(x: width * split - 1)
                Circle().fill(.white).frame(width: 32, height: 32)
                    .overlay {
                        Image(systemName: "arrow.left.and.right").font(.caption.weight(.bold)).foregroundStyle(theme.accent)
                    }
                    .environment(\.colorScheme, .light)
                    .offset(x: width * split - 16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
            // Waagerecht ziehen verschiebt, senkrecht scrollt die Seite weiter.
            .gesture(DragGesture(minimumDistance: 8).onChanged { value in
                split = min(max(value.location.x / max(width, 1), 0.02), 0.98)
            })
        }
        .accessibilityElement()
        .accessibilityLabel(T("compare.slider"))
        .accessibilityValue("\(Int(split * 100)) %")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: split = min(split + 0.1, 0.98)
            case .decrement: split = max(split - 0.1, 0.02)
            @unknown default: break
            }
        }
    }

    private func notes(_ measured: OutlineComparison) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if measured.isComparable {
                Text(hideNumbers ? T("compare.track.hint") : T("compare.track.hint") + " " + T("measure.note"))
                    .font(.footnote).foregroundStyle(Ink.sub)
            } else {
                Text(T("align.title")).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                ForEach(measured.issues, id: \.self) { issue in
                    Text(issue.hint).font(.footnote).foregroundStyle(Ink.sub)
                }
                Button(T("compare.toPair")) { mode = .pair }.buttonStyle(.formText)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Was sich verändert hat

    private func changes(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> some View {
        let deltas: [RegionDelta] = {
            guard let a = before.analysis, let b = after.analysis else { return [] }
            return CheckInMath.regionDeltas(from: a, to: b)
        }()
        return VStack(alignment: .leading, spacing: 10) {
            FormHeading(T("compare.changed"))
            if !deltas.isEmpty, !measured.isComparable {
                // Ungleiche Aufnahmen täuschen Entwicklung vor. Dann lieber nichts behaupten.
                Text(T("compare.notComparable")).font(.body).foregroundStyle(Ink.sub)
            } else if let summary = CheckInMath.summary(of: deltas) {
                Text(summary).font(.body).foregroundStyle(Ink.text)
            } else {
                Text(T("compare.noAnalysis")).font(.body).foregroundStyle(Ink.sub)
            }
            ForEach(facts(before, after, measured), id: \.title) { fact in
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
            Text(T("compare.hint")).font(.footnote).foregroundStyle(Ink.sub)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private struct Fact {
        let title: String
        let value: String
    }

    private func facts(_ before: CheckIn, _ after: CheckIn, _ measured: OutlineComparison) -> [Fact] {
        // „Zahlen ausblenden“ meint alle: Körperfett, Gewicht und Maßband.
        guard !hideNumbers else { return [] }
        var result: [Fact] = []
        if measured.isComparable, before.bfHigh > 0, after.bfHigh > 0 {
            result.append(Fact(title: T("result.bodyFat"), value: BodyFatChange.text(before: before.bodyFat, after: after.bodyFat)))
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

    // MARK: Liste

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            FormHeading(T("compare.all"), trailing: "\(checkIns.count)").padding(.bottom, 8)
            ForEach(checkIns.reversed()) { checkIn in
                Hairline()
                NavigationLink(value: checkIn.id) { CheckInRow(checkIn: checkIn, hideNumbers: hideNumbers) }
                    .buttonStyle(.plain)
            }
            Hairline()
            if checkIns.count >= 2 {
                Button(T("import.open")) { showImport = true }.buttonStyle(.formText).padding(.top, 8)
                Text(T("import.open.d")).font(.footnote).foregroundStyle(Ink.sub)
            }
            Text(T("compare.private")).font(.footnote).foregroundStyle(Ink.sub).padding(.top, 12)
        }
    }

    private func renderShare(_ before: CheckIn, _ after: CheckIn) {
        guard before.id != after.id else {
            shareImage = nil
            return
        }
        let card = CompareShareCard(
            before: PhotoCache.shared.image(for: before), after: PhotoCache.shared.image(for: after),
            beforeOutline: before.outline, afterOutline: after.outline,
            beforeDate: before.date.shortDay, afterDate: after.date.shortDay,
            showsLines: mode == .line, accent: theme.accent
        )
        shareImage = ShareImage.render(card).map { Image(uiImage: $0) }
    }
}

/// Zeile eines Check-ins in der Liste.
struct CheckInRow: View {
    let checkIn: CheckIn
    let hideNumbers: Bool

    var body: some View {
        HStack(spacing: 14) {
            ContourThumb(outline: checkIn.outline)
            VStack(alignment: .leading, spacing: 2) {
                Text(checkIn.date.fullDay).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                Text(detail).font(.subheadline).foregroundStyle(Ink.sub)
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Ink.sub).accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        guard checkIn.analysisData != nil else { return T("compare.withoutAI") }
        if !hideNumbers, checkIn.bfHigh > 0 { return T("compare.row.bf", checkIn.bodyFat.text) }
        return T("compare.row.done")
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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                photos
                if let analysis = checkIn.analysis { details(analysis) } else {
                    Text(T("compare.withoutAI.d")).font(.body).foregroundStyle(Ink.sub)
                }
                if checkIn.weightKg > 0, planStore.plan?.hideBodyFat != true {
                    Text(T("detail.weight", checkIn.weightKg.oneDecimal)).font(.body).foregroundStyle(Ink.text)
                }
                Hairline()
                Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.red)
                    .frame(minHeight: 44)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(20)
        }
        .background(Ink.ground.ignoresSafeArea())
        .navigationTitle(checkIn.date.fullDay)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task { extras = checkIn.extraPhotoData.compactMap { UIImage(data: $0) } }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive, action: delete)
        } message: {
            Text(T("detail.delete.d"))
        }
    }

    private var photos: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 10) {
                if let image = PhotoCache.shared.image(for: checkIn) {
                    PhotoWithContour(image: image, outline: checkIn.outline).frame(width: 210, height: 280)
                }
                ForEach(extras.indices, id: \.self) { index in
                    Image(uiImage: extras[index]).resizable().scaledToFill()
                        .frame(width: 150, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ViewBuilder
    private func details(_ analysis: PhysiqueAnalysis) -> some View {
        if planStore.plan?.hideBodyFat != true {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.bodyFat")).font(.subheadline).foregroundStyle(Ink.sub)
                BigFigure(checkIn.bodyFat.text, size: 40)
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
            CheckInStore.delete(checkIn, in: context)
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
    let accent: Color

    var body: some View {
        VStack(spacing: 16) {
            if showsLines {
                ZStack {
                    if let beforeOutline { ContourShape(outline: beforeOutline).stroke(Color(hex: 0x8B94A6), lineWidth: 1.5) }
                    if let afterOutline { ContourShape(outline: afterOutline).stroke(accent, lineWidth: 3) }
                }
                .frame(width: 320, height: 440)
                HStack {
                    Text(beforeDate).foregroundStyle(Color(hex: 0x4B5262))
                    Spacer()
                    Text(afterDate).foregroundStyle(accent)
                }
            } else {
                HStack(spacing: 8) {
                    photo(before, beforeOutline)
                    photo(after, afterOutline)
                }
                .frame(height: 440)
                HStack {
                    Text(beforeDate).frame(maxWidth: .infinity)
                    Text(afterDate).frame(maxWidth: .infinity)
                }
            }
            Text(verbatim: "Formwerk").font(.system(size: 13, weight: .semibold).width(.expanded)).foregroundStyle(Color(hex: 0x4B5262))
        }
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(Color(hex: 0x0E1116))
        .padding(20)
        .frame(width: 360, height: 560)
        .background(Color(hex: 0xF5F7FA))
        .environment(\.colorScheme, .light)
    }

    private func photo(_ image: UIImage?, _ outline: BodyOutline?) -> some View {
        AlignedPhoto(image: image, outline: outline).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
