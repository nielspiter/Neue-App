import SwiftUI
import PhotoCore

/// Der Moment nach dem Speichern: Der ganze Bildschirm gehört dem Fang. Beim Rekord hängt der bisherige daneben, im selben
/// Maßstab, und das Band zeigt, um wie viel der neue länger ist. Kein Konfetti.
struct SavedMoment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Freigestellt; `nil` = es gibt nur das Foto.
    let picture: FishPicture?
    let photo: UIImage
    let species: FishSpecies
    let name: String
    let info: LengthInfo
    let isRecord: Bool
    /// Erster gemessener Fang dieser Art.
    let isFirst: Bool
    let previous: SpeciesRecord?
    let shareCard: Image?
    let onDone: () -> Void

    @State private var progress = 1.0
    @State private var started = false
    /// Der Zuwachs steht im Band.
    @State private var numberFits = true

    /// Bisheriger Rekord einer Art aus gemessenen Fängen, sonst `nil` (reine Logik, getestet).
    static func previousRecord(of species: String, in catches: [Catch]) -> SpeciesRecord? {
        let key = CatchInsights.speciesKey(species)
        return CatchInsights.records(catches).first { $0.key == key && $0.longestMeasured }
    }

    /// Der geschlagene Rekord, nur wenn dieser Fang ihn wirklich schlägt.
    private var beaten: SpeciesRecord? { isRecord ? previous : nil }
    private var length: Double { info.best ?? 0 }

    var body: some View {
        FangActionPage {
            VStack(alignment: .leading, spacing: 0) {
                stage.padding(.top, 12)
                words
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 14)
            }
        } actions: {
            Button(T("result.done"), action: onDone).buttonStyle(FangPrimaryButtonStyle())
            if let shareCard {
                ShareLink(item: shareCard, preview: SharePreview(name, image: shareCard)) { Text(T("detail.share")) }
                    .buttonStyle(FangOutlineButtonStyle())
                    .padding(.top, 10)
            }
        } more: {
            EmptyView()
        }
        .task { await unroll() }
    }

    // MARK: Bild

    @ViewBuilder private var stage: some View {
        let own = picture ?? .drawing(.of(species))
        if length > 0, let beaten {
            GeometryReader { geo in versus(own, beaten, room: geo.size.width) }
                .frame(height: stageHeight + HangMath.zero + HangingScale.foot)
        } else if length > 0, picture != nil {
            HangingHero(picture: own, info: info, height: stageHeight, numberSize: info.span == nil ? 88 : 44, progress: progress)
        } else {
            Color.clear
                .frame(height: 260)
                .frame(maxWidth: .infinity)
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .clipped()
                .accessibilityHidden(true)
        }
    }

    private var stageHeight: CGFloat { typeSize.isAccessibilitySize ? 240 : 364 }

    /// Neuer und bisheriger Rekord nebeneinander. Das Band liegt zwischen den beiden Schwanzenden, darin steht der Zuwachs.
    private func versus(_ own: FishPicture, _ beaten: SpeciesRecord, room: CGFloat) -> some View {
        let old = FishPicture.of(cutout: beaten.cutout, species: beaten.species)
        let top = TapeMath.top(length: length)
        // Beide Breiten zusammen, im Verhältnis zur Länge des neuen.
        let ratio = own.ratio + old.ratio * CGFloat(beaten.longestCm / length)
        let tall = HangMath.height(most: stageHeight, ratio: ratio, share: TapeMath.position(length, max: top),
                                   widest: room - HangMath.fish - 24)
        let scale = tall / CGFloat(top)
        let edge = HangMath.edge(length: length, scale: scale, ratio: own.ratio)
        let from = HangMath.zero + CGFloat(beaten.longestCm) * scale
        let gain = CGFloat(length - beaten.longestCm) * scale
        return ZStack(alignment: .topLeading) {
            HangingScale(top: top, scale: scale, range: beaten.longestCm...length)
            // Der geschlagene Rekord tritt als Umriss zurück, der neue Fisch trägt das Bild.
            FangStyle.fish
                .frame(width: CGFloat(beaten.longestCm) * scale * old.ratio, height: CGFloat(beaten.longestCm) * scale)
                .mask { HungFish(picture: old, length: CGFloat(beaten.longestCm) * scale) }
                .offset(x: edge + 12, y: HangMath.zero)
            HungFish(picture: own, length: CGFloat(length) * scale, progress: progress).offset(x: HangMath.fish, y: HangMath.zero)
            line(FangStyle.tick, at: from)
            line(FangStyle.ink, at: HangMath.zero + CGFloat(length) * scale)
            if gain >= Self.roomForNumber {
                CountingNumber(value: (length - beaten.longestCm) * progress, size: min(gain * 0.95, 56))
                    .frame(width: max(room - edge - 12 - FangStyle.gutter, 0), height: gain, alignment: .leading)
                    .offset(x: edge + 12, y: from)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("board.a11y.length", CatchInsights.cm(length)) + ", +" + CatchInsights.cm(length - beaten.longestCm))
        .onAppear { numberFits = gain >= Self.roomForNumber }
    }

    private func line(_ color: Color, at y: CGFloat) -> some View {
        Rectangle().fill(color).frame(height: 1).padding(.leading, HangMath.tape).offset(y: y - 0.5)
    }

    /// So hoch muss das Band sein, damit der Zuwachs darin steht; sonst steht er darunter.
    private static let roomForNumber: CGFloat = 26

    // MARK: Worte

    private var words: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let beaten, !numberFits {
                CountingNumber(value: (length - beaten.longestCm) * progress, size: 44).accessibilityHidden(true)
            } else if length > 0, picture == nil, beaten == nil {
                BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: typeSize.isAccessibilitySize ? 68 : 88)
            }
            Text(headline)
                .font(FangStyle.font(34, .semibold))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(headline, lines: 3)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(FangStyle.font(17))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            if let beaten {
                Text(before(beaten))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headline: String {
        if isRecord { return T("saved.record", name) }
        return isFirst ? T("saved.first", name) : name
    }

    private var detail: String {
        let label = LengthLabel(info)
        switch label.origin {
        case .measured: return T("saved.measured", label.text)
        case .estimated: return T("saved.estimated", label.text)
        case .none: return T("result.saved")
        }
    }

    /// „Bisher: 31 cm am 23. Mai“, im anderen Jahr mit Jahreszahl.
    private func before(_ record: SpeciesRecord) -> String {
        let sameYear = Calendar.current.isDate(record.longestDate, equalTo: FangClock.now, toGranularity: .year)
        var style = Date.FormatStyle.dateTime.day().month(.wide)
        if !sameYear { style = style.year() }
        let line = T("saved.before", CatchInsights.cm(record.longestCm).glued,
                     record.longestDate.formatted(style.locale(FangLanguage.locale)).glued)
        return CatchTable.list(line, record.water)
    }

    @MainActor
    private func unroll() async {
        guard !started else { return }
        started = true
        guard length > 0, !reduceMotion, !ScreenshotSupport.isRunning else {
            if isRecord { Haptics.success() }
            return
        }
        progress = 0
        // Ein Bild Pause, damit der Anfang bei 0 wirklich gezeichnet ist.
        try? await Task.sleep(for: .milliseconds(40))
        withAnimation(.easeOut(duration: TapeMath.duration)) { progress = 1 }
        try? await Task.sleep(for: .seconds(TapeMath.duration))
        if isRecord, !Task.isCancelled { Haptics.success() }
    }
}

/// „+5 cm“, zählt mit der Bewegung hoch.
struct CountingNumber: View, Animatable {
    var value: Double
    var size: CGFloat = 88

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        BigNumber(number: "+" + Self.text(value), unit: T("table.cm"), size: size)
    }

    /// Auf halbe Zentimeter wie überall (reine Logik, getestet).
    static func text(_ value: Double) -> String {
        value > 0 ? CatchTable.cmText(lengthCm: value, measured: true) : 0.0.whole
    }
}
