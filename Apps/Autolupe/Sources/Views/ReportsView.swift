import SwiftUI
import PhotoCore

/// Berichte: bis zu drei Autos nebeneinander wie auf Stellplätzen, jedes in seiner Lackfarbe mit seinen Funden. Darüber sagt ein
/// Hinweis nur, was sich messen lässt; eine Kaufempfehlung gibt es nicht. Mit nur einem Auto gleich die Liste.
struct ReportsView: View {
    @Environment(GarageStore.self) private var store
    /// Geöffneter Bericht (auch von der Garage und vom Rundgang gesetzt).
    @Binding var path: [UUID]
    let resumeWalk: (UUID, StationID?) -> Void
    /// Aus der leeren Liste den ersten Rundgang beginnen.
    let start: () -> Void
    @State private var mode = "compare"
    @Environment(\.dynamicTypeSize) private var typeSize

    private var canCompare: Bool { store.compared.count > 1 }
    /// Sind alle verglichenen Autos Beispiele, steht das Wort einmal oben statt in jeder Spalte.
    private var comparesOnlySamples: Bool { canCompare && mode == "compare" && store.compared.allSatisfy(\.inspection.hasSample) }

    /// Rot heißt „hier ist ein Fund“, in jeder Zeile gleich.
    private func findingsColor(_ count: Int) -> Color { count > 0 ? Lupe.warn : Lupe.mute }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    LupeStack {
                        TitleText(text: T("tab.reports"))
                        LupeSpacer()
                        if comparesOnlySamples { SampleTag() }
                    }
                    if store.reports.isEmpty {
                        empty
                    } else if canCompare {
                        LupeSwitch(items: [.init(id: "compare", title: T("reports.compare", store.compared.count)),
                                           .init(id: "all", title: T("reports.all", store.reports.count))], selection: $mode)
                        if mode == "compare" { compare } else { allReports }
                    } else {
                        allReports
                    }
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.top, 12)
                .padding(.bottom, Lupe.groupGap)
            }
            .lupeTopBar()
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                ReportView(inspectionID: id, resumeWalk: resumeWalk)
            }
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-shotOpen report`): neuesten Bericht direkt öffnen.
            guard path.isEmpty, UserDefaults.standard.string(forKey: "shotOpen") == "report", let latest = store.reports.first else { return }
            path = [latest.id]
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("reports.empty.title")).lupe(.head).foregroundStyle(Lupe.fg)
            Text(T("reports.empty.text")).font(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Haptics.tap()
                start()
            } label: { Text(T(store.currentCar == nil ? "tab.start" : "garage.startWalk")) }
                .buttonStyle(LupeButtonStyle())
                .padding(.top, 12)
            CarPicture(paint: nil, height: 330).frame(maxWidth: .infinity).padding(.top, 20)
        }
    }

    // MARK: Vergleich

    private struct Column: Identifiable {
        let car: Car
        let inspection: Inspection
        let sums: CarSums
        /// „Leichteste Funde“, „Niedrigster Preis nach Abzug“; leer, wenn nichts davon klar zutrifft.
        let hints: [String]
        var id: UUID { inspection.id }
    }

    private var columns: [Column] {
        let entries = store.compared
        let sums = entries.map { CarSums($0.inspection, $0.car) }
        let lightest = Rules.lightestFindings(entries.map(\.inspection))
        let lowest = Rules.lowestPrice(zip(entries, sums).map { (inspection: $0.0.inspection, sums: $0.1) })
        return zip(entries, sums).map { entry, sum in
            let id = entry.inspection.id
            let hints = [id == lightest ? T("reports.lightest") : nil, id == lowest ? T("reports.lowest") : nil].compactMap { $0 }
            return Column(car: entry.car, inspection: entry.inspection, sums: sum, hints: hints)
        }
    }

    private var compare: some View {
        let cols = columns
        return VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                ForEach(cols) { col in
                    stackedCar(col)
                    LupeRule()
                }
            } else {
                parking(cols)
            }
            Text(T(cols.allSatisfy(\.hints.isEmpty) ? "reports.hints.none" : "reports.hints.note")).lupe(.note).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
            otherReports(excluding: Set(cols.map(\.id)))
        }
    }

    private func items(_ col: Column) -> [LensItem] {
        LensItem.items(col.inspection, form: col.car.form) { store.image(of: $0, in: col.inspection) }
    }

    /// Stellplätze nebeneinander, mit Linien dazwischen. Unter jedem Auto die Fotos der Funde, groß der Preis nach Abzug; Einzelheiten
    /// zeigt der Bericht nach dem Antippen. Jede Zeile hat in allen Spalten dieselbe Höhe.
    private func parking(_ cols: [Column]) -> some View {
        VStack(spacing: 0) {
            if cols.contains(where: { !$0.hints.isEmpty }) {
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(cols) { col in
                        cell(col) {
                            Text(col.hints.joined(separator: "\n")).lupe(.noteStrong).foregroundStyle(Lupe.fg)
                                .minimumScaleFactor(0.8)
                                .padding(.bottom, 10)
                        }
                    }
                }
            }
            HStack(spacing: 0) {
                ForEach(cols) { col in
                    ParkedCar(paint: col.car.paint, form: col.car.form, items: items(col), height: 186, lens: 40)
                        .contentShape(Rectangle())
                        .onTapGesture { open(col) }
                }
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(cols) { col in
                    cell(col) {
                        VStack(spacing: 2) {
                            Text(col.car.shortName).lupe(.rowTitle).foregroundStyle(Lupe.fg).lineLimit(2).minimumScaleFactor(0.7)
                            if !col.inspection.isComplete {
                                Text(T("walk.done", col.inspection.doneCount)).lupe(.note).foregroundStyle(Lupe.mute)
                            }
                            ForEach(StationText.compareNotes(col.inspection), id: \.self) { Text($0).lupe(.noteStrong).foregroundStyle(Lupe.fg) }
                            if col.inspection.hasSample, !comparesOnlySamples { Text(T("demo.tag")).lupe(.note).foregroundStyle(Lupe.mute) }
                        }
                        .padding(.top, 10)
                    }
                }
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(cols) { col in
                    cell(col) { afterPrice(col.sums) }
                }
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(cols) { col in
                    cell(col) { askingPrice(col.sums) }
                }
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(cols) { col in
                    cell(col) { findingsLine(col.inspection).padding(.bottom, 4) }
                }
            }
        }
        .background { bays(cols.count) }
    }

    /// Senkrechte Linien zwischen den Stellplätzen über die ganze Höhe.
    private func bays(_ count: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { index in
                Color.clear
                    .overlay(alignment: .leading) {
                        if index > 0 { Rectangle().fill(Lupe.bay).frame(width: 2) }
                    }
            }
        }
        .accessibilityHidden(true)
    }

    /// Ein Feld der Spalte: Der Tipp öffnet den Bericht, wo immer man das Auto antippt.
    private func cell<Content: View>(_ col: Column, @ViewBuilder _ content: () -> Content) -> some View {
        content()
            .multilineTextAlignment(.center)
            .padding(.horizontal, 5)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { open(col) }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { open(col) }
    }

    private func open(_ col: Column) {
        Haptics.tick()
        path.append(col.inspection.id)
    }

    /// Die führende Zahl der Spalte.
    private func afterPrice(_ sums: CarSums) -> some View {
        VStack(spacing: 0) {
            ForEach(sums.afterLines, id: \.self) { line in
                Text(line).font(.title2.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(T("reports.row.after")).lupe(.note).foregroundStyle(Lupe.mute)
        }
        .padding(.top, 8)
    }

    private func askingPrice(_ sums: CarSums) -> some View {
        Text(T("reports.row.price") + " " + (sums.askingText ?? "–"))
            .monospacedDigit()
            .lupe(.note)
            .foregroundStyle(Lupe.mute)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.top, 2)
    }

    /// „1 Fund“ mit Pfeil: Dahinter stehen Fotos und Einzelheiten.
    private func findingsLine(_ inspection: Inspection) -> some View {
        HStack(spacing: 4) {
            Text(StationText.count(inspection)).lupe(.body).lineLimit(1).minimumScaleFactor(0.7)
            Glyph(kind: .chevron, size: 11)
        }
        .foregroundStyle(findingsColor(inspection.remarkCount))
        .frame(minHeight: 44)
    }

    /// Sehr große Schrift: jedes Auto als eigener Block statt drei schmaler Spalten.
    private func stackedCar(_ col: Column) -> some View {
        Button { open(col) } label: {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(col.car.displayName).lupe(.head).foregroundStyle(Lupe.fg)
                    ForEach(col.hints, id: \.self) { Text($0).lupe(.bodyStrong).foregroundStyle(Lupe.fg) }
                }
                Text(StationText.count(col.inspection)).font(.body).foregroundStyle(findingsColor(col.inspection.remarkCount))
                if !col.inspection.isComplete {
                    Text(T("walk.done", col.inspection.doneCount)).font(.body).foregroundStyle(Lupe.mute)
                }
                ForEach(StationText.compareNotes(col.inspection), id: \.self) { Text($0).font(.body.weight(.semibold)).foregroundStyle(Lupe.fg) }
                if col.inspection.hasSample, !comparesOnlySamples { Text(T("demo.tag")).font(.body).foregroundStyle(Lupe.mute) }
                stackedAfter(col.sums)
                Text(T("reports.row.price") + " " + (col.sums.askingText ?? "–")).font(.body.monospacedDigit()).foregroundStyle(Lupe.mute)
                ParkedCar(paint: col.car.paint, form: col.car.form, items: items(col), height: 226, lens: 60)
            }
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 20)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func stackedAfter(_ sums: CarSums) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(sums.afterText ?? "–").font(.title2.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(T("reports.row.after")).lupe(.note).foregroundStyle(Lupe.mute)
        }
    }

    // MARK: Alle

    private var allReports: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(store.reports) { reportRow($0) }
        }
    }

    @ViewBuilder
    private func otherReports(excluding: Set<UUID>) -> some View {
        let rest = store.reports.filter { !excluding.contains($0.id) }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rest) { reportRow($0) }
            }
            .padding(.top, Lupe.groupGap - 12)
        }
    }

    private func reportRow(_ inspection: Inspection) -> some View {
        let car = store.car(inspection.carID)
        let detail = StationText.report(inspection, discarded: car?.discarded == true)
        return VStack(spacing: 0) {
            Button { path.append(inspection.id) } label: {
                HStack(spacing: 10) {
                    LupeStack(spacing: 6) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(car?.displayName ?? T("car.unnamed")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                                .multilineTextAlignment(.leading)
                            Text(detail).lupe(.note).foregroundStyle(Lupe.mute)
                                .multilineTextAlignment(.leading)
                        }
                        LupeSpacer()
                        Text(StationText.count(inspection)).lupe(.body)
                            .foregroundStyle(findingsColor(inspection.remarkCount))
                    }
                    Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
                }
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            LupeRule()
        }
    }
}
