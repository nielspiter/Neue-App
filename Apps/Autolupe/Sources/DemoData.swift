import UIKit

/// Beispiel-Bestand: drei Autos mit ihren Funden. Für Bildschirmfotos (`-seedDemo YES`) landet er in der Garage und ist dort überall
/// als Beispiel markiert; Einstieg und Bezahlseite zeigen dieselben Autos, ebenfalls als Beispiel beschriftet.
enum DemoData {
    /// Ein Beispiel-Fund mit Bild. Die Texte stehen unter `demo.<Text>.t/.r/.w/.q` in allen acht Sprachen.
    enum Sample: CaseIterable {
        case golfDent, golfTire, golfScratch, astraScratch, octaviaDent, octaviaBumper

        /// Bilddatei in `Resources/DemoPhotos` (selbst gerechnet, siehe `BILDNACHWEISE.md`).
        var photo: String {
            switch self {
            case .golfDent, .golfScratch: return "demo-scan"
            case .golfTire: return "demo-reifen"
            case .astraScratch: return "demo-astra"
            case .octaviaDent: return "demo-octavia"
            case .octaviaBumper: return "demo-octavia-front"
            }
        }

        var station: StationID {
            switch self {
            case .golfDent, .golfScratch, .octaviaDent: return .fenderFR
            case .golfTire: return .tires
            case .astraScratch: return .fenderFL
            case .octaviaBumper: return .front
            }
        }

        private var text: String {
            switch self {
            case .golfDent, .octaviaDent: return "dent"
            case .golfTire: return "tire"
            case .golfScratch, .astraScratch: return "scratch"
            case .octaviaBumper: return "bumper"
            }
        }

        private var kind: String {
            switch self {
            case .golfDent, .octaviaDent: return "dent"
            case .golfTire: return "tire"
            case .golfScratch, .astraScratch, .octaviaBumper: return "scratch"
            }
        }

        private var severity: Severity {
            switch self {
            case .golfDent, .golfTire, .octaviaDent: return .major
            case .golfScratch, .astraScratch, .octaviaBumper: return .minor
            }
        }

        private var range: (low: Double, high: Double) {
            switch self {
            case .golfDent: return (200, 400)
            case .golfTire, .octaviaBumper: return (200, 300)
            case .golfScratch: return (50, 150)
            case .astraScratch: return (100, 250)
            case .octaviaDent: return (250, 450)
            }
        }

        /// Lage der Stelle auf dem Beispielbild (0…1).
        var spot: CGPoint {
            switch self {
            case .golfDent: return CGPoint(x: 0.636, y: 0.354)
            case .golfScratch: return CGPoint(x: 0.241, y: 0.476)
            case .golfTire: return CGPoint(x: 0.455, y: 0.44)
            case .astraScratch: return CGPoint(x: 0.515, y: 0.455)
            case .octaviaDent: return CGPoint(x: 0.565, y: 0.415)
            case .octaviaBumper: return CGPoint(x: 0.625, y: 0.51)
            }
        }

        /// So käme der Fund aus der Auswertung.
        var item: StationAnalysis.Item {
            StationAnalysis.Item(location: T("demo.\(text).t"), kind: kind, severity: severity.rawValue, confidence: "high",
                                 reason: T("demo.\(text).r"), sellerQuestion: T("demo.\(text).q"),
                                 discountLow: range.low, discountHigh: range.high, photo: 1, spotX: spot.x, spotY: spot.y,
                                 work: T("demo.\(text).w"))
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
            return inspection
        }
    }

    static func examples(now: Date) -> [Example] {
        [
            Example(car: Car(name: "VW Golf VII 1.4 TSI", vin: "WVWZZZAUZGW123456", firstRegistration: "03/2016", mileageKm: 118_400,
                             askingPrice: 12_900, place: "Leipzig", paint: .blue, listingMake: "VW", listingModel: "Golf",
                             created: now.addingTimeInterval(-600)),
                    samples: [.golfDent, .golfTire, .golfScratch]),
            Example(car: Car(name: "Opel Astra K 1.4 Turbo", firstRegistration: "2017", mileageKm: 96_000, askingPrice: 11_800,
                             place: "Halle", paint: .red, listingMake: "Opel", listingModel: "Astra",
                             created: now.addingTimeInterval(-86_400 * 2)),
                    samples: [.astraScratch]),
            Example(car: Car(name: "Škoda Octavia III 1.4 TSI", firstRegistration: "2016", mileageKm: 134_000, askingPrice: 11_400,
                             place: "Dresden", paint: .silver, listingMake: "Škoda", listingModel: "Octavia Combi",
                             created: now.addingTimeInterval(-86_400 * 4)),
                    samples: [.octaviaDent, .octaviaBumper])
        ]
    }

    @MainActor
    static func seed(into store: GarageStore, partial: Bool = false, now: Date = .now) {
        let all = examples(now: now)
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
                } else {
                    inspection.update(.tires) { $0.treadFrontMm = 2.4 }
                    inspection.update(.interior) { $0.odometerKm = 118_400 }
                }
            }
            for sample in samples {
                if let image = SamplePhoto.named(sample.photo) { photos[inspection.id, default: [:]][sample.station] = image }
            }
            inspections.append(inspection)
        }
        store.importDemo(cars: all.map(\.car), inspections: inspections, photos: photos)
    }
}

/// Mitgelieferte Beispielbilder.
enum SamplePhoto {
    static func named(_ name: String) -> UIImage? {
        Bundle.main.path(forResource: name, ofType: "jpg").flatMap(UIImage.init(contentsOfFile:))
    }

    static var image: UIImage? { named("demo-scan") }
}
