import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Vergleich: das neueste Foto gegen das erste oder das vorige, dazu Kurve, Bilanz der Aufhellung und ein Bild zum Teilen.
struct ComparePage: View {
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var isAgainstFirst = true
    /// Hauptansicht ist der Regler; „Untereinander“ steht oben rechts.
    @State private var isSlider = true
    /// Beim ersten Blick teilt der Regler den Mund in der Mitte (siehe `StripCrop.mouthX`).
    @State private var split = 0.64
    @State private var shareImage: Image?

    /// Neueste zuerst, nur vergleichbare Fotos (Messlatte Nr. 37).
    private var comparable: [SmileCheck] { TrendSet.comparable(checks) }

    private var pair: (before: SmileCheck, after: SmileCheck)? {
        let list = comparable
        guard list.count >= 2, let first = SmileStory.start(list) else { return nil }
        return (isAgainstFirst ? first : list[1], list[0])
    }

    var body: some View {
        ScreenReader {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let pair, let result = SmileStory.compared(comparable, isAgainstFirst: isAgainstFirst) {
                        comparison(before: pair.before, after: pair.after, story: result.story, reason: result.reason)
                    }
                    ChartSection(checks: checks)
                    if let balance = WhiteningPlan.balance(checks: checks, since: WhiteningPlan.start) { whitening(balance) }
                }
                .padding(.horizontal, Smile.margin)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
        }
        .background(Smile.page.ignoresSafeArea())
        .navigationTitle(T("history.compare"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if pair != nil {
                    Button(isSlider ? T("history.view.side") : T("history.view.slider")) {
                        Haptics.tick()
                        isSlider.toggle()
                    }
                    .tint(Smile.accent)
                }
            }
        }
    }

    @ViewBuilder
    private func comparison(before: SmileCheck, after: SmileCheck, story: SmileStory, reason: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker(T("history.compare"), selection: $isAgainstFirst) {
                Text(T("history.compare.first")).tag(true)
                Text(T("history.compare.previous")).tag(false)
            }
            .pickerStyle(.segmented)
            TitleBlock(title: story.title, detail: story.detail)
            photos(before: before, after: after)
            SharedLadder(before: before.shadeSide, after: after.shadeSide)
        }
        .padding(.bottom, 12)
        // Die Erklärung beginnt erst beim Rollen, statt halb hinter der Menüleiste zu stehen.
        .firstScreen()
        Fact(title: reason, detail: ShadeTrend.rule)
        shareButton
            .task(id: [before.id, after.id]) {
                // Nach dem Umschalten nie noch das Bild des anderen Paares teilen.
                shareImage = nil
                let made = await ShareCard.image(before: before, after: after, title: story.title)
                if !Task.isCancelled { shareImage = made }
            }
    }

    @ViewBuilder
    private func photos(before: SmileCheck, after: SmileCheck) -> some View {
        if isSlider {
            SliderCompare(before: before, after: after, split: $split)
        } else {
            VStack(spacing: 0) {
                CheckStrip(check: before, height: 150)
                CheckStrip(check: after, height: 150)
            }
            .padding(.horizontal, -Smile.margin)
        }
    }

    /// Bild zum Teilen, z. B. für die Praxis. Entsteht nur auf dem iPhone.
    private var shareButton: some View {
        ZStack {
            if let shareImage {
                ShareLink(item: shareImage, preview: SharePreview(T("history.share.title"), image: shareImage)) {
                    HStack(spacing: 10) {
                        Image(systemName: "square.and.arrow.up").accessibilityHidden(true)
                        Text(T("history.share"))
                    }
                }
                .buttonStyle(PillStyle(.soft))
            } else {
                Color.clear
            }
        }
        .frame(minHeight: 54)
    }

    private func whitening(_ change: ShadeTrend) -> some View {
        PageSection(T("history.balance")) {
            Fact(title: change.title, detail: T("history.balance.since", WhiteningPlan.method.title, Day.long(WhiteningPlan.start ?? .now)))
            Fact(title: change.verdict, detail: WhiteningPlan.method.expectation)
        }
    }
}

/// Oben = heller. Die Spanne je Foto als senkrechter Strich, gut vergleichbare Fotos als große Punkte.
private struct ChartSection: View {
    let checks: [SmileCheck]

    private var oldestFirst: [SmileCheck] { checks.sorted { $0.date < $1.date } }

    var body: some View {
        PageSection(T("history.chart")) {
            Chart {
                ForEach(oldestFirst) { check in
                    if check.countsInTrend {
                        RuleMark(
                            x: .value(T("history.axis.date"), check.date),
                            yStart: .value(T("history.axis.brightness"), 17 - check.highStage),
                            yEnd: .value(T("history.axis.brightness"), 17 - check.lowStage)
                        )
                        .foregroundStyle(Smile.accent.opacity(0.2))
                        .lineStyle(StrokeStyle(lineWidth: 8, lineCap: .round))
                        LineMark(x: .value(T("history.axis.date"), check.date), y: .value(T("history.axis.brightness"), 17 - check.stage))
                            .foregroundStyle(Smile.accent)
                        PointMark(x: .value(T("history.axis.date"), check.date), y: .value(T("history.axis.brightness"), 17 - check.stage))
                            .foregroundStyle(Smile.accent)
                            .symbolSize(check.comparability == .good ? 90 : 45)
                    } else {
                        // Kaum vergleichbar: nur ein grauer Punkt unten am Rand, kein Wert auf der Kurve.
                        PointMark(x: .value(T("history.axis.date"), check.date), y: .value(T("history.axis.brightness"), 1))
                            .foregroundStyle(Smile.quiet)
                            .symbolSize(40)
                    }
                }
            }
            .chartYScale(domain: 1...16)
            // Der letzte Punkt bleibt frei von der Beschriftung am Rand.
            .chartXScale(range: .plotDimension(padding: 14))
            .chartYAxis {
                AxisMarks(values: [1, 8, 16]) { value in
                    AxisGridLine()
                    AxisValueLabel { Text(axisLabel(value.as(Int.self) ?? 8)) }
                }
            }
            .frame(height: 200)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("history.chart.a11y", TrendSet.comparable(checks).count))
            Text(T("history.chart.footer")).font(.footnote).foregroundStyle(Smile.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func axisLabel(_ value: Int) -> String {
        if value >= 16 { return T("ladder.light") }
        return value <= 1 ? T("ladder.dark") : ""
    }
}

/// Beide Fotos übereinander, die Münder rechnerisch deckungsgleich (`PairPlacement`): Der Regler schiebt die Grenze zwischen
/// früherem (links) und neuem Foto. Datum und Stufe stehen direkt darunter auf derselben Seite.
private struct SliderCompare: View {
    let before: SmileCheck
    let after: SmileCheck
    @Binding var split: Double
    @State private var old: SmilePicture?
    @State private var new: SmilePicture?

    var body: some View {
        if !before.isGone, !after.isGone { compare }
    }

    private var compare: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in pair(geo.size) }
                .frame(height: 240)
                .background(Smile.soft)
                .clipped()
                .padding(.horizontal, -Smile.margin)
                .accessibilityHidden(true)
            Slider(value: $split, in: 0...1)
                .tint(Smile.accent)
                .accessibilityLabel(T("history.view.slider"))
        }
        .task(id: [before.id, after.id]) {
            guard !before.isGone else { return }
            old = await SmileAlbum.picture(before.id.uuidString, data: before.photo)
            guard !after.isGone else { return }
            new = await SmileAlbum.picture(after.id.uuidString, data: after.photo)
        }
    }

    @ViewBuilder
    private func pair(_ size: CGSize) -> some View {
        if let old, let new, !before.isGone, !after.isGone {
            let place = PairPlacement(old: old, new: new, strip: size)
            let edge = size.width * CGFloat(split)
            ZStack(alignment: .topLeading) {
                photo(new, size: place.newSize, transform: place.new)
                photo(old, size: place.oldSize, transform: place.old)
                    .mask(alignment: .leading) { Rectangle().frame(width: edge) }
                Color.white.frame(width: 2).offset(x: edge - 1)
            }
            .frame(width: size.width, height: size.height)
            .overlay(alignment: .bottomLeading) { if split > 0.3 { tag(before.date) } }
            .overlay(alignment: .bottomTrailing) { if split < 0.7 { tag(after.date) } }
        }
    }

    /// Datum auf der Seite des Reglers, zu der es gehört; schiebt der Regler sie fast zu, entfällt es.
    private func tag(_ date: Date) -> some View {
        Text(Day.short(date)).font(.footnote.weight(.semibold)).foregroundStyle(.black)
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(12)
    }

    /// Das Foto füllt genau den Streifen; was übersteht, ist abgeschnitten.
    private func photo(_ picture: SmilePicture, size: CGSize, transform: CGAffineTransform) -> some View {
        Color.clear
            .overlay(alignment: .topLeading) {
                Image(uiImage: picture.image)
                    .resizable()
                    .frame(width: size.width, height: size.height)
                    .scaleEffect(x: picture.look.isMirrored ? -1 : 1, y: 1)
                    .transformEffect(transform)
            }
            .clipped()
    }
}

/// Bild zum Teilen: zwei Streifen mit Datum und Spanne, darunter das ehrliche Ergebnis und der Hinweis „Handyfoto“.
struct ShareCard: View {
    struct Side {
        let picture: SmilePicture?
        let date: String
        let range: String
    }

    let before: Side
    let after: Side
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            strip(before)
            strip(after)
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.title2.weight(.semibold)).foregroundStyle(Color(hex: 0x17151A))
                Text(T("history.share.footer")).font(.footnote).foregroundStyle(Color(hex: 0x66636E))
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Smile.margin)
        }
        .frame(width: 393)
        .background(Color.white)
        .environment(\.colorScheme, .light)
        .environment(\.dynamicTypeSize, .large)
    }

    private func strip(_ side: Side) -> some View {
        SmileStrip(picture: side.picture, height: 182, label: side.date, note: side.range)
    }

    @MainActor
    static func image(before: SmileCheck, after: SmileCheck, title: String) async -> Image? {
        guard let old = await side(before), let new = await side(after) else { return nil }
        let renderer = ImageRenderer(content: ShareCard(before: old, after: new, title: title))
        renderer.scale = 3
        return renderer.uiImage.map { Image(uiImage: $0) }
    }

    @MainActor
    private static func side(_ check: SmileCheck) async -> Side? {
        guard !check.isGone else { return nil }
        // Vor dem Warten lesen: Währenddessen kann das Foto gelöscht werden.
        let date = Day.short(check.date), range = T("strip.a11y.range", check.lowStage, check.highStage)
        return Side(picture: await SmileAlbum.picture(check.id.uuidString, data: check.photo), date: date, range: range)
    }
}
