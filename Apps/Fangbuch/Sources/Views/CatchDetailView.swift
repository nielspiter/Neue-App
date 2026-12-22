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
    @State private var deletion = DeletionRequest()
    @State private var deleteFailed = false
    /// Neue eigene Messung für einen Fang ohne Messwert: beginnt leer, die Schätzung steht nur daneben.
    @State private var typedLength: Double = 0
    @State private var pickingSpecies = false
    /// Neue Länge, die erst nach Bestätigung als „selbst gemessen“ gilt.
    @State private var pendingLength: Double?
    /// Gewässer beim Teilen mitschicken: nur auf ausdrücklichen Wunsch.
    @State private var sharing = false
    @State private var shareWater = false
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var range: ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = item.lengthInfo { return low...high }
        return nil
    }

    var body: some View {
        ScrollView {
          VStack(spacing: 0) {
            CatchTapeHeader(image: item.photo.flatMap(UIImage.init(data:)), verdict: item.verdict, species: item.fishSpecies,
                            length: item.lengthInfo.best, range: range, minSize: item.minSizeCm)
            VStack(alignment: .leading, spacing: 16) {
                VerdictBanner(verdict: item.verdict, areaNote: item.outcome.areaNote, lookalike: item.outcome.lookalike,
                              unproven: item.outcome.unproven)
                header
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(item.measured ? T("result.length.measured") : T("result.length.estimated"))
                            .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        if item.lengthCm > 0 {
                            if MeasureBoard.isClose(length: item.lengthCm, range: range, minSize: item.minSizeCm) {
                                MeasureBoard(length: item.lengthCm, range: range, minSize: item.minSizeCm)
                            }
                        } else {
                            Label(T("result.length.noReference"), systemImage: "ruler").foregroundStyle(.orange)
                        }
                        if item.lengthMeasured {
                            LengthEntry(value: Binding(get: { item.lengthCm }, set: { _ = item.changeLength(to: $0) }))
                        } else {
                            if let estimate = MeasureDraft.estimateText(item.lengthInfo) {
                                Text(T("measure.estimate", estimate)).font(theme.font(.footnote, weight: .semibold))
                            }
                            LengthEntry(value: $typedLength)
                            Button(T("measure.apply")) { pendingLength = typedLength }
                                .buttonStyle(FangOutlineButtonStyle())
                                .disabled(typedLength <= 0)
                        }
                        Text(item.lengthMeasured ? T("result.measure.hint") : T("detail.measure.hint"))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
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
                        HStack(spacing: 10) {
                            Image(systemName: "square.and.pencil").foregroundStyle(theme.accent)
                            TextField(T("catch.note"), text: $item.note, axis: .vertical)
                        }
                        Picker(T("result.log.fate"), selection: $item.released) {
                            Text(T("result.log.released")).tag(true)
                            Text(T("result.log.kept")).tag(false)
                        }
                        .pickerStyle(.segmented)
                        KeyValueRow(T("detail.date"), value: item.date.formatted(Date.FormatStyle(date: .long, time: .shortened, locale: FangLanguage.locale)), systemImage: "calendar")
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
                        RulesSummary(species: item.fishSpecies, region: item.region, water: item.water)
                        Text(T("rules.stricter")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                if let tip = item.analysis?.tip, !tip.isEmpty {
                    Label(tip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Button(role: .destructive) { deletion.ask(item) } label: {
                    Label(T("detail.delete"), systemImage: "trash")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 24)
          }
        }
        .scrollDismissesKeyboard(.interactively)
        .fangBackground()
        .fangTopBar()
        .navigationTitle(item.displaySpecies)
        .toolbar(.visible, for: .navigationBar)
        .onChange(of: clubRaw) { _, _ in item.refreshVerdict() }
        // Der Gewässername entscheidet mit (Bodensee, Küste haben eigene Regeln).
        .onChange(of: item.water) { _, _ in item.refreshVerdict() }
        .onAppear {
            // Bildschirmfoto der Bestätigung (`-shotOpen confirm`).
            if ScreenshotSupport.shotOpen == "confirm", !item.measured, item.lengthCm > 0 { pendingLength = item.lengthCm + 1 }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { sharing = true } label: { Label(T("detail.share"), systemImage: "square.and.arrow.up") }
            }
        }
        .sheet(isPresented: $sharing) { shareSheet }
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
                            titleVisibility: .visible, presenting: pendingLength) { value in
            Button(T("detail.measure.confirm.yes", CatchInsights.cm(value))) {
                item.confirmMeasured(value)
                pendingLength = nil
            }
            Button(T("common.cancel"), role: .cancel) { pendingLength = nil }
        } message: { _ in
            Text(T("detail.measure.confirm.body"))
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: Binding(get: { deletion.isAsking }, set: { if !$0 { deletion.cancel() } }),
                            titleVisibility: .visible, presenting: deletion.item) { asked in
            Button(T("detail.delete"), role: .destructive) {
                do {
                    try deletion.confirm(asked, in: context)
                    dismiss()
                } catch {
                    deleteFailed = true
                }
            }
            Button(T("common.cancel"), role: .cancel) { deletion.cancel() }
        }
        .alert(T("delete.failed.title"), isPresented: $deleteFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("delete.failed.body"))
        }
    }

    /// Vor dem Teilen: genau zeigen, was mitgeht. Ohne Gewässer ist der Standard.
    private var shareSheet: some View {
        let text = item.sharingText(withWater: shareWater)
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(text)
                        .font(FangStyle.text(.body))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !item.water.trimmingCharacters(in: .whitespaces).isEmpty {
                        Toggle(isOn: $shareWater) { Text(T("share.water")).font(FangStyle.text(.body)) }
                            .tint(FangStyle.chartreuse)
                    }
                    Text(T("share.hint"))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                    if let image = item.photo.flatMap(UIImage.init(data:)) {
                        let picture = Image(uiImage: image)
                        ShareLink(item: picture, subject: Text(item.displaySpecies), message: Text(text),
                                  preview: SharePreview(item.displaySpecies, image: picture)) {
                            Label(T("detail.share"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(FangPrimaryButtonStyle())
                    } else {
                        ShareLink(item: text) { Label(T("detail.share"), systemImage: "square.and.arrow.up") }
                            .buttonStyle(FangPrimaryButtonStyle())
                    }
                }
                .padding(FangStyle.gutter)
            }
            .fangBackground()
            .navigationTitle(T("detail.share"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { sharing = false } }
            }
        }
        .presentationDetents([.medium, .large])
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

    private var header: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.displaySpecies).font(FangStyle.display(34, relativeTo: .title)).lineLimit(2).minimumScaleFactor(0.6)
                if !item.latinName.isEmpty {
                    Text(item.latinName).font(theme.font(.subheadline)).italic().foregroundStyle(.secondary)
                }
                Text(item.displayWater).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}
