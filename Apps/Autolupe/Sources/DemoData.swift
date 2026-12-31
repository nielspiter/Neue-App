import UIKit

/// Beispiel-Bestand: drei Autos mit ihren Funden. Für Bildschirmfotos (`-seedDemo YES`) landet er in der Garage und ist dort überall
/// als Beispiel markiert; Einstieg und Bezahlseite zeigen dieselben Autos, ebenfalls als Beispiel beschriftet.
/// Sie heißen nur nach Farbe und Bauform: Marke und Modell zeigt keines der Fotos.
enum DemoData {
    /// Ein Beispiel-Fund mit Bild. Die Texte stehen unter `demo.<Text>.t/.r/.w/.q` in allen acht Sprachen.
    enum Sample: CaseIterable {
        case golfCrack, golfScuffs, astraGlass, octaviaDent, octaviaScratch

        /// Bilddatei in `Resources/DemoPhotos` (mit KI erzeugt, siehe `BILDNACHWEISE.md`).
        var photo: String {
            switch self {
            case .golfCrack, .golfScuffs: return "demo-scan"
            case .astraGlass: return "demo-scheibe"
            case .octaviaDent, .octaviaScratch: return "demo-tuer"
            }
        }

        var station: StationID {
            switch self {
            case .golfCrack, .golfScuffs: return .fenderFR
            case .astraGlass: return .front
            case .octaviaDent, .octaviaScratch: return .sideR
            }
        }

        private var text: String {
            switch self {
            case .golfCrack: return "crack"
            case .golfScuffs: return "bumper"
            case .astraGlass: return "glass"
            case .octaviaDent: return "dent"
            case .octaviaScratch: return "scratch"
            }
        }

        private var kind: String {
            switch self {
            case .golfCrack: return "crack"
            case .astraGlass: return "glass"
            case .octaviaDent: return "dent"
            case .golfScuffs, .octaviaScratch: return "scratch"
            }
        }

        /// Bauteil, auf dem der Punkt am Auto sitzt.
        private var part: CarPart {
            switch self {
            case .golfCrack, .golfScuffs: return .frontBumper
            case .astraGlass: return .windscreen
            case .octaviaDent, .octaviaScratch: return .rearDoor
            }
        }

        /// Der Steinschlag liegt vor dem Lenkrad, also links; das Lenkrad ist auf dem Bild zu sehen.
        private var side: CarSide { self == .astraGlass ? .left : .right }

        private var severity: Severity {
            switch self {
            case .golfCrack, .octaviaDent: return .major
            case .astraGlass, .octaviaScratch: return .minor
            case .golfScuffs: return .note
            }
        }

        /// Die Schrammen sitzen am selben Stoßfänger wie der Riss: Ihr Betrag steckt dort schon drin.
        private var range: (low: Double, high: Double) {
            switch self {
            case .golfCrack: return (500, 900)
            case .golfScuffs: return (0, 0)
            case .astraGlass: return (100, 250)
            case .octaviaDent: return (200, 400)
            case .octaviaScratch: return (100, 250)
            }
        }

        /// Was zu tun wäre; ein Hinweis ohne Betrag hat keine Arbeit.
        var work: String { self == .golfScuffs ? "" : T("demo.\(text).w") }

        /// Lage der Stelle auf dem Beispielbild (0…1).
        var spot: CGPoint {
            switch self {
            case .golfCrack: return CGPoint(x: 0.354, y: 0.554)
            case .golfScuffs: return CGPoint(x: 0.391, y: 0.846)
            case .astraGlass: return CGPoint(x: 0.383, y: 0.484)
            case .octaviaDent: return CGPoint(x: 0.595, y: 0.464)
            case .octaviaScratch: return CGPoint(x: 0.36, y: 0.446)
            }
        }

        /// So käme der Fund aus der Auswertung.
        var item: StationAnalysis.Item {
            StationAnalysis.Item(location: T("demo.\(text).t"), kind: kind, severity: severity.rawValue, confidence: "high",
                                 reason: T("demo.\(text).r"), sellerQuestion: T("demo.\(text).q"),
                                 discountLow: range.low, discountHigh: range.high, photo: 1, spotX: spot.x, spotY: spot.y,
                                 work: work, part: part.rawValue, side: side.rawValue)
        }

        var finding: Finding {
            StationAnalysis(findings: [item]).findings(for: station, photoCount: 1)[0]
        }
    }

    /// Ein Beispiel-Auto mit seinen Funden.
    struct Example {
        let car: Car
        let samples: [Sample]

        /// Vollständiger Beispiel-Rundgang; die Stationen mit Fund sind als Beispiel markiert.
        func inspection(started: Date) -> Inspection {
            var inspection = Inspection(carID: car.id, started: started, listedKm: car.mileageKm)
            inspection.findings = samples.map(\.finding)
            for station in StationID.allCases {
                let isSample = samples.contains { $0.station == station }
                inspection.update(station) {
                    $0.done = true
                    $0.isDemo = isSample
                }
            }
            // Wirklich beurteilt: Profil und Anzeigen waren zu sehen.
            inspection.update(.tires) {
                $0.treadFrontMm = 5
                $0.treadRearMm = 5
            }
            inspection.update(.interior) { $0.odometerKm = car.mileageKm }
            return inspection
        }
    }

    static func examples(now: Date) -> [Example] {
        [
            Example(car: Car(name: T("demo.car.1"), firstRegistration: "03/2016", mileageKm: 118_400,
                             askingPrice: 12_900, place: "Leipzig", paint: .white,
                             created: now.addingTimeInterval(-600)),
                    samples: [.golfCrack, .golfScuffs]),
            Example(car: Car(name: T("demo.car.2"), firstRegistration: "2017", mileageKm: 96_000, askingPrice: 11_800,
                             place: "Halle", paint: .blue,
                             created: now.addingTimeInterval(-86_400 * 2)),
                    samples: [.astraGlass]),
            Example(car: Car(name: T("demo.car.3"), firstRegistration: "2016", mileageKm: 134_000, askingPrice: 11_400,
                             place: "Dresden", paint: .grey,
                             created: now.addingTimeInterval(-86_400 * 4)),
                    samples: [.octaviaDent, .octaviaScratch])
        ]
    }

    /// Nur für das Bildschirmfoto der Fahrgestellnummer: ein Inserat ohne Fotos, dessen Nummer sich entschlüsseln lässt.
    static let vinListing = Car(name: "VW Golf VII 1.4 TSI", vin: "WVWZZZAUZGW123456", firstRegistration: "03/2016", listingMake: "VW", listingModel: "Golf")

    /// Warnleuchten für das Bildschirmfoto der Warnungen.
    static let lamps: [(name: String, kind: LampKind)] = [
        ("Öldruck", .oilPressure), ("Airbag", .airbag), ("Handbremse", .parkingBrake), ("Reifendruck", .tirePressure), ("Gurt", .seatBelt)
    ]

    /// Sonderfälle des ersten Autos für Bildschirmfotos (`-shotCase many`).
    enum Special: String {
        /// Nichts gefunden.
        case clean
        /// Mehrere Schäden.
        case many
        /// Schaden links am Auto.
        case left
        /// Fund, aber kein Foto mehr da.
        case nophoto
        /// Langer Name.
        case longname
    }

    @MainActor
    static func seed(into store: GarageStore, partial: Bool = false, doubt: Bool = false, special: Special? = nil, now: Date = .now) {
        let all = examples(now: now)
        var cars: [Car] = all.map(\.car)
        var inspections: [Inspection] = []
        var photos: [UUID: [StationID: UIImage]] = [:]
        for (index, example) in all.enumerated() {
            var inspection = example.inspection(started: example.car.created.addingTimeInterval(60))
            var samples = example.samples
            if index == 0 {
                if partial {
                    // Angefangener Rundgang: die ersten sechs Stationen sind fertig, als Nächstes kommt die linke Seite.
                    let done = Array(StationID.allCases.prefix(6))
                    samples = samples.filter { done.contains($0.station) }
                    inspection.findings = samples.map(\.finding)
                    for station in StationID.allCases where !done.contains(station) {
                        inspection.update(station) { $0 = StationRecord(station: station) }
                    }
                }
            }
            if let special, index == 0 {
                switch special {
                case .clean: samples = []
                case .many: samples += [.astraGlass, .octaviaDent]
                case .left: samples = [.octaviaDent]
                case .nophoto: break
                case .longname: cars[0].name = "Volkswagen Golf Sportsvan 1.4 TSI BlueMotion Highline"
                }
                inspection.findings = samples.map(\.finding)
                if special == .left {
                    for place in inspection.findings.indices {
                        inspection.findings[place].station = .sideL
                        inspection.findings[place].side = CarSide.left.rawValue
                    }
                    if let image = SamplePhoto.named(Sample.octaviaDent.photo) { photos[inspection.id, default: [:]][.sideL] = image }
                }
                if special == .nophoto || special == .left { samples = [] }
            }
            if doubt, index == 0 {
                // Bildschirmfoto: rote und gelbe Leuchte, Frage zur Handbremse, nicht beurteiltes Profil, derselbe Schaden von zwei Stationen.
                // Die Namen sind deutsch gespeichert; die Kennung bringt sie in jede Sprache (`LampName`).
                inspection.update(.interior) {
                    $0.warningLights = lamps.map(\.name)
                    $0.lightColors = ["Reifendruck": "red"]
                    $0.lightKinds = Dictionary(uniqueKeysWithValues: lamps.map { ($0.name, $0.kind.rawValue) })
                    $0.lightLanguages = Dictionary(uniqueKeysWithValues: lamps.map { ($0.name, "de") })
                }
                inspection.update(.tires) { ($0.treadFrontMm, $0.treadRearMm) = (nil, nil) }
                if var twin = inspection.findings.first {
                    twin.id = UUID()
                    twin.station = .front
                    twin.side = nil
                    twin.photoIndex = nil
                    inspection.findings.append(twin)
                }
            }
            for sample in samples {
                if let image = SamplePhoto.named(sample.photo) { photos[inspection.id, default: [:]][sample.station] = image }
            }
            inspections.append(inspection)
        }
        store.importDemo(cars: cars, inspections: inspections, photos: photos)
    }
}

/// Mitgelieferte Beispielbilder.
enum SamplePhoto {
    static func named(_ name: String) -> UIImage? {
        Bundle.main.path(forResource: name, ofType: "jpg").flatMap(UIImage.init(contentsOfFile:))
    }

    static var image: UIImage? { named("demo-scan") }
}
