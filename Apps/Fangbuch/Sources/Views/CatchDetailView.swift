import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fang im Fangbuch: oben derselbe Kopf wie auf „Heute“ (Fisch am Lineal, Länge), darunter Urteil, Messwert, Eintrag, Wetter und
/// Regel. Schwimmt der Fisch wieder, steht oben kein Urteil mehr; die Regel bleibt unten nachzulesen.
/// Alles lässt sich nachträglich ändern; Löschen steht allein am Ende.
/// Jede Änderung (Art, Länge, Tag, Region) rechnet die Einordnung sofort neu, ohne neue KI-Anfrage.
struct CatchDetailView: View {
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
    @State private var showsPhoto = false
    @State private var showsRule = false
    @Query private var catches: [Catch]
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }

    var body: some View {
        // Nach dem Löschen baut SwiftUI die Seite beim Zurückgehen noch einmal: Ein gelöschter Fang darf dann nicht mehr gelesen werden.
        if item.isDeleted || item.modelContext == nil {
            FangStyle.paper.ignoresSafeArea()
        } else {
            page
        }
    }

    private var page: some View {
        ScrollView {
            VStack(spacing: 0) {
                head
                VStack(alignment: .leading, spacing: 32) {
                    if !item.released || !item.speciesConfirmed {
                        VStack(alignment: .leading, spacing: 6) {
                            if !item.released {
                                VerdictBlock(text: VerdictText(outcome: item.outcome, species: item.fishSpecies, region: item.region,
                                                               length: item.lengthInfo, date: item.date)) { showsRule = true }
                            }
                            if !item.speciesConfirmed {
                                FangLink(title: T("result.species.confirm")) { item.confirmSpecies() }
                            }
                        }
                    }
                    lengthBlock
                    entryBlock
                    weatherBlock
                    rulesBlock
                    if let tip = item.analysis?.tip, !tip.isEmpty {
                        Text(tip).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
                        Button(role: .destructive) { deletion.ask(item) } label: {
                            Text(T("detail.delete"))
                                .font(FangStyle.text(.body))
                                .foregroundStyle(FangStyle.bad)
                                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 8)
                }
                .foregroundStyle(FangStyle.ink)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 20)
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
            if ScreenshotSupport.shotOpen == "confirm", !item.measured { pendingLength = max(item.lengthCm, 24) + 1 }
        }
        .navigationBarTitleDisplayMode(.inline)
        // Der Name steht groß auf der Seite, in der Leiste stünde er doppelt.
        .toolbar {
            ToolbarItem(placement: .principal) { Text(verbatim: "") }
            ToolbarItem(placement: .topBarTrailing) {
                Button(T("common.share")) { sharing = true }
            }
        }
        .sheet(isPresented: $sharing) { shareSheet }
        .sheet(isPresented: $showsRule) {
            RuleSheet(species: item.outcome.lookalike ?? item.fishSpecies,
                      region: Binding(get: { item.region }, set: { item.correct(region: $0) }), water: item.water)
        }
        .sheet(isPresented: $showsPhoto) { photoSheet }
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
        .alert(T("detail.delete.ask", deletion.name), isPresented: Binding(get: { deletion.isAsking }, set: { if !$0 { deletion.cancel() } }),
               presenting: deletion.item) { asked in
            Button(T("detail.delete"), role: .destructive) {
                do {
                    try deletion.confirm(asked, in: context)
                    dismiss()
                } catch {
                    deleteFailed = true
                }
            }
            Button(T("common.cancel"), role: .cancel) { deletion.cancel() }
        } message: { _ in
            Text(deletion.info)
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
                    if let image = FangPhoto.image(item.photo) {
                        let picture = Image(uiImage: image)
                        ShareLink(item: picture, subject: Text(item.displaySpecies), message: Text(text),
                                  preview: SharePreview(item.displaySpecies, image: picture)) {
                            Text(T("detail.share"))
                        }
                        .buttonStyle(FangPrimaryButtonStyle())
                    } else {
                        ShareLink(item: text) { Text(T("detail.share")) }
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

    // MARK: Abschnitte

    /// Der Fisch am Lineal, die große Zahl, wann und wo. Gibt es ein Foto, öffnet Antippen es ganz.
    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            CatchPicture(item: item, showsMinimum: !item.released, photoHeight: 280)
            CatchHeadline(item: item, now: FangClock.now, isRecord: CatchInsights.isRecord(item, among: catches))
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 18)
            if item.photo != nil {
                FangLink(title: T("detail.photo")) { showsPhoto = true }
                    .padding(.horizontal, FangStyle.gutter)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { if item.photo != nil { showsPhoto = true } }
    }

    private var photoSheet: some View {
        VStack(spacing: 0) {
            FangHeader(title: item.displaySpecies, symbol: "xmark", label: T("common.close")) { showsPhoto = false }
            Spacer(minLength: 0)
            if let image = FangPhoto.image(item.photo) {
                Image(uiImage: image).resizable().scaledToFit().accessibilityLabel(item.displaySpecies)
            }
            Spacer(minLength: 0)
        }
        .fangBackground()
    }

    private var lengthBlock: some View {
        FangBlock(title: item.measured ? T("result.length.measured") : T("result.measure.action")) {
            if let estimate = MeasureDraft.estimateText(item.lengthInfo) {
                Text(T("measure.fromPhoto") + ": ≈\u{00A0}" + estimate)
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            } else if item.lengthCm <= 0 {
                Text(T("result.length.noReference"))
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if item.lengthMeasured {
                LengthEntry(value: Binding(get: { item.lengthCm }, set: { _ = item.changeLength(to: $0) }))
            } else {
                LengthEntry(value: $typedLength)
                Button(typedLength > 0 ? T("measure.apply", CatchInsights.cm(typedLength).glued) : T("measure.apply.empty")) {
                    pendingLength = typedLength
                }
                    .buttonStyle(FangOutlineButtonStyle())
                    .disabled(typedLength <= 0)
            }
            Text(item.lengthMeasured ? T("result.measure.hint") : T("detail.measure.hint"))
                .font(FangStyle.text(.footnote))
                .foregroundStyle(FangStyle.sub)
        }
    }

    private var entryBlock: some View {
        FangBlock(title: T("log.entry")) {
            Button { pickingSpecies = true } label: {
                FangStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.speciesName).font(FangStyle.text(.body, bold: true)).wholeWords(item.speciesName)
                        if !item.latinName.isEmpty {
                            Text(item.latinName).font(FangStyle.text(.subheadline)).italic().foregroundStyle(FangStyle.sub)
                        }
                    }
                    Spacer(minLength: 0)
                    Text(T("water.at.change")).font(FangStyle.text(.subheadline, bold: true)).foregroundStyle(FangStyle.chartreuse)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("result.species.change") + ", " + item.speciesName)
            line(T("result.log.water.placeholder"), text: $item.water)
                .textInputAutocapitalization(.words)
            BaitPicker(selection: Binding(get: { item.bait }, set: { item.bait = $0 }), baits: profile.orderedBaits)
            line(T("log.rig.placeholder"), text: $item.rig)
            line(T("catch.note"), text: $item.note)
            FateSwitch(released: $item.released)
            // Der Tag entscheidet über die Schonzeit, deshalb rechnet eine Korrektur die Einordnung neu.
            DatePicker(T("detail.date"), selection: Binding(get: { item.date }, set: { item.correct(date: $0) }),
                       in: ...max(FangClock.now, item.date))
                .font(FangStyle.text(.body))
                .tint(FangStyle.chartreuse)
            let moon = CatchInsights.MoonPhase.of(item.date)
            FangFact(title: T("detail.moon"), value: moon.title)
        }
    }

    /// Eingabezeile mit Haarlinie, wie auf der Fangkarte.
    private func line(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text, axis: .vertical)
            .font(FangStyle.text(.body))
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
    }

    private var weatherBlock: some View {
        FangBlock(title: T("weather.title")) {
            FangStack(spacing: 8) {
                Text(T("weather.sky")).font(FangStyle.text(.body))
                Spacer(minLength: 0)
                Picker(T("weather.sky"), selection: $item.skyRaw) {
                    Text(T("weather.sky.none")).tag("")
                    ForEach(CatchWeather.Sky.allCases) { sky in
                        Text(sky.title).tag(sky.rawValue)
                    }
                }
                .labelsHidden()
                .tint(FangStyle.chartreuse)
            }
            HStack(spacing: 8) {
                TextField(T("weather.temp.placeholder"), value: $item.weatherTempC,
                          format: .number.precision(.fractionLength(0...1)).locale(FangLanguage.locale))
                    .keyboardType(.numbersAndPunctuation)
                Text(verbatim: "°C").foregroundStyle(FangStyle.sub)
            }
            .font(FangStyle.text(.body))
            HStack(spacing: 8) {
                TextField(T("weather.pressure.placeholder"), value: $item.pressureHPa,
                          format: .number.precision(.fractionLength(0)).locale(FangLanguage.locale))
                    .keyboardType(.numberPad)
                Text(verbatim: "hPa").foregroundStyle(FangStyle.sub)
            }
            .font(FangStyle.text(.body))
            if let trend = item.pressureTrend {
                Text(trend.title).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
            }
            if item.weatherAuto {
                FangStack(spacing: 8) {
                    Text(verbatim: "\u{F8FF} Weather").font(FangStyle.text(.footnote, bold: true))
                    Link(T("weather.legal"), destination: CatchWeather.legalURL)
                        .font(FangStyle.text(.footnote))
                        .tint(FangStyle.chartreuse)
                }
                .foregroundStyle(FangStyle.sub)
            } else {
                Text(T("weather.manual.hint")).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            }
        }
    }

    private var rulesBlock: some View {
        FangBlock(title: T("result.rules")) {
            FangStack(spacing: 8) {
                Text(T("profile.region")).font(FangStyle.text(.body))
                Spacer(minLength: 0)
                Picker(T("profile.region"), selection: Binding(get: { item.region }, set: { item.correct(region: $0) })) {
                    ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                .tint(FangStyle.chartreuse)
            }
            RulesSummary(species: item.fishSpecies, region: item.region, water: item.water)
            Text(T("rules.stricter")).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
        }
    }
}
