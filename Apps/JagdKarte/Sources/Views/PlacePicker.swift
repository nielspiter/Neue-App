import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Teile der Strecke.
enum LogPart: CaseIterable { case harvests, sightings, sittings }

/// Was alle Reiter voneinander wissen müssen. Mitte der Hauptkarte: das [+] trägt neue Einträge dort ein, wo man gerade auf die Karte schaut.
@MainActor
@Observable
final class MapFocus {
    /// Stellt vor jeder neuen Seite die Uhr: Sie rechnet dann vom ersten Bild an mit jetzt.
    var tab = ScreenshotSupport.startTab { didSet { clock.tick() } }
    let clock: AppClock
    var center: Coord?
    /// Offenes Sitzblatt auf der Karte. Ein anderer Sitz zeigt zuerst immer heute.
    var seatID: UUID? {
        didSet {
            if seatID != oldValue { seatDay = nil }
            clock.tick()
        }
    }
    /// Tag, für den das Sitzblatt gilt (im Ansitz gewählt); `nil` = heute.
    private(set) var seatDay: Date?
    /// Was die Strecke zeigt.
    var logPart = LogPart.harvests
    /// Zeichnen oder Verschieben auf der Karte.
    var isEditingMap = false
    /// Öffnet die eigene Bezahlseite `PremiumView` (nicht die des Kerns). `-showPaywall YES` öffnet sie für Bildschirmfotos sofort.
    var showsPremium = UserDefaults.standard.bool(forKey: "showPaywall")

    /// Etwas ließ sich nicht sichern; `RootView` sagt es, egal auf welchem Reiter.
    var notSaved = false

    /// Erst wenn das Blatt oder die Frage davor zu ist: Zwei Meldungen auf einmal zeigt iOS nicht.
    func reportNotSaved() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(500))
            self.notSaved = true
        }
    }

    init(clock: AppClock? = nil) { self.clock = clock ?? AppClock() }

    /// Sitzblatt, Zeichnen und Verschieben haben ihren eigenen Hauptknopf: die ganze Leiste tritt zurück.
    var hidesBar: Bool { tab == "map" && (seatID != nil || isEditingMap) }

    /// Öffnet einen Sitz auf der Karte, für heute oder den gewählten Tag.
    func open(_ id: UUID, on day: Date? = nil) {
        seatID = id
        seatDay = day
        tab = "map"
    }

    /// Schließt das Sitzblatt, wenn es diese Einrichtung zeigt. Vor dem Löschen nötig: Es läse sonst weiter einen gelöschten Eintrag.
    func closeSeat(_ id: UUID) {
        if seatID == id { seatID = nil }
    }
}

/// Ort auf der Karte wählen: Karte verschieben, bis das Fadenkreuz auf der Stelle liegt, dann „Ort übernehmen“.
struct PlacePicker: View {
    let start: Coord?
    let onPick: (Coord) -> Void
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var center: Coord?
    /// Sichtbare Höhe in Grad: erst ab etwa 5 km Ausschnitt lässt sich ein Ort übernehmen (keine Mitte einer Landkarte).
    @State private var span: Double = 1
    /// Kartenart der Hauptkarte, hier mit einem Tipp gegen das Luftbild zu tauschen. Gilt nur für diese Auswahl.
    @AppStorage("map.kind") private var mainKind = MapKind.standard.rawValue
    @State private var ownKind: MapKind?

    @Environment(\.colorScheme) private var scheme

    private var kind: MapKind { ownKind ?? MapKind(rawValue: mainKind) ?? .standard }

    var body: some View {
        NavigationStack {
            // Karte, Linie und Fuß stehen untereinander: Die Karte hat keine verdeckten Ränder, ihre Mitte ist genau das Fadenkreuz.
            VStack(spacing: 0) {
                JKLine()
                Map(position: $position) {
                    UserAnnotation()
                    ForEach(reviere) { r in
                        if r.boundary.count >= 3 {
                            MapPolyline(coordinates: (r.boundary + [r.boundary[0]]).map(\.clCoordinate))
                                .stroke(kind == .standard ? AppRecipe.ink : .white, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        }
                    }
                    ForEach(facilities.filter(\.kind.isSeat)) { f in
                        Annotation(f.name, coordinate: f.coord.clCoordinate) {
                            Circle().fill(AppRecipe.ink).frame(width: 10, height: 10).overlay(Circle().stroke(AppRecipe.page, lineWidth: 2))
                        }
                    }
                }
                .mapStyle(kind.style(relief: false))
                .onMapCameraChange(frequency: .continuous) { ctx in
                    center = Coord(ctx.camera.centerCoordinate)
                    span = ctx.region.span.latitudeDelta
                }
                .mapLook(MapTone.look(kind, dark: scheme == .dark))
                .overlay { Crosshair().allowsHitTesting(false) }
                .overlay(alignment: .topLeading) { aerialButton }
                JKLine()
                VStack(spacing: PremiumMetrics.tight) {
                    Text(T(span < 0.05 ? "place.hint" : "place.zoom")).jk(15).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center)
                    Button {
                        if let center { onPick(center); dismiss() }
                    } label: {
                        Text(T("place.take"))
                    }
                    .buttonStyle(.jkPrimary)
                    .disabled(center == nil || span >= 0.05)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(PremiumMetrics.outer)
                .frame(maxWidth: .infinity)
                .background(AppRecipe.page)
            }
            .navigationTitle(T("place.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
            .onAppear {
                if let c = start ?? reviere.first?.center {
                    position = .region(MKCoordinateRegion(center: c.clCoordinate, latitudinalMeters: 900, longitudinalMeters: 900))
                }
            }
        }
    }

    /// Auf dem Luftbild sieht man Waldkanten, Schneisen und einzelne Bäume: Das hilft, die Stelle zu treffen.
    private var aerialButton: some View {
        let isAerial = kind != .standard
        return Button { Haptics.tick(); ownKind = isAerial ? .standard : .hybrid } label: {
            Label(T(isAerial ? "tab.map" : "map.kind.imagery"), systemImage: isAerial ? "map" : "mountain.2")
                .jk(15, .semibold).foregroundStyle(AppRecipe.ink)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .jkFloat(Capsule())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(12)
    }
}
