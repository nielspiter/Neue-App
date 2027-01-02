import SwiftUI
import PhotoCore

/// Garage (Start): das Auto groß in seiner Lackfarbe mit den benannten Fotos seiner Funde, darunter das Urteil, direkt daran der Spielraum
/// und eine Hauptaktion. Bei sehr großer Schrift stehen erst Urteil, Beträge und Knopf da, dann die Funde als Liste.
struct GarageView: View {
    @Environment(GarageStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung, gemessen: sichtbare Höhe, Überschrift samt Hinweisen, Frage und Betrag. Das Bild bekommt den Rest.
    @State private var screenHeight: CGFloat = 0
    @State private var topHeight: CGFloat = 0
    @State private var factsHeight: CGFloat = 0
    /// Nur bei „Nicht weiterfahren“, gemessen: alles zwischen roter Fläche und Bild.
    @State private var stopHeight: CGFloat = 0
    /// Mehrere Schäden: Höhe ihrer Liste und der angetippte; ohne Tipp der wichtigste.
    @State private var listHeight: CGFloat = 44
    @State private var picked: UUID?
    @Binding var sheet: LupeSheet?
    /// Rundgang eines Autos beginnen (Auto-ID), optional gleich an einer Station.
    let openWalk: (UUID, StationID?) -> Void
    /// Genau diesen Rundgang öffnen (Rundgang-ID), auch wenn er fertig ist.
    let resumeWalk: (UUID, StationID?) -> Void
    let newWalk: (UUID) -> Void
    let openReport: (UUID) -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung zum Testen.
    private var isNew: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Vor dem ersten Foto zeigt sie alle zwölf Stationen als Tafel. Bei sehr großer Schrift gilt dort der bisherige Aufbau.
    private var isBold: Bool { isNew && !isLarge }
    /// Sichtbare Höhe, vor dem Messen die eines gängigen iPhones.
    private var screen: CGFloat { screenHeight > 0 ? screenHeight : 753 }
    /// iPhones mit Home-Taste haben unter der Uhr keinen freien Streifen: Dort rücken die Knöpfe im Kopf selbst ab.
    private var headGap: CGFloat { isNew && GarageFit.isShort(screen) ? 8 : 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header.padding(.top, headGap)
                    if let car = store.currentCar {
                        carFile(car)
                    } else {
                        emptyGarage
                    }
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.bottom, Lupe.groupGap)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { screenHeight = $0 }
            .lupeFold(isNew ? screen : nil)
            .lupeTopBar()
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Kopf: links die Autowahl, rechts „Auto prüfen“

    private var header: some View {
        HStack(spacing: 12) {
            if let car = store.currentCar, isNew, shownInspection(car) != nil {
                carPill(car)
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
            if store.currentCar != nil { newCarButton }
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
    private func carPill(_ car: Car) -> some View {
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
            .foregroundStyle(Lupe.fg)
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .frame(minHeight: 44)
            .background(Lupe.soft, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(Rectangle())
        }
    }

    private var newCarButton: some View {
        Button {
            Haptics.tap()
            sheet = .newInspection
        } label: {
            HStack(spacing: 6) {
                Glyph(kind: .plus, size: isLarge ? 24 : 18, lineWidth: 2)
                // Bei großer Schrift bleibt nur das Zeichen, sonst verdrängte der Knopf die Autowahl.
                if !isLarge { Text(T("garage.newCar")).lupe(.bodyStrong).lineLimit(1).fixedSize() }
            }
            .foregroundStyle(isLarge ? Lupe.onAc : Lupe.fg)
            .padding(.leading, isLarge ? 0 : 12)
            .padding(.trailing, isLarge ? 0 : 16)
            .frame(minWidth: isLarge ? 52 : 44, minHeight: isLarge ? 52 : 44)
            .background(isLarge ? Lupe.btn : Lupe.soft, in: Capsule())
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

    // MARK: Neue Gestaltung: Überschrift und Hinweise, das Bild, Frage und Betrag, Taste, Zeilen

    @ViewBuilder
    private func boldFile(_ car: Car, _ inspection: Inspection) -> some View {
        if inspection.driveStops.isEmpty {
            calmFile(car, inspection)
        } else {
            Group { stopFile(car, inspection) }.environment(\.quietFindings, true)
        }
        carRows(car, isStop: !inspection.driveStops.isEmpty)
    }

    @ViewBuilder
    private func calmFile(_ car: Car, _ inspection: Inspection) -> some View {
        let texts: CGFloat = headGap + topHeight + factsHeight
        let least: CGFloat = isDamage(inspection) ? GarageFit.lowestDamage : GarageFit.lowest
        let hasList: Bool = isDamage(inspection) && inspection.counted.count > 1
        // Die Liste der Schäden gehört unter das Bild. Auf niedrigen iPhones behält das Bild den Platz, dann folgt sie nach der Taste.
        let withList = GarageFit(screen: screen, texts: texts + listHeight + Self.listGap, least: least)
        let isListAbove: Bool = hasList && withList.isWhole
        let fit: GarageFit = isListAbove ? withList : GarageFit(screen: screen, texts: texts, least: least)
        boldTop(car, inspection, isShort: GarageFit.isShort(screen))
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { topHeight = $0 }
        if isLarge {
            // Sehr große Schrift: Rat, Betrag und Taste vor den Bildern.
            facts(car, inspection).padding(.top, 18)
            mainButton(car, inspection).padding(.top, 18)
            foundRows(car, inspection).padding(.top, 10)
            walkRows(car, inspection).padding(.top, 6)
        } else {
            if fit.isWhole { hero(car, inspection, height: fit.height).padding(.top, 14) }
            if isListAbove { damageList(car, inspection).padding(.top, Self.listGap) }
            facts(car, inspection)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { factsHeight = $0 }
                .padding(.top, 14)
            mainButton(car, inspection).padding(.top, 14)
            if !fit.isWhole { lowHero(car, inspection, height: fit.height) }
            if hasList, !isListAbove { damageList(car, inspection).lupeWholeLine().padding(.top, 14) }
            walkRows(car, inspection).padding(.top, 6)
        }
    }

    private static let listGap: CGFloat = 10

    /// Der gezeigte Schaden: der angetippte, sonst der wichtigste.
    private func shown(_ inspection: Inspection) -> Finding? {
        inspection.counted.first { $0.id == picked } ?? inspection.counted.first
    }

    /// „1 Riss  2 Delle  3 Glas“, jede Nummer wie am Auto.
    private func damageList(_ car: Car, _ inspection: Inspection) -> some View {
        let all: [LensItem] = items(inspection, car.form)
        let named: [LensItem] = Array(all.prefix(1 + DamageHero.named(others: all.count - 1)))
        return DamageList(items: named, selected: shown(inspection)?.id ?? UUID()) { picked = $0 }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
    }

    /// „Nicht weiterfahren“: rote Fläche als einziges Rot, direkt darunter die Taste „Was jetzt zu tun ist“, dann jede weitere fahrverbietende
    /// Warnung offen mit ganzem Wortlaut. Kein Schadenfoto und höchstens zwei Zeilen unten: Alles Weitere steht im Prüfbericht.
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
            stopHints(inspection)
            nextButton(car, inspection).lupeWholeLine().padding(.top, 14)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { stopHeight = $0 }
        if !isLarge, !isDamage(inspection) {
            hero(car, inspection, height: fit.height).lupeWholeLine().padding(.top, StopFit.gap)
        }
        stopFacts(car, inspection).padding(.top, 14)
        stopRows(car, inspection).padding(.top, 6)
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

    /// Bericht oder weiterer Rundgang bleibt erreichbar, tritt aber zurück.
    private func nextButton(_ car: Car, _ inspection: Inspection) -> some View {
        Button { goOn(car, inspection) } label: { Text(mainTitle(inspection)) }
            .buttonStyle(OutlineButtonStyle())
    }

    private func isDamage(_ inspection: Inspection) -> Bool { inspection.isComplete && !inspection.counted.isEmpty }

    /// Das Bild unterhalb des ersten Blicks: nie angeschnitten über der Menüleiste, es erscheint, sobald es ganz hereinrollt.
    private func lowHero(_ car: Car, _ inspection: Inspection, height: CGFloat) -> some View {
        hero(car, inspection, height: height).lupeWholeLine().padding(.top, 18)
    }

    @ViewBuilder
    private func discardedLine(_ car: Car) -> some View {
        if car.discarded {
            Text(T("garage.discarded")).lupe(.bodyStrong).foregroundStyle(Lupe.mute).padding(.top, 10)
        }
    }

    /// Überschrift und alles, was vor dem Bild zu lesen sein muss: Leuchten, Profil, Tacho, nicht Geprüftes.
    private func boldTop(_ car: Car, _ inspection: Inspection, isShort: Bool) -> some View {
        let gap: CGFloat = isShort ? 10 : 14
        return VStack(alignment: .leading, spacing: 0) {
            discardedLine(car)
            TitleText(text: headline(car, inspection), size: isShort ? 26 : 33).padding(.top, isShort ? 6 : 14)
            ForEach(inspection.issues, id: \.self) { issue in
                noteRow(issue, isRed: true, isShort: isShort).padding(.top, gap)
            }
            if !inspection.uncheckedLines.isEmpty {
                NoticeRow(sign: "questionmark.circle", head: T("report.unchecked"), lines: inspection.uncheckedLines, isShort: isShort)
                    .padding(.top, gap)
            }
        }
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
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
                NoticeLink(sign: "exclamationmark.triangle", text: issue.text) { openReport(inspection.id) }.lupeWholeLine()
            }
            if !unchecked.isEmpty {
                NoticeLink(sign: "questionmark.circle", text: T("report.unchecked") + ": " + unchecked) { openReport(inspection.id) }.lupeWholeLine()
            }
        }
        .padding(.top, issues.isEmpty && unchecked.isEmpty ? 0 : 8)
        .lupeWholeWords()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Unter der Taste: das Urteil nur, wenn es mehr sagt als die rote Fläche, der Stand des Rundgangs und „Kein Gutachten“.
    private func stopFacts(_ car: Car, _ inspection: Inspection) -> some View {
        let isTold: Bool = Rules.verdict(inspection, listedKm: car.mileageKm) == .doNotDrive && inspection.driveStops.contains(where: \.namesWorkshop)
        return VStack(alignment: .leading, spacing: 6) {
            if !isTold { verdict(inspection, car).lupeWholeLine() }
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

    /// Unterwegs die Tafel mit dem nächsten Schritt, danach der wichtigste Schaden; ohne Fund das Auto mit dem Stand jeder Station.
    @ViewBuilder
    private func hero(_ car: Car, _ inspection: Inspection, height: CGFloat) -> some View {
        if !inspection.isComplete {
            WalkBoard(inspection: inspection, paint: car.paint, form: car.form, items: items(inspection, car.form), height: height,
                      photo: { boardPhoto($0, inspection) }, onTap: { openTile($0, inspection) })
        } else if let finding = shown(inspection) {
            DamageHero(finding: finding, paint: car.paint, form: car.form, items: items(inspection, car.form),
                       image: store.image(of: finding, in: inspection), height: height, onSelect: { picked = $0 },
                       onTap: { openReport(inspection.id) })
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
                question(inspection)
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

    /// Die Frage zum gezeigten Schaden, wörtlich zum Vorlesen; darüber steht immer, wem man sie stellt.
    @ViewBuilder
    private func question(_ inspection: Inspection) -> some View {
        let text: String = shown(inspection)?.question.trimmed ?? ""
        if !text.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: "text.bubble").font(.subheadline.weight(.semibold)).accessibilityHidden(true)
                    Text(T("result.ask")).lupe(.bodyStrong)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .foregroundStyle(Lupe.mute)
                Text(T("garage.quote", text)).lupe(.head).foregroundStyle(Lupe.fg)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("result.ask") + ": " + text)
            .lupeWholeLine()
            .padding(.bottom, 12)
        }
    }

    /// Betrag, wofür er gilt und woher er kommt: eine Fläche, erscheint nur zusammen.
    private func money(_ sums: CarSums, isSample: Bool) -> some View {
        // „Beispiel“ steht neben dem Betrag; ohne Betrag vor „Von der KI geschätzt“.
        let isTagged: Bool = isSample && sums.hasRange
        return VStack(alignment: .leading, spacing: 2) {
            amounts(sums, isSample: isTagged)
            basis(isSample: isSample && !isTagged)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, GarageFit.isShort(screen) ? 8 : 12)
        .background(Lupe.soft, in: RoundedRectangle(cornerRadius: Lupe.radius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Ein ganzer Satz mit großem Betrag: „Biete 500–900 € weniger“, darunter „Verlangt: 12.900 €“ und rechts „Beispiel“.
    @ViewBuilder
    private func amounts(_ sums: CarSums, isSample: Bool) -> some View {
        if sums.hasRange {
            VStack(alignment: .leading, spacing: 2) {
                Text(roomLine(sums.rangeText))
                if sums.askingText != nil || isSample {
                    LupeStack(alignment: .firstTextBaseline, spacing: 8) {
                        if let asking = sums.askingText {
                            Text(T("garage.room.of", asking)).font(.body.monospacedDigit())
                        }
                        LupeSpacer()
                        if isSample { Text(T("demo.tag")).lupe(.body) }
                    }
                }
            }
            .foregroundStyle(Lupe.fg)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
        } else if let asking = sums.askingText {
            offer(asking)
        }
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

    /// „Nicht weiterfahren“: höchstens zwei Zeilen. Die gefundenen Schäden in einer, dann der neue Rundgang, unterwegs der Bericht.
    /// Angaben und Fahrgestellnummer liegen hinter dem Namen im Kopf.
    private func stopRows(_ car: Car, _ inspection: Inspection) -> some View {
        // Unterwegs nennt die Tafel die Funde; bei sehr großer Schrift gibt es sie nicht.
        let found: String? = inspection.isComplete || isLarge ? StationText.found(inspection.counted.map(\.title)) : nil
        return VStack(alignment: .leading, spacing: 0) {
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
