import SwiftUI
import SwiftData
import PhotoCore

/// Look: Make-up- und Haarfarben aus der Bestimmung, Schmuck, Kontrast-Regel und Grundregeln der Jahreszeit.
struct LookView: View {
    static let seenKey = "farbsaison.lookSeen"

    @Environment(\.theme) private var theme
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @AppStorage(LookView.seenKey) private var lookSeen = false
    @State private var shown: ShownColor?
    let onFaceScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let reading = readings.first {
                        intro(reading.type)
                        if let face = reading.analysis?.face, reading.analysis?.isUsableFace == true {
                            makeup(face)
                            hair(face)
                            rules(reading.type, contrast: face.contrast, metal: face.metal)
                        } else {
                            rules(reading.type, contrast: nil, metal: nil)
                            Card {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(T("look.manual")).font(theme.font(.subheadline))
                                    Button(T("look.manual.scan"), action: onFaceScan).buttonStyle(.secondary)
                                }
                            }
                        }
                    } else {
                        EmptyStateView(systemImage: "paintbrush.pointed", title: T("look.empty.title"),
                                       message: T("look.empty.body"), actionTitle: T("scan.button.face"), action: onFaceScan)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.look"))
            .onAppear { if !readings.isEmpty { lookSeen = true } }
            .fullScreenCover(item: $shown) { color in
                ColorShowView(color: color.value) { shown = nil }
            }
        }
    }

    private func intro(_ type: SeasonType) -> some View {
        HStack(spacing: 12) {
            LinearGradient(colors: type.bannerColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(width: 44, height: 44)
                .clipShape(Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(type.title).font(theme.font(.headline, weight: .semibold))
                Text(T("look.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
        }
    }

    private func makeup(_ face: FaceReading) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Label(T("look.makeup"), systemImage: "paintbrush.pointed.fill").font(theme.font(.headline, weight: .semibold))
                group(T("look.lips"), face.lips)
                group(T("look.cheeks"), face.cheeks)
                group(T("look.eyes"), face.eyeshadow)
                if !face.makeupTip.isEmpty {
                    Label(face.makeupTip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func group(_ title: String, _ swatches: [Swatch]) -> some View {
        if !swatches.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary).textCase(.uppercase)
                ForEach(swatches, id: \.self) { swatch in
                    NamedSwatchRow(swatch: swatch) { shown = ShownColor(value: $0) }
                }
            }
        }
    }

    @ViewBuilder
    private func hair(_ face: FaceReading) -> some View {
        if !face.hairColors.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Label(T("look.hair"), systemImage: "scissors").font(theme.font(.headline, weight: .semibold))
                    ForEach(face.hairColors, id: \.self) { color in
                        NamedSwatchRow(swatch: Swatch(name: color.name, hex: color.hex), note: color.note) { shown = ShownColor(value: $0) }
                    }
                    if !face.hairTip.isEmpty {
                        Label(face.hairTip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    Text(T("look.hair.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func rules(_ type: SeasonType, contrast: String?, metal: String?) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("look.rules"), systemImage: type.season.symbol).font(theme.font(.headline, weight: .semibold))
                Text(type.season.rules).font(theme.font(.subheadline))
                if let contrast {
                    KeyValueRow(T("trait.contrast"), value: T("contrast.\(contrast)"), systemImage: "circle.lefthalf.filled")
                    Text(T("contrast.\(contrast).tip")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if let metal {
                    KeyValueRow(T("reading.metal"), value: T("metal.\(metal)"), systemImage: "sparkle")
                }
            }
        }
    }
}
