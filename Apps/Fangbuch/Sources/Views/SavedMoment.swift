import SwiftUI
import PhotoCore

/// Der Moment nach dem Speichern: Der ganze Bildschirm gehört dem Fang. Beim Rekord hängt er groß am Lineal, und das Band zwischen
/// alter und neuer Länge zeigt, um wie viel er länger ist. Ohne Rekord steht das eigene Foto da. Kein Konfetti.
struct SavedMoment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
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
    /// Höhe der Seite: Auf kleinen iPhones ist das Lineal kürzer, damit Titel und Knöpfe ohne Rollen dastehen.
    @State private var pageHeight: CGFloat = 760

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
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { pageHeight = geo.size.height }
                    .onChange(of: geo.size.height) { _, new in pageHeight = new }
            }
        }
        .task { await unroll() }
    }

    // MARK: Bild

    @ViewBuilder private var stage: some View {
        if length > 0, let beaten {
            GeometryReader { geo in versus(.drawing(.of(species)), beaten, room: geo.size.width) }
                // Unter der Latte Platz für die Zahl: Sie steht unter der Längenlinie und reicht tiefer als das Lineal.
                .frame(height: stageHeight + HangMath.zero + HangingScale.foot + (typeSize.isAccessibilitySize ? 80 : 44))
        } else {
            Color.clear
                .frame(height: 260)
                .frame(maxWidth: .infinity)
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .clipped()
                .accessibilityHidden(true)
        }
    }

    private var stageHeight: CGFloat {
        if typeSize.isAccessibilitySize { return 240 }
        return pageHeight < 740 ? 320 : 420
    }

    /// Der neue Rekord am Lineal. Das Band reicht von der alten zur neuen Länge; darüber steht die alte, darin der Zuwachs, darunter die neue.
    private func versus(_ own: FishPicture, _ beaten: SpeciesRecord, room: CGFloat) -> some View {
        let top = TapeMath.top(length: length)
        // Rechts bleiben 110 Punkte für die Worte.
        let tall = HangMath.height(most: stageHeight, ratio: own.ratio, share: TapeMath.position(length, max: top),
                                   widest: room - HangMath.fish - FangStyle.gutter - 110)
        let scale = tall / CGFloat(top)
        let left = HangMath.edge(length: length, scale: scale, ratio: own.ratio) + 10
        let from = HangMath.zero + CGFloat(beaten.longestCm) * scale
        let end = HangMath.zero + CGFloat(length) * scale
        // So hoch muss das Band sein, damit der Zuwachs darin steht; sonst steht er neben der neuen Länge.
        let fits = end - from >= (typeSize.isAccessibilitySize ? 60 : 34)
        return ZStack(alignment: .topLeading) {
            HangingScale(top: top, scale: scale, range: beaten.longestCm...length)
            line(FangStyle.tick, at: from)
            line(FangStyle.ink, at: end)
            HungFish(picture: own, length: CGFloat(length) * scale, progress: progress).offset(x: HangMath.fish, y: HangMath.zero)
            Group {
                before(beaten)
                    .frame(height: max(from - 4, 1), alignment: .bottomTrailing)
                if fits {
                    CountingNumber(value: (length - beaten.longestCm) * progress, size: 28)
                        .frame(height: end - from)
                        .offset(y: from)
                }
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    if !fits { CountingNumber(value: (length - beaten.longestCm) * progress, size: 28) }
                    BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: 76).layoutPriority(1)
                }
                .offset(y: end - 4)
            }
            .frame(width: max(room - left - FangStyle.gutter, 0), alignment: .trailing)
            .offset(x: left)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("board.a11y.length", CatchInsights.cm(length)) + ", +" + CatchInsights.cm(length - beaten.longestCm)
            + ", " + T("saved.before.short", CatchInsights.cm(beaten.longestCm)))
    }

    /// „Bisher 31 cm“, darunter der Tag. Neben dem Fisch ist der Platz fest, darum wächst die Schrift hier nur begrenzt.
    private func before(_ record: SpeciesRecord) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(T("saved.before.short", CatchInsights.cm(record.longestCm).glued))
                .font(FangStyle.font(15, .semibold))
                .foregroundStyle(FangStyle.ink)
            Text(dayText(record)).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func line(_ color: Color, at y: CGFloat) -> some View {
        Rectangle().fill(color).frame(height: 1)
            .padding(.leading, HangMath.tape)
            .padding(.trailing, FangStyle.gutter)
            .offset(y: y - 0.5)
    }

    // MARK: Worte

    private var words: some View {
        VStack(alignment: .leading, spacing: 0) {
            if length > 0, beaten == nil {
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
        case .measured: return T("saved.measured.short")
        case .estimated: return T("saved.estimated", label.text)
        case .none: return T("result.saved")
        }
    }

    /// „23. Mai“, im anderen Jahr mit Jahreszahl.
    private func dayText(_ record: SpeciesRecord) -> String {
        let sameYear = Calendar.current.isDate(record.longestDate, equalTo: FangClock.now, toGranularity: .year)
        var style = Date.FormatStyle.dateTime.day().month(.wide)
        if !sameYear { style = style.year() }
        return record.longestDate.formatted(style.locale(FangLanguage.locale))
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
