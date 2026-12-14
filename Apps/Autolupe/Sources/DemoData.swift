import Foundation

/// Beispiel-Bestand für Bildschirmfotos (`-seedDemo YES`), nach den Entwürfen: drei Autos im Vergleich.
/// Die Befunde sind als Beispiel gekennzeichnet (`isDemo`), Fotos gibt es keine.
enum DemoData {
    @MainActor
    static func seed(into store: GarageStore, now: Date = .now) {
        let golf = Car(name: "VW Golf VII 1.4 TSI", vin: "WVWZZZAUZGW123456", firstRegistration: "03/2016", mileageKm: 118_400,
                       askingPrice: 12_900, place: "Leipzig", listingMake: "VW", listingModel: "Golf",
                       created: now.addingTimeInterval(-600))
        let astra = Car(name: "Opel Astra K 1.4 Turbo", vin: "", firstRegistration: "2017", mileageKm: 96_000,
                        askingPrice: 11_800, place: "Halle", listingMake: "Opel", listingModel: "Astra",
                        created: now.addingTimeInterval(-86_400 * 2))
        let octavia = Car(name: "Škoda Octavia III 1.4 TSI", vin: "", firstRegistration: "2016", mileageKm: 134_000,
                          askingPrice: 11_400, place: "Dresden", listingMake: "Škoda", listingModel: "Octavia",
                          created: now.addingTimeInterval(-86_400 * 4))

        var a = Inspection(carID: golf.id, started: now.addingTimeInterval(-500))
        a.findings = [
            finding(.fenderFR, 1, .major, "medium", question: true, 200, 300),
            finding(.tires, 2, .major, "high", question: true, 200, 300),
            finding(.front, 3, .minor, "low", question: true, 0, 100),
        ]
        for station in StationID.allCases {
            a.update(station) {
                $0.done = true
                $0.isDemo = true
            }
        }
        a.update(.tires) {
            $0.treadFrontMm = 3.0
            $0.treadRearMm = 5.5
        }
        a.update(.interior) { $0.odometerKm = 118_400 }

        var b = Inspection(carID: astra.id, started: now.addingTimeInterval(-86_400 * 2))
        b.findings = [
            finding(.rearL, 4, .minor, "high", question: true, 200, 400),
        ]
        for station in StationID.allCases {
            b.update(station) {
                $0.done = true
                $0.isDemo = true
            }
        }
        b.update(.tires) { $0.treadFrontMm = 5.5 }

        var c = Inspection(carID: octavia.id, started: now.addingTimeInterval(-86_400 * 4))
        c.findings = [
            finding(.front, 5, .minor, "high", question: false, 100, 200),
            finding(.fenderFR, 6, .major, "medium", question: true, 200, 400),
            finding(.sideL, 7, .major, "medium", question: true, 200, 300),
            finding(.sideR, 8, .major, "high", question: true, 200, 400),
            finding(.tires, 9, .major, "high", question: false, 200, 300),
        ]
        for station in StationID.allCases {
            c.update(station) {
                $0.done = true
                $0.isDemo = true
            }
        }
        c.update(.tires) { $0.treadFrontMm = 2.1 }

        store.importDemo(cars: [golf, astra, octavia], inspections: [a, b, c])
    }

    /// Texte aus `demo.<n>.t/.r/.q` (alle 8 Sprachen), damit Bildschirmfotos je Sprache passen.
    private static func finding(_ station: StationID, _ number: Int, _ severity: Severity, _ confidence: String,
                                question: Bool, _ low: Double, _ high: Double) -> Finding {
        Finding(station: station, title: T("demo.\(number).t"), kind: "other", severity: severity, confidenceRaw: confidence,
                reason: T("demo.\(number).r"), question: question ? T("demo.\(number).q") : "",
                discountLow: low, discountHigh: high)
    }
}
