import SwiftUI
import PhotoCore

/// Garage (Start), bisherige Gestaltung: das Auto groß in seiner Lackfarbe mit den benannten Fotos seiner Funde, darunter das Urteil,
/// direkt daran der Spielraum und eine Hauptaktion. Neue Gestaltung nach dem Rundgang: das Schadensfoto randlos, darunter Betrag und
/// Frage. Bei sehr großer Schrift stehen erst Urteil, Beträge und Knopf da, dann die Funde als Liste.
struct GarageView: View {
    @Environment(GarageStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung, gemessen: sichtbare Höhe und Breite, Höhe hinter der Uhr, Überschrift samt Hinweisen, Text unter dem Bild, feste
    /// Taste. Das Bild bekommt den Rest.
    @State private var screenHeight: CGFloat = 0
    @State private var screenWidth: CGFloat = 0
    @State private var clock: CGFloat = 0
    @State private var topHeight: CGFloat = 0
    @State private var factsHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 82
    /// Nur bei „Nicht weiterfahren“, gemessen: alles zwischen roter Fläche und Bild.
    @State private var stopHeight: CGFloat = 0
    /// Mehrere Schäden: der angetippte; ohne Tipp der wichtigste.
    @State private var picked: UUID?
    /// Steht das randlose Foto gerade hinter der Uhr?
    @State private var isPhotoUp = true
    @Binding var sheet: LupeSheet?
    /// Rundgang eines Autos beginnen (Auto-ID), optional gleich an einer Station.
    let openWalk: (UUID, StationID?) -> Void
    /// Genau diesen Rundgang öffnen (Rundgang-ID), auch wenn er fertig ist.
    let resumeWalk: (UUID, StationID?) -> Void
    let newWalk: (UUID) -> Void
    let openReport: (UUID) -> Void
    /// Ein anderer Reiter oder ein Vollbild liegt davor: Dann bestimmt die Garage die Farbe der Uhr nicht.
    let isCovered: Bool

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung zum Testen.
    private var isNew: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Vor dem ersten Foto zeigt sie alle zwölf Stationen als Tafel. Bei sehr großer Schrift gilt dort der bisherige Aufbau.
    private var isBold: Bool { isNew && !isLarge }
    /// Sichtbare Höhe, vor dem Messen die eines gängigen iPhones.
    private var screen: CGFloat { screenHeight > 0 ? screenHeight : 753 }
    /// iPhones mit Home-Taste haben unter der Uhr keinen freien Streifen: Dort rücken die Knöpfe im Kopf selbst ab.
    private var headGap: CGFloat { isNew && GarageFit.isShort(screen) ? 8 : 0 }

    /// Auto und Rundgang, deren Hauptknopf fest über der Menüleiste steht.
    private struct PinnedFile {
        let car: Car
        let inspection: Inspection
    }

    /// Neue Gestaltung mit Rundgang und ohne „Nicht weiterfahren“. Bei sehr großer Schrift rollt der Knopf mit.
    private var pinned: PinnedFile? {
        guard isBold, let car = store.currentCar, let inspection = shownInspection(car), inspection.driveStops.isEmpty else { return nil }
        return PinnedFile(car: car, inspection: inspection)
    }

    /// Sichtbare Höhe über dem festen Knopf; mit randlosem Foto zählt der Streifen hinter der Uhr dazu.
    private func viewport(isBleed: Bool) -> CGFloat { max(200, screen - barHeight + (isBleed ? clock : 0)) }

    var body: some View {
        NavigationStack {
            page(pinned)
                .lupeScreen()
                .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func page(_ file: PinnedFile?) -> some View {
        let isBleed: Bool = file.map { isDamage($0.inspection) } ?? false
        let isUnderClock: Bool = isBleed && isPhotoUp
        let hasPhoto: Bool = file.map { shownImage($0.inspection) != nil } ?? false
        let fold: CGFloat = file == nil ? screen : viewport(isBleed: isBleed)
        let edges: Edge.Set = isBleed ? .top : []
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { content(file) }
                    .padding(.horizontal, Lupe.margin)
                    .padding(.bottom, Lupe.groupGap)
            }
            .scrollIndicatorsFlash(onAppear: isNew)
            .lupeFold(isNew ? fold : nil)
            .ignoresSafeArea(.container, edges: edges)
            if let file { pinnedButton(file) }
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
            screenHeight = size.height
            screenWidth = size.width
        }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { clock = $0 }
        .lupeTopBar(isUnderClock ? Color.clear : Lupe.bg)
        .clockTone(isUnderClock && hasPhoto && !isCovered ? .light : .system)
    }

    @ViewBuilder
    private func content(_ file: PinnedFile?) -> some View {
        if let file {
            pinnedFile(file.car, file.inspection)
        } else {
            header().padding(.top, headGap)
            if let car = store.currentCar {
                carFile(car)
            } else {
                emptyGarage
            }
        }
    }

    private func pinnedButton(_ file: PinnedFile) -> some View {
        mainButton(file.car, file.inspection)
            .lupeBottomBar(fade: 8)
            .padding(.bottom, GarageFit.isShort(screen) ? 0 : 8)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { barHeight = $0 }
    }

    // MARK: Kopf: links die Autowahl, rechts „Auto prüfen“

    /// Farben der beiden Kapseln: auf dem Foto in Hell und Dunkel weiß mit dunkler Schrift.
    private struct PillLook {
        var fill: Color = Lupe.soft
        var ink: Color = Lupe.fg
        var shadow: Double = 0

        static let onPhoto = PillLook(fill: .white, ink: LupeHex(Lupe.fgHex.light).color, shadow: 0.16)
        static let onSoft = PillLook(fill: Lupe.bg)
    }

    private func header(_ look: PillLook = PillLook()) -> some View {
        HStack(spacing: 12) {
            if let car = store.currentCar, isNew, shownInspection(car) != nil {
                carPill(car, look)
            } else if store.showsCarChooser {
                Menu { carChoices } label: {
                    HStack(spacing: 6) {
                        Text(chooserTitle).lupe(.body).lineLimit(1).minimumScaleFactor(0.7)
                        Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Lupe.mute)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
            } else {
                Text(T("garage.label")).lupe(.body).foregroundStyle(Lupe.mute).lineLimit(1).minimumScaleFactor(0.7).frame(minHeight: 44)
            }
            Spacer(minLength: 8)
            if store.currentCar != nil { newCarButton(look) }
        }
    }

    @ViewBuilder
    private var carChoices: some View {
        ForEach(store.activeCars) { car in carButton(car) }
        if !store.discardedCars.isEmpty {
            Section(T("garage.discarded")) {
                ForEach(store.discardedCars) { car in carButton(car) }
            }
        }
    }

    /// Neue Gestaltung: Der Name steht im Kopf. Dahinter liegen die anderen Autos, die Angaben und die Fahrgestellnummer; ein langer Name
    /// steht weiter unten noch einmal ganz.
    private func carPill(_ car: Car, _ look: PillLook) -> some View {
        Menu {
            if store.showsCarChooser { carChoices }
            Section {
                Button(T("garage.edit")) { sheet = .editCar(car) }
                Button(T("garage.vin")) { sheet = .vin }
            }
        } label: {
            HStack(spacing: 7) {
                Text(car.displayName).lupe(.bodyStrong)
                    .lineLimit(isLarge ? 2 : 1)
                    .minimumScaleFactor(0.85)
                    .multilineTextAlignment(.leading)
                Image(systemName: "chevron.down").font(.caption.weight(.semibold)).accessibilityHidden(true)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(look.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .frame(minHeight: 44)
            .background(look.fill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(look.shadow), radius: 5, y: 1)
            .contentShape(Rectangle())
        }
    }

    private func newCarButton(_ look: PillLook) -> some View {
        Button {
            Haptics.tap()
            sheet = .newInspection
        } label: {
            HStack(spacing: 6) {
                Glyph(kind: .plus, size: isLarge ? 24 : 18, lineWidth: 2)
                // Bei großer Schrift bleibt nur das Zeichen, sonst verdrängte der Knopf die Autowahl.
                if !isLarge { Text(T("garage.newCar")).lupe(.bodyStrong).lineLimit(1).fixedSize() }
            }
            .foregroundStyle(isLarge ? Lupe.onAc : look.ink)
            .padding(.leading, isLarge ? 0 : 12)
            .padding(.trailing, isLarge ? 0 : 16)
            .frame(minWidth: isLarge ? 52 : 44, minHeight: isLarge ? 52 : 44)
            .background(isLarge ? Lupe.btn : look.fill, in: Capsule())
            .shadow(color: .black.opacity(look.shadow), radius: 5, y: 1)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("garage.newCar"))
    }

    private func carButton(_ car: Car) -> some View {
        Button {
            Haptics.tick()
            store.select(car.id)
        } label: {
            if car.id == store.currentCar?.id { Label(car.displayName, systemImage: "checkmark") } else { Text(car.displayName) }
        }
    }

    private var chooserTitle: String {
        guard let car = store.currentCar else { return T("garage.label") }
        if car.discarded { return T("garage.discarded") }
        guard let index = store.activeCars.firstIndex(where: { $0.id == car.id }) else { return T("garage.label") }
        return T(isLarge ? "garage.count" : "garage.label.count", index + 1, store.activeCars.count)
    }

    // MARK: Aktuelles Auto

    /// Neuester Rundgang mit mindestens einer fertigen Station.
    private func shownInspection(_ car: Car) -> Inspection? {
        store.latestInspection(for: car.id).flatMap { $0.doneCount > 0 ? $0 : nil }
    }

    @ViewBuilder
    private func carFile(_ car: Car) -> some View {
        let inspection = shownInspection(car)
        if isNew, let inspection {
            boldFile(car, inspection)
        } else {
            standardFile(car, inspection)
        }
        InspectionTimeline(car: car)
            .padding(.top, Lupe.groupGap)
    }

    @ViewBuilder
    private func standardFile(_ car: Car, _ inspection: Inspection?) -> some View {
        name(car)
        if inspection == nil {
            Text(T("garage.noWalk.text")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
        if isLarge {
            largeFile(car, inspection)
        } else if isBold {
            boldStart(car)
        } else {
            picture(car, inspection)
            if let inspection {
                issues(inspection)
                verdict(inspection, car).padding(.top, 8)
                if inspection.isComplete {
                    sums(CarSums(inspection, car), isSample: inspection.hasSample)
                } else {
                    progress(inspection, CarSums(inspection, car))
                }
            }
            mainButton(car, inspection)
                .padding(.top, 14)
            links(car, inspection)
                .padding(.top, 4)
        }
    }

    // MARK: Neue Gestaltung: erster Blick bis zum festen Knopf, alles Weitere beginnt darunter

    @ViewBuilder
    private func pinnedFile(_ car: Car, _ inspection: Inspection) -> some View {
        let isBleed: Bool = isDamage(inspection)
        VStack(alignment: .leading, spacing: 0) {
            if isBleed { damageFirst(car, inspection) } else { calmFirst(car, inspection) }
        }
        // Mindestens so hoch wie der erste Blick: So steht darin nie eine angeschnittene Zeile.
        .frame(maxWidth: .infinity, minHeight: viewport(isBleed: isBleed), alignment: .topLeading)
        walkRows(car, inspection).padding(.top, 6)
        carRows(car, isStop: false)
        InspectionTimeline(car: car).padding(.top, Lupe.groupGap)
    }

    /// Schaden gefunden: das Foto randlos bis unter die Uhr, darauf die beiden Kapseln, darunter Auswahl, Hinweise, Betrag und Frage.
    @ViewBuilder
    private func damageFirst(_ car: Car, _ inspection: Inspection) -> some View {
        let width: CGFloat = screenWidth > 0 ? screenWidth : 375
        let texts: CGFloat = factsHeight > 0 ? factsHeight : 290
        let fit = DamageFit(viewport: viewport(isBleed: true), texts: texts, width: width, clock: clock)
        let image: UIImage? = shownImage(inspection)
        let behindClock: CGFloat = clock
        if let finding = shown(inspection) {
            DamageHero(finding: finding, paint: car.paint, form: car.form, items: items(inspection, car.form), image: image,
                       size: CGSize(width: width, height: fit.height), clock: clock, onTap: { openReport(inspection.id) })
                .overlay(alignment: .top) {
                    header(image == nil ? .onSoft : .onPhoto)
                        .padding(.horizontal, Lupe.margin)
                        .padding(.top, clock + DamageHero.headGap)
                        .accessibilitySortPriority(1)
                }
                .onGeometryChange(for: Bool.self) { $0.frame(in: .global).maxY > behindClock } action: { isPhotoUp = $0 }
                .padding(.horizontal, -Lupe.margin)
        }
        damageWords(car, inspection)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { factsHeight = $0 }
    }

    /// Ohne Fund oder unterwegs: Überschrift und Hinweise, das Bild, darunter Rat und Betrag.
    @ViewBuilder
    private func calmFirst(_ car: Car, _ inspection: Inspection) -> some View {
        let isShort: Bool = GarageFit.isShort(screen)
        let fit = GarageFit(viewport: viewport(isBleed: false), texts: headGap + topHeight + factsHeight)
        header().padding(.top, headGap)
        boldTop(car, inspection, isShort: isShort)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { topHeight = $0 }
        if fit.isWhole { hero(car, inspection, height: fit.height).padding(.top, 14) }
        facts(car, inspection)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { factsHeight = $0 }
            .padding(.top, 14)
        if !fit.isWhole { hero(car, inspection, height: fit.height).lupeWholeLine().padding(.top, 18) }
    }

    /// Alles unter dem Schadensfoto.
    private func damageWords(_ car: Car, _ inspection: Inspection) -> some View {
        let isShort: Bool = GarageFit.isShort(screen)
        return VStack(alignment: .leading, spacing: 0) {
            // Warnungen, die das Fahren einschränken, stehen immer zuerst.
            notices(inspection, isShort: isShort)
            if inspection.counted.count > 1 { damageList(car, inspection).padding(.top, 12) }
            discardedLine(car)
            offerTitle(car, inspection, isShort: isShort).padding(.top, isShort ? 12 : 18)
            if !shownQuestion(inspection).isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    LupeRule()
                    question(inspection).padding(.top, isShort ? 10 : 14)
                }
                .lupeWholeLine()
                .padding(.top, isShort ? 10 : 16)
            }
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 10)
    }

    /// „Biete 500–900 € weniger“ als Überschrift, darunter wofür, wovon und woher. Muss das Auto erst in die Werkstatt oder ist erst etwas
    /// zu klären, steht dieses Urteil groß und der Betrag darunter; ebenso ohne Betrag.
    private func offerTitle(_ car: Car, _ inspection: Inspection, isShort: Bool) -> some View {
        let sums = CarSums(inspection, car)
        let isOffer: Bool = sums.hasRange && Rules.verdict(inspection, listedKm: car.mileageKm) == .withDiscount
        // Die Spanne bleibt in einer Zeile zusammen.
        let amount: String = sums.rangeText.replacingOccurrences(of: "–", with: "\u{2060}–\u{2060}")
        return VStack(alignment: .leading, spacing: 4) {
            TitleText(text: isOffer ? T("garage.room", amount) : headline(car, inspection), size: isShort ? 26 : 31)
            if sums.hasRange, !isOffer { Text(roomLine(amount)).foregroundStyle(Lupe.fg) }
            if let together = sums.togetherText { Text(together).lupe(.bodyStrong).foregroundStyle(Lupe.fg) }
            Text(offerSource(sums, isSample: inspection.hasSample)).lupe(.body).monospacedDigit().foregroundStyle(Lupe.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .lupeWholeLine()
    }

    /// „Verlangt: 12.900 €. Beispiel. Von der KI geschätzt. Kein Gutachten.“
    private func offerSource(_ sums: CarSums, isSample: Bool) -> String {
        let asking: String? = sums.askingText.map { T("garage.room.of", $0) + "." }
        let sample: String? = isSample ? T("demo.tag") + "." : nil
        return [asking, sample, T("report.basis")].compactMap { $0 }.joined(separator: " ")
    }

    @ViewBuilder
    private func boldFile(_ car: Car, _ inspection: Inspection) -> some View {
        if inspection.driveStops.isEmpty {
            largeCalmFile(car, inspection)
        } else {
            Group { stopFile(car, inspection) }.environment(\.quietFindings, true)
        }
        carRows(car, isStop: !inspection.driveStops.isEmpty)
    }

    /// Sehr große Schrift: Rat, Betrag und Taste vor den Bildern.
    @ViewBuilder
    private func largeCalmFile(_ car: Car, _ inspection: Inspection) -> some View {
        boldTop(car, inspection, isShort: GarageFit.isShort(screen))
        facts(car, inspection).padding(.top, 18)
        mainButton(car, inspection).padding(.top, 18)
        foundRows(car, inspection).padding(.top, 10)
        walkRows(car, inspection).padding(.top, 6)
    }

    /// Der gezeigte Schaden: der angetippte, sonst der wichtigste.
    private func shown(_ inspection: Inspection) -> Finding? {
        inspection.counted.first { $0.id == picked } ?? inspection.counted.first
    }

    private func shownImage(_ inspection: Inspection) -> UIImage? {
        shown(inspection).flatMap { store.image(of: $0, in: inspection) }
    }

    /// „1 Riss  2 Delle  3 Glas“. Ein Tipp wechselt Foto, Ring, Schild und Frage.
    private func damageList(_ car: Car, _ inspection: Inspection) -> some View {
        let all: [LensItem] = items(inspection, car.form)
        let named: [LensItem] = Array(all.prefix(1 + DamageHero.named(others: all.count - 1)))
        return DamageList(items: named, selected: shown(inspection)?.id ?? UUID()) { picked = $0 }
    }

    /// „Nicht weiterfahren“: rote Fläche als einziges Rot, direkt darunter die Taste „Was jetzt zu tun ist“, dann jede weitere fahrverbietende
    /// Warnung offen mit ganzem Wortlaut. Alles andere ist eine einzige Liste gleicher Zeilen: übrige Hinweise, Prüfbericht, Schäden, neuer
    /// Rundgang. Kein Schadenfoto, kein zweiter Knopf.
    @ViewBuilder
    private func stopFile(_ car: Car, _ inspection: Inspection) -> some View {
        let isShort: Bool = GarageFit.isShort(screen)
        let fit = StopFit(screen: screen, texts: headGap + topHeight + stopHeight)
        VStack(alignment: .leading, spacing: 0) {
            discardedLine(car)
            StopLead(stops: inspection.driveStops, isShort: isShort).padding(.top, 12)
        }
        .lupeWholeWords()
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { topHeight = $0 }
        VStack(alignment: .leading, spacing: 0) {
            stepsButton(inspection).padding(.top, StopFit.gap)
            stopWarnings(inspection, isShort: isShort)
            if !(Rules.verdict(inspection, listedKm: car.mileageKm) == .doNotDrive && inspection.driveStops.contains(where: \.namesWorkshop)) {
                // Das Urteil nur, wenn es mehr sagt als die rote Fläche.
                verdict(inspection, car).lupeWholeWords().lupeWholeLine().padding(.top, 14)
            }
            stopHints(inspection).padding(.top, 10)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { stopHeight = $0 }
        if !isLarge, !isDamage(inspection) {
            hero(car, inspection, height: fit.height).lupeWholeLine().padding(.top, StopFit.gap)
        }
        stopRows(car, inspection)
        stopFacts(inspection).padding(.top, 14)
    }

    /// Die Hauptaktion bei Gefahr. Eine Nummer zum Anrufen hat die App nicht, darum verspricht sie auch keine.
    private func stepsButton(_ inspection: Inspection) -> some View {
        Button {
            Haptics.tap()
            sheet = .stopSteps(inspection.id)
        } label: { Text(T("stop.now")) }
            .buttonStyle(LupeButtonStyle())
            .accessibilityIdentifier("stopNow")
    }

    private func isDamage(_ inspection: Inspection) -> Bool { inspection.isComplete && !inspection.counted.isEmpty }

    @ViewBuilder
    private func discardedLine(_ car: Car) -> some View {
        if car.discarded {
            Text(T("garage.discarded")).lupe(.bodyStrong).foregroundStyle(Lupe.mute).padding(.top, 10)
        }
    }

    /// Überschrift und alles, was vor dem Bild zu lesen sein muss: Leuchten, Profil, Tacho, nicht Geprüftes.
    private func boldTop(_ car: Car, _ inspection: Inspection, isShort: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            discardedLine(car)
            TitleText(text: headline(car, inspection), size: isShort ? 26 : 33).padding(.top, isShort ? 6 : 14)
            notices(inspection, isShort: isShort)
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Leuchten, Profil, Tacho und nicht Geprüftes, jeweils mit ganzem Wortlaut.
    private func notices(_ inspection: Inspection, isShort: Bool) -> some View {
        let gap: CGFloat = isShort ? 10 : 14
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(inspection.issues, id: \.self) { issue in
                noteRow(issue, isRed: true, isShort: isShort).padding(.top, gap)
            }
            if !inspection.uncheckedLines.isEmpty {
                NoticeRow(sign: "questionmark.circle", head: T("report.unchecked"), lines: inspection.uncheckedLines, isShort: isShort)
                    .padding(.top, gap)
            }
        }
    }

    /// Jede weitere Warnung, die das Fahren verbietet oder davon abhängig macht: immer offen mit vollem Wortlaut.
    private func stopWarnings(_ inspection: Inspection, isShort: Bool) -> some View {
        let warnings: [StationIssue] = inspection.issuesBesideStop.filter(\.limitsDriving)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(warnings, id: \.self) { issue in
                noteRow(issue, isRed: false, isShort: isShort).lupeWholeLine().padding(.top, StopFit.gap)
            }
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Alles Übrige in je einer Zeile; ein Tipp öffnet den Prüfbericht mit Erklärung und Rat.
    private func stopHints(_ inspection: Inspection) -> some View {
        let issues: [StationIssue] = inspection.issuesBesideStop.filter { !$0.limitsDriving }
        let unchecked: String = inspection.uncheckedStations.map(\.title).joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(issues, id: \.self) { issue in
                boldRow(rowText(issue.text)) { openReport(inspection.id) }
            }
            if !unchecked.isEmpty {
                boldRow(T("report.unchecked") + ": " + rowText(unchecked)) { openReport(inspection.id) }
            }
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Weiche Trennstellen nur bei sehr großer Schrift.
    private func rowText(_ text: String) -> String { isLarge ? text : text.replacingOccurrences(of: "\u{00AD}", with: "") }

    /// Ganz unten: der Stand des Rundgangs und „Kein Gutachten“.
    private func stopFacts(_ inspection: Inspection) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if !inspection.isComplete {
                Text(T("walk.done", inspection.doneCount)).font(.body).foregroundStyle(Lupe.mute).lupeWholeLine()
            }
            basis(isSample: inspection.hasSample).lupeWholeLine()
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func noteRow(_ issue: StationIssue, isRed: Bool, isShort: Bool) -> some View {
        let words = NoticeWords(issue.text, softBreaks: isLarge)
        return NoticeRow(sign: "exclamationmark.triangle", head: words.head, lines: [words.rest].compactMap { $0 }, isRed: isRed, isShort: isShort)
    }

    /// Unterwegs zählt, wie weit der Rundgang ist, danach das Urteil. „Erst …, dann …“ bricht am Komma um.
    private func headline(_ car: Car, _ inspection: Inspection) -> String {
        guard inspection.isComplete else { return T("walk.done", inspection.doneCount) }
        let text: String = T(Rules.verdict(inspection, listedKm: car.mileageKm).key)
        return isLarge ? text : text.replacingOccurrences(of: ", ", with: ",\n")
    }

    /// Unterwegs die Tafel mit dem nächsten Schritt; ohne Fund das Auto mit dem Stand jeder Station.
    @ViewBuilder
    private func hero(_ car: Car, _ inspection: Inspection, height: CGFloat) -> some View {
        if !inspection.isComplete {
            WalkBoard(inspection: inspection, paint: car.paint, form: car.form, items: items(inspection, car.form), height: height,
                      photo: { boardPhoto($0, inspection) }, onTap: { openTile($0, inspection) })
        } else {
            // Die Karte hat oben und unten 16 Punkt eigene Luft.
            CarMap(inspection: inspection, paint: car.paint, form: car.form, height: height - 32,
                   onTap: { openTile(StationTile($0, in: inspection), inspection) })
                .frame(maxWidth: .infinity)
        }
    }

    /// Was zu tun ist und um wie viel es geht.
    private func facts(_ car: Car, _ inspection: Inspection) -> some View {
        let sums = CarSums(inspection, car)
        return VStack(alignment: .leading, spacing: 0) {
            if inspection.isComplete {
                if inspection.remarkCount == 0 {
                    Text(T("report.noFindings", inspection.doneCount)).font(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .lupeWholeLine()
                        .padding(.bottom, 8)
                }
                question(inspection).padding(.bottom, 10)
                money(sums, isSample: inspection.hasSample).lupeWholeLine()
            } else {
                verdict(inspection, car).lupeWholeLine().padding(.bottom, 8)
                if sums.hasRange {
                    Text(soFar(sums, inspection.hasSample)).font(.body.monospacedDigit()).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let asking = sums.askingText { offer(asking).padding(.top, 4) }
            }
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func shownQuestion(_ inspection: Inspection) -> String { shown(inspection)?.question.trimmed ?? "" }

    /// Die Frage zum gezeigten Schaden, wörtlich zum Vorlesen; darüber steht immer, wem man sie stellt.
    @ViewBuilder
    private func question(_ inspection: Inspection) -> some View {
        let text: String = shownQuestion(inspection)
        if !text.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("garage.askFirst")).lupe(.body).foregroundStyle(Lupe.mute)
                Text(T("garage.quote", text)).lupe(.head).foregroundStyle(Lupe.fg)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("garage.askFirst") + ": " + text)
        }
    }

    /// Betrag, wofür er gilt und woher er kommt: eine Fläche, erscheint nur zusammen.
    private func money(_ sums: CarSums, isSample: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            amounts(sums)
            basis(isSample: isSample)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, GarageFit.isShort(screen) ? 8 : 12)
        .background(Lupe.soft, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Ein ganzer Satz mit großem Betrag: „Biete 800–1.550 € weniger“, darunter „Für 3 Schäden zusammen“ und „Verlangt: 12.900 €“.
    @ViewBuilder
    private func amounts(_ sums: CarSums) -> some View {
        if sums.hasRange {
            VStack(alignment: .leading, spacing: 5) {
                Text(roomLine(sums.rangeText))
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) { amountNotes(sums, isLine: true) }
                    VStack(alignment: .leading, spacing: 3) { amountNotes(sums, isLine: false) }
                }
            }
            .foregroundStyle(Lupe.fg)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
        } else if let asking = sums.askingText {
            offer(asking)
        }
    }

    /// Was der Betrag umfasst und wovon er abgeht; in einer Zeile links und rechts.
    @ViewBuilder
    private func amountNotes(_ sums: CarSums, isLine: Bool) -> some View {
        if let together = sums.togetherText { Text(together).lupe(.body) }
        if isLine, sums.togetherText != nil, sums.askingText != nil { Spacer(minLength: 0) }
        if let asking = sums.askingText { Text(T("garage.room.of", asking)).lupe(.body).monospacedDigit() }
    }

    /// Der Betrag steht groß im Satz.
    private func roomLine(_ amount: String) -> AttributedString {
        var line = AttributedString(T("garage.room", amount))
        line.font = Font.body.weight(.semibold)
        let big: Font = .title2.weight(.semibold).monospacedDigit()
        if let range = line.range(of: amount) { line[range].font = big }
        return line
    }

    /// Angebot allein in einer Zeile; bei sehr großer Schrift darf es umbrechen.
    @ViewBuilder
    private func offer(_ price: String) -> some View {
        if isLarge {
            Text(T("reports.row.price") + " " + price).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(T("reports.row.price")).font(.body).foregroundStyle(Lupe.mute)
                Text(price).font(.body.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
            }
            .lineLimit(1)
        }
    }

    /// „Beispiel. Von der KI geschätzt. Kein Gutachten.“
    private func basis(isSample: Bool) -> some View {
        let source: String = T("report.basis")
        return Text(isSample ? T("demo.tag") + ". " + source : source).lupe(.body).foregroundStyle(Lupe.fg)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Weitere Schäden, der Stand der Stationen, neuer Rundgang.
    private func walkRows(_ car: Car, _ inspection: Inspection) -> some View {
        // Was das Bild und seine Liste schon nennen, steht hier nicht noch einmal.
        let told: Int = 1 + DamageHero.named(others: inspection.counted.count - 1)
        let others: [Finding] = isLarge ? [] : Array(inspection.counted.dropFirst(told))
        return VStack(alignment: .leading, spacing: 0) {
            if inspection.isComplete {
                ForEach(Array(others.enumerated()), id: \.element.id) { index, finding in
                    boldRow(finding.title, number: index + told + 1) { openReport(inspection.id) }
                }
                if inspection.clearCount > 0 { boldRow(Fmt.clear(inspection.clearCount)) { openReport(inspection.id) } }
                boldRow(T("garage.newWalk")) { newWalk(car.id) }
            } else {
                boldRow(T("garage.report"), StationText.count(inspection)) { openReport(inspection.id) }
            }
        }
    }

    /// „Nicht weiterfahren“: der Prüfbericht, die gefundenen Schäden in einer Zeile, der neue Rundgang; unterwegs der Rundgang und der Bericht.
    /// Angaben und Fahrgestellnummer liegen hinter dem Namen im Kopf.
    private func stopRows(_ car: Car, _ inspection: Inspection) -> some View {
        // Unterwegs nennt die Tafel die Funde; bei sehr großer Schrift gibt es sie nicht.
        let found: String? = inspection.isComplete || isLarge ? StationText.found(inspection.counted.map(\.title)) : nil
        return VStack(alignment: .leading, spacing: 0) {
            boldRow(mainTitle(inspection)) { goOn(car, inspection) }
            if let found { boldRow(found) { openReport(inspection.id) } }
            if inspection.isComplete {
                boldRow(T("garage.newWalk")) { newWalk(car.id) }
            } else {
                boldRow(T("garage.report"), StationText.count(inspection)) { openReport(inspection.id) }
            }
        }
    }

    /// Fahrgestellnummer und Angaben zum Auto. Bei „Nicht weiterfahren“ nur Name und Angaben, ohne Zeilen zum Antippen.
    private func carRows(_ car: Car, isStop: Bool) -> some View {
        let vin: String? = car.vin.isEmpty ? nil : "…" + String(car.vin.suffix(6))
        return VStack(alignment: .leading, spacing: 0) {
            if !isStop { boldRow(T("garage.vin"), vin) { sheet = .vin } }
            VStack(alignment: .leading, spacing: 2) {
                Text(car.displayName).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                if !subline(car).isEmpty {
                    Text(subline(car).joined(separator: " · ")).lupe(.body).foregroundStyle(Lupe.mute)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .lupeWholeLine()
            .padding(.top, 14)
            if !isStop { LinkRow(title: T("garage.edit"), height: Self.row) { sheet = .editCar(car) }.lupeWholeLine() }
        }
    }

    private func boldRow(_ title: String, _ value: String? = nil, number: Int? = nil, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            LinkRow(title: title, value: value, height: Self.row, number: number, action: action)
            LupeRule()
        }
        .lupeWholeLine()
    }

    /// Vor dem ersten Foto: die zwölf Stellen als Tafel, der Knopf, dann alles Weitere. Antippen beginnt den Rundgang an dieser Station.
    /// Ein unklares Foto aus einem angefangenen Rundgang bleibt auf seiner Kachel zu sehen.
    @ViewBuilder
    private func boldStart(_ car: Car) -> some View {
        let begun: Inspection? = store.latestInspection(for: car.id)
        WalkBoard(inspection: begun ?? Inspection(carID: car.id, started: .now), paint: car.paint, form: car.form, items: [], isPreview: true,
                  photo: { station in begun.flatMap { boardPhoto(station, $0) } }, onTap: { openWalk(car.id, $0.station) })
            .padding(.top, 12)
        mainButton(car, nil).padding(.top, 14)
        links(car, nil).padding(.top, 4)
    }

    /// Ein Fund steht im Bericht erklärt; jede andere Station öffnet der Rundgang.
    private func openTile(_ tile: StationTile, _ inspection: Inspection) {
        switch tile.mark {
        case .found: openReport(inspection.id)
        case .next, .open, .clear, .unchecked: resumeWalk(inspection.id, tile.station)
        }
    }

    /// Das Foto des wichtigsten Funds, sonst das erste Foto der Station.
    private func boardPhoto(_ station: StationID, _ inspection: Inspection) -> WalkBoard.Photo? {
        for finding in StationTile.findings(station, in: inspection) {
            if let image = store.image(of: finding, in: inspection) { return WalkBoard.Photo(image: image, spot: finding.spot) }
        }
        guard let name = inspection.record(station).photos.first,
              let image = store.image(name, inspectionID: inspection.id) else { return nil }
        return WalkBoard.Photo(image: image, spot: nil)
    }

    private func verdict(_ inspection: Inspection, _ car: Car) -> some View {
        Text(T(Rules.verdict(inspection, listedKm: car.mileageKm).key)).lupe(.head).foregroundStyle(Lupe.fg)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Bei Beispielen sagt schon die Zeile am Betrag, dass es eines ist.
    private func rangeCaption(_ isSample: Bool) -> String { T(isSample ? "paywall.sample" : "report.range") }

    private func name(_ car: Car) -> some View {
        Button { sheet = .editCar(car) } label: {
            VStack(alignment: .leading, spacing: 2) {
                TitleText(text: car.displayName)
                    .multilineTextAlignment(.leading)
                if !isLarge, !subline(car).isEmpty {
                    Text(subline(car).joined(separator: " · ")).lupe(.body).foregroundStyle(Lupe.mute)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("garage.edit"))
    }

    private func subline(_ car: Car) -> [String] {
        [car.firstRegistration.trimmed.isEmpty ? nil : T("car.firstReg.short", car.firstRegistration.trimmed),
         car.mileageKm.map { Fmt.distance(km: $0) },
         car.place.trimmed.isEmpty ? nil : car.place.trimmed].compactMap { $0 }
    }

    private func items(_ inspection: Inspection, _ form: CarForm) -> [LensItem] {
        LensItem.items(inspection, form: form) { store.image(of: $0, in: inspection) }
    }

    @ViewBuilder
    private func picture(_ car: Car, _ inspection: Inspection?) -> some View {
        if let inspection {
            FindingsCar(paint: car.paint, form: car.form, items: items(inspection, car.form)) { _ in openReport(inspection.id) }
                .padding(.horizontal, -Lupe.margin)
                .padding(.top, 6)
        } else {
            CarPicture(paint: car.paint, form: car.form, height: 350)
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
        }
    }

    /// Warnleuchte, Tacho, Reifen: Auffälliges ohne eigenes Foto am Auto.
    @ViewBuilder
    private func issues(_ inspection: Inspection) -> some View {
        if !inspection.driveStops.isEmpty { StopNotice(stops: inspection.driveStops).padding(.top, 8) }
        otherIssues(inspection)
    }

    @ViewBuilder
    private func otherIssues(_ inspection: Inspection) -> some View {
        ForEach(inspection.issues.filter { !$0.isStop }, id: \.self) { issue in
            IssueLine(text: issue.text).padding(.top, 8)
        }
        UncheckedNote(lines: inspection.uncheckedLines).padding(.top, inspection.uncheckedLines.isEmpty ? 0 : 8)
    }

    @ViewBuilder
    private func sums(_ sums: CarSums, isSample: Bool) -> some View {
        if sums.hasRange {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(sums.rangeText)
                        .lupeSize(46, .regular).tracking(-1.4)
                        .foregroundStyle(Lupe.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    if let asking = sums.askingText { askingLine(asking).fixedSize() }
                }
                Text(rangeCaption(isSample)).font(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        } else if let asking = sums.askingText {
            askingLine(asking).padding(.top, 6)
        }
    }

    /// Angefangener Rundgang: Groß steht, wie weit er ist. Der Betrag ist noch vorläufig und bleibt klein.
    private func progress(_ inspection: Inspection, _ sums: CarSums) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("walk.done", inspection.doneCount))
                .lupeSize(46, .regular).tracking(-1.4)
                .foregroundStyle(Lupe.fg)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if sums.hasRange {
                Text(soFar(sums, inspection.hasSample)).font(.body.monospacedDigit()).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let asking = sums.askingText { askingLine(asking).padding(.top, 4) }
        }
        .accessibilityElement(children: .combine)
    }

    private func soFar(_ sums: CarSums, _ isSample: Bool) -> String { T(isSample ? "garage.soFar.sample" : "garage.soFar", sums.rangeText) }

    private func askingLine(_ price: String) -> some View {
        HStack(spacing: 5) {
            Text(T("reports.row.price")).lupe(.body).foregroundStyle(Lupe.mute)
            Text(price).lupe(.bodyStrong).monospacedDigit().foregroundStyle(Lupe.fg)
        }
        .lineLimit(1)
    }

    // MARK: Sehr große Schrift: erst Beträge und Knopf, dann die Funde als Liste, dann das Auto

    @ViewBuilder
    private func largeFile(_ car: Car, _ inspection: Inspection?) -> some View {
        if let inspection {
            let sums = CarSums(inspection, car)
            verdict(inspection, car).padding(.top, 6)
            if !inspection.isComplete {
                AmountBlock(text: T("walk.done", inspection.doneCount), caption: sums.hasRange ? soFar(sums, inspection.hasSample) : nil)
                    .padding(.top, 14)
            } else if sums.hasRange {
                AmountBlock(text: sums.rangeText, caption: rangeCaption(inspection.hasSample)).padding(.top, 14)
            }
            if let asking = sums.askingText {
                Text(T("reports.row.price") + " " + asking).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            mainButton(car, inspection).padding(.top, 18)
            issues(inspection)
            foundRows(car, inspection).padding(.top, 10)
            VStack(alignment: .leading, spacing: 4) {
                if inspection.hasSample { Text(T("demo.tag")) }
                Text(Fmt.clear(inspection.clearCount))
                ForEach(subline(car), id: \.self) { Text($0) }
            }
            .font(.body)
            .foregroundStyle(Lupe.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 16)
        } else {
            mainButton(car, nil).padding(.top, 18)
        }
        // Mit Funden steht das Auto schon neben jedem Foto.
        if inspection?.counted.isEmpty ?? true {
            CarPicture(paint: car.paint, form: car.form, height: 300)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
        }
        links(car, inspection)
            .padding(.top, 12)
    }

    private func foundRows(_ car: Car, _ inspection: Inspection) -> some View {
        let places: [LensItem] = items(inspection, car.form)
        return VStack(spacing: 0) {
            ForEach(inspection.counted) { finding in
                FindingRow(finding: finding, image: store.image(of: finding, in: inspection),
                           place: place(places.filter { $0.id == finding.id }, car)) { openReport(inspection.id) }
                LupeRule()
            }
        }
    }

    private func place(_ items: [LensItem], _ car: Car) -> ParkedCar {
        ParkedCar(paint: car.paint, form: car.form, items: items, height: 132)
    }

    // MARK: Aktionen

    private func mainButton(_ car: Car, _ inspection: Inspection?) -> some View {
        Button {
            goOn(car, inspection)
        } label: { Text(mainTitle(inspection)) }
            .buttonStyle(LupeButtonStyle())
    }

    private func goOn(_ car: Car, _ inspection: Inspection?) {
        Haptics.tap()
        if let inspection, inspection.isComplete {
            openReport(inspection.id)
        } else if let inspection {
            resumeWalk(inspection.id, nil)
        } else {
            openWalk(car.id, nil)
        }
    }

    private func mainTitle(_ inspection: Inspection?) -> String {
        guard let inspection else { return T("garage.startWalk") }
        if inspection.isComplete { return T(isLarge ? "garage.report.short" : "garage.report") }
        return T("garage.continue")
    }

    /// Niedrige Zeilen: So stehen unter dem Knopf ganze Zeilen statt einer halben über der Leiste.
    private func links(_ car: Car, _ inspection: Inspection?) -> some View {
        let vin: String? = car.vin.isEmpty ? nil : "…" + String(car.vin.suffix(6))
        return VStack(spacing: 0) {
            LinkRow(title: T("garage.vin"), value: vin, height: Self.row) { sheet = .vin }.lupeWholeLine()
            LupeRule()
            if let inspection {
                if inspection.isComplete {
                    LinkRow(title: T("garage.newWalk"), height: Self.row) { newWalk(car.id) }.lupeWholeLine()
                } else {
                    LinkRow(title: T("garage.report"), value: StationText.count(inspection), height: Self.row) { openReport(inspection.id) }
                        .lupeWholeLine()
                }
                LupeRule()
            }
            LinkRow(title: T("garage.edit"), height: Self.row) { sheet = .editCar(car) }.lupeWholeLine()
        }
    }

    private static let row: CGFloat = 44

    // MARK: Leer

    private var emptyGarage: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleText(text: T("garage.empty.title"))
            Text(T(isBold && isFirstFree ? "garage.empty.free" : "garage.empty.text")).font(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            if isLarge { startButton.padding(.top, 18) }
            if isBold {
                // Die zwölf Stellen, die gleich fotografiert werden; jede Kachel beginnt wie der Knopf mit den Angaben zum Auto.
                WalkBoard(inspection: Inspection(carID: UUID(), started: .now), paint: nil, form: .compact, items: [], isPreview: true,
                          photo: { _ in nil }, onTap: { _ in sheet = .newInspection })
                    .padding(.top, 12)
                startButton.padding(.top, 14)
            } else {
                CarPicture(paint: nil, height: 330)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                if !isLarge { startButton.padding(.top, 22) }
            }
            LinkRow(title: T("garage.vin")) { sheet = .vin }
                .padding(.top, 8)
        }
    }

    /// „Die erste Besichtigung ist gratis“ steht nur da, solange es stimmt und noch kein Abo läuft.
    private var isFirstFree: Bool { !store.freeInspectionUsed && !core.purchases.hasAccess }

    private var startButton: some View {
        Button { sheet = .newInspection } label: { Text(T("tab.start")) }
            .buttonStyle(LupeButtonStyle())
    }
}
