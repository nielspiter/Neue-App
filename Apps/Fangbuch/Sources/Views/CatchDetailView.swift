import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fang im Fangbuch: Messbrett, Einordnung, Angaben nachträglich ändern, löschen.
struct CatchDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: Catch
    @State private var confirmDelete = false

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var analysis: CatchAnalysis? { item.analysis }
    private var range: ClosedRange<Double>? {
        guard !item.measured, let analysis else { return nil }
        return analysis.lengthLowCm...analysis.lengthHighCm
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(item.measured ? T("result.length.measured") : T("result.length.estimated"))
                            .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        MeasureBoard(length: item.lengthCm, range: range, minSize: item.minSizeCm)
                        Stepper(value: lengthBinding, in: 1...250, step: 0.5) {
                            Text(T("result.measure.value", CatchInsights.cm(item.lengthCm)))
                                .font(theme.font(.body, weight: .semibold)).monospacedDigit()
                        }
                        Text(T("detail.measure.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                VerdictBanner(verdict: item.verdict)
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("result.log")).font(theme.heading(.headline))
                        HStack(spacing: 10) {
                            Image(systemName: "fish").foregroundStyle(theme.accent)
                            TextField(T("result.species.placeholder"), text: $item.species)
                                .textInputAutocapitalization(.words)
                        }
                        .accessibilityLabel(T("detail.species"))
                        HStack(spacing: 10) {
                            Image(systemName: "mappin.and.ellipse").foregroundStyle(theme.accent)
                            TextField(T("result.log.water.placeholder"), text: $item.water)
                                .textInputAutocapitalization(.words)
                        }
                        BaitPicker(selection: Binding(get: { item.bait }, set: { item.bait = $0 }), baits: profile.orderedBaits)
                        Picker(T("result.log.fate"), selection: $item.released) {
                            Text(T("result.log.released")).tag(true)
                            Text(T("result.log.kept")).tag(false)
                        }
                        .pickerStyle(.segmented)
                        if let weight = CatchInsights.weight(item.weightG) {
                            KeyValueRow(T("result.weight"), value: T("result.weight.value", weight), systemImage: "scalemass")
                        }
                        KeyValueRow(T("detail.date"), value: item.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
                    }
                }
                if let analysis {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("result.rules")).font(theme.heading(.headline))
                            KeyValueRow(T("result.rules.min"),
                                        value: analysis.rules.minSizeCm > 0 ? CatchInsights.cm(analysis.rules.minSizeCm) : T("result.rules.none"),
                                        systemImage: "ruler")
                            KeyValueRow(T("result.rules.season"),
                                        value: analysis.rules.closedSeason.isEmpty ? T("result.rules.none") : analysis.rules.closedSeason,
                                        systemImage: "calendar")
                            Text(T("result.rules.check")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                    if !analysis.tip.isEmpty {
                        Label(analysis.tip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                Button(role: .destructive) { confirmDelete = true } label: {
                    Label(T("detail.delete"), systemImage: "trash")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(item.species)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: item.species) { _, new in
            // Art von Hand berichtigt: die Regeln der KI galten für die alte Art.
            guard let original = item.analysis?.species.commonName,
                  CatchInsights.speciesKey(new) != CatchInsights.speciesKey(original) else { return }
            item.minSizeCm = 0
            item.verdictRaw = Verdict.noRule.rawValue
        }
        .onDisappear {
            try? context.save()
            Achievements.evaluate(context: context, badges: badges)
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(item)
                try? context.save()
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private var lengthBinding: Binding<Double> {
        Binding(
            get: { item.lengthCm },
            set: { value in
                item.lengthCm = value
                item.measured = true
                item.refreshVerdict()
            }
        )
    }

    private var header: some View {
        HStack(spacing: 14) {
            Group {
                if let data = item.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack { theme.accent.opacity(0.12); Image(systemName: "fish.fill").font(.title).foregroundStyle(theme.accent) }
                }
            }
            .frame(width: 96, height: 96)
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.species).font(theme.heading(.title2))
                if !item.latinName.isEmpty {
                    Text(item.latinName).font(theme.font(.subheadline)).italic().foregroundStyle(.secondary)
                }
                Text(item.displayWater).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}
