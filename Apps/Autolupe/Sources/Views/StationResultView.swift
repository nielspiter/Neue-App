import SwiftUI
import PhotoCore

/// Ergebnis einer Station: oben das Foto mit allen Funden darauf, darunter der gewählte Fund mit Betrag, Begründung und Frage an
/// den Verkäufer. Wird sofort in die Besichtigung übernommen; der Hauptknopf führt nur weiter.
struct StationResultView: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let scan: ScanResult<StationAnalysis>
    let station: StationID
    let inspectionID: UUID
    let onCorrect: ([String: String]) -> Void
    /// Schließen, ohne zur nächsten Station zu gehen.
    let onClose: () -> Void
    let onNext: () -> Void

    @State private var counted: Set<UUID> = []
    @State private var showCorrection = false
    /// Gewählter Fund; ohne Wahl gilt der erste.
    @State private var selectedID: UUID?
    @State private var page = 0

    private struct ApplyKey: Equatable {
        let capture: UUID
        let output: StationAnalysis
    }

    private var inspection: Inspection? { store.inspection(inspectionID) }
    /// Ohne eingerichtete Auswertung: Beispiel dieser Station statt einer echten Antwort.
    private var output: StationAnalysis {
        #if DEBUG
        // Nur für Bildschirmfotos (`-shotUnclear YES`): Das Foto reicht nicht.
        if scan.isDemo, UserDefaults.standard.bool(forKey: "shotUnclear") { return StationAnalysis(retakeTip: T("demo.unclear")) }
        #endif
        return scan.isDemo ? .sample(for: station) : scan.output
    }
    /// Funde dieser Aufnahme. Auf unklaren Fotos keine: Sie gehörten zum früheren Foto.
    private var list: [Finding] {
        output.isInconclusive ? [] : (inspection?.findings ?? []).filter { $0.station == station }
    }
    private var selected: Finding? { list.first { $0.id == selectedID } ?? list.first }
    private var stops: [DriveStop] { output.isInconclusive ? [] : inspection?.driveStops(at: station) ?? [] }
    /// Was hier nicht zu beurteilen war; dann gilt auch die Zusammenfassung der KI nicht als Entwarnung.
    private var gaps: [StationGap] { output.isInconclusive ? [] : inspection?.gaps(at: station) ?? [] }
    private var issues: [StationIssue] { inspection?.issues(at: station) ?? [] }
    /// Bei den Reifen ohne Millimeter: Aus einem Foto lässt sich nichts messen.
    private var summary: String {
        station == .tires ? TreadWording.withoutMillimetres(output.summary, fallback: "") : output.summary
    }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung, wenn das Foto nicht reicht: neben dem eigenen Foto steht, wie es aussehen soll.
    private var showsGuide: Bool { LookVariant.shown(lookRaw) == .bold && output.isInconclusive }
    /// So breit ist die Karte „So soll das Foto aussehen“, und so weit hängt sie unter das Foto.
    private var guideWidth: CGFloat { min(196, UIScreen.main.bounds.width * 0.46) }
    private static let hang: CGFloat = 44

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photos
                    .overlay(alignment: .bottomTrailing) { if showsGuide, !isLarge { guideCard } }
                    .overlay(alignment: .bottomLeading) { if showsGuide, !isLarge, scan.images.count > 1 { pageDots } }
                    // Die Karte liegt über dem Text darunter.
                    .zIndex(1)
                if !showsGuide { SaveNotice() }
                VStack(alignment: .leading, spacing: 0) {
                    if station == .interior, !output.isInconclusive { LampQuestions(inspectionID: inspectionID).padding(.bottom, 16) }
                    if !stops.isEmpty { StopNotice(stops: stops).padding(.bottom, 16) }
                    if let finding = selected {
                        detail(finding)
                    } else if showsGuide {
                        unclearWords
                    } else {
                        withoutFinding
                    }
                    measurements
                    Text(T(scan.isDemo ? "demo.note" : "report.basis")).lupe(.note).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                    if isLarge {
                        buttons.padding(.top, 20)
                        if showsGuide { largeGuide.padding(.top, 24) }
                    }
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        // Auf dem dunklen Foto wäre die schwarze Uhr nicht lesbar, wie an der Kamera entfällt sie.
        .statusBarHidden()
        .overlay(alignment: .topLeading) {
            PhotoCloseButton(action: onClose).padding(.leading, Lupe.margin).padding(.top, 4)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                buttons
                    .padding(.horizontal, Lupe.margin)
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                    .background(Lupe.bg)
            }
        }
        .lupeScreen()
        .task(id: ApplyKey(capture: scan.captureID, output: scan.output)) { apply() }
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(title: T("result.correct.title"), fields: [], allowsFreeText: true) { changes in
                onCorrect(changes)
            }
        }
    }

    /// Ergebnis übernehmen. Zählt je Aufnahme einmal (neu auswerten derselben Fotos zählt nicht).
    private func apply() {
        let isNew = !counted.contains(scan.captureID)
        counted.insert(scan.captureID)
        store.apply(output, station: station, images: isNew ? scan.images : [], to: inspectionID,
                    isDemo: scan.isDemo, countsAnalysis: isNew)
        selectedID = list.first?.id
        show(selected?.photoIndex)
    }

    /// Übernommene Funde gehören zu einem früheren Foto, das hier nicht liegt.
    private func show(_ index: Int?) { page = index.flatMap { scan.images.indices.contains($0) ? $0 : nil } ?? 0 }

    // MARK: Foto

    private var photos: some View {
        TabView(selection: $page) {
            ForEach(Array(scan.images.enumerated()), id: \.offset) { index, image in
                SpotPhoto(image: image, marks: marks(on: index), selected: selected?.id) { selectedID = $0 }
                    .overlay(alignment: .top) {
                        // Dunkler Verlauf, damit die Uhrzeit auf hellen Fotos lesbar bleibt.
                        LinearGradient(colors: [.black.opacity(0.5), .clear], startPoint: .top, endPoint: .bottom)
                            .frame(height: 110)
                            .allowsHitTesting(false)
                    }
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: scan.images.count > 1 && (isLarge || !showsGuide) ? .always : .never))
        .containerRelativeFrame(.vertical) { length, _ in min(420, length * (isLarge ? 0.4 : 0.5)) }
        // Oben rechts, gegenüber von „Schließen“: Unten läge die Marke bei großer Schrift auf dem Ring.
        .overlay(alignment: .topTrailing) {
            if scan.isDemo { SampleTag().padding(.trailing, Lupe.margin).padding(.top, 68) }
        }
    }

    private func marks(on index: Int) -> [SpotPhoto.Mark] {
        list.compactMap { finding in
            guard finding.photoIndex == index, let spot = finding.spot else { return nil }
            return SpotPhoto.Mark(id: finding.id, spot: spot, title: finding.title,
                                  price: finding.discountHigh > 0 && !finding.dismissed ? finding.amountText : nil)
        }
    }

    // MARK: Gewählter Fund

    @ViewBuilder
    private func detail(_ finding: Finding) -> some View {
        FindingWords(finding: finding)
        ForEach(issues.filter { !$0.isWarningLight }, id: \.self) { issue in
            IssueLine(text: issue.text).padding(.top, 12)
        }
        let others = list.filter { $0.id != finding.id }
        if !others.isEmpty {
            VStack(spacing: 0) {
                ForEach(others) { other in
                    LupeRule()
                    LinkRow(title: other.title, value: other.amountText) {
                        selectedID = other.id
                        if let index = other.photoIndex { show(index) }
                    }
                }
            }
            .padding(.top, 14)
        }
        SameDamageList(inspectionID: inspectionID, findings: Set(list.map(\.id))).padding(.top, 14)
    }

    /// Nichts gefunden oder Foto unklar.
    @ViewBuilder
    private var withoutFinding: some View {
        Text(T("report.station", station.number) + " · " + station.title).lupe(.body).foregroundStyle(Lupe.mute)
            .fixedSize(horizontal: false, vertical: true)
        TitleText(text: output.isInconclusive ? T("result.verdict.unclear") : inspection.map { StationText.verdict($0, station) } ?? "", size: 28)
            .padding(.top, 2)
        if output.isInconclusive {
            Text(output.retakeTip).font(.body).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            if inspection?.record(station).done == true {
                Text(T("result.kept")).lupe(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        } else {
            ForEach(issues.filter { !$0.isWarningLight }, id: \.self) { issue in
                IssueLine(text: issue.text).padding(.top, 8)
            }
            if issues.isEmpty, gaps.isEmpty, stops.isEmpty, !summary.isEmpty {
                Text(summary).font(.body).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
    }

    // MARK: Foto reicht nicht (neue Gestaltung)

    /// Die Zeichnung der Station in der Lackfarbe des Autos, wie vor dem Fotografieren.
    private var guideSketch: some View {
        let car: Car? = inspection.flatMap { store.car($0.carID) }
        return StationSketch(station: station, paint: car?.paint, form: car?.form ?? .compact)
            .background(Lupe.soft)
            .clipped()
    }

    private var guideCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            guideSketch.frame(height: guideWidth * 0.66)
            Text(T("walk.guide")).lupe(.noteStrong).foregroundStyle(Lupe.fg)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .frame(width: guideWidth, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .background(Lupe.bg)
        .clipShape(RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous).strokeBorder(Lupe.btn, lineWidth: 3) }
        .shadow(color: .black.opacity(0.18), radius: 9, y: 5)
        .accessibilityElement(children: .combine)
        // Der untere Rand der Karte liegt tiefer als der des Fotos.
        .alignmentGuide(.bottom) { $0[.bottom] - Self.hang }
        .padding(.trailing, Lupe.margin)
        // Zum Blättern wischt man auch über die Karte.
        .allowsHitTesting(false)
    }

    /// Mehrere Fotos: Die Punkte stehen links, in der Mitte läge die Karte darauf.
    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(scan.images.indices, id: \.self) { index in
                Circle().fill(Color.white.opacity(index == page ? 1 : 0.45)).frame(width: 7, height: 7)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.62), in: Capsule())
        .padding(.leading, Lupe.margin)
        .padding(.bottom, 12)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var largeGuide: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("walk.guide")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            guideSketch.frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        }
        .accessibilityElement(children: .combine)
    }

    /// Was fehlt und was zu tun ist; danach, wie die Station bis dahin gilt.
    private var unclearWords: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("report.station", station.number) + " · " + station.title).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                // Rechts daneben hängt die Karte; die Überschrift beginnt erst darunter.
                .frame(maxWidth: .infinity, minHeight: isLarge ? nil : Self.hang - 8, alignment: .topLeading)
                .padding(.trailing, isLarge ? 0 : guideWidth + 12)
            TitleText(text: T("result.verdict.unclear"), size: 28).padding(.top, isLarge ? 2 : 6)
            Text(output.retakeTip).font(.body.weight(.semibold)).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Text(T(inspection?.record(station).done == true ? "result.kept" : "result.notChecked")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            SaveNotice().padding(.horizontal, -Lupe.margin)
        }
    }

    // MARK: Reifen, Kilometer, Warnleuchten

    @ViewBuilder
    private var measurements: some View {
        if !output.isInconclusive {
            ForEach(gaps, id: \.self) { gap in
                Text(gap.text).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            if let tip = inspection?.openTip(at: station) {
                Text(tip).font(.body).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            if let tread = inspection?.tread, station == .tires {
                TreadNote(tread: tread).padding(.top, 20)
            }
            if station == .tires { TreadChecks(inspectionID: inspectionID).padding(.top, 12) }
            if let km = output.odometer {
                LupeStack(spacing: 4) {
                    Text(T("result.odometer")).font(.body).foregroundStyle(Lupe.fg)
                    LupeSpacer()
                    Text(Fmt.distance(km: km)).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
                }
                .frame(minHeight: 52)
            }
            if station == .interior, inspection?.record(.interior).warningLights.isEmpty == false {
                WarningLights(inspectionID: inspectionID)
                    .padding(.top, 16)
            }
        }
    }

    // MARK: Knöpfe

    private var nextTitle: String {
        if let next = inspection?.nextOpen(after: station), next != station { return T("result.next", next.title) }
        return T("result.toWalk")
    }

    private var buttons: some View {
        VStack(spacing: 4) {
            if output.isInconclusive {
                Button { scan.retake() } label: { Text(T("result.retake")) }.buttonStyle(LupeButtonStyle())
                Button { onNext() } label: { Text(T("result.later")) }.buttonStyle(QuietButtonStyle())
            } else {
                Button {
                    Haptics.success()
                    onNext()
                } label: { Text(nextTitle) }
                    .buttonStyle(LupeButtonStyle())
                if isLarge {
                    VStack(spacing: 4) { smallButtons }
                } else {
                    HStack(spacing: 8) { smallButtons }
                }
            }
        }
    }

    @ViewBuilder
    private var smallButtons: some View {
        if let finding = selected {
            small(T(finding.dismissed ? "result.undismiss" : "result.dismiss")) {
                store.setDismissed(finding.id, in: inspectionID, !finding.dismissed)
                Haptics.tick()
            }
            if !isLarge { Spacer(minLength: 0) }
        }
        small(T("result.retake")) { scan.retake() }
        if scan.canReanalyze, !scan.isDemo {
            if !isLarge { Spacer(minLength: 0) }
            small(T("result.correct")) { showCorrection = true }
        }
    }

    private func small(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                .lineLimit(isLarge ? nil : 1)
                .minimumScaleFactor(0.75)
                .multilineTextAlignment(.center)
                .frame(minWidth: 44, maxWidth: isLarge ? .infinity : nil, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Ein Fund in Worten: Station und Sicherheit, Name, Betrag, Begründung, was der Betrag bezahlt, Frage an den Verkäufer.
/// Ergebnis der Station und Bericht zeigen genau dasselbe.
struct FindingWords: View {
    let finding: Finding

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(finding.placeText).lupe(.body).foregroundStyle(Lupe.mute)
            TitleText(text: finding.title, size: 28).padding(.top, 2)
            LupeStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(finding.amountText).font(.title2.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
                if finding.discountHigh > 0, !finding.dismissed {
                    Text(T("amount.estimated") + " · " + T(finding.severity.titleKey)).lupe(.body).foregroundStyle(Lupe.mute)
                }
            }
            .padding(.top, 2)
            VStack(alignment: .leading, spacing: 4) {
                if !finding.reason.isEmpty { WholeWordText(text: finding.reason, margin: Lupe.margin) }
                if let work = finding.work, finding.discountHigh > 0 { Text(T("amount.covers", work)) }
                if finding.kind == "tire" { Text(T("tread.how")) }
            }
            .font(.body)
            .foregroundStyle(Lupe.fg)
            .padding(.top, 6)
            if !finding.question.isEmpty {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("result.ask")).lupe(.note).foregroundStyle(Lupe.mute)
                    Text(finding.question).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Lupe.soft, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
                .padding(.top, 14)
                .accessibilityElement(children: .combine)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .opacity(finding.dismissed ? 0.55 : 1)
    }
}

/// Warnleuchten, die auf dem Foto leuchten, jede für sich. Mit nur eingeschalteter Zündung leuchten sie bei jedem Auto; darum lässt
/// sich je Leuchte sagen, dass sie bei laufendem Motor ausging. Was bei Rot zu tun ist, steht darüber in `StopNotice`.
struct WarningLights: View {
    @Environment(GarageStore.self) private var store
    let inspectionID: UUID

    var body: some View {
        let inspection = store.inspection(inspectionID)
        let active = inspection?.warningLights ?? []
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(Set(inspection?.record(.interior).warningLights ?? [])).sorted(), id: \.self) { name in
                // Wozu die App fragt, das steht oben mit eigenen Antworten.
                if let inspection, !inspection.handbrakeQuestions.contains(name), !inspection.manualQuestions.contains(name) {
                    row(name, isOn: active.contains(name), inspection)
                }
            }
        }
    }

    private func row(_ name: String, isOn: Bool, _ inspection: Inspection) -> some View {
        let title: String = inspection.lampTitle(name)
        return VStack(alignment: .leading, spacing: 4) {
            if isOn {
                if inspection.isStopLight(name) {
                    Label(T("issue.lights", title), systemImage: "exclamationmark.octagon.fill").lupe(.rowTitle).foregroundStyle(Lupe.warn)
                } else if let note = inspection.note(name) {
                    Text(T(note.titleKey, title)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    Text(T(inspection.lampHint(name))).lupe(.body).foregroundStyle(Lupe.mute)
                } else {
                    IssueLine(text: T("issue.lights", title))
                    Text(T(inspection.lampHint(name))).lupe(.body).foregroundStyle(Lupe.mute)
                }
            } else {
                Text(T(inspection.lampDone(name), title)).lupe(.rowTitle).foregroundStyle(Lupe.mute)
            }
            if isOn, inspection.asksBlinking(name) {
                Text(T("lamp.blink.ask")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                LampAnswer(title: T("lamp.blink.yes")) { store.setBlinking(name, true, in: inspectionID) }
                LampAnswer(title: T("lamp.blink.no")) { store.setBlinking(name, false, in: inspectionID) }
            }
            Button {
                if isOn, inspection.isBlinkAnswer(name) {
                    store.setBlinking(name, false, in: inspectionID)
                } else {
                    store.setWarningLight(name, cleared: isOn, in: inspectionID)
                }
                Haptics.tick()
            } label: {
                Text(T(inspection.lampAction(name, isOn: isOn)))
                    .lupe(.bodyStrong).foregroundStyle(Lupe.ac)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title + ": " + T(inspection.lampAction(name, isOn: isOn)))
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
