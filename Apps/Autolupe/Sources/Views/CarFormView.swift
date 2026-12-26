import SwiftUI
import UIKit
import PhotoCore

/// Angefangene Eingabe eines neuen Autos: bleibt beim Wegwischen erhalten, weg nach dem Speichern und bei „Alle Daten löschen“.
struct CarDraft: Codable, Equatable {
    var car: Car
    var price: String
    var km: String

    static let key = "al.draft"

    static func load() -> CarDraft? {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(CarDraft.self, from: $0) }
    }

    func save() {
        if let raw = try? JSONEncoder().encode(self) { UserDefaults.standard.set(raw, forKey: Self.key) }
    }

    /// Fertiges Auto aus den Eingaben. Unberührte Felder behalten den genauen gespeicherten Wert: Angezeigt wird gerundet,
    /// in Meilen verschöbe sich sonst der Kilometerstand bei jedem Speichern.
    func finished(since opened: CarDraft?) -> Car {
        var result = car
        result.name = result.name.trimmed
        result.vin = VIN.clean(result.vin)
        if price != opened?.price { result.askingPrice = NumberInput.parse(price) }
        if km != opened?.km { result.mileageKm = Units.toKm(NumberInput.parse(km)) }
        if result.name.isEmpty, let name = VIN(result.vin).suggestedName { result.name = name }
        return result
    }

    static func clear() { UserDefaults.standard.removeObject(forKey: key) }
}

/// Auto anlegen oder ändern: Angaben aus dem Inserat, alle freiwillig. Der Entwurf bleibt beim Wegwischen erhalten,
/// ein Doppeltipp legt nichts doppelt an.
struct CarFormView: View {
    enum Mode {
        case new
        case edit(Car)
    }

    @Environment(GarageStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let mode: Mode
    /// Auto gespeichert; `true` = gleich den Rundgang starten.
    let onDone: (Car, Bool) -> Void

    @State private var car = Car()
    @State private var price = ""
    @State private var km = ""
    @State private var isSaving = false
    @State private var loaded = false
    @State private var showScanner = false
    @State private var confirmDelete = false
    @State private var askLeave = false
    /// Stand beim Öffnen, um ungesicherte Änderungen zu erkennen.
    @State private var opened: CarDraft?

    private var hasUnsavedChanges: Bool {
        guard !isNew, !isSaving, let opened else { return false }
        return opened != CarDraft(car: car, price: price, km: km)
    }

    private var isNew: Bool {
        if case .new = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    TitleText(text: T(isNew ? "form.title.new" : "form.title.edit"), size: 28)
                    Text(T("form.hint")).lupe(.body).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    field(T("form.name"), text: $car.name, prompt: "VW Golf VII 1.4 TSI")
                    LupeStack(alignment: .top, spacing: 14) {
                        field(T("form.price"), text: $price, prompt: "12.900", keyboard: .numberPad)
                        field(Units.current == .miles ? T("form.miles") : T("form.km"), text: $km, prompt: "118.400", keyboard: .numberPad)
                    }
                    LupeStack(alignment: .top, spacing: 14) {
                        field(T("form.firstReg"), text: $car.firstRegistration, prompt: "03/2016", keyboard: .numbersAndPunctuation)
                        field(T("form.place"), text: $car.place, prompt: "Leipzig")
                    }
                    if car.isRegistrationUnreadable {
                        Text(T("form.firstReg.hint")).lupe(.note).foregroundStyle(Lupe.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    paintField
                    field(T("form.vin"), text: $car.vin, prompt: "WVWZZZAUZGW123456", mono: true)
                    if VinScannerView.isSupported {
                        Button { showScanner = true } label: {
                            HStack(spacing: 8) {
                                Glyph(kind: .camera, size: 18)
                                Text(T("vin.scan"))
                            }
                        }
                        .buttonStyle(LupeButtonStyle(kind: .frame, compact: true))
                    }
                    Text(T("form.listing")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                    LupeStack(alignment: .top, spacing: 14) {
                        field(T("form.make"), text: $car.listingMake, prompt: "VW")
                        field(T("form.model"), text: $car.listingModel, prompt: "Golf")
                    }
                    if isNew { newButtons.padding(.top, 8) }
                    if case .edit(let original) = mode {
                        editActions(original)
                    }
                }
                .padding(Lupe.margin)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                // Beim Ändern steht „Speichern“ oben: So verdeckt unten nichts die letzten Felder.
                if isNew, !typeSize.isAccessibilitySize { walkButton.lupeBottomBar() }
            }
            .lupeScreen()
            .confirmationDialog(T("form.leave.title"), isPresented: $askLeave, titleVisibility: .visible) {
                Button(T("form.leave.discard"), role: .destructive) { dismiss() }
                Button(T("form.leave.stay"), role: .cancel) {}
            }
            .lupeHeader {
                PageHeader(onLeave: leave) {
                    if !isNew { saveButton }
                }
            }
        }
        // Ein neues Auto bleibt als Entwurf erhalten; beim Ändern ginge die Eingabe durch Wegwischen verloren.
        .interactiveDismissDisabled(hasUnsavedChanges)
        .sheet(isPresented: $showScanner) {
            VinScannerView { found in car.vin = found.text }
        }
        .onAppear(perform: load)
        .onChange(of: car) { _, _ in saveDraft() }
        .onChange(of: price) { _, _ in saveDraft() }
        .onChange(of: km) { _, _ in saveDraft() }
    }

    private func leave() {
        if hasUnsavedChanges { askLeave = true } else { dismiss() }
    }

    private var saveButton: some View {
        Button { save(walk: false) } label: {
            Text(T("common.save")).lupe(.button).foregroundStyle(Lupe.ac)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isSaving)
    }

    /// Lackfarbe: Das gezeichnete Auto trägt sie überall. Ohne Wahl kommt sie vom ersten Außenfoto.
    private var paintField: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text([T("form.paint"), car.paint?.title].compactMap { $0 }.joined(separator: ": ")).lupe(.note).foregroundStyle(Lupe.mute)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 44, maximum: 56), spacing: 6)], alignment: .leading, spacing: 6) {
                ForEach(CarPaint.allCases) { paint in
                    let isOn = car.paint == paint
                    Button {
                        Haptics.tick()
                        car.paint = isOn ? nil : paint
                    } label: {
                        Circle().fill(paint.color)
                            .overlay(Circle().strokeBorder(Lupe.dot.opacity(0.6), lineWidth: 1))
                            .frame(width: 32, height: 32)
                            .padding(4)
                            .overlay { if isOn { Circle().strokeBorder(Lupe.btn, lineWidth: 2.5) } }
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(paint.title)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            if car.paint == nil {
                Text(T("form.paint.hint")).lupe(.note).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var walkButton: some View {
        Button { save(walk: true) } label: {
            HStack(spacing: 8) {
                Glyph(kind: .walk, size: 20)
                Text(T("form.saveWalk"))
            }
        }
        .buttonStyle(LupeButtonStyle(kind: .accent))
        .disabled(isSaving)
    }

    /// Ende des neuen Formulars; bei sehr großer Schrift steht hier auch der Hauptknopf.
    private var newButtons: some View {
        VStack(spacing: 10) {
            if typeSize.isAccessibilitySize { walkButton }
            Button { save(walk: false) } label: { Text(T("form.saveOnly")) }
                .buttonStyle(QuietButtonStyle())
                .disabled(isSaving)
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
            Button(role: .destructive) { confirmDelete = true } label: {
                Text(T("form.delete")).font(.body).foregroundStyle(Lupe.warn)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .confirmationDialog(T("form.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("form.delete"), role: .destructive) {
                    dismiss()
                    store.deleteCar(original.id)
                }
            }
        }
    }

    private func field(_ label: String, text: Binding<String>, prompt: String, keyboard: UIKeyboardType = .default,
                       mono: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).lupe(.note).foregroundStyle(Lupe.mute)
            TextField(prompt, text: text)
                .font(mono ? .body.monospaced() : .body)
                .foregroundStyle(Lupe.fg)
                .keyboardType(keyboard)
                .textInputAutocapitalization(mono ? .characters : .sentences)
                .autocorrectionDisabled(mono)
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .background(Lupe.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
            km = original.mileageKm.map { Fmt.int(Units.fromKm($0)) } ?? ""
            opened = CarDraft(car: car, price: price, km: km)
        case .new:
            if let draft = CarDraft.load() {
                car = draft.car
                price = draft.price
                km = draft.km
            }
        }
    }

    private func saveDraft() {
        guard isNew, loaded, !isSaving else { return }
        CarDraft(car: car, price: price, km: km).save()
    }

    private func save(walk: Bool) {
        guard !isSaving else { return }
        isSaving = true
        let saved = store.save(CarDraft(car: car, price: price, km: km).finished(since: opened))
        if isNew { CarDraft.clear() }
        Haptics.success()
        onDone(saved, walk)
    }
}
