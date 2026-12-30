import SwiftUI
import SwiftData
import PhotoCore

/// „Sitz hier“: der erste Sitz am eigenen Standort, ohne Revier und ohne Seitenwechsel.
enum QuickSeat {
    /// „Sitz 1“, „Sitz 2“ … die erste freie Nummer.
    static func name(existing: [String]) -> String {
        var number = 1
        while existing.contains(T("quick.name", number)) { number += 1 }
        return T("quick.name", number)
    }

    @MainActor
    static func add(name: String, winds: [WindDir], at coord: Coord, reviere: [Revier], into context: ModelContext) throws -> Facility {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let seat = Facility(name: trimmed, kind: .highSeat, at: coord, goodWinds: winds, revierID: reviere.first { Geo.contains($0.boundary, coord) }?.id)
        context.insert(seat)
        do {
            try context.save()
        } catch {
            context.delete(seat)
            throw error
        }
        return seat
    }
}

/// Das Blatt über der Karte: Name, Wind jetzt, gute Winde. Das Urteil steht sofort unten über dem Knopf.
struct QuickSeatSheet: View {
    /// Kartenmitte, falls es keinen Standort gibt.
    let fallback: Coord?
    let onSaved: (Coord) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var name = ""
    @State private var winds: [WindDir] = []
    @State private var picked: Coord?
    @State private var pickPlace = false
    @State private var failed = false
    /// Vorgeschlagener Name; steht er noch da, ist er keine Eingabe.
    @State private var suggested = ""
    @State private var asksDrop = false

    private var isChanged: Bool { !winds.isEmpty || picked != nil || name != suggested }
    private var coord: Coord? { picked ?? location.last ?? fallback }
    private var current: WindSlot? { wind.current(at: focus.clock.now) }
    private var canSave: Bool { coord != nil && !winds.isEmpty && !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHead(title: T("quick.here")) {
                    Button { if isChanged { asksDrop = true } else { dismiss() } } label: { RoundIcon(symbol: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                        .askBeforeDropping($asksDrop) { dismiss() }
                }
                TextField(T("facility.name.short"), text: $name)
                    .jk(22, .semibold).foregroundStyle(AppRecipe.ink)
                    .submitLabel(.done)
                    .frame(minHeight: 44)
                    .accessibilityLabel(T("facility.name"))
                JKLine()
                if coord == nil {
                    Text(T("quick.noPlace")).jk(16).foregroundStyle(AppRecipe.muted)
                    Button(T("quick.pick")) { pickPlace = true }.buttonStyle(JKQuietStyle(minHeight: 46))
                }
                windNow
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("quick.windGood")).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                    WindGrid(isOn: { winds.contains($0) }) { d in
                        if let i = winds.firstIndex(of: d) { winds.remove(at: i) } else { winds.append(d) }
                    }
                }
            }
            .padding(20)
        }
        .safeAreaInset(edge: .bottom) { foot }
        .background(AppRecipe.page.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationBackground(AppRecipe.page)
        .interactiveDismissDisabled(isChanged)
        .sheet(isPresented: $pickPlace) { PlacePicker(start: coord) { picked = $0 } }
        .onAppear {
            location.request()
            if suggested.isEmpty {
                suggested = QuickSeat.name(existing: facilities.map(\.name))
                name = suggested
            }
        }
        .alert(T("quick.failed"), isPresented: $failed) { Button(T("common.done"), role: .cancel) {} }
    }

    /// Ohne Wind für jetzt wird gefragt; sonst steht er da.
    @ViewBuilder private var windNow: some View {
        if let current {
            Text(T("map.wind", SeatText.wind(current.direction, current.strength))).jk(16).foregroundStyle(AppRecipe.muted)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("quick.windNow")).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                WindGrid(isOn: { _ in false }) { d in wind.set(direction: d, now: focus.clock.now) }
            }
        }
    }

    private var foot: some View {
        VStack(alignment: .leading, spacing: 10) {
            JKLine()
            let fit = WindFit.rate(wind: current?.direction, good: winds)
            if fit == .unknown {
                Text(T("quick.wait")).jk(15).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
            } else {
                FitLabel(fit: fit, text: T("quick.now", fit.title), size: 24)
            }
            Button(T("quick.save"), action: save).buttonStyle(.jkPrimary).disabled(!canSave)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
        .background(AppRecipe.page)
    }

    private func save() {
        guard canSave, let coord else { return }
        do {
            _ = try QuickSeat.add(name: name, winds: winds, at: coord, reviere: reviere, into: context)
            Haptics.success()
            onSaved(coord)
            dismiss()
        } catch {
            failed = true
        }
    }
}
