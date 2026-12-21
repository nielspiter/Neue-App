import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Ort auf der Karte wählen: Karte unter dem Fadenkreuz verschieben, dann übernehmen. Erst wenn nah genug herangezoomt ist,
/// damit kein Ort aus einer Landkarte heraus geraten wird.
struct PlacePicker: View {
    let start: Coord?
    let onPick: (Coord) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(LocationProvider.self) private var location
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @AppStorage(Ground.storageKey) private var revierRaw = ""
    @State private var position: MapCameraPosition = .automatic
    @State private var center: Coord?
    @State private var metersPerPoint: Double?
    @State private var cross = CGPoint.zero

    private var usable: Coord? { MapFocus.usable(center: center, metersPerPoint: metersPerPoint) }

    var body: some View {
        NavigationStack {
            MapReader { proxy in
                Map(position: $position) {
                    UserAnnotation()
                    ForEach(reviere) { r in
                        if r.boundary.count >= 3 {
                            MapPolygon(coordinates: r.boundary.map(\.clCoordinate))
                                .foregroundStyle(.clear)
                                .stroke(AppRecipe.ink, lineWidth: 2.5)
                        }
                    }
                    ForEach(facilities) { f in
                        Marker(f.name, systemImage: f.kind.symbol, coordinate: f.coord.clCoordinate).tint(AppRecipe.ink)
                    }
                }
                .onMapCameraChange(frequency: .continuous) { ctx in
                    center = Coord(proxy.coordinate(under: cross) ?? ctx.region.center)
                    metersPerPoint = proxy.metersPerPoint
                }
            }
            .overlay { Crosshair().allowsHitTesting(false).reportCenter { cross = $0 } }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Text(usable == nil ? T("place.zoom") : usable?.text ?? "").jkRole(.note).foregroundStyle(.secondary).monospacedDigit()
                    Button {
                        if let usable { onPick(usable) }
                        dismiss()
                    } label: { Text(T("place.use")).frame(maxWidth: .infinity) }
                        .buttonStyle(.primary)
                        .disabled(usable == nil)
                        .opacity(usable == nil ? 0.4 : 1)
                }
                .padding(PremiumMetrics.outer)
                .background(.bar)
            }
            .navigationTitle(T("place.choose"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
            .onAppear {
                if let c = start ?? Ground.place(Ground.current(reviere, revierRaw), facilities) ?? location.last {
                    position = .region(MKCoordinateRegion(center: c.clCoordinate, latitudinalMeters: 1500, longitudinalMeters: 1500))
                }
            }
        }
    }
}

/// Zeile „Ort“ in den Formularen: zeigt, woher der Ort stammt, und öffnet die Kartenwahl.
struct PlaceRow: View {
    let place: EntryPlace?
    @Binding var picked: Coord?
    @State private var choosing = false

    var body: some View {
        Button { choosing = true } label: {
            HStack(spacing: 8) {
                Image(systemName: place == nil ? "exclamationmark.circle" : "mappin.and.ellipse")
                    .foregroundStyle(place == nil ? AppRecipe.bad : AppRecipe.ink)
                VStack(alignment: .leading, spacing: 2) {
                    Text(place == nil ? T("place.choose") : "\(T("form.place")): \(place?.title ?? "")").foregroundStyle(.primary)
                    if let place { Text(place.coord.text).jkRole(.note).foregroundStyle(.secondary) }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary).accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $choosing) { PlacePicker(start: place?.coord) { picked = $0 } }
    }
}

extension MapProxy {
    /// Ort unter einem Punkt des Fensters; `nil`, solange die Stelle noch nicht vermessen ist.
    func coordinate(under point: CGPoint) -> CLLocationCoordinate2D? {
        point == .zero ? nil : convert(point, from: .global)
    }

    /// Maßstab der Karte: Meter je Bildschirmpunkt, gemessen zwischen zwei Punkten.
    var metersPerPoint: Double? {
        guard let a = convert(CGPoint(x: 100, y: 200), from: .local), let b = convert(CGPoint(x: 200, y: 200), from: .local) else { return nil }
        let d = Coord(a).distance(to: Coord(b)) / 100
        return d > 0 ? d : nil
    }
}

extension View {
    /// Mitte dieser Ansicht im Fenster: Der Ort unter dem Fadenkreuz wird damit genau abgelesen (Leisten verschieben sonst die Kartenmitte).
    func reportCenter(_ action: @escaping (CGPoint) -> Void) -> some View {
        onGeometryChange(for: CGPoint.self) { g in
            let f = g.frame(in: .global)
            return CGPoint(x: f.midX, y: f.midY)
        } action: { action($0) }
    }
}

/// Fadenkreuz in der Kartenmitte beim Zeichnen, Verschieben und Wählen (hell und dunkel lesbar).
struct Crosshair: View {
    var body: some View {
        ZStack {
            Circle().stroke(.white, lineWidth: 5).frame(width: 30, height: 30)
            Circle().stroke(AppRecipe.ink, lineWidth: 2).frame(width: 30, height: 30)
            Image(systemName: "plus").font(.system(size: 14, weight: .semibold)).foregroundStyle(AppRecipe.ink)
        }
        .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
        .accessibilityHidden(true)
    }
}
