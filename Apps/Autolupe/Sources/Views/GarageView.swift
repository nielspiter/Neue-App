import SwiftUI
import PhotoCore

/// Garage (Start): das Auto groß in der Draufsicht mit seinen Befunden, darunter eine Hauptaktion.
/// Nur Befunde tragen Zahlen; ein Tipp auf einen Punkt zeigt die Stelle in einer Zeile unter dem Auto.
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
    /// Angetippte Station; ohne Wahl gilt der wichtigste Befund.
    @State private var selected: StationID?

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
                .padding(.top, 4)
                .padding(.bottom, Lupe.groupGap)
            }
            .lupeTopBar()
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onChange(of: store.currentCar?.id) { _, _ in selected = nil }
    }

    // MARK: Kopf: links die Autowahl, rechts ein Knopf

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
                        Text(chooserTitle).lupe(.bodyStrong).lineLimit(1).minimumScaleFactor(0.7)
                        Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Lupe.mute)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
            } else {
                Text(T("garage.label")).lupe(.bodyStrong).foregroundStyle(Lupe.mute).frame(minHeight: 44)
            }
            Spacer(minLength: 8)
            RoundIconButton(glyph: .plus, label: T("garage.newCar")) { sheet = .newInspection }
        }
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
        return T("garage.label.count", index + 1, store.activeCars.count)
    }

    // MARK: Aktuelles Auto

    @ViewBuilder
    private func carFile(_ car: Car) -> some View {
        let inspection = store.latestInspection(for: car.id).flatMap { $0.doneCount > 0 ? $0 : nil }
        let station = selected ?? inspection?.counted.first?.station ?? StationID.allCases.first { inspection?.issues(at: $0).isEmpty == false }
        Button { sheet = .editCar(car) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(car.displayName).lupe(.title).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if !subline(car).isEmpty {
                    Text(subline(car)).lupe(.body).foregroundStyle(Lupe.mute)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("garage.edit"))
        CarMap(inspection: inspection, height: 300, selected: station) { selected = $0 }
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
        stationRow(car, inspection, station)
            .padding(.top, 2)
        Button { mainAction(car, inspection) } label: { Text(mainTitle(inspection)) }
            .buttonStyle(LupeButtonStyle(kind: .accent))
            .padding(.top, 14)
        links(car, inspection)
            .padding(.top, 10)
        InspectionTimeline(car: car)
            .padding(.top, Lupe.groupGap)
    }

    private func subline(_ car: Car) -> String {
        var parts: [String] = []
        if !car.firstRegistration.trimmed.isEmpty { parts.append(T("car.firstReg.short", car.firstRegistration.trimmed)) }
        if let km = car.mileageKm { parts.append(Fmt.distance(km: km)) }
        if let price = car.askingPrice { parts.append(Fmt.euro(price)) }
        if !car.place.trimmed.isEmpty { parts.append(car.place.trimmed) }
        return parts.joined(separator: " · ")
    }

    private func openStation(_ car: Car, _ inspection: Inspection?, _ station: StationID?) {
        if let inspection { resumeWalk(inspection.id, station) } else { openWalk(car.id, station) }
    }

    /// Eine Zeile zur gewählten Stelle. Befund: weiter zum Bericht. Sonst: diese Station fotografieren.
    @ViewBuilder
    private func stationRow(_ car: Car, _ inspection: Inspection?, _ station: StationID?) -> some View {
        if let station {
            let finding = inspection?.counted.first { $0.station == station }
            Button {
                Haptics.tick()
                if let inspection, finding != nil || !inspection.issues(at: station).isEmpty {
                    openReport(inspection.id)
                } else {
                    openStation(car, inspection, station)
                }
            } label: {
                HStack(spacing: 10) {
                    LupeStack(spacing: 6) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(StationText.title(inspection, station, finding)).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                                .minimumScaleFactor(0.85)
                            Text(StationText.detail(inspection, station, finding)).lupe(.note).foregroundStyle(Lupe.mute)
                        }
                        .multilineTextAlignment(.leading)
                        LupeSpacer()
                        if let finding, finding.discountHigh > 0 {
                            Text(Fmt.euroRange(finding.discountLow, finding.discountHigh))
                                .font(.body.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
                                .lineLimit(1)
                                .fixedSize()
                        }
                    }
                    Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        } else {
            Text(T(inspection == nil ? "garage.noWalk.text" : "garage.map.hint")).lupe(.body).foregroundStyle(Lupe.mute)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
    }

    private func mainTitle(_ inspection: Inspection?) -> String {
        guard let inspection else { return T("garage.startWalk") }
        return inspection.isComplete ? T("garage.report") : T("garage.continue", inspection.doneCount)
    }

    private func mainAction(_ car: Car, _ inspection: Inspection?) {
        Haptics.tap()
        if let inspection, inspection.isComplete { openReport(inspection.id) } else { openStation(car, inspection, nil) }
    }

    private func links(_ car: Car, _ inspection: Inspection?) -> some View {
        VStack(spacing: 0) {
            LinkRow(title: T("garage.vin"), value: car.vin.isEmpty ? nil : "…" + String(car.vin.suffix(6))) { sheet = .vin }
            if let inspection {
                LupeRule()
                if inspection.isComplete {
                    LinkRow(title: T("garage.newWalk")) { newWalk(car.id) }
                } else {
                    LinkRow(title: T("garage.report"), value: Fmt.findings(inspection.remarkCount)) { openReport(inspection.id) }
                }
            }
        }
    }

    // MARK: Leer

    private var emptyGarage: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("garage.empty.title")).lupe(.title).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("garage.empty.text")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            CarMap(inspection: nil, height: 300)
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
            Button { sheet = .newInspection } label: { Text(T("tab.start")) }
                .buttonStyle(LupeButtonStyle(kind: .accent))
                .padding(.top, 16)
            LinkRow(title: T("garage.vin")) { sheet = .vin }
                .padding(.top, 10)
        }
    }
}
