import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: Der ausgeschnittene Fund steht auf der Wiese, der Fuchs schnuppert daran. In der Kammer darunter: wie sicher,
/// Name, Schutzsatz, zwei Sätze zum Vorlesen. Mehr nicht.
/// Die neue Gestaltung (`LookVariant.bold`) zeigt den Fund riesig (`BoldFind.swift`).
/// Rätsel, Fragen und „Wusstest du?“ kommen, sobald der Fund im Bau liegt.
struct FindResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var reader = ReadAloud()

    let image: UIImage
    let analysis: FindAnalysis
    let profile: FamilyProfile
    let keepPhoto: Bool
    let isDemo: Bool
    let onAgain: () -> Void
    /// Mit dem Hinweis der Familie neu auswerten (zählt nicht als neue Entdeckung). `nil` = schon zweimal gefragt.
    var onReask: ((String) -> Void)? = nil
    let onDone: (_ saved: Bool) -> Void

    /// Antwort auf „Schau mal genau hin“ bei einer unsicheren Vermutung (nil = noch nicht beantwortet).
    @State private var lookAnswer: Bool?
    @State private var showWrong = false
    /// „Mehr vom Fuchs“ (neue Gestaltung).
    @State private var showMore = false
    @State private var sticker: StickerMaker.Result?
    @State private var saving = false
    @State private var saveFailed = false
    @State private var savedFind: Find?
    /// Höhe von Überschrift und Bühne der neuen Seite, wenn sie rollt.
    @State private var headHeight: CGFloat?
    @ScaledMetric(relativeTo: .largeTitle) private var nameSize: CGFloat = 40
    @ScaledMetric(relativeTo: .title3) private var textSize: CGFloat = 19

    /// Bei einer unsicheren Vermutung fragt der Fuchs zuerst nach einem Merkmal.
    private var asksFirst: Bool { analysis.certainty == .guess && !analysis.lookCloser.isEmpty && lookAnswer != true }

    /// Solange nur geraten wird, nennt der Fuchs keinen Namen.
    private var hidesName: Bool { analysis.hidesName(confirmed: lookAnswer == true) }
    /// Die Ja/Nein-Frage ist offen: Dann ist sie die eine Aufgabe der Seite.
    private var isWaiting: Bool { asksFirst && lookAnswer == nil }
    /// Neue Gestaltung: Der Tipp für ein zweites Foto kommt erst, wenn die Vermutung nicht passt.
    private var showsTip: Bool { hidesName && !isWaiting }
    /// Auf der neuen Seite steht ein Satz, die übrigen liest der Fuchs vor oder zeigt sie eine Ebene tiefer.
    private var hasMore: Bool { !asksFirst && analysis.explanation.count > 1 }
    private var shownName: String { hidesName ? T("result.unsure.title") : analysis.name }

    var body: some View {
        if !analysis.isUsable {
            RefusalView(
                title: refusalTitle,
                message: Self.refusalText(for: analysis),
                mainTitle: T("refusal.again"), main: onAgain,
                secondTitle: T("common.close"), second: { onDone(false) }
            )
        } else if let savedFind {
            FindDetailView(find: savedFind, isNew: true, onDone: { onDone(true) }, onAgain: onAgain)
        } else {
            result
        }
    }

    /// Eine Ablehnung spricht nur die App. Ein KI-Tipp wie „Geh näher ran“ wäre bei einer Wespe der falsche.
    static func refusalText(for analysis: FindAnalysis) -> String {
        switch analysis.subjectKind {
        case "person": return T("person.body")
        case "unsuitable": return T("guard.refusal")
        default: return T("unclear.body")
        }
    }

    private var refusalTitle: String {
        switch analysis.subjectKind {
        case "person": return T("person.title")
        case "unsuitable": return T("unsuitable.title")
        default: return T("unclear.title")
        }
    }

    /// Neue Gestaltung (nur Testversionen, nicht bei sehr großer Schrift).
    private var isBold: Bool { LookVariant.isBold(lookRaw, typeSize) }

    /// Die Gefahr-Seite der neuen Gestaltung.
    private var isDanger: Bool { isBold && analysis.effectiveSafety.isAlarm }

    @ViewBuilder private var page: some View {
        if !isBold {
            resultPage
        } else if isDanger {
            dangerPage
        } else if showsPhoto {
            photoPage
        } else {
            findPage
        }
    }

    /// Kein sauberer Ausschnitt: Dann steht das eigene Foto groß da statt eines runden Bilds.
    private var showsPhoto: Bool {
        guard isBold, !analysis.effectiveSafety.isAlarm else { return false }
        if let sticker { return !sticker.isCutout }
        return !keepPhoto
    }

    private var result: some View {
        page
        // Das große Foto reicht bis hinter die Uhr.
        .topBar(showsPhoto ? .clear : .burrowSky)
        .overlay(alignment: .topTrailing) {
            CloseButton { onDone(false) }.padding(.trailing, 20).padding(.top, 2)
        }
        .overlay(alignment: .topLeading) {
            // Im Test-Betrieb Pflicht: Das hier ist nicht das eigene Foto.
            if isDemo {
                DemoPill()
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .background(showsPhoto ? Color.room : Color.clear, in: Capsule())
                    .padding(.leading, 20)
                    .padding(.top, 8)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Neue Gestaltung: Den weichen Rand zeichnet der Rollbereich selbst (`rolling`), damit er nicht auf den Knöpfen liegt.
            EarthFooter(spacing: isBold ? (showsWrongLink ? 2 : 8) : 4, fade: isBold ? 0 : 24) {
                // Immer zu sehen, auch wenn die Seite rollt.
                if isBold, showsWrongLink {
                    // Der KI-Hinweis bricht neben dem Link nie um: Reicht die Breite nicht (iPhone SE, große Schrift), steht der Link darunter.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 0) {
                            aiNote.lineLimit(1)
                            Spacer(minLength: 10)
                            wrongLink.fixedSize()
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            aiNote
                            wrongLink
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else if isBold {
                    aiNote.multilineTextAlignment(.center)
                }
                Button(action: save) { Text(T("result.save")) }
                    .buttonStyle(FoxButtonStyle(height: isBold ? 60 : 64, fill: isBold ? .foxDeep : .foxOrange))
                    .disabled(saving)
            }
        }
        .background { SkyAndEarth() }
        .saveAlert($saveFailed)
        .onAppear {
            ShotArgs.markResult()
            if profile.autoRead { reader.speak(readParts) }
        }
        .onDisappear { reader.stop() }
        .task {
            if sticker == nil { sticker = await cutout() }
            if ShotArgs.flag("shotStick") { save() }
            if ShotArgs.flag("shotNo") { lookAnswer = false }
            if ShotArgs.flag("shotMore") { showMore = true }
        }
        .sheet(isPresented: $showMore, onDismiss: { reader.stop() }) {
            FoxMoreSheet(title: FindTitle.text(for: analysis, confirmed: lookAnswer == true), analysis: analysis, reader: reader)
        }
        .sheet(isPresented: $showWrong) {
            WrongNameSheet(analysis: analysis, canReask: onReask != nil, onReask: { hint in
                reader.stop()
                onReask?(hint)
            }, onRename: { name in rename(to: name) })
        }
    }

    /// Lange Sprachen: Erst wird die Bühne niedriger, damit alles bis zum KI-Hinweis über dem Knopf steht. Reicht das nicht,
    /// rollt die Seite, und die Kammer schließt über dem Knopf: Nichts steht dort angeschnitten.
    private var resultPage: some View {
        GeometryReader { area in
            Group {
                if typeSize.isAccessibilitySize {
                    rollingCard(stageHeight: 160, area: area.size.height)
                } else {
                    ViewThatFits(in: .vertical) {
                        card(stageHeight: 300, fold: nil)
                        card(stageHeight: 260, fold: nil)
                        card(stageHeight: 225, fold: nil)
                        rollingCard(stageHeight: 225, area: area.size.height)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(Color.earth)
    }

    private func rollingCard(stageHeight: CGFloat, area: CGFloat) -> some View {
        ScrollView { card(stageHeight: stageHeight, fold: area - stageHeight - FoldStack.fade) }
            .scrollIndicators(.hidden)
    }

    /// Bühne und Kammer: Name, Schutzsatz, Erklärung, „Vorlesen“, ganz unten der KI-Hinweis.
    private func card(stageHeight: CGFloat, fold: CGFloat?) -> some View {
        let big = typeSize.isAccessibilitySize
        return VStack(spacing: 0) {
            // Große Schrift: niedrige Bühne, aber hoch genug, dass Fuchs und Fund unter dem Schild und dem Schließen-Knopf stehen.
            stage(height: stageHeight)
            // Das Zeichen vor dem Schutzsatz bleibt frei von der runden Ecke der Kammer.
            FoldRooms(seed: 6, fold: fold, spacing: 16, top: big ? 34 : 28, bottom: 14, hasTunnel: false) {
                // Bei sehr großer Schrift steht der Schutz vor dem Namen: Er muss ohne Rollen ganz zu sehen sein.
                // „Vorlesen“ folgt dort gleich darauf, sonst fände es ein Kind erst nach dem Rollen.
                if big {
                    safety
                    title
                    ReadCapsule(reader: reader, parts: readParts)
                } else {
                    title
                    safety
                }
                if asksFirst { question } else { explanation }
                if hidesName { retakeTip }
                if !big { ReadCapsule(reader: reader, parts: readParts) }
                honesty
            }
            .padding(.horizontal, 12)
        }
        .padding(.bottom, 24)
        .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -400) }
    }

    private var readParts: [ReadAloud.Part] {
        let language = analysis.textLanguage
        var parts = [hidesName ? ReadAloud.Part(shownName) : ReadAloud.Part(analysis.name, language: language)]
        if let note = analysis.safetyText { parts.append(.init(note)) }
        if isBold, asksFirst, lookAnswer == false {
            parts.append(.init(secondGuess))
        } else if asksFirst {
            parts.append(.init(analysis.lookCloser, language: language))
        } else {
            parts += analysis.explanation.prefix(2).map { ReadAloud.Part($0, language: language) }
        }
        if isBold ? showsTip : hidesName { parts.append(.init(T("result.unsure.tip"))) }
        return parts
    }

    // MARK: Teile

    /// Bilder ausgeschaltet: Der Fund ist hier als runder Ausschnitt zu sehen, gespeichert wird er nicht.
    private func cutout() async -> StickerMaker.Result {
        if ShotArgs.flag("shotRound") { return .init(image: StickerMaker.round(image), isCutout: false) }
        // Der Simulator kann nicht freistellen: Bildschirmfotos zeigen dasselbe Motiv, von Hand ausgeschnitten.
        if ShotArgs.flag("shotScan"), let ready = DemoData.sticker(DemoData.shotSticker) { return .init(image: ready, isCutout: true) }
        guard keepPhoto else {
            let photo = image
            let circle = await Task.detached(priority: .userInitiated) { StickerMaker.round(photo) }.value
            return .init(image: circle, isCutout: false)
        }
        return await StickerMaker.make(from: image)
    }

    /// Links schnuppert der Fuchs, rechts steht der Fund auf dem Gras.
    private func stage(height: CGFloat) -> some View {
        // Auf der niedrigen Bühne kleiner: Oben liegen das Schild und der Schließen-Knopf (bis 46 Punkt).
        let fox = height * (typeSize.isAccessibilitySize ? 0.62 : 0.87)
        // So breit, dass Fuchs und Fund zusammen auch auf ein schmales iPhone passen.
        let find = fox * 0.6
        return HillStage(height: height, tufts: [0.05, 0.93]) {
            HStack(alignment: .bottom, spacing: -fox * 0.16) {
                // Er staunt über den Fund; rät er nur, sieht man es ihm an.
                FoxView(pose: .sniff, width: fox, look: CGPoint(x: 1, y: -0.4), mood: asksFirst ? .unsure : nil)
                    .padding(.bottom, fox * -8 / 330)
                    .zIndex(1)
                Group {
                    if let sticker {
                        StickerImage(image: sticker.image, size: find, alignment: .bottom, grounded: true)
                            .transition(.opacity)
                    } else {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: find * 0.9, height: find * 0.9)
                            .clipShape(Circle())
                    }
                }
                .frame(width: find, height: find, alignment: .bottom)
                .animation(.easeInOut(duration: 0.25), value: sticker != nil)
                .accessibilityElement()
                .accessibilityLabel(shownName)
                .accessibilityAddTraits(.isImage)
            }
        }
    }

    @ViewBuilder private var safety: some View {
        if let note = analysis.safetyText { SafetyLine(level: analysis.effectiveSafety, text: note) }
    }

    private var title: some View { title(scale: 1) }

    private func title(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let lead = analysis.nameLead(confirmed: lookAnswer == true) {
                Text(lead)
                    .font(.fox(.callout, .bold))
                    .foregroundStyle(Color.foxQuiet)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Bricht nie mitten im Wort um: Erst wird der Name kleiner, dann nimmt er eine zweite Zeile.
            Text(shownName)
                .font(.system(size: nameSize * scale, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.foxInk)
                .lineLimit(shownName.contains(" ") ? 2 : 1)
                .minimumScaleFactor(0.4)
                .accessibilityAddTraits(.isHeader)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Der KI-Hinweis und klein darunter „Das stimmt nicht“.
    private var honesty: some View {
        VStack(alignment: .leading, spacing: 0) {
            aiNote
            wrongLink
        }
    }

    private var wrongLink: some View {
        Button { showWrong = true } label: {
            Text(T("result.wrong"))
                .font(.fox(.footnote, .bold))
                .underline()
                .foregroundStyle(isBold ? Color.foxInk : Color.foxQuiet)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Solange der Fuchs fragt, ohne einen Namen zu nennen, gibt es nichts zu berichtigen: „Nein“ sagt dasselbe.
    private var showsWrongLink: Bool { !(isWaiting && hidesName) }

    // MARK: Fund (neue Gestaltung)

    /// Oben der Name, der Fund riesig auf der Wiese, dazwischen der Schutz als Zeichen auf eigenem Feld; in der Kammer genau ein Satz.
    private var findPage: some View {
        GeometryReader { area in
            let width: CGFloat = area.size.width
            // Fragt der Fuchs und ist wenig Platz, steht der Fund groß neben der Frage statt winzig auf der Wiese.
            let sizes: [FindSize] = asksFirst ? FindSize.all.filter { $0.stage >= 130 } : FindSize.all
            let last: FindSize = asksFirst ? .tiny : .smallest
            ViewThatFits(in: .vertical) {
                ForEach(sizes, id: \.self) { size in
                    findCard(size, width: width, fold: nil)
                }
                if asksFirst {
                    findCard(.tinyWide, width: width, fold: nil)
                    findCard(.tiny, width: width, fold: nil)
                }
                rolling { fold in
                    findCard(last, width: width, fold: belowHead(fold), isRolling: true)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(Color.earth)
    }

    /// Höhe des weichen Rands unter dem Rollbereich.
    private static let softEdge: CGFloat = 12

    /// Passt nicht alles auf die Seite, rollen nur die Worte: „Ja“ und „Nein“, „Vorlesen“ und „Mehr vom Fuchs“ stehen immer im ersten Bild.
    /// `content` bekommt die Höhe, bis zu der beim Öffnen alles zu sehen ist.
    private func rolling<Words: View>(@ViewBuilder content: @escaping (CGFloat) -> Words) -> some View {
        VStack(spacing: 0) {
            GeometryReader { place in
                ScrollView { content(place.size.height - Self.softEdge) }
                    .scrollIndicators(.hidden)
            }
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [Color.earth.opacity(0), Color.earth], startPoint: .top, endPoint: .bottom)
                    .frame(height: Self.softEdge)
                    .allowsHitTesting(false)
            }
            VStack(spacing: 8) {
                if asksFirst { answers(onEarth: true, height: 56) }
                actionRow(onEarth: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity)
            .background(Color.earth)
        }
    }

    /// Platz für die Kammer unter Überschrift und Bühne.
    private func belowHead(_ fold: CGFloat) -> CGFloat? {
        guard let headHeight, headHeight > 0 else { return nil }
        return fold - headHeight
    }

    /// Merkt sich die Höhe von Überschrift und Bühne.
    private var headMeter: some View {
        GeometryReader { place in
            Color.clear
                .onAppear { headHeight = place.size.height }
                .onChange(of: place.size.height) { _, height in headHeight = height }
        }
    }

    private func findCard(_ size: FindSize, width: CGFloat, fold: CGFloat?, isRolling: Bool = false) -> some View {
        let isTiny: Bool = size.stage == 0
        let inner: CGFloat = width - 80
        return VStack(spacing: 0) {
            findHead(size, width: width)
                .background { headMeter }
            FoldRooms(seed: 6, fold: fold, spacing: size.gap, top: size.gap + (isTiny ? 8 : 12), bottom: size.stage < 100 ? 10 : (size.stage < 200 ? 12 : 16), hasTunnel: false) {
                if isTiny {
                    HStack(spacing: 12) {
                        FindPicture(image: sticker?.image ?? image, isRound: sticker?.isCutout != true, name: shownName, wide: size.beside, tall: size.beside)
                            .frame(width: size.beside)
                        leadText(scale: size.words, width: inner - size.beside - 12)
                    }
                } else if asksFirst {
                    HStack(spacing: 12) {
                        OwnPhoto(image: image, size: 88)
                        leadText(scale: size.words * 0.92, width: inner - 100)
                    }
                } else {
                    leadText(scale: size.words, width: inner)
                }
                if asksFirst, !isRolling { answers(onEarth: false, height: isTiny ? 56 : 60) }
                if showsTip { retakeTip }
                // Rollt die Seite, stehen die Knöpfe fest darunter.
                if !isRolling { actionRow() }
            }
            .padding(.horizontal, 10)
        }
        .padding(.bottom, isTiny ? 4 : size.gap)
        .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -400) }
    }

    /// Der eine Satz der Seite: die Frage des Fuchses oder sein erster Satz zum Fund. Kein Wort bricht in der Mitte um.
    @ViewBuilder private func leadText(scale: CGFloat, width: CGFloat) -> some View {
        let text: String = asksFirst ? (lookAnswer == false ? secondGuess : analysis.lookCloser) : analysis.explanation.first ?? ""
        if !text.isEmpty {
            let points: CGFloat = FindTitle.wordSize(for: text, wanted: textSize * scale, width: width)
            Text(text)
                .font(.system(size: points, weight: .bold, design: .rounded))
                .lineSpacing(2)
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Nur die Grasnarbe: Himmel oben, Erde darunter, wie auf jeder Seite.
    private var grassStrip: some View {
        Meadow(hill: Hill(left: 14, top: 5, right: 14), tufts: [0.03, 0.97]).frame(height: 20).background(Color.burrowSky)
    }

    private func findHead(_ size: FindSize, width: CGFloat) -> some View {
        // Wo viel Platz ist oder das Schild steht, beginnt der Name unter dem Schließen-Knopf, sonst links daneben.
        let isBelow: Bool = isDemo || size.title > 40
        let room: CGFloat = width - 40 - (isBelow ? 0 : 56)
        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: size.gap) {
                heading(size, width: room)
                firstNote(size, width: width - 40).padding(.bottom, size.stage == 0 ? 8 : 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, isBelow ? 50 : 6)
            if size.stage > 0 {
                FindMeadow(find: sticker?.image, name: shownName, mood: hidesName ? .unsure : nil, width: width, height: size.stage)
            } else {
                grassStrip
            }
        }
        .background(Color.burrowSky)
    }

    /// Name und wie sicher er ist. Bei nur Geratenem steht das zuerst; sagt die Überschrift selbst „Ich bin nicht sicher“, genügt sie.
    private func heading(_ size: FindSize, width: CGFloat) -> some View {
        let isConfirmed: Bool = lookAnswer == true
        let text: String = FindTitle.text(for: analysis, confirmed: isConfirmed)
        let wanted: CGFloat = size.title * min(1.15, nameSize / 40)
        let points: CGFloat = FindTitle.size(for: text, wanted: wanted, width: width)
        let isGuess: Bool = analysis.certainty == .guess
        return VStack(alignment: .leading, spacing: 4) {
            if isGuess, !hidesName { certaintyLine(Color.foxAccentText) }
            Text(text)
                .font(.system(size: points, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: width, alignment: .leading)
            if !isGuess { certaintyLine(Color.foxQuiet) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func certaintyLine(_ color: Color) -> some View {
        Text(analysis.certainty.title)
            .font(.fox(.callout, .bold))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Der Schutz auf eigenem weißem Feld, getrennt vom Wissen: dieselben Zeichen wie auf der Gefahr-Seite, nur kleiner und ohne „Vorsicht!“,
    /// darunter immer der ausgeschriebene Schutzsatz (SOLL P6).
    @ViewBuilder private func firstNote(_ size: FindSize, width: CGFloat) -> some View {
        if let text = analysis.safetyText {
            DangerSigns(signs: DangerSign.friendly(for: analysis.effectiveSafety), size: size.sign, width: width, scale: nameSize / 40,
                        spoken: text, note: text)
        }
    }

    /// Ohne sauberen Ausschnitt: das eigene Foto groß, der Fuchs davor. Reicht der Platz nicht, bleibt das Foto stehen, und die Worte rollen.
    private var photoPage: some View {
        GeometryReader { area in
            let width: CGFloat = area.size.width
            let inset: CGFloat = area.safeAreaInsets.top
            let low: FindSize = .smallest
            ViewThatFits(in: .vertical) {
                ForEach(FindSize.all, id: \.self) { size in
                    VStack(spacing: 0) {
                        findPhoto(size, width: width, inset: inset)
                        photoWords(size, width: width, fold: nil)
                    }
                }
                VStack(spacing: 0) {
                    findPhoto(low, width: width, inset: inset).zIndex(1)
                    rolling { fold in photoWords(low, width: width, fold: fold, isRolling: true) }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(Color.earth)
    }

    private func findPhoto(_ size: FindSize, width: CGFloat, inset: CGFloat) -> some View {
        FindPhoto(photo: image, name: shownName, width: width, height: size.photo, inset: inset)
    }

    private func photoWords(_ size: FindSize, width: CGFloat, fold: CGFloat?, isRolling: Bool = false) -> some View {
        FoldStack(fold: fold, spacing: size.gap) {
            heading(size, width: width - 40)
            firstNote(size, width: width - 40)
            leadText(scale: size.words, width: width - 40)
            if asksFirst, !isRolling { answers(onEarth: true, height: size == .smallest ? 56 : 60) }
            if showsTip { retakeTip }
            if !isRolling { actionRow(onEarth: true) }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, size.gap)
    }

    // MARK: Gefahr (neue Gestaltung)

    /// Zuerst die Warnung mit Zeichen, die ein Kind ohne Lesen versteht, darunter der Fund, sein Name und ein Satz.
    /// Erst wird alles kleiner, dann rückt der Fund neben seinen Namen, zuletzt rollt die Seite.
    private var dangerPage: some View {
        GeometryReader { area in
            let width: CGFloat = area.size.width
            ViewThatFits(in: .vertical) {
                ForEach(DangerSize.all, id: \.self) { size in dangerCard(size, width: width) }
                dangerCard(.compact, width: width)
                rolling { fold in dangerCard(.compact, width: width, fold: belowHead(fold), isRolling: true) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(Color.earth)
    }

    private func dangerCard(_ measure: DangerSize, width: CGFloat, fold: CGFloat? = nil, isRolling: Bool = false) -> some View {
        let isTiny: Bool = measure.stage == 0
        let inner: CGFloat = width - 84
        return VStack(spacing: 0) {
            dangerHead(measure, width: width)
                .background { headMeter }
            FoldRooms(seed: 6, fold: fold, spacing: measure.gap, top: isTiny ? 16 : measure.gap + 8, bottom: 12, hasTunnel: false) {
                if isTiny {
                    dangerRow(measure, width: inner)
                } else {
                    title(scale: measure.name)
                    leadText(scale: measure.words, width: inner)
                }
                if asksFirst, !isRolling { answers(onEarth: false, height: 56) }
                if !isRolling { actionRow() }
            }
            .padding(.horizontal, 12)
        }
        .padding(.bottom, isTiny ? 4 : measure.gap)
        .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -400) }
    }

    /// Warnung, Zeichen und die Wiese mit dem Fund.
    private func dangerHead(_ measure: DangerSize, width: CGFloat) -> some View {
        let level: SafetyLevel = analysis.effectiveSafety
        let note: String = analysis.safetyText ?? ""
        // Sagen die Zeichen mit ihren Worten schon alles, steht der Satz nicht noch einmal da. Vorgelesen wird er immer.
        let isInSigns: Bool = DangerSign.sayAll(for: level)
        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: measure.gap) {
                DangerHeader(note: note, measure: measure, scale: nameSize / 40, showsRest: !isInSigns)
                DangerSigns(signs: DangerSign.all(for: level), size: measure.sign, width: width - 40, scale: nameSize / 40,
                            spoken: isInSigns ? DangerHeader.words(for: note).rest : nil)
            }
            .padding(.horizontal, 20)
            .padding(.top, isDemo ? 50 : 2)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            if measure.stage > 0 {
                // Der Fuchs hält Abstand, der Fund steht groß auf der Wiese, das Warndreieck direkt an ihm.
                FindMeadow(find: sticker?.image ?? image, name: shownName, mood: nil, width: width, height: measure.stage,
                           pose: .sit, isRound: sticker?.isCutout != true, warns: true)
            } else {
                grassStrip
            }
        }
        .background(Color.burrowSky)
    }

    /// Kleine iPhones: der Fund groß mit Warndreieck, daneben Name und Satz an einer Kante.
    private func dangerRow(_ measure: DangerSize, width: CGFloat) -> some View {
        // Rechts darf der Text näher an die Wand der Kammer: Der Platz gehört dem Bild.
        let extra: CGFloat = 10
        let wide: CGFloat = measure.beside
        let mark: CGSize = FindPicture.warningRoom
        return HStack(spacing: 12) {
            FindPicture(image: sticker?.image ?? image, isRound: sticker?.isCutout != true, name: shownName,
                        wide: wide - mark.width / 2, tall: wide * 1.18 - mark.height, warns: true)
                // Platz für das Dreieck: So ragt es weder aus der Kammer noch in den Text.
                .padding(.top, mark.height)
                .padding(.leading, mark.width / 2)
                .frame(width: wide)
            VStack(alignment: .leading, spacing: 2) {
                title(scale: measure.name)
                leadText(scale: measure.words, width: width + extra - wide - 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.trailing, -extra)
    }

    /// „Vorlesen“ und „Mehr vom Fuchs“ nebeneinander, notfalls enger; ein langes „Vorlesen“ nimmt zwei Zeilen.
    /// Nur bei großer Schrift stehen sie untereinander.
    @ViewBuilder private func actionRow(onEarth: Bool = false) -> some View {
        if hasMore {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    ReadCapsule(reader: reader, parts: readParts, onEarth: onEarth).fixedSize()
                    moreButton(onEarth, inset: 16).fixedSize()
                }
                HStack(spacing: 6) {
                    ReadCapsule(reader: reader, parts: readParts, onEarth: onEarth, inset: 12).fixedSize()
                    moreButton(onEarth, inset: 12).fixedSize()
                }
                if typeSize > .large {
                    VStack(alignment: .leading, spacing: 8) {
                        ReadCapsule(reader: reader, parts: readParts, onEarth: onEarth)
                        moreButton(onEarth, inset: 16)
                    }
                } else {
                    HStack(spacing: 6) {
                        ReadCapsule(reader: reader, parts: readParts, onEarth: onEarth, inset: 12)
                        moreButton(onEarth, inset: 12).fixedSize()
                    }
                }
            }
        } else {
            ReadCapsule(reader: reader, parts: readParts, onEarth: onEarth)
        }
    }

    private func moreButton(_ onEarth: Bool, inset: CGFloat) -> some View {
        MoreButton(onEarth: onEarth, inset: inset) {
            reader.stop()
            showMore = true
        }
    }

    private var aiNote: some View {
        Text(T("result.ai"))
            .font(.fox(.footnote, .semibold))
            .foregroundStyle(Color.foxQuiet)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Bisherige Seite: zwei Sätze.
    @ViewBuilder private var explanation: some View {
        // Sehr große Schrift: jeder Satz für sich, damit ein Kind Gedanke für Gedanke liest und nur ganze
        // Sätze über dem Knopf stehen.
        let sentences = Array(analysis.explanation.prefix(2))
        let blocks = typeSize.isAccessibilitySize || sentences.isEmpty ? sentences : [sentences.joined(separator: " ")]
        ForEach(blocks, id: \.self) { block in
            Text(block)
                .font(.system(size: textSize, weight: .semibold, design: .rounded))
                .lineSpacing(2)
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(lookAnswer == false ? secondGuess : analysis.lookCloser)
                .font(.system(size: textSize, weight: .bold, design: .rounded))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
            answers(onEarth: false, height: 60)
        }
    }

    /// „Ja“ und „Nein“, nach „Nein“ der Knopf für den zweiten Blick.
    @ViewBuilder private func answers(onEarth: Bool, height: CGFloat) -> some View {
        if lookAnswer == nil {
            if isBold {
                HStack(spacing: 12) {
                    Button { answer(true) } label: { Label(T("common.yes"), systemImage: "hand.thumbsup.fill") }
                    Button { answer(false) } label: { Label(T("common.no"), systemImage: "hand.thumbsdown.fill") }
                }
                .buttonStyle(AnswerButtonStyle(height: height))
            } else {
                HStack(spacing: 12) {
                    Button(T("common.yes")) { answer(true) }.buttonStyle(SkyButtonStyle(height: height, onEarth: onEarth))
                    Button(T("common.no")) { answer(false) }.buttonStyle(SkyButtonStyle(height: height, onEarth: onEarth))
                }
            }
        } else if let onReask, !analysis.alternative.isEmpty {
            Button(T("result.look.again")) {
                reader.stop()
                onReask(analysis.alternative)
            }
            .buttonStyle(SkyButtonStyle(height: height, onEarth: onEarth))
        }
    }

    /// Tipp für das zweite Foto. Nie „geh näher ran“: Das wäre bei einer Wespe der falsche Rat.
    private var retakeTip: some View {
        Text(T("result.unsure.tip"))
            .font(.fox(.callout, .semibold))
            .foregroundStyle(Color.foxQuiet)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var secondGuess: String {
        analysis.alternative.isEmpty ? T("result.look.noAlt") : T("result.look.no", analysis.alternative)
    }

    private func answer(_ yes: Bool) {
        Haptics.tap()
        withAnimation { lookAnswer = yes }
        if profile.autoRead {
            if yes {
                reader.speak(readParts)
            } else {
                let tip: [ReadAloud.Part] = isBold && hidesName ? [.init(T("result.unsure.tip"))] : []
                reader.speak([ReadAloud.Part(secondGuess)] + tip)
            }
        }
    }

    // MARK: Speichern

    /// Passte das Merkmal nicht, wandert die Vermutung nicht als Name in den Bau.
    private func save() { store(lookAnswer == false ? analysis.asUnknown : analysis) }

    /// Nur der Name ist neu: Texte zum alten Namen fallen weg (siehe `FindAnalysis.renamed`).
    private func rename(to name: String) { store(analysis.renamed(to: name)) }

    private func store(_ final: FindAnalysis) {
        guard !saving else { return }
        saving = true
        reader.stop()
        Task { @MainActor in
            var picture: UIImage?
            if keepPhoto {
                if let sticker { picture = sticker.image } else { picture = await cutout().image }
            }
            var failed = false
            let find = Self.stick(final, picture: picture?.pngData(), context: context, failed: { failed = true })
            saving = false
            // Nicht gesichert: Das Ergebnis bleibt stehen, „In den Bau“ geht noch einmal.
            guard !failed else {
                saveFailed = true
                return
            }
            Achievements.evaluate(context: context, badges: badges)
            Haptics.success()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { savedFind = find }
        }
    }

    /// Gleiches Ding = gleicher Eintrag im Bau: Er zählt mit, wie oft es gefunden wurde, und behält den ersten Tag.
    @MainActor
    static func stick(_ analysis: FindAnalysis, picture: Data?, context: ModelContext, now: Date = .now,
                      saving write: ((ModelContext) throws -> Void)? = nil, failed: () -> Void = {}) -> Find {
        let name = analysis.name
        let known: [Find] = analysis.isSameThingByName ? (try? context.fetch(FetchDescriptor<Find>(predicate: #Predicate<Find> { $0.name == name }))) ?? [] : []
        // Bei „Ball“ oder „Stuhl“ muss mehr passen als der Name: dieselbe Kammer und keine andere Farbe.
        let isGeneral = HazardWords.isGeneral(name, language: analysis.textLanguage)
        let colors = Set(analysis.traits)
        let find: Find
        if let first = known.first(where: { old in
            !old.isGuess && (!isGeneral || (old.category == analysis.kind && FindAnalysis.sameColors(old.traits, colors)))
        }) {
            find = first
            find.timesFound += 1
            find.date = now
            // Ein nur umbenannter Fund hat keine Texte: vorhandene nicht überschreiben.
            if !analysis.explanation.isEmpty { find.update(from: analysis) }
            if let picture { find.photo = picture }
        } else {
            find = Find(analysis: analysis, photo: picture)
            find.date = now
            find.firstDate = now
            context.insert(find)
        }
        // Wird das Ding später wiedergefunden, bekommt es ein neues Datum. Die geschaffte Aufgabe von heute bleibt gemerkt.
        let solvesMission = Mission.ofTheDay(now).isMet(by: find)
        guard context.keep(tells: false, by: write) else {
            failed()
            return find
        }
        if solvesMission { MissionLog.record(now: now) }
        return find
    }

    /// "ein Marienkäfer" → "Marienkäfer" (für den Namen der zweiten Vermutung), in allen acht Sprachen.
    static func stripArticle(_ text: String) -> String {
        let articles = ["einen ", "eine ", "ein ", "der ", "die ", "das ", "an ", "a ", "the ", "une ", "un ", "les ", "le ", "la ",
                        "una ", "uno ", "unos ", "unas ", "el ", "los ", "las ", "il ", "lo ", "gli ", "i ", "um ", "uma ", "o ", "os ", "as ",
                        "een ", "het ", "de ", "l'", "l’", "un'", "un’"]
        let lower = text.lowercased()
        for article in articles where lower.hasPrefix(article) {
            return String(text.dropFirst(article.count))
        }
        return text
    }
}

/// „Das stimmt nicht“: Merkmal prüfen, richtigen Namen nennen, neu fragen oder nur den Namen ändern.
struct WrongNameSheet: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: FindAnalysis
    let canReask: Bool
    /// Hinweis unter den Knöpfen, wenn der Fuchs nicht noch einmal gefragt werden kann.
    var renameNote = "result.wrong.noteNoReask"
    var onReask: (String) -> Void = { _ in }
    let onRename: (String) -> Void
    @State private var name = ""
    @State private var showGate = false
    @State private var approved = false

    /// Die eigene zweite Vermutung des Fuchses darf jedes Kind antippen. Einen selbst getippten Text schickt nur ein Erwachsener ab.
    static func needsGrownUp(_ name: String, alternative: String) -> Bool {
        alternative.isEmpty || name.caseInsensitiveCompare(FindResultView.stripArticle(alternative)) != .orderedSame
    }

    private var clean: String { String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }
    /// Nur Namen, die auch der Fuchs sagen dürfte.
    private var isAllowed: Bool {
        !clean.isEmpty && ContentGuard.allowsName(clean, language: AppLang.effective)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    Text(T("result.wrong.title"))
                        .font(.fox(.title, .heavy))
                        .foregroundStyle(Color.foxInk)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    CloseButton { dismiss() }
                }
                if !analysis.lookCloser.isEmpty {
                    Text(analysis.lookCloser).font(.fox(.body)).foregroundStyle(Color.foxQuiet)
                }
                if !analysis.alternative.isEmpty {
                    Button(T("result.maybe", analysis.alternative)) { name = FindResultView.stripArticle(analysis.alternative) }
                        .buttonStyle(SkyButtonStyle())
                }
                TextField(T("result.wrong.placeholder"), text: $name)
                    .font(.fox(.title3, .semibold))
                    .padding(.horizontal, 16)
                    .frame(minHeight: 56)
                    .background(Color.room, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.foxOutline, lineWidth: 1.5))
                if canReask {
                    Button(T("result.wrong.reask")) { ask() }
                        .buttonStyle(FoxButtonStyle(height: 56))
                        .disabled(!isAllowed)
                    Button(T("result.wrong.rename")) { finish(onRename) }
                        .buttonStyle(QuietButtonStyle())
                        .disabled(!isAllowed)
                } else {
                    Button(T("result.wrong.rename")) { finish(onRename) }
                        .buttonStyle(FoxButtonStyle(height: 56))
                        .disabled(!isAllowed)
                }
                Text(T(canReask ? "result.wrong.note" : renameNote))
                    .font(.fox(.footnote))
                    .foregroundStyle(Color.foxQuiet)
            }
            .padding(24)
        }
        .foxBackground()
        // Ein getippter Name geht nicht durch ein Wischen verloren; das Kreuz schließt weiter.
        .interactiveDismissDisabled(!clean.isEmpty)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showGate, onDismiss: {
            if approved { finish(onReask) }
        }) {
            ParentGateView(reason: T("gate.reason.name"), onPass: {
                approved = true
                showGate = false
            }, onCancel: { showGate = false })
        }
    }

    private func ask() {
        if Self.needsGrownUp(clean, alternative: analysis.alternative) { showGate = true } else { finish(onReask) }
    }

    private func finish(_ action: (String) -> Void) {
        let text = clean
        dismiss()
        action(text)
    }
}

/// Der Schutzsatz in zwei Fassungen. Freundlich, wie er bei fast jedem Fund steht: kleines Zeichen, ruhige Schrift.
/// Bei erkannter Gefahr: ein volles Schild in der Aktionsfarbe, das man nicht übersieht.
struct SafetyLine: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let level: SafetyLevel
    let text: String

    var body: some View {
        // Bei sehr großer Schrift steht das Zeichen über dem Satz, damit er die ganze Breite hat.
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Image(systemName: level.symbol)
                .font(.fox(.title3, .bold))
                .foregroundStyle(level.isAlarm ? Color.white : Color.foxAccentText)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(minWidth: 28)
            Text(text)
                .font(.fox(.headline, level.isAlarm ? .heavy : .bold))
                .foregroundStyle(level.isAlarm ? Color.white : Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
                // Größer ginge nur auf Kosten des Satzes: Er stünde nicht mehr ganz auf der Seite.
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(level.isAlarm ? 14 : 0)
        .background {
            if level.isAlarm { RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.foxOrange) }
        }
        .accessibilityElement(children: .combine)
    }
}
