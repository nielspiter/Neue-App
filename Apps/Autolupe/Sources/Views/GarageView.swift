import SwiftUI
import PhotoCore

/// Garage (Start): aktuelles Auto als Prüfakte mit Fahrgestellnummer-Streifen und Draufsicht-Schadenkarte,
/// Zeitleiste der Besichtigung, gemerkte Autos (Platz 1 „Prüfakte mit Draufsicht“, `entwuerfe/bilder/garage-2.jpg`).
struct GarageView: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var sheet: LupeSheet?
    let startWalk: (UUID) -> Void
    /// v2.2: Einzelheiten (FIN, Draufsicht, Zeitleiste) im leichten Stil eingeklappt.
    @State private var showsDetails = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    if let car = store.currentCar {
                        if Lupe.light { lightCarFile(car) } else { carFile(car) }
                    } else {
                        emptyGarage
                    }
                    others
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 12)
            }
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        let cars = store.activeCars
        let index = store.currentCar.flatMap { car in cars.firstIndex { $0.id == car.id } }
        let label = index.map { T("garage.label.count", $0 + 1, cars.count) } ?? T("garage.label")
        return LupeHeader(label: label, title: nil) {
            HStack(spacing: 8) {
                Button { sheet = .vin } label: {
                    HStack(spacing: 6) {
                        Glyph(kind: .camera, size: 16)
                        Text(T("garage.vin"))
                    }
                }
                .buttonStyle(LupeChipStyle())
                // Im leichten Stil gibt es keinen Startknopf in der Leiste: neues Auto hier.
                if Lupe.light, store.currentCar != nil {
                    Button { sheet = .newInspection } label: { Text(T("garage.newCar")) }
                        .buttonStyle(LupeChipStyle())
                }
            }
        }
    }

    // MARK: Aktuelles Auto, leicht (v2.2)

    /// bewertung-v2.md Nr. 6: Auto + eine große Zahl + eine Hauptaktion; der Rest klappt auf.
    @ViewBuilder
    private func lightCarFile(_ car: Car) -> some View {
        let inspection = store.latestInspection(for: car.id)
        VStack(alignment: .leading, spacing: 4) {
            Button { sheet = .editCar(car) } label: {
                Text(car.displayName).lupe(.hero).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("garage.edit"))
            if !subline(car).isEmpty {
                Text(subline(car)).lupe(.body).foregroundStyle(Lupe.mute)
            }
        }
        VStack(alignment: .leading, spacing: 6) {
            if let inspection, inspection.doneCount > 0 {
                let counted = inspection.counted
                let range = Rules.negotiation(inspection.findings, askingPrice: car.askingPrice)
                if range.high > 0 {
                    FieldLabel(T("garage.negotiate"))
                    Text(Fmt.euroRange(range.low, range.high)).lupe(.figure).foregroundStyle(Lupe.fg)
                        .lineLimit(1).minimumScaleFactor(0.5)
                } else {
                    Text("\(counted.count)").lupe(.figure).foregroundStyle(Lupe.fg)
                        .accessibilityHidden(true)
                }
                HStack(spacing: 8) {
                    Circle().fill(inspection.flagCount > 0 ? Lupe.warn : Lupe.ac).frame(width: 8, height: 8)
                    Text(T("garage.findings", counted.count, inspection.clearCount)).lupe(.body).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(T("garage.noWalk.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                Text(T("garage.noWalk.text")).lupe(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 8)
        if inspection.map({ $0.doneCount < StationID.allCases.count }) ?? true {
            Button { startWalk(car.id) } label: {
                Text(inspection.map { $0.doneCount > 0 ? T("garage.continue", $0.doneCount) : T("garage.startWalk") } ?? T("garage.startWalk"))
            }
            .buttonStyle(LupeButtonStyle(kind: .accent))
            .padding(.top, 4)
        }
        DisclosureGroup(isExpanded: $showsDetails) {
            VStack(alignment: .leading, spacing: 14) {
                if !car.vin.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        FinStrip(vin: VIN(car.vin))
                        FinLegend(vin: VIN(car.vin))
                    }
                }
                mapBlock(car, inspection)
                InspectionTimeline(car: car)
            }
            .padding(.top, 10)
        } label: {
            Text(T("garage.details")).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
        }
        .tint(Lupe.mute)
        .padding(.top, 6)
    }

    // MARK: Aktuelles Auto

    @ViewBuilder
    private func carFile(_ car: Car) -> some View {
        let inspection = store.latestInspection(for: car.id)
        VStack(alignment: .leading, spacing: 4) {
            Button { sheet = .editCar(car) } label: {
                Text(car.displayName).lupe(.hero).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("garage.edit"))
            if !subline(car).isEmpty {
                Text(subline(car)).lupe(.body).foregroundStyle(Lupe.mute)
            }
        }
        if !car.vin.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                FinStrip(vin: VIN(car.vin))
                FinLegend(vin: VIN(car.vin))
            }
        }
        mapBlock(car, inspection)
        InspectionTimeline(car: car)
            .padding(.top, 4)
    }

    private func subline(_ car: Car) -> String {
        var parts: [String] = []
        if !car.firstRegistration.trimmed.isEmpty { parts.append(T("car.firstReg.short", car.firstRegistration.trimmed)) }
        if let km = car.mileageKm { parts.append(Fmt.distance(km: km)) }
        if let price = car.askingPrice { parts.append(Fmt.euro(price)) }
        if !car.place.trimmed.isEmpty { parts.append(car.place.trimmed) }
        return parts.joined(separator: " · ")
    }

    @ViewBuilder
    private func mapBlock(_ car: Car, _ inspection: Inspection?) -> some View {
        let map = TopViewDamageMap(inspection: inspection, width: typeSize.isAccessibilitySize ? 110 : 132) { _ in
            startWalk(car.id)
        }
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 12) {
                map
                findingsColumn(car, inspection)
            }
        } else {
            HStack(alignment: .top, spacing: 14) {
                map
                findingsColumn(car, inspection)
            }
        }
    }

    @ViewBuilder
    private func findingsColumn(_ car: Car, _ inspection: Inspection?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let inspection, inspection.doneCount > 0 {
                let counted = inspection.counted
                Text("\(counted.count)").lupe(.figure).foregroundStyle(counted.isEmpty ? Lupe.fg : Lupe.warn)
                    .accessibilityHidden(true)
                Text(T("garage.findings", counted.count, inspection.clearCount)).lupe(.bodyStrong).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(counted.prefix(3)) { finding in
                    VStack(spacing: 6) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(finding.station.number)").lupe(.noteStrong)
                                .foregroundStyle(finding.isFlag ? Lupe.warn : Lupe.fg)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(finding.title).lupe(.body).foregroundStyle(Lupe.fg)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(finding.confidence.title).lupe(.note).foregroundStyle(Lupe.mute)
                            }
                        }
                        LupeRule()
                    }
                }
                let range = Rules.negotiation(inspection.findings, askingPrice: car.askingPrice)
                if range.high > 0 {
                    FieldLabel(T("garage.negotiate"))
                        .padding(.top, 4)
                    Text(Fmt.euroRange(range.low, range.high)).lupe(.monoBig).foregroundStyle(Lupe.fg)
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
                if inspection.doneCount < StationID.allCases.count {
                    Button { startWalk(car.id) } label: {
                        Text(T("garage.continue", inspection.doneCount))
                    }
                    .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                }
            } else {
                Text(T("garage.noWalk.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("garage.noWalk.text")).lupe(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Button { startWalk(car.id) } label: {
                    Text(T("garage.startWalk"))
                }
                .buttonStyle(LupeButtonStyle(kind: .accent, compact: true))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Leer

    private var emptyGarage: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("garage.empty.title")).lupe(.hero).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 14) {
                TopViewDamageMap(inspection: nil, width: 110)
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("garage.empty.text")).lupe(.body).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { sheet = .newInspection } label: { Text(T("tab.start")) }
                        .buttonStyle(LupeButtonStyle(kind: .accent, compact: true))
                    Button { sheet = .vin } label: { Text(T("garage.vin.type")) }
                        .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                }
            }
            MapLegend()
        }
    }

    // MARK: Gemerkt

    @ViewBuilder
    private var others: some View {
        let rest = store.activeCars.filter { $0.id != store.currentCar?.id }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                FieldLabel(T("garage.saved")).padding(.bottom, 6).padding(.top, 8)
                ForEach(rest) { car in
                    Button {
                        Haptics.tick()
                        store.select(car.id)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(otherLine(car)).lupe(.body).foregroundStyle(Lupe.fg)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            if let price = car.askingPrice {
                                Text(Fmt.euro(price)).lupe(.mono).foregroundStyle(Lupe.fg)
                            }
                        }
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    LupeRule()
                }
            }
        }
    }

    private func otherLine(_ car: Car) -> String {
        var parts = [car.displayName]
        if let year = car.registrationYear { parts.append(String(year)) }
        if let km = car.mileageKm { parts.append(Fmt.distance(km: km)) }
        return parts.joined(separator: " · ")
    }
}
