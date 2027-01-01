import AVFoundation
import SwiftUI
import PhotosUI
import PhotoCore

/// Welcher Schritt bearbeitet wird; ohne `index` ein neuer.
struct StepTarget: Identifiable {
    let room: SavedRoom
    var index: Int?
    var id: String { "\(room.id.uuidString)-\(index ?? -1)" }
}

/// Was in den Feldern des Schritts steht. Beträge als Text: Ein Zahlenfeld übernimmt die Eingabe erst nach dem Verlassen,
/// „Sichern“ käme dann zu früh. Ohne Tausenderzeichen vorgefüllt, damit nichts falsch zurückgelesen wird.
struct StepForm: Equatable {
    var title = ""
    var detail = ""
    var low = ""
    var high = ""
    var paid = ""
    var bought = false
    var diy = true
    var note = ""
    var spot: PhotoSpot?

    init() {}

    init(_ change: InteriorProposal.Change?, isDone: Bool) {
        guard let change else { return }
        title = change.title
        detail = change.detail
        low = change.high > 0 ? String(change.low) : ""
        high = change.high > 0 ? String(change.high) : ""
        paid = change.paid.map(String.init) ?? ""
        // Schon gekauft bleibt gekauft, auch wenn der Schritt gerade keinen Preis und keine Farbmenge mehr hat.
        bought = change.isBought || (change.isPurchase && change.stand(isDone: isDone) != .offen)
        diy = change.diy
        note = change.note ?? ""
        spot = change.spot.flatMap { $0.isVisible ? $0 : nil }
    }

    private static func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var cleanTitle: String { Self.clean(title) }

    /// Der Schritt mit allem, was gerade in den Feldern steht. Ein bezahlter Betrag heißt immer auch gekauft.
    func change(from original: InteriorProposal.Change?) -> InteriorProposal.Change {
        // Ohne Obergrenze gilt der eine Betrag für beide; negative oder riesige Eingaben werden begrenzt.
        let lowest = StepEditor.amount(low) ?? StepEditor.amount(high) ?? 0
        let highest = StepEditor.amount(high) ?? lowest
        var change = original ?? InteriorProposal.Change(title: "", kind: "decor", detail: "", diy: true, priceMin: 0, priceMax: 0, minutes: 0)
        change.title = cleanTitle
        change.detail = Self.clean(detail)
        change.priceMin = min(lowest, highest)
        change.priceMax = max(lowest, highest)
        change.diy = diy
        change.paid = StepEditor.amount(paid)
        change.bought = bought || change.paid != nil
        let cleanNote = Self.clean(note)
        change.note = cleanNote.isEmpty ? nil : cleanNote
        change.spot = spot
        return change
    }

    /// Nur was sich beim Sichern auswirkt, gilt als Änderung: Leerzeichen am Ende oder „12“ statt „12,00“ nicht.
    func differs(from start: StepForm, original: InteriorProposal.Change?) -> Bool {
        change(from: original) != start.change(from: original)
    }
}

/// Schritt anlegen oder ändern: Text, geschätzter Preis, bezahlt, gekauft, Notiz (Maß, Laden, Farbton).
struct StepEditor: View {
    let target: StepTarget
    let onDone: () -> Void
    /// Zusätzlich nach dem Löschen, damit eine Seite darunter schließen kann.
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var form: StepForm
    @State private var asksDiscard = false
    @State private var asksUnbuy = false
    private let original: InteriorProposal.Change?
    private let start: StepForm

    init(target: StepTarget, onDone: @escaping () -> Void, onDelete: @escaping () -> Void = {}) {
        self.target = target
        self.onDone = onDone
        self.onDelete = onDelete
        let change = target.index.flatMap { target.room.step(at: $0) }
        original = change
        start = StepForm(change, isDone: target.index.map { target.room.done.contains($0) } ?? false)
        _form = State(initialValue: start)
    }

    private var hasChanges: Bool { form.differs(from: start, original: original) }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { if hasChanges { asksDiscard = true } else { dismiss() } },
                       trailing: Kopfleiste.Knopf(title: T("common.save"), isStrong: true, isEnabled: !form.cleanTitle.isEmpty,
                                                  identifier: "step.save") { save() })
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: original == nil ? T("step.new") : T("step.edit"), font: Grundriss.page)
                    what
                    if let photo = target.room.workImage { place(photo) }
                    estimate
                    purchase
                    if original != nil {
                        Button(T("step.delete")) {
                            // Ohne Nachfrage: Die Seite davor bietet „Rückgängig“ an.
                            if let index = target.index { SchrittPapierkorb.shared.delete(at: index, in: target.room) }
                            onDelete()
                            onDone()
                            dismiss()
                        }
                            .font(Grundriss.strong)
                            .foregroundStyle(Grundriss.warn)
                            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget)
                            .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, PremiumMetrics.section)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .grundrissScreen()
        .ungesichert(hasChanges, asks: $asksDiscard) { dismiss() }
    }

    // MARK: Abschnitte

    private var what: some View {
        VStack(spacing: 0) {
            EingabeFeld(title: T("step.title"), text: $form.title, identifier: "step.title")
            Hairline().padding(.leading, 16)
            EingabeFeld(title: T("step.detail"), text: $form.detail)
            Hairline().padding(.leading, 16)
            toggle(T("step.diy"), $form.diy)
        }
        .grundrissBox()
    }

    /// Dieselbe Marke wie im Raumfoto, zum Verschieben.
    private func place(_ photo: UIImage) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Abschnitt(T("spot.title"))
                hint(T("spot.d"))
            }
            SpotPicker(image: photo, number: number, spot: $form.spot)
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
            if form.spot != nil {
                Button(T("spot.remove")) { form.spot = nil }.buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
            }
        }
    }

    private var estimate: some View {
        VStack(alignment: .leading, spacing: 10) {
            Abschnitt(T("step.estimate"))
            AdaptiveRow(alignment: .center, spacing: 10) {
                EingabeFeld(title: T("step.low"), text: $form.low, placeholder: "0", isAmount: true).grundrissBox()
                EingabeFeld(title: T("step.high"), text: $form.high, placeholder: "0", isAmount: true).grundrissBox()
            }
        }
    }

    private var purchase: some View {
        VStack(alignment: .leading, spacing: 10) {
            Abschnitt(T("step.real"))
            VStack(spacing: 0) {
                toggle(T("step.bought"), isBought)
                Hairline().padding(.leading, 16)
                EingabeFeld(title: T("step.paid"), text: $form.paid, placeholder: "0", isAmount: true)
                    .onChange(of: form.paid) { _, text in if StepEditor.amount(text) != nil { form.bought = true } }
                Hairline().padding(.leading, 16)
                EingabeFeld(title: T("step.note"), text: $form.note)
            }
            .grundrissBox()
            .confirmationDialog(T("buy.remove.q", (StepEditor.amount(form.paid) ?? 0).euro), isPresented: $asksUnbuy, titleVisibility: .visible) {
                Button(T("buy.remove"), role: .destructive) {
                    form.paid = ""
                    form.bought = false
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
            hint(T("paid.optional"))
            if target.room.budget > 0 { budget } else { hint(T("step.real.d")) }
        }
    }

    /// „Gekauft“ und ein bezahlter Betrag gehören zusammen: Wer den Haken wegnimmt, entscheidet auch über den Betrag.
    private var isBought: Binding<Bool> {
        Binding(get: { form.bought }, set: { isOn in
            if !isOn, StepEditor.amount(form.paid) != nil { asksUnbuy = true } else { form.bought = isOn }
        })
    }

    /// Rechnet beim Tippen mit: Platz dieses Schritts in der Strecke und was danach übrig bleibt.
    private var budget: some View {
        let index = number - 1
        var changes = target.room.proposal?.changes ?? []
        if changes.indices.contains(index) { changes[index] = edited } else { changes.append(edited) }
        return BudgetVorschau(changes: changes, budget: target.room.budget, done: target.room.done, selected: index)
            .padding(.top, 6)
    }

    private func toggle(_ title: String, _ value: Binding<Bool>) -> some View {
        Toggle(title, isOn: value)
            .font(Grundriss.body)
            .tint(Grundriss.control)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 54)
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(Grundriss.note).foregroundStyle(Grundriss.mute).fixedSize(horizontal: false, vertical: true)
    }

    /// Nummer im Foto; ein neuer Schritt kommt ans Ende.
    private var number: Int { (target.index ?? target.room.proposal?.changes.count ?? 0) + 1 }

    private var edited: InteriorProposal.Change { form.change(from: original) }

    private func save() {
        target.room.saveStep(edited, at: target.index)
        onDone()
        dismiss()
    }

    /// Ganze Euro aus der Eingabe; `nil` ohne Ziffern, höchstens eine Million.
    nonisolated static func amount(_ text: String) -> Int? { Eingabe.euro(text) }
}

/// „Rückgängig“ nach dem Löschen eines Schritts; steht nur beim Raum, aus dem er kam, und bleibt bis zum nächsten Löschen.
struct SchrittZurueck: View {
    let room: SavedRoom
    let onChange: () -> Void

    var body: some View {
        if let item = SchrittPapierkorb.shared.eintrag, item.roomID == room.id {
            Button {
                SchrittPapierkorb.shared.restore(to: room)
                onChange()
            } label: { Label(T("paint.undo") + ": " + item.change.title, systemImage: "arrow.uturn.backward") }
                .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
                .accessibilityIdentifier("step.undo")
        }
    }
}

/// Zeigt den Schritt im eigenen Foto; ein Tipp setzt die Marke an die neue Stelle.
struct SpotPicker: View {
    let image: UIImage
    let number: Int
    @Binding var spot: PhotoSpot?

    var body: some View {
        Color.clear
            .aspectRatio(max(image.size.width / max(image.size.height, 1), 0.8), contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .contentShape(Rectangle())
                        .onTapGesture { point in spot = SpotMap.spot(at: point, image: image.size, frame: geo.size) }
                    if let spot {
                        let change = InteriorProposal.Change(title: "", kind: "", detail: "", diy: true, priceMin: 0, priceMax: 0, minutes: 0, spot: spot)
                        FotoMarken(changes: Array(repeating: change, count: number), selected: number - 1, showsOnlySelected: true,
                                   image: image.size, frame: geo.size)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("spot.title"))
            .accessibilityValue(spot.map { "\($0.x) %, \($0.y) %" } ?? T("spot.none"))
            .accessibilityAdjustableAction { direction in
                // Ohne Zielen: die Marke wandert waagerecht durchs Foto.
                let now = spot ?? PhotoSpot(x: 50, y: 50)
                spot = PhotoSpot(x: min(max(now.x + (direction == .increment ? 10 : -10), 0), 100), y: now.y)
            }
    }
}

/// Foto aufnehmen oder aus der Mediathek holen; das Ergebnis ist schon verkleinert.
struct PhotoButtons: View {
    var ghost: UIImage?
    let onPhoto: (Data) -> Void
    @State private var item: PhotosPickerItem?
    @State private var opensCamera = false
    @State private var isDenied = false
    @State private var didFail = false
    @State private var problem = ""
    /// Die Aufnahme kam nicht an. Gesagt wird es erst, wenn die Kamera zu ist.
    @State private var cameraFailed = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        AdaptiveRow(alignment: .center, spacing: 10) {
            if GhostCameraScreen.isAvailable {
                Button { takePhoto() } label: { Label(T("photo.take"), systemImage: "camera") }
                    .buttonStyle(.grundrissQuiet)
            }
            PhotosPicker(selection: $item, matching: .images) { Label(T("photo.library"), systemImage: "photo") }
                .buttonStyle(.grundrissQuiet)
        }
        .alert(T("photo.denied"), isPresented: $isDenied) {
            Button(T("photo.settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("photo.denied.d")) }
        .alert(problem, isPresented: $didFail) {
            Button(coreText("common.ok"), role: .cancel) {}
        }
        .fullScreenCover(isPresented: $opensCamera, onDismiss: {
            guard cameraFailed else { return }
            cameraFailed = false
            problem = T("photo.failed")
            didFail = true
        }) {
            GhostCameraScreen(ghost: ghost) { image in
                if let data = image.flatMap({ PhotoData.jpeg($0) }) { onPhoto(data) } else { cameraFailed = true }
            }
        }
        .onChange(of: item) { _, picked in
            guard let picked else { return }
            Task { @MainActor in
                if let raw = try? await picked.loadTransferable(type: Data.self), let data = PhotoData.jpeg(raw) {
                    onPhoto(data)
                } else {
                    problem = coreText("capture.loadFailed")
                    didFail = true
                }
                item = nil
            }
        }
    }

    private func takePhoto() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .denied, .restricted: isDenied = true
        default: opensCamera = true
        }
    }
}

/// Raum ohne Vorschlag anlegen: eigene Schritte, Farbprobe, Stellprobe und Einkaufsliste funktionieren ohne Auswertung.
struct ManualRoomSheet: View {
    var takenNames: [String] = []
    let onCreate: (SavedRoom) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var kind = "living"
    @State private var budget: Budget = .medium
    @State private var photo: Data?
    @State private var asksDiscard = false

    private var hasChanges: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || photo != nil || kind != "living" || budget != .medium
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { if hasChanges { asksDiscard = true } else { dismiss() } }).padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: T("manual.title"), font: Grundriss.page)
                    Text(T("manual.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: 6) {
                        Abschnitt(T("manual.name"))
                        TextField(RoomKind.title(kind), text: $name)
                            .font(Grundriss.body)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 52)
                            .grundrissBox()
                            .accessibilityLabel(T("manual.name"))
                            .accessibilityIdentifier("manual.name")
                    }
                    VStack(spacing: 0) {
                        picker(T("pick.kind"), selection: $kind) { ForEach(RoomKind.all, id: \.self) { Text(RoomKind.title($0)).tag($0) } }
                        Hairline()
                        picker(T("pick.budget"), selection: $budget) { ForEach(Budget.allCases) { Text($0.title).tag($0) } }
                    }
                    .padding(.horizontal, 16)
                    .grundrissBox()
                    VStack(alignment: .leading, spacing: 10) {
                        Abschnitt(T("manual.photo"))
                        if let image = PhotoCache.image(photo, key: "manual") {
                            Color.clear.frame(height: 220).frame(maxWidth: .infinity)
                                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                                .accessibilityLabel(T("result.photo"))
                        }
                        PhotoButtons { photo = $0 }
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .rollEnde()
                .padding(.bottom, Grundriss.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .festerFuss { createButton }
        .grundrissScreen()
        .ungesichert(hasChanges, asks: $asksDiscard) { dismiss() }
    }

    private var createButton: some View {
        Button(T("manual.create")) { create() }
            .buttonStyle(.grundriss)
            .accessibilityIdentifier("manual.create")
    }

    private func picker<Value: Hashable, Options: View>(_ title: String, selection: Binding<Value>, @ViewBuilder options: () -> Options) -> some View {
        let choices = options()
        return AdaptiveRow(alignment: .center) {
            Text(title).font(Grundriss.body)
            Spacer(minLength: 0)
            Picker(title, selection: selection) { choices }.labelsHidden().tint(Grundriss.ink)
        }
        .frame(minHeight: 52)
    }

    private func create() {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let room = SavedRoom.manual(name: clean.isEmpty ? RaumName.free(RoomKind.title(kind), taken: takenNames) : clean, kind: kind, budget: budget.rawValue, photo: photo)
        dismiss()
        onCreate(room)
    }
}
