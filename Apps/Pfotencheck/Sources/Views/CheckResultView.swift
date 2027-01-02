import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis eines Checks: das Foto, dann groß, wie dringend es ist, dann was zu sehen ist und was jetzt zu tun ist.
struct CheckResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let analysis: PetCheckAnalysis
    let session: CheckSession
    let pet: Pet?
    let previous: HealthCheck?
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true` = danach die Akte zeigen.
    let onDone: (Bool) -> Void

    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var saved: HealthCheck?
    /// Das Sichern hat nicht geklappt: Es steht im Ergebnis, nichts springt vor den Rat.
    @State private var isUnsaved = false
    @State private var notSaved = false
    @State private var isGrown = false
    @State private var showPhoto = false
    /// Neue Gestaltung: Was liegt noch auf dem Foto?
    @State private var reach = ResultSheet.Reach()
    /// Neue Gestaltung: Marke, zu der gerollt werden soll.
    @State private var jump: String?
    /// Überschrift der neuen Gestaltung, damit „In den nächsten Tagen“ auch auf 375 Punkt in eine Zeile passt.
    @ScaledMetric(relativeTo: .largeTitle) private var boldTitleSize: CGFloat = 31

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var species: Species { pet?.species ?? Species(raw: analysis.speciesSeen) }
    private var floor: Urgency {
        Triage.floor(session: session, species: species, ageGroup: pet?.ageGroup ?? .adult)
    }
    private var level: Urgency { Triage.finalUrgency(analysis: analysis, floor: floor, note: noteState) }
    private var noteState: Triage.NoteState { Triage.noteState(session, species: species) }
    private var area: BodyArea { session.area == .other ? BodyArea(raw: analysis.areaSeen) : session.area }
    private var isPoor: Bool { analysis.photoQuality == "poor" }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        Group {
            if analysis.isUsable, isBold {
                boldContent
            } else {
                plainPage
            }
        }
        .fullScreenCover(isPresented: $showPhoto) { WholePhoto(image: images[0]) { showPhoto = false } }
        .saveAlert($notSaved)
        // Ein unklares Foto landet nur auf Wunsch in der Akte, sonst sofort, damit nichts verloren geht.
        .onAppear { if !isPoor { save() } }
    }

    /// Seiten mit gewöhnlicher Uhr.
    private var plainPage: some View {
        Group {
            if analysis.isUsable {
                content
            } else if isBold {
                noAnimal
            } else {
                notRecognized
            }
        }
        .paper()
        .overlay(alignment: .topLeading) {
            CloseButton { onDone(false) }.padding(.leading, 24).padding(.top, 8)
        }
    }

    /// Neue Gestaltung von „Kein Tier erkannt“.
    private var noAnimal: some View {
        NoAnimalPage(image: images[0], told: told, hint: analysis.note, noteLine: noteLine, hasPoison: session.flags.contains("poison"),
                     tips: AppRecipe.photoTips(area: session.area, species: pet?.species ?? .other), onRetake: onRetake)
    }

    /// Dringlichkeit ohne brauchbares Foto: nur, was die eigenen Angaben ergeben.
    private var told: Urgency { max(floor, level == .emergency ? .emergency : .watch) }

    private var notRecognized: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("result.none.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note).font(AppFont.body).foregroundStyle(Palette.ink)
                // Die eigenen Angaben gelten auch ohne brauchbares Foto, und der Weg zum Notfall steht immer da.
                if told >= .today {
                    DotLine(level: told, text: told.title)
                } else {
                    Text(T("result.none.emergency")).font(AppFont.strong).foregroundStyle(Palette.ink)
                }
                if let noteLine { Text(noteLine).font(AppFont.body).foregroundStyle(Palette.ink) }
                EmergencyActions()
                if session.flags.contains("poison") { PoisonHelpRow() }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .padding(.top, 48)
        }
        .bottomAction { Button(T("result.retake"), action: onRetake).buttonStyle(.primary) }
    }

    private var content: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        firstPage(size: geo.size)
                        VStack(alignment: .leading, spacing: 16) {
                            steps
                            // Das Kontrollfoto direkt unter dem, was jetzt zu tun ist.
                            if let saved { FollowUpLine(check: saved) } else if isUnsaved { unsavedNote }
                            VStack(spacing: 0) {
                                why
                                if !analysis.possibleCauses.isEmpty || !analysis.vetQuestions.isEmpty {
                                    Button {
                                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { proxy.scrollTo("more", anchor: .top) }
                                    } label: { LinkRow(title: T("result.more")) }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        details
                            .padding(.horizontal, 24)
                            .padding(.top, 26)
                    }
                    .padding(.bottom, 24)
                }
            }
        }
        .bottomAction { actions }
    }

    /// Bis zum Rat füllt der Inhalt genau den Platz über den Knöpfen: Das Bild gibt nach, damit keine Zeile im weichen Rand verblasst.
    private func firstPage(size: CGSize) -> some View {
        let fills = isWide(size.width)
        return VStack(alignment: .leading, spacing: 0) {
            picture(width: size.width, height: size.height)
            VStack(alignment: .leading, spacing: 16) {
                verdict
                if level == .emergency { EmergencyActions() }
                if isPoor { poorPhoto }
                if !analysis.warningSigns.isEmpty { warnings }
                // Ohne Befund stehen die Zeichen zum Anrufen immer da, auch wenn die KI keine nennt.
                if level <= .noted { Text(T("result.callIf")).font(AppFont.body).foregroundStyle(Palette.ink) }
                TextSection(title: T(level == .watch ? "result.care" : "result.now")) { Sentences(items: [Triage.advice(level, analysis: analysis)]) }
                    .padding(.top, 6)
                if isLarge, level == .noted { callButton.buttonStyle(.secondary) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, fills ? 20 : 10)
        }
        .frame(minHeight: fills ? size.height : nil, alignment: .top)
    }

    // MARK: Neue Gestaltung

    /// Foto bis unter die Uhr, darüber das Blatt: Stufe, Aussage, Befund und die Zeichen für den Notfall, der Rest eine Bewegung tiefer.
    private var boldContent: some View {
        GeometryReader { geo in
            boldScroll(size: geo.size, clock: geo.safeAreaInsets.top)
        }
        .resultBar { boldActions }
        .background(Palette.page.ignoresSafeArea())
        // Ist das Foto weggerollt, liegt unter der Uhr wieder eine feste Fläche.
        .overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Palette.page, ignoresSafeAreaEdges: .top)
                .opacity(reach.clock ? 0 : 1)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .overlay(alignment: .topLeading) { boldClose.padding(.leading, 16).padding(.top, 8) }
        .clockTone(reach.clock && !showPhoto ? .light : .system)
    }

    @ViewBuilder
    private var boldClose: some View {
        if reach.close { PhotoCloseButton { onDone(false) } } else { CloseButton { onDone(false) } }
    }

    private func boldScroll(size: CGSize, clock: CGFloat) -> some View {
        let page = CGSize(width: size.width, height: size.height + clock)
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    boldFirstPage(page: page, clock: clock)
                    boldRest.padding(.horizontal, ResultSheet.side)
                }
                .padding(.bottom, 24)
            }
            .coordinateSpace(.named(ResultSheet.space))
            .ignoresSafeArea(.container, edges: .top)
            .onChange(of: jump) { _, target in
                guard let target else { return }
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) {
                    proxy.scrollTo(target, anchor: ResultSheet.anchor(clock: clock, height: page.height))
                }
                jump = nil
            }
        }
    }

    /// Unsichtbare Marke am Anfang eines Abschnitts.
    private func mark(_ name: String) -> some View {
        Color.clear.frame(height: 1).accessibilityHidden(true).id(name)
    }

    /// „Bis zum Termin“ gibt es nur, wenn ein Termin geraten ist. Der Rat steht dann dort zuerst; sonst steht er schon auf der ersten Seite.
    static func hasUntilRow(_ level: Urgency, warnings: Int) -> Bool { (level == .soon || level == .today) && warnings > 0 }
    private var hasUntilRow: Bool { Self.hasUntilRow(level, warnings: analysis.warningSigns.count) }

    /// Der hellrote Kasten: die Zeichen der Auswertung, ohne Befund dazu immer die festen Zeichen zum Anrufen. Bei „Sofort“ sagt er nichts
    /// Neues, dort steht an seiner Stelle der Anruf.
    private var alarms: [String] {
        guard level != .emergency else { return [] }
        let signs: [String] = analysis.warningSigns.map(\.sentence)
        return level <= .noted ? signs + Self.callSigns : signs
    }

    /// Dieselben Zeichen wie in „result.callIf“, eines je Zeile statt in einem langen Satz.
    static var callSigns: [String] { T("result.call.signs").components(separatedBy: "|") }

    /// `page`: sichtbare Fläche vom oberen Bildschirmrand bis zum Fuß.
    private func boldFirstPage(page: CGSize, clock: CGFloat) -> some View {
        let isShort: Bool = page.height - clock < 560
        let gap: CGFloat = isShort ? 10 : 16
        let rows: [String] = alarms
        return PictureFirst(viewport: page.height, least: ResultSheet.least(clock: clock), most: page.width * 1.05, fills: !isLarge) {
            ResultPhoto(image: images[0], clock: clock) { showPhoto = true }
                .onGeometryChange(for: ResultSheet.Reach.self) { geo in
                    let bottom: CGFloat = geo.frame(in: .named(ResultSheet.space)).maxY
                    return ResultSheet.reach(top: bottom - ResultSheet.corner, clock: clock)
                } action: { reach = $0 }
            UnevenRoundedRectangle(topLeadingRadius: ResultSheet.corner, topTrailingRadius: ResultSheet.corner, style: .continuous)
                .fill(Palette.page)
                .accessibilityHidden(true)
            Group {
                ScaleBar(level: level, width: page.width - ResultSheet.side * 2).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .resultBlock(top: isShort ? 18 : 22)
                boldTitle(isShort: isShort).resultBlock(top: isShort ? 8 : 12)
                boldFinding.resultBlock(top: isShort ? 5 : 8)
                if level == .emergency { EmergencyActions().resultBlock(top: gap) }
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                boldAlarm(row, index: index, count: rows.count).resultBlock(top: index == 0 ? gap : 0)
            }
            // Gleich über „Neues Foto machen“; die Zeichen für den Notfall gehen vor.
            if isPoor { poorPhoto.resultBlock(top: gap) }
            if !hasUntilRow {
                TextSection(title: T(level == .watch ? "result.care" : "result.now")) { boldText(Triage.advice(level, analysis: analysis)) }
                    .resultBlock(top: gap)
            }
            if isLarge, level == .noted { callButton.buttonStyle(.secondary).resultBlock(top: gap) }
            // Bei sehr großer Schrift hätte der Fuß dafür keinen Platz.
            if isLarge, hasUntilRow { untilRow.resultBlock(top: gap) }
        }
    }

    private var isRaised: Bool { Triage.raisedByAnswers(analysis: analysis, floor: floor, note: noteState) }

    private func boldText(_ text: String) -> some View {
        Text(text).font(AppFont.body).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .wholeWords(text)
    }

    /// Tier, Alter und Stelle stehen weiter unten bei „Das ist zu sehen“.
    private func boldTitle(isShort: Bool) -> some View {
        let font: Font = isShort || isLarge ? AppFont.title : .system(size: boldTitleSize, weight: .semibold)
        return Text(level.title).font(font).foregroundStyle(Palette.ink)
            .wholeWords(level.title, isTitle: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var boldFinding: some View {
        VStack(alignment: .leading, spacing: 8) {
            boldText(finding)
            if raisedBesidesNote {
                boldText(T("result.raised"))
            } else if Triage.raisedByDoubt(analysis: analysis, floor: floor) {
                boldText(T("result.unsure"))
            }
            if let noteLine, level >= .soon {
                boldText(noteLine)
                // Beim schlechten Foto gehört die Leiste unten dem neuen Foto.
                if isPoor { callButton.buttonStyle(SoftButtonStyle()) }
            }
        }
    }

    /// Ein Satz im hellroten Kasten, jeder in eigener Zeile; die Überschrift steht nie ohne den ersten.
    private func boldAlarm(_ text: String, index: Int, count: Int) -> some View {
        // Bei „Weiter beobachten“ ohne jedes Zeichen sähe Hellrot aus, als wäre doch etwas gefunden.
        AlarmPiece(isFirst: index == 0, isLast: index == count - 1, isCalm: level <= .noted && analysis.warningSigns.isEmpty) {
            VStack(alignment: .leading, spacing: 3) {
                if index == 0, let title = alarmTitle {
                    Text(title).font(AppFont.strong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .wholeWords(title)
                        .accessibilityAddTraits(.isHeader)
                }
                boldText(text)
            }
        }
    }

    /// „Sofort hin“ nur, wenn der Tierarzt schon in der großen Aussage steht.
    private var alarmTitle: String? {
        let count: Int = analysis.warningSigns.count
        if count == 0 { return level <= .noted ? T("result.call.title") : nil }
        if count == 1 { return T("result.warning") }
        return T(level >= .soon ? "result.warning.go" : "result.warning.any")
    }

    private var untilRow: some View {
        Button { jump = "until" } label: {
            HStack(spacing: 10) {
                Text(T("result.until")).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.ink)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Hauptknopf, Zweitaktionen und „keine Diagnose“: immer zu sehen.
    @ViewBuilder
    private var boldActions: some View {
        if isPoor {
            Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            links(T("result.poor.keep"))
        } else if level == .noted {
            Button(T("result.finish")) { onDone(false) }.buttonStyle(.primary)
            // Bei sehr großer Schrift steht der Anruf gleich unter dem Satz.
            if !isLarge { callButton.buttonStyle(.secondary).padding(.top, 4) }
        } else if Triage.callsFirst(level) {
            callButton.buttonStyle(.primary)
            if !isLarge { links(T("result.done")) }
        } else if level == .emergency {
            // Der Anruf steht rot unter dem Urteil und bleibt der einzige Hauptknopf.
            links(T("result.done"))
        } else {
            recordButton.buttonStyle(.primary)
        }
        Text(T(isRaised ? "result.photoOnly.told" : "result.photoOnly")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 2)
    }

    private func links(_ record: String) -> some View {
        let until: ResultLinks.Item? = hasUntilRow && !isLarge ? ResultLinks.Item(title: T("result.until.link")) { jump = "until" } : nil
        return ResultLinks(first: ResultLinks.Item(title: record) { keepAndLeave() }, second: until)
    }

    private var boldRest: some View {
        VStack(alignment: .leading, spacing: 16) {
            if hasUntilRow {
                VStack(alignment: .leading, spacing: 0) {
                    mark("until")
                    VStack(alignment: .leading, spacing: 8) {
                        TextSection(title: T("result.until")) { boldText(Triage.advice(level, analysis: analysis)) }
                        steps
                    }
                    // Platz für den Schließen-Knopf, der oben stehen bleibt.
                    .padding(.top, 58)
                }
            } else {
                VStack(alignment: .leading, spacing: 16) { steps }.padding(.top, 10)
            }
            // Oben steht bei „Sofort“ der Anruf statt des Kastens; die Zeichen gehen trotzdem nicht verloren.
            if level == .emergency, !analysis.warningSigns.isEmpty { warnings }
            if let saved { FollowUpLine(check: saved) } else if isUnsaved { unsavedNote }
            VStack(spacing: 0) {
                why
                if !analysis.possibleCauses.isEmpty || !analysis.vetQuestions.isEmpty {
                    Button { jump = "more" } label: { LinkRow(title: T("result.more")) }.buttonStyle(.plain)
                }
            }
            VStack(alignment: .leading, spacing: 12) {
                Text(caption).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                details
            }
            .padding(.top, 10)
        }
    }

    // MARK: Bisherige Gestaltung

    /// „Sofort zum Tierarzt, wenn“: immer offen.
    private var warnings: some View {
        TextSection(title: T("result.warning"), tint: Palette.alarm) {
            Text(analysis.warningSigns.map(\.sentence).joined(separator: " ")).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Alles Weitere: was zu sehen war, Vergleich, Ursachen, Fragen.
    private var details: some View {
        VStack(alignment: .leading, spacing: 26) {
            if !analysis.observations.isEmpty {
                TextSection(title: T("result.seen")) { Sentences(items: analysis.observations) }
            }
            if let previous { CompareView(previous: previous, image: images[0], level: level) }
            BodyScale(score: analysis.bodyCondition.valid(for: species), summary: analysis.bodyCondition.summary)
            VStack(alignment: .leading, spacing: 0) {
                if isBold { mark("more") }
                VStack(alignment: .leading, spacing: 26) {
                    if !analysis.possibleCauses.isEmpty { CausesView(causes: analysis.possibleCauses) }
                    if !analysis.vetQuestions.isEmpty { forTheVet }
                }
                // Platz für den Schließen-Knopf, der oben stehen bleibt.
                .padding(.top, isBold ? 58 : 34)
                .id(isBold ? "more.text" : "more")
            }
            small
            if isLarge, !isPoor, Triage.callsFirst(level) { recordButton.buttonStyle(QuietButtonStyle()) }
        }
    }

    @ViewBuilder
    private var actions: some View {
        if isPoor {
            Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            Button(T("result.poor.keep")) {
                keepAndLeave()
            }
            .buttonStyle(QuietButtonStyle())
        } else if level == .noted {
            Button(T("result.finish")) { onDone(false) }.buttonStyle(.primary)
            // Bei sehr großer Schrift steht der Anruf gleich unter dem Satz.
            if !isLarge { callButton.buttonStyle(.secondary) }
        } else if Triage.callsFirst(level) {
            callButton.buttonStyle(.primary)
            if !isLarge { recordButton.buttonStyle(QuietButtonStyle()) }
        } else {
            recordButton.buttonStyle(.primary)
        }
    }

    @ViewBuilder
    private var callButton: some View {
        if let url = Contact.phoneURL(vetPhone) {
            Button { openURL(url) } label: { callLabel }
        } else {
            Button(T("vet.find")) { openURL(Contact.practiceMapURL) }
        }
    }

    /// Bei sehr großer Schrift bricht der Text um, dann steht kein Hörer neben nur einer der Zeilen; die neue Gestaltung kommt ohne ihn aus.
    @ViewBuilder
    private var callLabel: some View {
        if isLarge || isBold { Text(T("result.call")) } else { Label(T("result.call"), systemImage: "phone") }
    }

    private var recordButton: some View { Button(T("result.done"), action: keepAndLeave) }

    /// In die Akte geht es erst, wenn der Check wirklich darin steht. Das Kreuz schließt immer.
    private func keepAndLeave() {
        if save() { onDone(true) } else { notSaved = true }
    }

    private var unsavedNote: some View {
        TextSection(title: T("save.failed.title"), tint: Palette.alarm) {
            Text(T("save.failed.text")).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            Button(CoreText.current("common.retry")) {
                if !save() { notSaved = true }
            }
            .buttonStyle(QuietButtonStyle())
        }
    }

    // MARK: Teile

    /// Die Nahaufnahme über die volle Breite, außer sie ist zu klein dafür, die Schrift sehr groß oder die Notfallknöpfe brauchen den Platz.
    private func isWide(_ width: CGFloat) -> Bool {
        let pixels: CGFloat = images[0].size.width * images[0].scale
        return !isLarge && level != .emergency && pixels >= width * displayScale * 0.8
    }

    @ViewBuilder
    private func picture(width: CGFloat, height: CGFloat) -> some View {
        if isWide(width) {
            wide(width: width, least: min(width * 0.55, height * 0.36))
        } else {
            photo(diameter: SpotPhoto.sharp(isLarge || level == .emergency ? 200 : min(324, height * 0.52, width * 0.83),
                                            image: images[0], scale: displayScale))
        }
    }

    /// Der Ring so groß, dass nur sein unterer Bogen auf der Seite liegt: Die Stelle füllt die Breite. Antippen zeigt das ganze Foto.
    private func wide(width: CGFloat, least: CGFloat) -> some View {
        Button { showPhoto = true } label: {
            Color.clear
                .frame(width: width)
                .frame(minHeight: least, maxHeight: width * 0.9)
                .overlay { Image(uiImage: images[0]).resizable().scaledToFill() }
                .clipShape(LensArc())
                .overlay { LensArc().stroke(Palette.rim, lineWidth: 12) }
                .overlay { LensArc().stroke(level.color, lineWidth: 7) }
                .contentShape(LensArc())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("result.photo"))
        .opacity(isGrown ? 1 : 0)
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.45)) { isGrown = true } }
        .clipped()
        .padding(.bottom, 4)
    }

    /// Das Foto im Ring der Dringlichkeit; groß läuft es etwas über den rechten Rand. Antippen zeigt es ganz.
    private func photo(diameter: CGFloat) -> some View {
        Button { showPhoto = true } label: {
            SpotPhoto(image: images[0], color: level.color, diameter: diameter, width: 7)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("result.photo"))
        .scaleEffect(isGrown || reduceMotion ? 1 : 0.35)
        .opacity(isGrown ? 1 : 0)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .offset(x: isLarge || diameter < 260 ? -24 : 23)
        .padding(.top, 4)
        .onAppear { withAnimation(.easeOut(duration: 0.45)) { isGrown = true } }
    }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(caption).font(AppFont.small).foregroundStyle(Palette.muted)
                Text(level.title).font(AppFont.text(.largeTitle, .semibold)).foregroundStyle(Palette.ink)
                    .minimumScaleFactor(0.8)
                    .accessibilityAddTraits(.isHeader)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            }
            Text(finding).font(AppFont.body).foregroundStyle(Palette.ink)
            if raisedBesidesNote {
                Text(T("result.raised")).font(AppFont.body).foregroundStyle(Palette.ink)
            } else if Triage.raisedByDoubt(analysis: analysis, floor: floor) {
                Text(T("result.unsure")).font(AppFont.body).foregroundStyle(Palette.ink)
            }
            if let noteLine, level >= .soon {
                Text(noteLine).font(AppFont.body).foregroundStyle(Palette.ink)
                // Beim schlechten Foto gehört die Leiste unten dem neuen Foto.
                if isPoor { callButton.buttonStyle(SoftButtonStyle()) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Was mit der Notiz ist. Bei `noted` und `unsure` ist derselbe Satz schon der Rat unter der Stufe.
    private var noteLine: String? { Triage.noteAdvice(level, note: noteState) }

    /// Hebt schon das Angekreuzte die Stufe an? Hebt nur die Notiz an, steht ihr eigener Satz da, sonst widersprächen sich beide.
    private var raisedBesidesNote: Bool {
        guard Triage.raisedByAnswers(analysis: analysis, floor: floor, note: noteState) else { return false }
        var other = session
        other.note = ""
        let age: AgeGroup = pet?.ageGroup ?? .adult
        return noteLine == nil || Triage.floor(session: other, species: species, ageGroup: age) == floor
    }

    /// Befund und wie sicher er ist: „Gerötete Haut zwischen den Ballen. Schmerz zeigt ein Foto nicht.“
    private var finding: String {
        let reason = analysis.confidenceReason ?? ""
        return analysis.headline.sentence + " " + (reason.isEmpty ? certainty : reason.sentence)
    }

    private var caption: String {
        return Self.caption(name: pet?.displayName, age: pet?.ageGroup, place: place)
    }

    /// „Bello (Älter), Pfote links“: Das angegebene Alter steht im Ergebnis, weil es die Dringlichkeit mitbestimmt.
    static func caption(name: String?, age: AgeGroup?, place: String) -> String {
        guard let name, let age else { return place }
        let ageWord = T("age.\(age.rawValue)")
        return "\(name) (\(ageWord)), \(place)"
    }

    private var place: String { Spots.name(area: area, side: session.side, point: session.spot, photo: session.photoSpot, species: species) }

    /// Wie sicher die Einschätzung ist, als Satz.
    private var certainty: String {
        let key: String
        switch analysis.confidenceLevel {
        case .high: key = "sure.high"
        case .medium: key = "sure.medium"
        default: key = "sure.low"
        }
        return T(key)
    }

    private var poorPhoto: some View {
        TextSection(title: T("result.poor.title")) {
            Text(analysis.note.isEmpty ? T("result.poor.body") : analysis.note).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("result.poor.free")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Der Grund klappt nur auf, wenn der Rat zum Tierarzt schon offen dasteht.
    private var foldsReason: Bool { level > .noted && !reason.isEmpty }

    /// Die Handgriffe unter dem Rat; ohne Aufklappzeile stehen Grund und Sicherheit gleich dabei.
    @ViewBuilder
    private var steps: some View {
        let open: [String] = foldsReason || reason.isEmpty ? [] : [reason]
        let items: [String] = open + analysis.untilVet
        if !items.isEmpty { Sentences(items: items) }
        if !foldsReason { certaintyLine }
    }

    /// „Warum zum Tierarzt“: zum Aufklappen, die Empfehlung selbst steht immer offen darüber.
    @ViewBuilder
    private var why: some View {
        if foldsReason {
            FoldRow(title: T("result.why")) {
                Sentences(items: [reason])
                certaintyLine
            }
        }
    }

    private var certaintyLine: some View {
        Text(certainty).font(AppFont.small).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Warum es so dringend ist; haben die eigenen Angaben die Stufe erhöht, passt die Begründung zum Foto nicht mehr.
    private var reason: String { Triage.photoReason(level, analysis: analysis, floor: floor, note: noteState) }

    private var forTheVet: some View {
        TextSection(title: T("result.vet")) {
            Sentences(items: analysis.vetQuestions)
            ShareLink(item: shareText) { Text(T("result.share")) }
                .buttonStyle(QuietButtonStyle())
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 10) {
            Hairline().padding(.bottom, 6)
            if !isPoor, !analysis.note.isEmpty || analysis.photoQuality != "good" {
                Text(analysis.note.isEmpty ? T("result.photoLimited") : analysis.note)
                    .font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VetDisclaimer()
            // Auch bei „beobachten“: Der Notdienst ist nie mehr als einen Tipp entfernt.
            if level < .emergency {
                Button(T("emergency.find")) { openURL(Contact.emergencyMapURL) }.buttonStyle(QuietButtonStyle())
            }
            if isDemo {
                Text(T("result.demo")).font(AppFont.text(.footnote, .semibold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            SourceLink(title: T("result.reportError"), url: AppRecipe.supportURL)
        }
    }

    private var shareText: String {
        var lines = [T("share.title", pet?.displayName ?? T("pet.yours"),
                       place, Dates.medium(.now))]
        lines.append(level.title)
        lines.append(analysis.headline)
        lines += analysis.observations.map { "– " + $0 }
        let answers = Triage.answersText(since: session.since, general: session.general, flags: session.flags.sorted().joined(separator: ","), species: species)
        if !answers.isEmpty { lines.append(answers) }
        if !session.note.isEmpty { lines.append(T("report.ownNote", session.note)) }
        lines.append("")
        lines.append(T("result.vet") + ":")
        lines += analysis.vetQuestions.map { "– " + $0 }
        lines.append("")
        lines.append(T("report.footer"))
        return lines.joined(separator: "\n")
    }

    // MARK: Speichern

    /// `false`: nicht gesichert.
    @discardableResult
    private func save() -> Bool {
        guard saved == nil else { return true }
        guard analysis.isUsable else { return false }
        let check = HealthCheck(pet: pet, area: area, urgency: level, analysis: analysis, photo: ImagePrep.thumbnailJPEG(images[0]))
        check.place(session)
        check.sinceRaw = session.since
        check.generalRaw = session.general
        check.ownNote = NoteCheck.limited(session.note.trimmingCharacters(in: .whitespacesAndNewlines))
        check.flagsRaw = session.flags.sorted().joined(separator: ",")
        context.insert(check)
        var looksBetter = false
        if let original = session.followUpOf {
            let query = FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.id == original })
            if let earlier = (try? context.fetch(query))?.first {
                earlier.followUpDone = true
                if Triage.supersedes(earlier: earlier.urgency, vetVisited: earlier.vetVisited) { earlier.superseded = true }
                looksBetter = level < .today
            }
        }
        guard context.keep(tells: false) else {
            isUnsaved = true
            return false
        }
        isUnsaved = false
        saved = check
        if looksBetter { core.notePositiveMoment() }
        if !ScreenshotSupport.isRunning { CareReminders.refresh(context) }
        Achievements.evaluate(context: context, badges: badges)
        return true
    }
}

extension String {
    /// Überschrift als Satz: endet mit einem Punkt.
    var sentence: String {
        let text = trimmingCharacters(in: .whitespacesAndNewlines)
        guard let last = text.last, !".!?…".contains(last) else { return text }
        return text + "."
    }
}

/// Unterer Teil eines Kreises, der breiter ist als die Seite. Oben und an den Seiten läuft er aus dem Bild.
struct LensArc: Shape {
    /// Etwas Luft unten, damit der Ring nicht abgeschnitten wird.
    static let inset: CGFloat = 7
    static func radius(width: CGFloat) -> CGFloat { width * 0.66 }

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = max(Self.radius(width: rect.width), rect.height * 0.56)
        let bottom: CGFloat = rect.maxY - Self.inset
        return Path(ellipseIn: CGRect(x: rect.midX - radius, y: bottom - radius * 2, width: radius * 2, height: radius * 2))
    }
}

/// Das ganze Foto, ohne Kreis.
struct WholePhoto: View {
    let image: UIImage
    let onClose: () -> Void

    var body: some View {
        Image(uiImage: image).resizable().scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.page.ignoresSafeArea())
            .overlay(alignment: .topLeading) { CloseButton(action: onClose).padding(.leading, 16).padding(.top, 8) }
            .accessibilityLabel(T("result.photo"))
    }
}

/// Vorher und jetzt nebeneinander, darunter ein Satz.
struct CompareView: View {
    let previous: HealthCheck
    let image: UIImage
    let level: Urgency

    var body: some View {
        TextSection(title: T("result.compare")) {
            HStack(alignment: .top, spacing: 12) {
                column(Dates.ago(previous.date), level: previous.urgency) {
                    if let data = previous.photo, let before = UIImage(data: data) {
                        Image(uiImage: before).resizable().scaledToFill()
                    } else {
                        Palette.field
                    }
                }
                column(T("date.today"), level: level) { Image(uiImage: image).resizable().scaledToFill() }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(Self.trend(from: previous.urgency, to: level)).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func column<Photo: View>(_ title: String, level: Urgency, @ViewBuilder photo: () -> Photo) -> some View {
        let picture = photo()
        return VStack(alignment: .leading, spacing: 6) {
            Color.clear.frame(height: 130).overlay { picture }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            // „Gestern“, „Heute“: steht allein als Bildunterschrift.
            Text(title.prefix(1).uppercased() + title.dropFirst()).font(AppFont.small).foregroundStyle(Palette.muted)
            DotLine(level: level, text: level.short, font: AppFont.text(.subheadline, .semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    static func trend(from before: Urgency, to now: Urgency) -> String {
        // Eine nicht verstandene Notiz macht das Foto nicht dringender als beim letzten Mal.
        let new: Urgency = now == .noted ? .watch : now
        let old: Urgency = before == .noted ? .watch : before
        if new < old { return T("result.trend.better") }
        if new > old { return T("result.trend.worse") }
        return T("result.trend.same")
    }
}

/// Mögliche Ursachen als Text; nie eine Diagnose.
struct CausesView: View {
    let causes: [PossibleCause]

    var body: some View {
        TextSection(title: T("result.causes")) {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(causes.enumerated()), id: \.offset) { _, cause in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(cause.name) · \(Self.likelihood(cause.likelihood))").font(AppFont.strong).foregroundStyle(Palette.ink)
                        Text(cause.explanation).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(T("result.causes.note")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Unbekannte Werte heißen „möglich“, nie ein roher Schlüssel.
    static func likelihood(_ raw: String) -> String {
        T("likelihood.\(["likely", "possible", "less_likely"].contains(raw) ? raw : "possible")")
    }
}

/// Körperzustand als Linie mit neun Strichen, 4 und 5 markiert. Zeigt nichts, wenn kein Wert da ist.
struct BodyScale: View {
    let score: Int
    var summary = ""

    var body: some View {
        if score > 0 {
            TextSection(title: T("result.body")) {
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(1...9, id: \.self) { value in
                        VStack(spacing: 6) {
                            Circle().fill(value == score ? Palette.ink : Color.clear).frame(width: 14, height: 14)
                            Capsule()
                                .fill((4...5).contains(value) ? Urgency.watch.color : Palette.line)
                                .frame(width: (4...5).contains(value) ? 6 : 3, height: 22)
                            Text(verbatim: "\(value)")
                                .font(AppFont.text(.footnote, value == score ? .bold : .regular)).monospacedDigit()
                                .foregroundStyle(value == score ? Palette.ink : Palette.muted)
                                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("report.body", score))
                Text(BodyScore.label(score)).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(summary.isEmpty ? T("result.body.caption") : summary + " " + T("result.body.caption"))
                    .font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

enum BodyScore {
    /// Ein Wort für die Zeile in der Akte: „gut“, „zu dünn“.
    static func short(_ score: Int) -> String {
        switch score {
        case ..<4: return T("body.thin.short")
        case 4...5: return T("body.ideal.short")
        case 6...7: return T("body.over.short")
        default: return T("body.obese.short")
        }
    }

    static func label(_ score: Int) -> String {
        switch score {
        case ..<1: return ""
        case 1...3: return T("body.thin")
        case 4...5: return T("body.ideal")
        case 6...7: return T("body.over")
        default: return T("body.obese")
        }
    }
}

/// „Kontrollfoto am Freitag“ mit Erinnerung. Um Erlaubnis gefragt wird erst beim Antippen.
struct FollowUpLine: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Bindable var check: HealthCheck
    @State private var refused = false
    @State private var notSaved = false

    var body: some View {
        if let date = check.followUpDate, !check.followUpDone, !check.superseded {
            TextSection(title: T("plan.follow", Dates.weekday(date))) {
                Text(T("plan.follow.d")).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if Dates.days(from: .now, to: date) > 0 {
                    if check.wantsReminder {
                        Text(T("plan.reminder.on")).font(AppFont.strong).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("plan.reminder.off")) { set(false) }.buttonStyle(QuietButtonStyle())
                    } else if refused {
                        Text(T("rem.denied")).font(AppFont.small).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("rem.settings")) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .buttonStyle(QuietButtonStyle())
                    } else {
                        Button(T("plan.reminder.ask")) {
                            Task { @MainActor in
                                if await Reminders.requestPermission() { set(true) } else { refused = true }
                            }
                        }
                        .buttonStyle(QuietButtonStyle())
                    }
                }
            }
            .saveAlert($notSaved)
        }
    }

    private func set(_ on: Bool) {
        check.wantsReminder = on
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        CareReminders.refresh(context)
    }
}
