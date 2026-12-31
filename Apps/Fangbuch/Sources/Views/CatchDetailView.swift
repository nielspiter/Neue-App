import SwiftUI
import SwiftData
import PhotoCore

/// Ein Fang im Fangbuch: oben das eigene Foto (Antippen zeigt es ganz), darunter der Fisch am Lineal, neben ihm groß der Name, dann Tag,
/// Länge und „Nachmessen“. Darunter das Urteil, die Angaben und das Wetter. Antippen des Urteils öffnet die ganze Regel; schwimmt der Fisch
/// wieder, steht kein Urteil mehr da und die Regel öffnet sich über eine Zeile unten.
/// Alles lässt sich nachträglich ändern; Löschen steht allein am Ende.
/// Jede Änderung (Art, Länge, Tag, Region) rechnet die Einordnung sofort neu, ohne neue KI-Anfrage.
struct CatchDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: Catch
    @State private var deletion = DeletionRequest()
    @State private var deleteFailed = false
    @State private var asksPlace = false
    @State private var placeFailed = false
    /// Neue eigene Messung für einen Fang ohne Messwert: beginnt leer, die Schätzung steht nur daneben.
    @State private var typedLength: Double = 0
    /// Minus und Plus stehen erst nach „Nachmessen“ da: Die Zahl steht schon groß oben.
    @State private var remeasures = false
    @State private var pickingSpecies = false
    /// Neue Länge, die erst nach Bestätigung als „selbst gemessen“ gilt. Die Frage steht an der Stelle der Eingabe und verdeckt nichts.
    @State private var pendingLength: Double?
    @AccessibilityFocusState private var asksMeasured: Bool
    /// Gewässer beim Teilen mitschicken: nur auf ausdrücklichen Wunsch.
    @State private var sharing = false
    @State private var shareWater = false
    @State private var showsPhoto = false
    @State private var showsRule = false
    @Query private var catches: [Catch]
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Die Zifferntastatur hat keine Eingabetaste; „Fertig“ darüber übernimmt Temperatur und Luftdruck.
    @FocusState private var editsWeather: Bool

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
                measureBlock
                VStack(alignment: .leading, spacing: 24) {
                    if !item.released || !item.speciesConfirmed {
                        VStack(alignment: .leading, spacing: 6) {
                            if !item.released {
                                verdict
                            }
                            if !item.speciesConfirmed {
                                FangLink(title: T("result.species.confirm")) { item.confirmSpecies() }
                            }
                        }
                        // Näher an den Angaben, damit die Köder-Auswahl ganz über der Tableiste steht.
                        .padding(.bottom, -15)
                    }
                    entryBlock
                    weatherBlock
                    // Das Urteil oben öffnet dieselbe Seite; ohne Urteil führt diese Zeile hin.
                    if item.released { ruleRow }
                    if let tip = item.analysis?.tip, !tip.isEmpty {
                        Text(tip).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
                        Button(role: .destructive, action: delete) {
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
        // Der Name steht groß auf der Seite, in der Kopfzeile stünde er doppelt.
        .fangSubpage("") { FangLink(title: T("common.share")) { sharing = true } }
        .onChange(of: clubRaw) { _, _ in item.refreshVerdict() }
        // Der Gewässername entscheidet mit (Bodensee, Küste haben eigene Regeln).
        .onChange(of: item.water) { _, _ in item.refreshVerdict() }
        .onAppear {
            let open = OpenLengths.value(for: item.persistentModelID)
            if open > 0, !item.lengthMeasured {
                typedLength = open
                remeasures = true
            }
            // Bildschirmfoto der Bestätigung (`-shotOpen confirm`).
            if ScreenshotSupport.shotOpen == "confirm", !item.measured {
                typedLength = max(item.lengthCm, 24) + 1
                pendingLength = typedLength
                remeasures = true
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
            if !item.isDeleted, item.modelContext != nil { OpenLengths.keep(typedLength, for: item.persistentModelID) }
            CatchStore.keepChanges(in: context)
            Achievements.evaluate(context: context, badges: badges)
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
        .alert(T("place.remove.failed"), isPresented: $placeFailed) {
            Button(T("common.close"), role: .cancel) {}
        }
        .alert(T("delete.failed.title"), isPresented: $deleteFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("delete.failed.body"))
        }
    }

    /// Bisher fragt die Seite nach. In der neuen Gestaltung ist der Fang gleich weg und lässt sich einige Sekunden zurückholen.
    private func delete() {
        guard LookVariant.shown(lookRaw) == .bold else { return deletion.ask(item) }
        do {
            try CatchUndo.shared.delete(item, from: context)
            dismiss()
        } catch {
            deleteFailed = true
        }
    }

    /// Das Urteil als ein Block direkt unter Foto und Länge. Ein Rand in seiner Farbe statt einer Fläche: So bleibt die Schrift darin gut lesbar.
    private var verdict: some View {
        let text = VerdictText(outcome: item.outcome, species: item.fishSpecies, region: item.region, length: item.lengthInfo, date: item.date)
        // Der eigene Fang führt: Ohne Einwand ist der Rahmen eine graue Haarlinie, Warnung und Verbot behalten ihre Farbe.
        let isCalm: Bool = text.mark == .passes
        return VerdictBlock(text: text, isQuiet: true) { showsRule = true }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            // Unten knapp: Der Weg zum Amt ist schon 44 Punkte hoch.
            .padding(.bottom, 1)
            .overlay {
                RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous)
                    .strokeBorder(isCalm ? FangStyle.hairline : text.color.opacity(0.4), lineWidth: isCalm ? FangStyle.hair : 1.5)
            }
    }

    /// Vor dem Teilen: genau zeigen, was mitgeht. Ohne Gewässer ist der Standard.
    private var shareSheet: some View {
        let text = item.sharingText(withWater: shareWater)
        return VStack(spacing: 0) {
            FangHeader(closing: T("detail.share")) { sharing = false }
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
        }
        .padding(.top, 10)
        .fangBackground()
        .presentationDetents([.medium, .large])
    }

    // MARK: Abschnitte

    /// Neben dem Fisch ist Platz für Art, Tag und „Nachmessen“; bei großer Schrift und ohne Länge stehen sie darunter.
    private var standsBeside: Bool { item.lengthCm > 0 && !typeSize.isAccessibilitySize }

    /// Das eigene Foto mit dem Schonmaß darin oder der Fisch am Lineal, dazu Länge, Art, wann und wo. Antippen öffnet das Foto ganz.
    private var head: some View {
        let isRecord = CatchInsights.isRecord(item, among: catches)
        return VStack(alignment: .leading, spacing: 0) {
            if standsBeside {
                if let photo = FangPhoto.image(item.photo), let ends = measuredEnds(photo) {
                    MeasuredHero(image: photo, ends: ends, info: item.shownLength, minSize: item.released ? 0 : item.minSizeCm,
                                 height: Self.photoHeight, note: item.lengthLabel.word, action: remeasureAction, tapsNumber: true) {
                        headline(isRecord)
                    }
                } else {
                    CatchPhotoStrip(item: item, height: 180)
                    HangingCard(picture: .of(item), info: item.shownLength, minSize: item.released ? 0 : item.minSizeCm,
                                note: item.lengthLabel.word, action: remeasureAction) { headline(isRecord) }
                }
            } else {
                CatchPicture(item: item, showsMinimum: !item.released)
                speciesButton { CatchHeadline(item: item, now: FangClock.now, isRecord: isRecord, showsPlace: false, isEditable: true) }
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, item.lengthCm > 0 ? HangMath.air - HangingScale.foot : HangMath.air)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { if item.photo != nil { showsPhoto = true } }
        .accessibilityElement(children: .contain)
        .accessibilityActions {
            if item.photo != nil { Button(T("detail.photo")) { showsPhoto = true } }
        }
    }

    private static let photoHeight: CGFloat = 200

    /// Misst das Foto selbst, trägt es Länge und Schonmaß; sonst liegt darunter die Zeichnung am Lineal.
    private func measuredEnds(_ photo: UIImage) -> FishEnds? {
        guard let ends = item.analysis?.ends else { return nil }
        let box = CGSize(width: FangScreen.bounds.width, height: Self.photoHeight)
        return PhotoFrame.shows(ends, image: photo.size, box: box) ? ends : nil
    }

    private var remeasureAction: (() -> Void)? {
        guard !remeasures else { return nil }
        return { withAnimation(FangMotion.quick) { remeasures = true } }
    }

    private func headline(_ isRecord: Bool) -> some View {
        speciesButton {
            CatchHeadline(item: item, now: FangClock.now, isRecord: isRecord, showsOrigin: false, showsPlace: false, size: 28, isEditable: true)
        }
    }

    /// Name und Länge ändern sich überall gleich: antippen, der Stift zeigt es. So steht der Name nur einmal auf der Seite.
    private func speciesButton<Label: View>(@ViewBuilder label: () -> Label) -> some View {
        Button { pickingSpecies = true } label: { label().contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityHint(T("result.species.change"))
    }

    private var photoSheet: some View {
        VStack(spacing: 0) {
            FangHeader(closing: item.displaySpecies) { showsPhoto = false }
                .padding(.top, 10)
            Spacer(minLength: 0)
            if let image = FangPhoto.image(item.photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .overlay { if let ends = item.analysis?.ends { EndMarks(ends: ends).clipped() } }
                    .accessibilityLabel(item.displaySpecies)
            }
            Spacer(minLength: 0)
        }
        .fangBackground()
    }

    /// Der Weg, die Länge zu ändern; woher sie kommt, steht unter der Zahl. Erst danach stehen Minus und Plus da.
    private var measureBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Neben dem Fisch steht „Nachmessen“ schon an der Zahl.
            if !standsBeside {
                FangStack(alignment: .center, spacing: 14) {
                    if item.lengthCm <= 0 {
                        Text(item.photo == nil ? T("manual.length.none") : T("result.length.noReference"))
                            .font(FangStyle.font(15))
                            .foregroundStyle(FangStyle.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !remeasures {
                        FangLink(title: T("result.measure.action")) {
                            withAnimation(FangMotion.quick) { remeasures = true }
                        }
                        .fixedSize()
                    }
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 44)
            }
            if remeasures, let pendingLength {
                measuredQuestion(pendingLength)
            } else if remeasures {
                if item.lengthMeasured {
                    LengthEntry(value: Binding(get: { item.lengthCm }, set: { _ = item.changeLength(to: $0) }))
                } else {
                    LengthEntry(value: $typedLength)
                    Button(typedLength > 0 ? T("measure.apply", CatchInsights.cm(typedLength).glued) : T("measure.apply.empty")) {
                        withAnimation(FangMotion.quick) { pendingLength = typedLength }
                    }
                    .buttonStyle(FangOutlineButtonStyle())
                    .disabled(typedLength <= 0)
                }
                Text(item.lengthMeasured ? T("result.measure.hint") : T("detail.measure.hint"))
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(FangStyle.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, FangStyle.gutter)
    }

    /// „Selbst gemessen?“: Erst das Ja macht aus der Zahl einen Messwert.
    private func measuredQuestion(_ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("detail.measure.confirm"))
                .font(FangStyle.font(22, .semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($asksMeasured)
            Text(T("detail.measure.confirm.body"))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("detail.measure.confirm.yes", CatchInsights.cm(value).glued)) {
                Haptics.success()
                withAnimation(FangMotion.quick) {
                    item.confirmMeasured(value)
                    typedLength = 0
                    remeasures = false
                    pendingLength = nil
                }
            }
            .buttonStyle(FangPrimaryButtonStyle())
            .padding(.top, 12)
            Button(T("common.cancel")) { withAnimation(FangMotion.quick) { pendingLength = nil } }
                .buttonStyle(FangTextButtonStyle())
        }
        .onAppear { asksMeasured = true }
    }

    private var entryBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            valueRow(T("result.log.water")) {
                TextField(T("result.log.water.placeholder"), text: $item.water, axis: .vertical)
                    .font(FangStyle.text(.body))
                    .textInputAutocapitalization(.words)
            }
            VStack(alignment: .leading, spacing: 4) {
                quietLabel(T("result.log.bait"))
                BaitPicker(selection: Binding(get: { item.bait }, set: { item.bait = $0 }), baits: profile.orderedBaits)
            }
            line(T("log.rig.placeholder"), text: $item.rig)
            line(T("catch.note"), text: $item.note)
            FateSwitch(released: $item.released)
            // Der Tag entscheidet über die Schonzeit, deshalb rechnet eine Korrektur die Einordnung neu.
            DatePicker(T("detail.date"), selection: Binding(get: { item.date }, set: { item.correct(date: $0) }),
                       in: ...max(FangClock.now, item.date))
                .localTime(item.clock)
                .font(FangStyle.text(.body))
                .tint(FangStyle.chartreuse)
            let moon = CatchInsights.MoonPhase.of(item.date)
            FangFact(title: T("detail.moon"), value: moon.title)
            // Der deutsche Name steht oben, hier nur leise der wissenschaftliche.
            if !item.latinName.isEmpty { FangFact(title: T("detail.species"), value: item.latinName) }
            if item.latitude != nil { placeRow }
        }
    }

    /// Der ungefähre Ort lässt sich weglassen, dann verschwindet auch die Nadel auf der eigenen Karte.
    private var placeRow: some View {
        Button { asksPlace = true } label: {
            Text(T("place.remove"))
                .font(FangStyle.text(.body))
                .foregroundStyle(FangStyle.chartreuse)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .confirmationDialog(T("place.remove.ask"), isPresented: $asksPlace, titleVisibility: .visible) {
            Button(T("place.remove"), role: .destructive, action: removePlace)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("place.remove.body"))
        }
    }

    private func removePlace() {
        let latitude = item.latitude, longitude = item.longitude, fromPhoto = item.placeFromPhoto
        item.removePlace()
        do {
            try context.save()
        } catch {
            item.latitude = latitude
            item.longitude = longitude
            item.placeFromPhoto = fromPhoto
            placeFailed = true
        }
    }

    /// Zeile mit Beschriftung und Wert, 52 Punkte hoch, mit Haarlinie. Bei großer Schrift steht der Wert darunter.
    private func valueRow<Value: View>(_ title: String, @ViewBuilder value: () -> Value) -> some View {
        FangStack(alignment: .center, spacing: 10) {
            quietLabel(title).fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
            value()
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        .contentShape(Rectangle())
    }

    private func quietLabel(_ title: String) -> some View {
        Text(title)
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
    }

    /// Eingabezeile mit Haarlinie, wie auf der Fangkarte.
    private func line(_ title: String, text: Binding<String>) -> some View {
        // Der Hinweis im leeren Feld in lesbarem Grau (über 4,5:1), nicht im blassen des Systems.
        TextField(title, text: text, prompt: Text(title).foregroundColor(FangStyle.sub), axis: .vertical)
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
                    .focused($editsWeather)
                Text(verbatim: "°C").foregroundStyle(FangStyle.sub)
            }
            .font(FangStyle.text(.body))
            HStack(spacing: 8) {
                TextField(T("weather.pressure.placeholder"), value: $item.pressureHPa,
                          format: .number.precision(.fractionLength(0)).locale(FangLanguage.locale))
                    .keyboardType(.numberPad)
                    .focused($editsWeather)
                Text(verbatim: "hPa").foregroundStyle(FangStyle.sub)
            }
            .font(FangStyle.text(.body))
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if editsWeather {
                        Spacer()
                        Button(T("water.at.done")) { editsWeather = false }
                    }
                }
            }
            if let trend = item.pressureTrend {
                Text(trend.title).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
            }
            if item.weatherAuto {
                FangStack(spacing: 8) {
                    Text(verbatim: "\u{F8FF} Weather").font(FangStyle.text(.footnote, bold: true))
                    Link(destination: CatchWeather.legalURL) {
                        Text(T("weather.legal"))
                            .font(FangStyle.text(.footnote))
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .tint(FangStyle.chartreuse)
                }
                .foregroundStyle(FangStyle.sub)
            } else {
                Text(T("weather.manual.hint")).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            }
        }
    }

    /// Bundesland, Schonmaß, Schonzeit, amtliche Stelle und eigene Regel stehen zusammen auf einem Blatt.
    private var ruleRow: some View {
        Button { showsRule = true } label: {
            FangRow(title: T("result.rules"), detail: item.region.title, ruled: false) { FangChevron() }
        }
        .buttonStyle(.plain)
    }
}
