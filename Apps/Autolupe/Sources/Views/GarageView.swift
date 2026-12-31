import SwiftUI
import PhotoCore

/// Garage (Start): das Auto groß in seiner Lackfarbe mit den benannten Fotos seiner Funde, darunter das Urteil, direkt daran der Spielraum
/// und eine Hauptaktion. Bei sehr großer Schrift stehen erst Urteil, Beträge und Knopf da, dann die Funde als Liste.
struct GarageView: View {
    @Environment(GarageStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Gemessene Höhe der roten Warnung in der neuen Gestaltung.
    @State private var noticeHeight: CGFloat = 0
    @Binding var sheet: LupeSheet?
    /// Rundgang eines Autos beginnen (Auto-ID), optional gleich an einer Station.
    let openWalk: (UUID, StationID?) -> Void
    /// Genau diesen Rundgang öffnen (Rundgang-ID), auch wenn er fertig ist.
    let resumeWalk: (UUID, StationID?) -> Void
    let newWalk: (UUID) -> Void
    let openReport: (UUID) -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Neue Gestaltung zum Testen: alle zwölf Stationen als Tafel. Bei sehr großer Schrift gilt der bisherige Aufbau.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold && !isLarge }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    if let car = store.currentCar {
                        carFile(car)
                    } else {
                        emptyGarage
                    }
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.bottom, Lupe.groupGap)
            }
            .lupeTopBar()
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Kopf: links die Autowahl, rechts „Auto prüfen“

    private var header: some View {
        HStack(spacing: 12) {
            if store.showsCarChooser {
                Menu {
                    ForEach(store.activeCars) { car in carButton(car) }
                    if !store.discardedCars.isEmpty {
                        Section(T("garage.discarded")) {
                            ForEach(store.discardedCars) { car in carButton(car) }
                        }
                    }
                } label: {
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

    @ViewBuilder
    private func carFile(_ car: Car) -> some View {
        let inspection = store.latestInspection(for: car.id).flatMap { $0.doneCount > 0 ? $0 : nil }
        name(car)
        if inspection == nil {
            Text(T("garage.noWalk.text")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
        if isLarge {
            largeFile(car, inspection)
        } else if isBold, let inspection {
            boldFile(car, inspection)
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
        InspectionTimeline(car: car)
            .padding(.top, Lupe.groupGap)
    }

    // MARK: Neue Gestaltung: die Tafel mit allen Stationen, dann Hinweise, Urteil und Betrag

    @ViewBuilder
    private func boldFile(_ car: Car, _ inspection: Inspection) -> some View {
        WalkBoard(inspection: inspection, paint: car.paint, form: car.form, items: items(inspection, car.form), notice: noticeHeight,
                  photo: { boardPhoto($0, inspection) }, onTap: { openTile($0, inspection) })
            .padding(.top, 10)
        // „Nicht weiterfahren“: erst die Warnung, gleich darunter die Taste, dann alles Weitere.
        let isStopped: Bool = !inspection.driveStops.isEmpty
        if isStopped {
            StopNotice(stops: inspection.driveStops, isTight: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { noticeHeight = $0 }
                .padding(.top, 8)
            mainButton(car, inspection).padding(.top, 10)
        }
        otherIssues(inspection)
        verdict(inspection, car).padding(.top, isStopped ? 14 : 8)
        if inspection.isComplete {
            boldSums(CarSums(inspection, car), isSample: inspection.hasSample)
        } else {
            progress(inspection, CarSums(inspection, car))
        }
        if !isStopped { mainButton(car, inspection).padding(.top, 12) }
        links(car, inspection)
            .padding(.top, 4)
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

    /// Der Angebotspreis steht in einer eigenen Zeile, sonst läse man beide Beträge als einen.
    @ViewBuilder
    private func boldSums(_ sums: CarSums, isSample: Bool) -> some View {
        if sums.hasRange {
            VStack(alignment: .leading, spacing: 0) {
                Text(sums.rangeText)
                    .lupeSize(42, .regular).tracking(-1.4)
                    .foregroundStyle(Lupe.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(rangeCaption(isSample)).font(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                if let asking = sums.askingText { askingLine(asking).padding(.top, 6) }
            }
            .accessibilityElement(children: .combine)
        } else if let asking = sums.askingText {
            askingLine(asking).padding(.top, 6)
        }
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
            let places = items(inspection, car.form)
            VStack(spacing: 0) {
                ForEach(inspection.counted) { finding in
                    FindingRow(finding: finding, image: store.image(of: finding, in: inspection),
                               place: place(places.filter { $0.id == finding.id }, car)) { openReport(inspection.id) }
                    LupeRule()
                }
            }
            .padding(.top, 10)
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

    private func place(_ items: [LensItem], _ car: Car) -> ParkedCar {
        ParkedCar(paint: car.paint, form: car.form, items: items, height: 132)
    }

    // MARK: Aktionen

    private func mainButton(_ car: Car, _ inspection: Inspection?) -> some View {
        Button {
            Haptics.tap()
            if let inspection, inspection.isComplete {
                openReport(inspection.id)
            } else if let inspection {
                resumeWalk(inspection.id, nil)
            } else {
                openWalk(car.id, nil)
            }
        } label: { Text(mainTitle(inspection)) }
            .buttonStyle(LupeButtonStyle())
    }

    private func mainTitle(_ inspection: Inspection?) -> String {
        guard let inspection else { return T("garage.startWalk") }
        if inspection.isComplete { return T(isLarge ? "garage.report.short" : "garage.report") }
        return T("garage.continue")
    }

    /// Niedrige Zeilen: So stehen unter dem Knopf ganze Zeilen statt einer halben über der Leiste.
    private func links(_ car: Car, _ inspection: Inspection?) -> some View {
        let vin: String? = car.vin.isEmpty ? nil : "…" + String(car.vin.suffix(6))
        // Neue Gestaltung: Nach dem fertigen Rundgang ist der neue das Nächstliegende und steht noch im ersten Bild.
        let newWalkFirst: Bool = isBold && inspection?.isComplete == true
        return VStack(spacing: 0) {
            if newWalkFirst {
                LinkRow(title: T("garage.newWalk"), height: Self.row) { newWalk(car.id) }.lupeWholeLine()
                LupeRule()
            }
            LinkRow(title: T("garage.vin"), value: vin, height: Self.row) { sheet = .vin }.lupeWholeLine()
            LupeRule()
            if let inspection, !newWalkFirst {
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
