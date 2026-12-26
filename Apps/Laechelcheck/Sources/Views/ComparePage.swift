import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Vergleich: das neueste Foto gegen das erste oder das vorige, dazu Kurve, Bilanz der Aufhellung und ein Bild zum Teilen.
struct ComparePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var isAgainstFirst = true
    @State private var isSlider = false
    @State private var split = 0.5
    @State private var shareImage: Image?

    /// Neueste zuerst, nur vergleichbare Fotos (Messlatte Nr. 37).
    private var comparable: [SmileCheck] { TrendSet.comparable(checks) }

    private var pair: (before: SmileCheck, after: SmileCheck)? {
        let list = comparable
        guard list.count >= 2, let first = list.last else { return nil }
        return (isAgainstFirst ? first : list[1], list[0])
    }

    private func trend(_ before: SmileCheck, _ after: SmileCheck) -> ShadeTrend {
        ShadeTrend.between(previous: before.stage, previousQuality: before.comparability,
                           current: after.stage, currentQuality: after.comparability)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let pair { comparison(before: pair.before, after: pair.after) }
                ChartSection(checks: checks)
                if let balance = WhiteningPlan.balance(checks: checks, since: WhiteningPlan.start) { whitening(balance) }
            }
            .padding(.horizontal, Smile.margin)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(Smile.page.ignoresSafeArea())
        .navigationTitle(T("history.compare"))
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func comparison(before: SmileCheck, after: SmileCheck) -> some View {
        let change = trend(before, after)
        let story = SmileStory.against(change, date: before.date)
        Picker(T("history.compare"), selection: $isAgainstFirst) {
            Text(T("history.compare.first")).tag(true)
            Text(T("history.compare.previous")).tag(false)
        }
        .pickerStyle(.segmented)
        TitleBlock(title: story.title, detail: story.detail)
        Group {
            if isSlider {
                SliderCompare(before: before, after: after, split: $split)
            } else {
                VStack(spacing: 0) {
                    CheckStrip(check: before, height: 182)
                    CheckStrip(check: after, height: 182)
                }
            }
        }
        .padding(.horizontal, -Smile.margin)
        ShadeFields(before: before.shadeSide, after: after.shadeSide)
            .padding(.horizontal, -Smile.margin)
            // Stößt an die Fotos an; unter dem Regler stehen erst die Daten.
            .padding(.top, isSlider || typeSize.isAccessibilitySize ? 0 : -20)
        Picker(T("history.view"), selection: $isSlider) {
            Text(T("history.view.side")).tag(false)
            Text(T("history.view.slider")).tag(true)
        }
        .pickerStyle(.segmented)
        Fact(title: change.detail, detail: T("source.trend"))
        shareButton
            .task(id: [before.id, after.id]) { shareImage = await ShareCard.image(before: before, after: after, title: story.title) }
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
            Fact(title: change.detail, detail: WhiteningPlan.method.expectation)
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

/// Beide Fotos übereinander, gleich ausgeschnitten: Der Regler schiebt die Grenze zwischen altem (links) und neuem Foto.
private struct SliderCompare: View {
    let before: SmileCheck
    let after: SmileCheck
    @Binding var split: Double
    @State private var old: SmilePicture?
    @State private var new: SmilePicture?

    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .leading) {
                SmileStrip(picture: new, height: 260)
                SmileStrip(picture: old, height: 260)
                    .mask(alignment: .leading) {
                        GeometryReader { geo in Rectangle().frame(width: geo.size.width * split) }
                    }
                GeometryReader { geo in
                    Color.white.frame(width: 2).offset(x: geo.size.width * split - 1)
                }
            }
            .frame(height: 260)
            .accessibilityHidden(true)
            VStack(spacing: 4) {
                Slider(value: $split, in: 0...1)
                    .tint(Smile.accent)
                    .accessibilityLabel(T("history.view.slider"))
                HStack {
                    Text(Day.short(before.date))
                    Spacer()
                    Text(Day.short(after.date))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Smile.ink)
            }
            .padding(.horizontal, Smile.margin)
        }
        .task(id: [before.id, after.id]) {
            old = await SmileAlbum.picture(before.id.uuidString, data: before.photo)
            new = await SmileAlbum.picture(after.id.uuidString, data: after.photo)
        }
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
        let old = await side(before)
        let new = await side(after)
        let renderer = ImageRenderer(content: ShareCard(before: old, after: new, title: title))
        renderer.scale = 3
        return renderer.uiImage.map { Image(uiImage: $0) }
    }

    @MainActor
    private static func side(_ check: SmileCheck) async -> Side {
        Side(picture: await SmileAlbum.picture(check.id.uuidString, data: check.photo), date: Day.short(check.date),
             range: T("strip.a11y.range", check.lowStage, check.highStage))
    }
}
