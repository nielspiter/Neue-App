import SwiftUI
import PhotoCore

/// Garage (Start): das Auto groß in seiner Lackfarbe mit den Fotos seiner Funde, darüber das Urteil, darunter der Spielraum
/// und eine Hauptaktion. Bei sehr großer Schrift stehen erst Urteil, Beträge und Knopf da, dann die Funde als Liste.
struct GarageView: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var sheet: LupeSheet?
    /// Rundgang eines Autos beginnen (Auto-ID), optional gleich an einer Station.
    let openWalk: (UUID, StationID?) -> Void
    /// Genau diesen Rundgang öffnen (Rundgang-ID), auch wenn er fertig ist.
    let resumeWalk: (UUID, StationID?) -> Void
    let newWalk: (UUID) -> Void
    let openReport: (UUID) -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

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
        if let inspection {
            VStack(alignment: .leading, spacing: 2) {
                Text(T(Rules.verdict(inspection, listedKm: car.mileageKm).key)).lupe(.head).foregroundStyle(Lupe.fg)
                if !isLarge { Text(countLine(inspection)).lupe(.body).foregroundStyle(Lupe.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
            .accessibilityElement(children: .combine)
        } else {
            Text(T("garage.noWalk.text")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
        if isLarge {
            largeFile(car, inspection)
        } else {
            picture(car, inspection)
            if let inspection {
                issues(inspection)
                sums(CarSums(inspection, car))
            }
            mainButton(car, inspection)
                .padding(.top, 14)
            links(car, inspection)
                .padding(.top, 8)
        }
        InspectionTimeline(car: car)
            .padding(.top, Lupe.groupGap)
    }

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

    /// „3 Funde · 10 Stellen ohne Fund“, bei Beispielen mit „Beispiel“ davor.
    private func countLine(_ inspection: Inspection) -> String {
        [inspection.hasSample ? T("demo.tag") : nil, inspection.remarkCount > 0 ? Fmt.findings(inspection.remarkCount) : nil,
         Fmt.clear(inspection.clearCount)].compactMap { $0 }.joined(separator: " · ")
    }

    private func items(_ inspection: Inspection) -> [LensItem] {
        LensItem.items(inspection) { store.image(of: $0, in: inspection) }
    }

    @ViewBuilder
    private func picture(_ car: Car, _ inspection: Inspection?) -> some View {
        if let inspection {
            FindingsCar(paint: car.paint, form: car.form, items: items(inspection)) { _ in openReport(inspection.id) }
                .padding(.horizontal, -Lupe.margin)
                .padding(.top, 10)
        } else {
            CarPicture(paint: car.paint, form: car.form, height: 330)
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
        }
    }

    /// Warnleuchte, Tacho, Reifen: Auffälliges ohne eigenes Foto am Auto.
    @ViewBuilder
    private func issues(_ inspection: Inspection) -> some View {
        ForEach(inspection.issues, id: \.self) { issue in
            Text(issue.text).lupe(.rowTitle).foregroundStyle(Lupe.warn)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }

    @ViewBuilder
    private func sums(_ sums: CarSums) -> some View {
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
                Text(T("report.range")).font(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 10)
            .accessibilityElement(children: .combine)
        } else if let asking = sums.askingText {
            askingLine(asking).padding(.top, 12)
        }
    }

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
            if sums.hasRange {
                AmountBlock(text: sums.rangeText, caption: T("report.range")).padding(.top, 14)
            }
            if let asking = sums.askingText {
                Text(T("reports.row.price") + " " + asking).font(.body.monospacedDigit()).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            mainButton(car, inspection).padding(.top, 18)
            issues(inspection)
            VStack(spacing: 0) {
                ForEach(inspection.counted) { finding in
                    FindingRow(finding: finding, image: store.image(of: finding, in: inspection)) { openReport(inspection.id) }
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
        CarPicture(paint: car.paint, form: car.form, height: 300)
            .frame(maxWidth: .infinity)
            .padding(.top, 20)
        links(car, inspection)
            .padding(.top, 12)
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
        return T("garage.continue", inspection.doneCount)
    }

    private func links(_ car: Car, _ inspection: Inspection?) -> some View {
        VStack(spacing: 0) {
            LinkRow(title: T("garage.vin"), value: car.vin.isEmpty ? nil : "…" + String(car.vin.suffix(6))) { sheet = .vin }
            LupeRule()
            if let inspection {
                if inspection.isComplete {
                    LinkRow(title: T("garage.newWalk")) { newWalk(car.id) }
                } else {
                    LinkRow(title: T("garage.report"), value: Fmt.findings(inspection.remarkCount)) { openReport(inspection.id) }
                }
                LupeRule()
            }
            LinkRow(title: T("garage.edit")) { sheet = .editCar(car) }
        }
    }

    // MARK: Leer

    private var emptyGarage: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleText(text: T("garage.empty.title"))
            Text(T("garage.empty.text")).font(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            if isLarge { startButton.padding(.top, 18) }
            CarPicture(paint: nil, height: 330)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
            if !isLarge { startButton.padding(.top, 22) }
            LinkRow(title: T("garage.vin")) { sheet = .vin }
                .padding(.top, 8)
        }
    }

    private var startButton: some View {
        Button { sheet = .newInspection } label: { Text(T("tab.start")) }
            .buttonStyle(LupeButtonStyle())
    }
}
