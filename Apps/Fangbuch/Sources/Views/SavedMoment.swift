import SwiftUI
import PhotoCore

/// Der Moment nach dem Speichern: Der ganze Bildschirm gehört dem Fang. Beim Rekord liegt der bisherige als Umriss darunter,
/// im selben Maßstab, damit man sieht, um wie viel der neue länger ist. Kein Konfetti.
struct SavedMoment: View {
    let image: UIImage
    let species: FishSpecies
    let name: String
    /// 0 = Länge unbekannt.
    let length: Double
    let measured: Bool
    let number: String
    /// „Ammersee · Wobbler · Zurückgesetzt“.
    let entry: String
    let isRecord: Bool
    let previous: SpeciesRecord?
    let shareCard: Image?
    let onNext: () -> Void
    let onDone: () -> Void

    /// Bisheriger Rekord einer Art aus gemessenen Fängen, sonst `nil` (reine Logik, getestet).
    static func previousRecord(of species: String, in catches: [Catch]) -> SpeciesRecord? {
        let key = CatchInsights.speciesKey(species)
        return CatchInsights.records(catches).first { $0.key == key && $0.longestMeasured }
    }

    /// Band für beide Fische.
    private var top: Double {
        TapeMath.heroMax(length: max(length, isRecord ? previous?.longestCm ?? 0 : 0))
    }

    private var beforeText: String? {
        guard isRecord, let previous else { return nil }
        let day = previous.longestDate.formatted(.dateTime.day().month(.wide).year().locale(FangLanguage.locale)).glued
        return T("saved.before", CatchInsights.cm(previous.longestCm).glued, day)
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {
                    FangStyle.photoBackdrop
                        .frame(height: min(max(geo.size.height * 0.36, 200), 320))
                        .overlay { Image(uiImage: image).resizable().scaledToFill() }
                        .clipped()
                        .accessibilityHidden(true)
                    MeasureTape(top: top, length: length > 0 ? length : nil, range: nil, minSize: 0)
                    water
                }
                .frame(minHeight: geo.size.height, alignment: .top)
                .background(FangStyle.waterDeep)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            VStack(spacing: 0) {
                FangStyle.paper
                FangStyle.waterDeep
            }
            .ignoresSafeArea()
        }
        .fangTopBar(line: false)
    }

    private var water: some View {
        VStack(alignment: .leading, spacing: 0) {
            if length > 0 {
                FishOnTape(species: species, length: length, top: top, look: measured ? .solid : .outline)
            }
            if isRecord, let previous {
                FishOnTape(species: species, length: previous.longestCm, top: top, look: .outline)
                    .opacity(0.75)
                    .padding(.top, 10)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(number)
                        .font(FangStyle.display(80, relativeTo: .largeTitle))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    if length > 0 { Text(T("table.cm")).font(FangStyle.text(.title3, bold: true)) }
                }
                Text(name)
                    .font(FangStyle.display(28, relativeTo: .title))
                    .wholeWords(name, lines: 3)
                    .accessibilityAddTraits(.isHeader)
                Text(isRecord ? T("result.saved.record") : T("result.saved"))
                    .font(FangStyle.text(.body, bold: true))
                    .fixedSize(horizontal: false, vertical: true)
                Text(beforeText ?? entry)
                    .font(FangStyle.text(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 14)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 28)
            buttons
        }
        .foregroundStyle(FangStyle.onWater)
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 20)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WaterFill())
    }

    private var buttons: some View {
        VStack(spacing: 4) {
            Button(T("result.done"), action: onDone)
                .buttonStyle(FangWaterButtonStyle())
            FangStack(spacing: 8) {
                if let shareCard {
                    ShareLink(item: shareCard, preview: SharePreview(name, image: shareCard)) {
                        Text(T("result.shareCard"))
                    }
                    .buttonStyle(FangWaterLinkStyle())
                }
                Button(T("result.next"), action: onNext)
                    .buttonStyle(FangWaterLinkStyle())
            }
        }
    }
}
