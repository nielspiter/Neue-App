import SwiftUI
import UIKit
import PhotoCore

/// Auto anlegen oder ändern: Angaben aus dem Inserat, alle freiwillig. Der Entwurf bleibt beim Wegwischen erhalten,
/// ein Doppeltipp legt nichts doppelt an.
struct CarFormView: View {
    enum Mode {
        case new
        case edit(Car)
    }

    @Environment(GarageStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let mode: Mode
    /// Auto gespeichert; `true` = gleich den Rundgang starten.
    let onDone: (Car, Bool) -> Void

    @State private var car = Car()
    @State private var price = ""
    @State private var km = ""
    @State private var isSaving = false
    @State private var loaded = false
    @State private var showScanner = false

    private static let draftKey = "al.draft"

    private var isNew: Bool {
        if case .new = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    LupeHeader(label: T(isNew ? "form.label.new" : "form.label.edit"), title: T(isNew ? "form.title.new" : "form.title.edit"))
                    Text(T("form.hint")).lupe(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    field(T("form.name"), text: $car.name, prompt: "VW Golf VII 1.4 TSI")
                    HStack(alignment: .top, spacing: 10) {
                        field(T("form.price"), text: $price, prompt: "12.900", keyboard: .numberPad)
                        field(Units.current == .miles ? T("form.miles") : T("form.km"), text: $km, prompt: "118.400", keyboard: .numberPad)
                    }
                    HStack(alignment: .top, spacing: 10) {
                        field(T("form.firstReg"), text: $car.firstRegistration, prompt: "03/2016", keyboard: .numbersAndPunctuation)
                        field(T("form.place"), text: $car.place, prompt: "Leipzig")
                    }
                    field(T("form.vin"), text: $car.vin, prompt: "WVWZZZAUZGW123456", mono: true)
                    if VinScannerView.isAvailable {
                        Button { showScanner = true } label: {
                            HStack(spacing: 8) {
                                Glyph(kind: .camera, size: 18)
                                Text(T("vin.scan"))
                            }
                        }
                        .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                    }
                    if !car.vin.isEmpty {
                        FinStrip(vin: VIN(car.vin))
                    }
                    FieldLabel(T("form.listing")).padding(.top, 6)
                    HStack(alignment: .top, spacing: 10) {
                        field(T("form.make"), text: $car.listingMake, prompt: "VW")
                        field(T("form.model"), text: $car.listingModel, prompt: "Golf")
                    }
                    buttons.padding(.top, 8)
                    if case .edit(let original) = mode {
                        editActions(original)
                    }
                }
                .padding(Lupe.margin)
            }
            .lupeScreen()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .sheet(isPresented: $showScanner) {
            VinScannerView { found in car.vin = found.text }
        }
        .onAppear(perform: load)
        .onChange(of: car) { _, _ in saveDraft() }
        .onChange(of: price) { _, _ in saveDraft() }
        .onChange(of: km) { _, _ in saveDraft() }
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            if isNew {
                Button { save(walk: true) } label: {
                    HStack(spacing: 8) {
                        Glyph(kind: .walk, size: 20)
                        Text(T("form.saveWalk"))
                    }
                }
                .buttonStyle(LupeButtonStyle(kind: .accent))
                .disabled(isSaving)
                Button { save(walk: false) } label: { Text(T("form.saveOnly")) }
                    .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                    .disabled(isSaving)
            } else {
                Button { save(walk: false) } label: { Text(T("common.save")) }
                    .buttonStyle(LupeButtonStyle(kind: .block))
                    .disabled(isSaving)
            }
        }
    }

    private func editActions(_ original: Car) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            LupeRule().padding(.vertical, 6)
            Button {
                store.setDiscarded(original.id, !original.discarded)
                dismiss()
            } label: {
                Text(T(original.discarded ? "form.restore" : "form.discard"))
            }
            .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
        }
    }

    private func field(_ label: String, text: Binding<String>, prompt: String, keyboard: UIKeyboardType = .default,
                       mono: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            FieldLabel(label)
            TextField(prompt, text: text)
                .font(Lupe.font(mono ? .mono : .body))
                .foregroundStyle(Lupe.fg)
                .keyboardType(keyboard)
                .textInputAutocapitalization(mono ? .characters : .sentences)
                .autocorrectionDisabled(mono)
                .padding(.horizontal, 10)
                .frame(minHeight: 44)
                .lupeBox()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Laden, Entwurf, Speichern

    private func load() {
        guard !loaded else { return }
        loaded = true
        switch mode {
        case .edit(let original):
            car = original
            price = original.askingPrice.map { Fmt.int($0) } ?? ""
            km = original.mileageKm.map { Fmt.int(Units.current == .miles ? $0 / Units.kmPerMile : $0) } ?? ""
        case .new:
            if let raw = UserDefaults.standard.data(forKey: Self.draftKey),
               let draft = try? JSONDecoder().decode(Draft.self, from: raw) {
                car = draft.car
                price = draft.price
                km = draft.km
            }
        }
    }

    private struct Draft: Codable {
        var car: Car
        var price: String
        var km: String
    }

    private func saveDraft() {
        guard isNew, loaded, !isSaving else { return }
        if let raw = try? JSONEncoder().encode(Draft(car: car, price: price, km: km)) {
            UserDefaults.standard.set(raw, forKey: Self.draftKey)
        }
    }

    private func save(walk: Bool) {
        guard !isSaving else { return }
        isSaving = true
        var result = car
        result.name = result.name.trimmed
        result.vin = VIN.clean(result.vin)
        result.askingPrice = NumberInput.parse(price)
        if let value = NumberInput.parse(km) {
            result.mileageKm = Units.current == .miles ? value * Units.kmPerMile : value
        } else {
            result.mileageKm = nil
        }
        if result.name.isEmpty, let m = VIN(result.vin).manufacturer {
            result.name = [m.brand, VIN(result.vin).modelName ?? ""].filter { !$0.isEmpty }.joined(separator: " ")
        }
        let saved = store.save(result)
        if isNew { UserDefaults.standard.removeObject(forKey: Self.draftKey) }
        Haptics.success()
        onDone(saved, walk)
    }
}
