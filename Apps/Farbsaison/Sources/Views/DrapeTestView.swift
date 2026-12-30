import SwiftUI
import PhotoCore

/// Tücher-Test: neun Mal dasselbe Gesicht zweimal nebeneinander, links und rechts mit einem anderen Tuch; angetippt wird das Bild selbst. Der Mensch entscheidet, die App zählt.
/// Ohne KI, ohne Netz; das Foto bleibt auf dem iPhone.
struct DrapeTestView: View {
    @Environment(\.dismiss) private var dismiss
    let currentType: SeasonType?
    let photoData: Data?
    /// Typ übernehmen; ein neues Foto geht mit.
    let onAdopt: (SeasonType, UIImage?) -> Void
    /// Test ohne Wechsel beendet; ein neues Foto geht mit.
    let onFinish: (UIImage?) -> Void

    @State private var test = DrapeTest()
    @State private var isRunning = false
    @State private var result: DrapeTestResult?
    @State private var photo: UIImage?
    @State private var newPhoto: UIImage?
    @State private var face: FaceSpot?
    @State private var showPicker = false
    @State private var showCamera = false
    /// Schließen mitten im Test: erst fragen.
    @State private var asksToQuit = false

    var body: some View {
        Group {
            if let result {
                outcome(result)
            } else if isRunning, let pair = test.current {
                running(pair)
            } else {
                intro
            }
        }
        .inkGround()
        .overlay(alignment: .topTrailing) {
            CloseButton(disc: Ink.second) {
                if test.hasProgress { asksToQuit = true } else { finish() }
            }
            .padding(.trailing, 14)
        }
        .confirmationDialog(T("test.quit.title"), isPresented: $asksToQuit, titleVisibility: .visible) {
            Button(T("test.quit.confirm"), role: .destructive) { finish() }
            Button(T("test.quit.keep"), role: .cancel) {}
        }
        .photoSource(picker: $showPicker, camera: $showCamera, front: true) { use($0) }
        .task {
            if photo == nil, let photoData, let image = UIImage(data: photoData) {
                photo = image
                face = await FaceFinder.find(in: image)
            }
            showForScreenshot()
        }
    }

    private func use(_ image: UIImage) {
        let upright = ImageTools.upright(image, maxSide: 1400)
        photo = upright
        newPhoto = upright
        face = nil
        Task { face = await FaceFinder.find(in: upright) }
    }

    // MARK: Anfang

    private var intro: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GeometryReader { proxy in
                    FaceTwice(photo: photo, face: face, colors: DrapeTest.pairs[3].cloths, size: CGSize(width: proxy.size.width, height: 240), tagTop: 12)
                }
                .frame(height: 240)
                .clipShape(SwatchShape())
                .accessibilityHidden(true)
                Text(T("test.title")).heroText().padding(.top, 12)
                Text(T("test.intro")).bodyText()
                Text(photo == nil ? T("test.photo") : T("test.tip")).bodyText(Ink.quiet)
                // Gilt nur für ein hier gewähltes Foto; ein Selfie ging schon zur Auswertung.
                if photo == nil || newPhoto != nil { Text(T("drape.local")).quietText(14) }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 64)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                if photo == nil {
                    if LocalCamera.isAvailable {
                        Button(T("drape.camera")) { showCamera = true }.buttonStyle(InkButtonStyle())
                        Button(T("drape.pick")) { showPicker = true }.linkText()
                    } else {
                        Button(T("drape.pick")) { showPicker = true }.buttonStyle(InkButtonStyle())
                    }
                } else {
                    Button(T("test.start"), action: start).buttonStyle(InkButtonStyle())
                    Button(T("drape.change")) { showPicker = true }.linkText()
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func start() {
        test = DrapeTest()
        result = nil
        withAnimation { isRunning = true }
    }

    // MARK: Ein Paar

    private func running(_ pair: ClothPair) -> some View {
        GeometryReader { proxy in
            let whole = proxy.size.height + proxy.safeAreaInsets.top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Eigene Zeile über den Gesichtern: Stand, Kreuz und Schild stehen sich nicht im Weg.
                    progress.frame(height: 44).padding(.bottom, Self.headerHeight - 44)
                    stage(pair, size: CGSize(width: proxy.size.width, height: max(300, whole * 0.6 - Self.headerHeight)))
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("test.question")).sectionText().fixedSize(horizontal: false, vertical: true)
                        Text(T("test.tap")).bodyText(Ink.quiet).fixedSize(horizontal: false, vertical: true)
                        Button(T("test.same")) { answer(nil) }.buttonStyle(QuietButtonStyle()).padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 20)
                    .padding(.bottom, 12)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private static let headerHeight: CGFloat = 54

    /// Jedes der beiden Gesichter ist ein Knopf.
    private func stage(_ pair: ClothPair, size: CGSize) -> some View {
        // Das Schild steht in der Zeile darüber, so füllen die Gesichter die Fläche.
        FaceTwice(photo: photo, face: face, colors: pair.cloths, size: size, tagTop: nil, headroom: 12)
            .overlay {
                HStack(spacing: 2) {
                    ForEach(0..<2, id: \.self) { side($0) }
                }
            }
    }

    private func side(_ index: Int) -> some View {
        Button { answer(index) } label: {
            Color.clear
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .bottom) { chooseLabel }
                .contentShape(Rectangle())
        }
        .buttonStyle(ClothSideStyle())
        .accessibilityLabel("\(T("test.cloth", index + 1)). \(T("test.choose"))")
    }

    private var chooseLabel: some View {
        Text(T("test.choose"))
            .font(Face.font(17, .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(Color(hex: 0x16161A))
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Color.white, in: Capsule())
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Zurück, Stand und bei einem Beispielbild dessen Schild.
    private var progress: some View {
        HStack(spacing: 6) {
            if test.index > 0 {
                Button {
                    Haptics.tick()
                    test.back()
                } label: {
                    Image(systemName: "chevron.left").font(.system(size: 15, weight: .semibold)).frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("test.back"))
            }
            Text(T("test.progress", test.index + 1, DrapeTest.pairs.count)).monospacedDigit()
            if photo == nil { SampleTag().padding(.leading, 6) }
        }
        .font(Face.font(15, .medium, relativeTo: .subheadline))
        .foregroundStyle(Ink.text)
        .padding(.leading, test.index > 0 ? Ink.margin - 14 : Ink.margin)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func answer(_ cloth: Int?) {
        Haptics.tap()
        test.answer(cloth)
        if test.isDone {
            let new = test.result()
            new.save()
            withAnimation { result = new }
            Haptics.success()
        }
    }

    // MARK: Ergebnis

    private func outcome(_ result: DrapeTestResult) -> some View {
        let types = result.types
        return ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 14) {
                    if !types.isEmpty { fans(types) }
                    Text(result.title).heroText(38).padding(.top, 8)
                    if types.isEmpty {
                        Text(T("test.result.none.d")).bodyText()
                    } else if let currentType {
                        Text(types.contains(currentType) ? T("test.match") : T("test.differs", currentType.title)).bodyText()
                    }
                }
                axes(result)
                Text(T("test.note")).quietText(14)
                Button(T("test.again"), action: start).linkText()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 64)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { buttons(types) }.dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func fans(_ types: [SeasonType]) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(types) { StripRail(colors: $0.railOrder, height: 200, showsNames: types.count == 1, rolls: true) }
        }
        .frame(maxWidth: 460)
        .frame(maxWidth: .infinity)
    }

    private func axes(_ result: DrapeTestResult) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            axis(T("trait.undertone"), T("trait.cool"), T("trait.warm"), result.warmth,
                 ["undertone.cool", "undertone.neutral", "undertone.warm"])
            axis(T("trait.depth"), T("trait.light"), T("trait.deep"), -result.depth,
                 ["depth.light", "depth.medium", "depth.deep"])
            axis(T("trait.chroma"), T("trait.soft"), T("trait.bright"), result.chroma,
                 ["chroma.soft", "chroma.medium", "chroma.bright"])
        }
    }

    private func axis(_ title: String, _ left: String, _ right: String, _ score: Int, _ words: [String]) -> some View {
        let word = score < 0 ? words[0] : score > 0 ? words[2] : words[1]
        let position = 0.5 + Double(score) / 6.0 * 0.88
        return TraitScale(title: title, left: left, right: right, position: position, value: T(word))
    }

    @ViewBuilder
    private func buttons(_ types: [SeasonType]) -> some View {
        if let currentType, types.isEmpty || types.contains(currentType) {
            Button(T("test.done")) { finish() }.buttonStyle(InkButtonStyle())
        } else if types.isEmpty {
            Button(T("test.done")) { finish() }.buttonStyle(InkButtonStyle())
        } else if currentType == nil {
            // Noch kein Typ: übernehmen ist der Hauptweg.
            ForEach(types) { type in
                Button(T("test.adopt", type.title)) { adopt(type) }.buttonStyle(InkButtonStyle())
            }
        } else {
            Button(T("test.done")) { finish() }.buttonStyle(InkButtonStyle())
            ForEach(types) { type in
                Button(T("test.adopt", type.title)) { adopt(type) }.linkText()
            }
        }
    }

    private func finish() {
        onFinish(newPhoto)
        dismiss()
    }

    private func adopt(_ type: SeasonType) {
        Haptics.success()
        onAdopt(type, newPhoto)
        dismiss()
    }

    /// Nur für Bildschirmfotos: `-shotTest pair` zeigt das vierte Paar, `result` das Ergebnis.
    private func showForScreenshot() {
        switch UserDefaults.standard.string(forKey: "shotTest") {
        case "pair":
            [0, 1, nil].forEach { test.answer($0) }
            isRunning = true
        case "result":
            result = DrapeTestResult(date: .now, warmth: 1, depth: 0, chroma: -3)
        default: break
        }
    }
}

/// Beim Antippen hellt sich die gewählte Hälfte kurz auf.
private struct ClothSideStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(Color.white.opacity(configuration.isPressed ? 0.25 : 0))
    }
}
