import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fang im Fangbuch: Ampel, Messbrett, Regel aus der Tabelle, Angaben nachträglich ändern, löschen.
/// Jede Änderung (Art, Länge) rechnet die Einordnung sofort neu, ohne neue KI-Anfrage.
struct CatchDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: Catch
    @State private var confirmDelete = false
    @State private var pickingSpecies = false
    /// Neue Länge, die erst nach Bestätigung als „selbst gemessen“ gilt.
    @State private var pendingLength: Double?
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var range: ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = item.lengthInfo { return low...high }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VerdictBanner(verdict: item.verdict, areaNote: item.outcome.areaNote, lookalike: item.outcome.lookalike)
                header
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(item.measured ? T("result.length.measured") : T("result.length.estimated"))
                            .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        if item.lengthCm > 0 {
                            MeasureBoard(length: item.lengthCm, range: range, minSize: item.minSizeCm)
                        } else {
                            Label(T("result.length.noReference"), systemImage: "ruler").foregroundStyle(.orange)
                        }
                        Stepper(value: lengthBinding, in: 1...250, step: 0.5) {
                            Text(T("result.measure.value", item.lengthCm > 0 ? CatchInsights.cm(item.lengthCm) : "–"))
                                .font(theme.font(.body, weight: .semibold)).monospacedDigit()
                        }
                        Text(T("detail.measure.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("result.log")).font(theme.heading(.headline))
                        Button { pickingSpecies = true } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "fish").foregroundStyle(theme.accent)
                                Text(item.speciesName).foregroundStyle(.primary)
                                Spacer()
                                Text(T("result.species.edit")).font(theme.font(.caption)).foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityLabel(T("detail.species"))
                        HStack(spacing: 10) {
                            Image(systemName: "mappin.and.ellipse").foregroundStyle(theme.accent)
                            TextField(T("result.log.water.placeholder"), text: $item.water)
                                .textInputAutocapitalization(.words)
                        }
                        BaitPicker(selection: Binding(get: { item.bait }, set: { item.bait = $0 }), baits: profile.orderedBaits)
                        HStack(spacing: 10) {
                            Image(systemName: "link").foregroundStyle(theme.accent)
                            TextField(T("log.rig.placeholder"), text: $item.rig)
                        }
                        Picker(T("result.log.fate"), selection: $item.released) {
                            Text(T("result.log.released")).tag(true)
                            Text(T("result.log.kept")).tag(false)
                        }
                        .pickerStyle(.segmented)
                        KeyValueRow(T("detail.date"), value: item.date.formatted(date: .long, time: .shortened), systemImage: "calendar")
                        let moon = CatchInsights.MoonPhase.of(item.date)
                        KeyValueRow(T("detail.moon"), value: moon.title, systemImage: moon.symbol)
                    }
                }
                weatherCard
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(T("result.rules")).font(theme.heading(.headline))
                            Spacer()
                            InfoPill(item.region.title, systemImage: "mappin", tint: .secondary)
                        }
                        RulesSummary(species: item.fishSpecies, region: item.region)
                        Text(T("rules.stricter")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                if let tip = item.analysis?.tip, !tip.isEmpty {
                    Label(tip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Button(role: .destructive) { confirmDelete = true } label: {
                    Label(T("detail.delete"), systemImage: "trash")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .fangBackground()
        .navigationTitle(item.displaySpecies)
        .toolbar(.visible, for: .navigationBar)
        .onChange(of: clubRaw) { _, _ in item.refreshVerdict() }
        .onAppear {
            // Bildschirmfoto der Bestätigung (`-shotOpen confirm`).
            if ScreenshotSupport.shotOpen == "confirm", !item.measured, item.lengthCm > 0 { pendingLength = item.lengthCm + 1 }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let data = item.photo, let image = UIImage(data: data) {
                    let picture = Image(uiImage: image)
                    ShareLink(item: picture, subject: Text(item.displaySpecies), message: Text(item.shareText),
                              preview: SharePreview(item.displaySpecies, image: picture)) {
                        Label(T("detail.share"), systemImage: "square.and.arrow.up")
                    }
                } else {
                    ShareLink(item: item.shareText) {
                        Label(T("detail.share"), systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .sheet(isPresented: $pickingSpecies) {
            SpeciesPicker(selection: Binding(get: { item.fishSpecies }, set: { new in
                item.fishSpecies = new
                item.refreshVerdict()
            }))
        }
        .onDisappear {
            try? context.save()
            Achievements.evaluate(context: context, badges: badges)
        }
        .confirmationDialog(T("detail.measure.confirm"), isPresented: Binding(get: { pendingLength != nil }, set: { if !$0 { pendingLength = nil } }),
                            titleVisibility: .visible) {
            Button(T("detail.measure.confirm.yes", CatchInsights.cm(pendingLength ?? 0))) {
                if let value = pendingLength { item.confirmMeasured(value) }
                pendingLength = nil
            }
            Button(T("common.cancel"), role: .cancel) { pendingLength = nil }
        } message: {
            Text(T("detail.measure.confirm.body"))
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

    private var weatherCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("weather.title")).font(theme.heading(.headline))
                    Spacer()
                    if let sky = item.sky {
                        Image(systemName: sky.symbol).symbolRenderingMode(.multicolor).font(.title3)
                            .accessibilityHidden(true)
                    }
                }
                Picker(selection: $item.skyRaw) {
                    Text(T("weather.sky.none")).tag("")
                    ForEach(CatchWeather.Sky.allCases) { sky in
                        Label(sky.title, systemImage: sky.symbol).tag(sky.rawValue)
                    }
                } label: {
                    Label(T("weather.sky"), systemImage: "cloud.sun").foregroundStyle(.primary)
                }
                HStack(spacing: 10) {
                    Image(systemName: "thermometer.medium").foregroundStyle(theme.accent).frame(width: 22)
                    TextField(T("weather.temp.placeholder"), value: $item.weatherTempC, format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.numbersAndPunctuation)
                    Text("°C").foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    Image(systemName: "gauge.with.dots.needle.50percent").foregroundStyle(theme.accent).frame(width: 22)
                    TextField(T("weather.pressure.placeholder"), value: $item.pressureHPa, format: .number.precision(.fractionLength(0)))
                        .keyboardType(.numberPad)
                    if let trend = item.pressureTrend {
                        Label(trend.title, systemImage: trend.symbol).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Text("hPa").foregroundStyle(.secondary)
                }
                if item.weatherAuto {
                    HStack(spacing: 6) {
                        Text("\u{F8FF} Weather").font(theme.font(.caption, weight: .semibold))
                        Link(T("weather.legal"), destination: CatchWeather.legalURL).font(theme.font(.caption))
                    }
                    .foregroundStyle(.secondary)
                } else {
                    Text(T("weather.manual.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var lengthBinding: Binding<Double> {
        Binding(
            get: { item.lengthCm > 0 ? item.lengthCm : 30 },
            set: { value in
                // Aus einer Schätzung wird erst nach kurzer Bestätigung ein Messwert (zählt dann für Rekorde).
                if !item.changeLength(to: value) { pendingLength = value }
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
                Text(item.displaySpecies).font(theme.heading(.title2))
                if !item.latinName.isEmpty {
                    Text(item.latinName).font(theme.font(.subheadline)).italic().foregroundStyle(.secondary)
                }
                Text(item.displayWater).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}
