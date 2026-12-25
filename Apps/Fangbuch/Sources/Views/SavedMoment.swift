import SwiftUI
import PhotoCore

/// Der Moment nach dem Speichern: Der ganze Bildschirm gehört dem Fang. Beim Rekord liegt der bisherige als Umriss darunter, im selben
/// Maßstab, und die Tönung zeigt, um wie viel der neue länger ist. Kein Konfetti.
struct SavedMoment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Freigestellt; `nil` = es gibt nur das Foto.
    let picture: FishPicture?
    let photo: UIImage
    let species: FishSpecies
    let name: String
    /// 0 = Länge unbekannt.
    let length: Double
    let measured: Bool
    let isRecord: Bool
    /// Erster gemessener Fang dieser Art.
    let isFirst: Bool
    let previous: SpeciesRecord?
    let shareCard: Image?
    let onNext: () -> Void
    let onDone: () -> Void

    @State private var progress = 1.0
    @State private var started = false

    /// Bisheriger Rekord einer Art aus gemessenen Fängen, sonst `nil` (reine Logik, getestet).
    static func previousRecord(of species: String, in catches: [Catch]) -> SpeciesRecord? {
        let key = CatchInsights.speciesKey(species)
        return CatchInsights.records(catches).first { $0.key == key && $0.longestMeasured }
    }

    /// Der geschlagene Rekord, nur wenn dieser Fang ihn wirklich schlägt.
    private var beaten: SpeciesRecord? { isRecord ? previous : nil }
    private var top: Double { TapeMath.top(length: length) }

    var body: some View {
        FangActionPage {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer()
                    FangLink(title: T("result.next"), action: onNext)
                }
                .padding(.horizontal, FangStyle.gutter)
                stage
                words
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 28)
            }
        } actions: {
            Button(T("result.done"), action: onDone).buttonStyle(FangPrimaryButtonStyle())
            if let shareCard {
                ShareLink(item: shareCard, preview: SharePreview(name, image: shareCard)) { Text(T("detail.share")) }
                    .buttonStyle(FangTextButtonStyle())
            }
        } more: {
            EmptyView()
        }
        .task { await unroll() }
    }

    // MARK: Bild

    @ViewBuilder private var stage: some View {
        if length > 0, picture != nil || beaten != nil {
            VStack(alignment: .leading, spacing: 0) {
                FishAtTape(picture: picture ?? .drawing(.of(species)), length: length, top: top, progress: progress)
                if let beaten {
                    FishOnTape(picture: .outline(.of(species)), length: beaten.longestCm, top: top)
                        .padding(.top, 22)
                    Text(before(beaten))
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.top, 10)
                }
            }
            .background { GeometryReader { geo in gain(geo.size) } }
        } else {
            Color.clear
                .frame(height: 260)
                .frame(maxWidth: .infinity)
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .clipped()
                .accessibilityHidden(true)
        }
    }

    /// Tönung zwischen dem alten und dem neuen Schwanzende.
    @ViewBuilder private func gain(_ size: CGSize) -> some View {
        if let beaten {
            let inner = size.width - FangStyle.gutter * 2
            let left = inner * CGFloat(TapeMath.position(beaten.longestCm, max: top))
            let right = inner * CGFloat(TapeMath.position(length, max: top))
            Rectangle().fill(FangStyle.petrolSoft)
                .frame(width: max(right - left, 0) * CGFloat(progress), height: max(size.height - MeasureTape.height, 0))
                .offset(x: FangStyle.gutter + left, y: MeasureTape.height)
                .accessibilityHidden(true)
        }
    }

    // MARK: Worte

    private var words: some View {
        let large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            if let beaten {
                CountingNumber(value: (length - beaten.longestCm) * progress, size: large ? 68 : 88)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("+" + CatchInsights.cm(length - beaten.longestCm))
            } else if length > 0 {
                BigNumber(number: CatchTable.cmText(lengthCm: length, measured: measured), unit: T("table.cm"), size: large ? 68 : 88)
            }
            Text(headline)
                .font(FangStyle.font(28, .semibold))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(headline, lines: 3)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 14)
            Text(detail)
                .font(FangStyle.font(17))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headline: String {
        if isRecord { return T("saved.record", name) }
        return isFirst ? T("saved.first", name) : name
    }

    private var detail: String {
        measured && length > 0 ? T("saved.measured", CatchInsights.cm(length).glued) : T("result.saved")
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
        BigNumber(number: "+" + Self.text(value), unit: T("table.cm"), size: size, tint: FangStyle.chartreuse)
    }

    /// Auf halbe Zentimeter wie überall (reine Logik, getestet).
    static func text(_ value: Double) -> String {
        value > 0 ? CatchTable.cmText(lengthCm: value, measured: true) : 0.0.whole
    }
}
