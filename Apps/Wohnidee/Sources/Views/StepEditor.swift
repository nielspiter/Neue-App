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

/// Schritt anlegen oder ändern: Text, geschätzter Preis, bezahlt, gekauft, Notiz (Maß, Laden, Farbton).
struct StepEditor: View {
    let target: StepTarget
    let onDone: () -> Void
    /// Zusätzlich nach dem Löschen, damit eine Seite darunter schließen kann.
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var detail: String
    // Beträge als Text: Ein Zahlenfeld übernimmt die Eingabe erst nach dem Verlassen, „Sichern“ käme dann zu früh.
    @State private var low: String
    @State private var high: String
    @State private var paid: String
    @State private var bought: Bool
    @State private var diy: Bool
    @State private var note: String
    @State private var spot: PhotoSpot?
    @State private var confirmsDelete = false
    private let original: InteriorProposal.Change?

    init(target: StepTarget, onDone: @escaping () -> Void, onDelete: @escaping () -> Void = {}) {
        self.target = target
        self.onDone = onDone
        self.onDelete = onDelete
        let changes = target.room.proposal?.changes ?? []
        let change = target.index.flatMap { changes.indices.contains($0) ? changes[$0] : nil }
        original = change
        _title = State(initialValue: change?.title ?? "")
        _detail = State(initialValue: change?.detail ?? "")
        _low = State(initialValue: change.flatMap { $0.high > 0 ? String($0.low) : nil } ?? "")
        _high = State(initialValue: change.flatMap { $0.high > 0 ? String($0.high) : nil } ?? "")
        _paid = State(initialValue: change?.paid.map(String.init) ?? "")
        _bought = State(initialValue: change?.isBought ?? false)
        _diy = State(initialValue: change?.diy ?? true)
        _note = State(initialValue: change?.note ?? "")
        _spot = State(initialValue: change?.spot.flatMap { $0.isVisible ? $0 : nil })
    }

    private var cleanTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { dismiss() },
                       trailing: Kopfleiste.Knopf(title: T("common.save"), isStrong: true, isEnabled: !cleanTitle.isEmpty,
                                                  identifier: "step.save") { save() })
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: original == nil ? T("step.new") : T("step.edit"), font: Grundriss.page)
                    what
                    if let photo = target.room.photoImage { place(photo) }
                    estimate
                    purchase
                    if original != nil {
                        Button(T("step.delete")) { confirmsDelete = true }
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
        .confirmationDialog(T("step.delete.q", original?.title ?? ""), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("step.delete"), role: .destructive) {
                if let index = target.index { target.room.removeStep(at: index) }
                onDelete()
                onDone()
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: Abschnitte

    private var what: some View {
        VStack(spacing: 0) {
            EingabeFeld(title: T("step.title"), text: $title, identifier: "step.title")
            Hairline().padding(.leading, 16)
            EingabeFeld(title: T("step.detail"), text: $detail)
            Hairline().padding(.leading, 16)
            toggle(T("step.diy"), $diy)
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
            SpotPicker(image: photo, number: number, spot: $spot)
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
            if spot != nil {
                Button(T("spot.remove")) { spot = nil }.buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
            }
        }
    }

    private var estimate: some View {
        VStack(alignment: .leading, spacing: 10) {
            Abschnitt(T("step.estimate"))
            AdaptiveRow(alignment: .center, spacing: 10) {
                EingabeFeld(title: T("step.low"), text: $low, placeholder: "0", isAmount: true).grundrissBox()
                EingabeFeld(title: T("step.high"), text: $high, placeholder: "0", isAmount: true).grundrissBox()
            }
        }
    }

    private var purchase: some View {
        VStack(alignment: .leading, spacing: 10) {
            Abschnitt(T("step.real"))
            VStack(spacing: 0) {
                toggle(T("step.bought"), $bought)
                Hairline().padding(.leading, 16)
                EingabeFeld(title: T("step.paid"), text: $paid, placeholder: "0", isAmount: true)
                Hairline().padding(.leading, 16)
                EingabeFeld(title: T("step.note"), text: $note)
            }
            .grundrissBox()
            if target.room.budget > 0 { budget } else { hint(T("step.real.d")) }
        }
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

    /// Der Schritt mit allem, was gerade in den Feldern steht.
    private var edited: InteriorProposal.Change {
        // Ohne Obergrenze gilt der eine Betrag für beide; negative oder riesige Eingaben werden begrenzt.
        let lowest = StepEditor.amount(low) ?? StepEditor.amount(high) ?? 0
        let highest = StepEditor.amount(high) ?? lowest
        var change = original ?? InteriorProposal.Change(title: "", kind: "decor", detail: "", diy: true, priceMin: 0, priceMax: 0, minutes: 0)
        change.title = cleanTitle
        change.detail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        change.priceMin = min(lowest, highest)
        change.priceMax = max(lowest, highest)
        change.diy = diy
        change.paid = StepEditor.amount(paid)
        change.bought = bought
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        change.note = cleanNote.isEmpty ? nil : cleanNote
        change.spot = spot
        return change
    }

    private func save() {
        if let index = target.index { target.room.replaceStep(at: index, with: edited) } else { target.room.addStep(edited) }
        onDone()
        dismiss()
    }

    /// Ganze Euro aus der Eingabe; `nil` ohne Ziffern, höchstens eine Million.
    nonisolated static func amount(_ text: String) -> Int? {
        let digits = text.filter { ("0"..."9").contains($0) }
        guard !digits.isEmpty else { return nil }
        return min(Int(digits.prefix(9)) ?? 0, 1_000_000)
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
        .fullScreenCover(isPresented: $opensCamera) {
            GhostCameraScreen(ghost: ghost) { image in
                if let data = PhotoData.jpeg(image) { onPhoto(data) }
            }
        }
        .onChange(of: item) { _, picked in
            guard let picked else { return }
            Task { @MainActor in
                if let raw = try? await picked.loadTransferable(type: Data.self), let data = PhotoData.jpeg(raw) { onPhoto(data) }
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
    let onCreate: (SavedRoom) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var kind = "living"
    @State private var budget: Budget = .medium
    @State private var photo: Data?

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { dismiss() }).padding(.top, 8)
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
        let room = SavedRoom.manual(name: clean.isEmpty ? RoomKind.title(kind) : clean, kind: kind, budget: budget.rawValue, photo: photo)
        dismiss()
        onCreate(room)
    }
}
