import SwiftUI
import SwiftData
import MapKit

/// Eigene Karte (Apple): eine Nadel je Stelle mit eigenen Fängen. Kein eigener Standort, kein Setzen von Nadeln, nichts wird geteilt.
struct SpotMapView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onOpen: (CatchSpot) -> Void

    var body: some View {
        let spots = CatchSpot.all(catches)
        VStack(alignment: .leading, spacing: 0) {
            if spots.isEmpty {
                ScrollView {
                    EmptyTape(title: T("map.empty.title"), message: T("map.empty.body"))
                }
            } else {
                Map(initialPosition: .region(CatchSpot.region(spots))) {
                    ForEach(spots) { spot in
                        Annotation(spot.water, coordinate: spot.coordinate) { pin(spot) }
                    }
                }
                Text(T("map.hint"))
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.vertical, 10)
            }
        }
        .fangBackground()
        .fangSubpage(T("map.title"))
    }

    private func pin(_ spot: CatchSpot) -> some View {
        let name = spot.water.isEmpty ? T("map.spot") : spot.water
        return Button { onOpen(spot) } label: {
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 30))
                .symbolRenderingMode(.palette)
                .foregroundStyle(FangStyle.onChartreuse, FangStyle.chartreuse)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(CatchTable.list(name, T("records.bait.count", spot.count)))
    }
}

/// Fänge an einer Nadel, neueste zuerst.
struct SpotCatchesView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let spot: CatchSpot
    let onOpen: (Catch) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(CatchSpot.items(catches, at: spot.id)) { item in
                    Button { onOpen(item) } label: {
                        CatchRow(item: item, detail: CatchTable.list(CatchTable.dayText(item.date, calendar: item.clock), item.water))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.bottom, 24)
        }
        .fangBackground()
        .fangSubpage(spot.water.isEmpty ? T("map.spot") : spot.water)
    }
}
