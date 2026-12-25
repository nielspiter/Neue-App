import SwiftUI
import PhotoCore

/// Tücher-Test: neun Mal zwei Tücher nacheinander unter dem eigenen Gesicht. Der Mensch entscheidet, die App zählt.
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
    /// Welches Tuch gerade unter dem Kinn liegt (0 oder 1).
    @State private var shown = 0
    @State private var photo: UIImage?
    @State private var newPhoto: UIImage?
    @State private var face: FaceSpot?
    @State private var showPicker = false
    @State private var showCamera = false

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
            CloseButton {
                onFinish(newPhoto)
                dismiss()
            }
            .padding(.trailing, 14)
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
                HStack(alignment: .top, spacing: 8) {
                    SwatchFace(color: DrapeTest.pairs[3].minus).frame(height: 230)
                    SwatchFace(color: DrapeTest.pairs[3].plus).frame(height: 200)
                }
                .accessibilityHidden(true)
                Text(T("test.title")).heroText().padding(.top, 12)
                Text(T("test.intro")).bodyText()
                Text(photo == nil ? T("test.photo") : T("test.tip")).bodyText(Ink.quiet)
                Text(T("drape.local")).quietText(14)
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
        shown = 0
        withAnimation { isRunning = true }
    }

    // MARK: Ein Paar

    private func running(_ pair: ClothPair) -> some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    stage(pair, size: CGSize(width: proxy.size.width, height: max(300, (proxy.size.height + proxy.safeAreaInsets.top) * 0.56)))
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("test.question")).sectionText().fixedSize(horizontal: false, vertical: true)
                        cloths(pair)
                        Button(T("test.choose")) { answer(shown) }.buttonStyle(InkButtonStyle())
                        Button(T("test.same")) { answer(nil) }.linkText().frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .topLeading) { progress }
    }

    private func stage(_ pair: ClothPair, size: CGSize) -> some View {
        DrapeStage(photo: photo, face: face, size: size, color: pair.cloths[shown], label: T("test.cloth", shown + 1))
            .contentShape(Rectangle())
            // Antippen wechselt das Tuch an derselben Stelle: So sieht man den Unterschied am besten.
            .onTapGesture { turn(to: 1 - shown) }
    }

    /// Zurück und Stand auf einem hellen Schild, damit beides auf jedem Foto lesbar ist.
    private var progress: some View {
        HStack(spacing: 6) {
            if test.index > 0 {
                Button {
                    Haptics.tick()
                    test.back()
                    shown = 0
                } label: {
                    Image(systemName: "chevron.left").font(.system(size: 15, weight: .semibold)).frame(width: 32, height: 44)
                }
                .accessibilityLabel(T("test.back"))
            }
            Text(T("test.progress", test.index + 1, DrapeTest.pairs.count)).monospacedDigit()
        }
        .font(Face.font(15, .medium, relativeTo: .subheadline))
        .foregroundStyle(Ink.text)
        .padding(.leading, test.index > 0 ? 4 : 14)
        .padding(.trailing, 14)
        .frame(minHeight: 36)
        .background(Ink.ground.opacity(0.92), in: Capsule())
        .padding(.leading, Ink.margin - 6)
        .padding(.top, 4)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func cloths(_ pair: ClothPair) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<2, id: \.self) { index in
                Button { turn(to: index) } label: {
                    SwatchFace(color: pair.cloths[index])
                        .frame(height: index == shown ? 92 : 72)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("test.cloth", index + 1))
                .accessibilityAddTraits(index == shown ? [.isSelected] : [])
            }
        }
        .frame(height: 92, alignment: .bottom)
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: shown)
    }

    private func turn(to index: Int) {
        guard index != shown else { return }
        Haptics.tick()
        shown = index
    }

    private func answer(_ cloth: Int?) {
        Haptics.tap()
        test.answer(cloth)
        shown = 0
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
            shown = 1
            isRunning = true
        case "result":
            result = DrapeTestResult(date: .now, warmth: -1, depth: 0, chroma: -3)
        default: break
        }
    }
}
