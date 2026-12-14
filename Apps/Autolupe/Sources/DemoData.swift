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
            finding(.fenderFR, "Lack Kotflügel vorn rechts weicht ab", .major, "medium",
                    "Im Gegenlicht heller als die Tür, feinere Oberfläche – wahrscheinlich nachlackiert.",
                    "Wurde der Kotflügel lackiert oder getauscht? Gibt es eine Rechnung?", 200, 300),
            finding(.tires, "Reifen vorn nur 3,0 mm", .major, "high",
                    "Zwei neue Sommerreifen werden bald fällig.", "Gibt es noch Winterreifen dazu?", 200, 300),
            finding(.front, "Spalt Haube rechts 2 mm breiter", .minor, "low",
                    "Kann Einstellung sein; zusammen mit Station 2 nachfragen.", "Hatte das Auto vorn rechts einen Schaden?", 0, 100),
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
            finding(.rearL, "Kratzer Seitenteil hinten links", .minor, "high", "Oberflächlich, Grundierung nicht sichtbar.",
                    "Ist der Kratzer schon im Preis berücksichtigt?", 200, 400),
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
            finding(.front, "Steinschläge Haube", .minor, "high", "Viele kleine Einschläge, typisch für Autobahn.", "", 100, 200),
            finding(.fenderFR, "Delle Kotflügel vorn rechts", .major, "medium", "Lichtreflex knickt ab.", "Woher stammt die Delle?", 200, 400),
            finding(.sideL, "Tür links hinten Farbton anders", .major, "medium", "Im Schräglicht dunkler als die Vordertür.",
                    "Wurde die Tür lackiert?", 200, 300),
            finding(.sideR, "Schweller rechts Rostansatz", .major, "high", "Braune Blasen am Übergang zum Radlauf.",
                    "Wurde der Schweller schon einmal behandelt?", 200, 400),
            finding(.tires, "Reifen vorn nur 2,1 mm", .major, "high", "Knapp über der gesetzlichen Grenze.", "", 200, 300),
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

    private static func finding(_ station: StationID, _ title: String, _ severity: Severity, _ confidence: String,
                                _ reason: String, _ question: String, _ low: Double, _ high: Double) -> Finding {
        Finding(station: station, title: title, kind: "other", severity: severity, confidenceRaw: confidence,
                reason: reason, question: question, discountLow: low, discountHigh: high)
    }
}
