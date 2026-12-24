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
    @State private var confirmsDelete = false
    private let original: InteriorProposal.Change?

    init(target: StepTarget, onDone: @escaping () -> Void) {
        self.target = target
        self.onDone = onDone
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
    }

    private var cleanTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("step.title"), text: $title, axis: .vertical)
                        .font(Grundriss.strong)
                        .accessibilityIdentifier("step.title")
                    TextField(T("step.detail"), text: $detail, axis: .vertical)
                    Toggle(T("step.diy"), isOn: $diy)
                }
                Section {
                    amount(T("step.low"), $low)
                    amount(T("step.high"), $high)
                } header: { Text(T("step.estimate")) }
                Section {
                    Toggle(T("step.bought"), isOn: $bought)
                    amount(T("step.paid"), $paid)
                    TextField(T("step.note"), text: $note, axis: .vertical)
                } header: { Text(T("step.real")) } footer: { Text(T("step.real.d")) }
                if original != nil {
                    Section {
                        Button(T("step.delete"), role: .destructive) { confirmsDelete = true }
                    }
                }
            }
            .font(Grundriss.body)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(original == nil ? T("step.new") : T("step.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(cleanTitle.isEmpty)
                        .accessibilityIdentifier("step.save")
                }
            }
            .confirmationDialog(T("step.delete.q"), isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button(T("step.delete"), role: .destructive) {
                    if let index = target.index { target.room.removeStep(at: index) }
                    onDone()
                    dismiss()
                }
            }
        }
    }

    private func amount(_ label: String, _ value: Binding<String>) -> some View {
        LabeledContent(label) {
            HStack(spacing: 4) {
                TextField("0", text: value)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .accessibilityLabel(label)
                Text("€").foregroundStyle(Grundriss.mute).accessibilityHidden(true)
            }
        }
    }

    private func save() {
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
        if let index = target.index { target.room.replaceStep(at: index, with: change) } else { target.room.addStep(change) }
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
                    .buttonStyle(.grundrissOutline)
            }
            PhotosPicker(selection: $item, matching: .images) { Label(T("photo.library"), systemImage: "photo") }
                .buttonStyle(.grundrissOutline)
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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    Text(T("manual.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: 6) {
                        SectionLabel(T("manual.name"))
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
                        SectionLabel(T("manual.photo"))
                        if let image = PhotoCache.image(photo, key: "manual") {
                            Color.clear.frame(height: 220).frame(maxWidth: .infinity)
                                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                                .accessibilityLabel(T("result.photo"))
                        }
                        PhotoButtons { photo = $0 }
                    }
                }
                .padding(Grundriss.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                Button(T("manual.create")) { create() }
                    .buttonStyle(.grundriss)
                    .padding(Grundriss.gutter)
                    .background(Grundriss.bg)
                    .accessibilityIdentifier("manual.create")
            }
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
            .grundrissScreen()
        }
    }

    private func picker<Value: Hashable, Options: View>(_ title: String, selection: Binding<Value>, @ViewBuilder options: () -> Options) -> some View {
        let choices = options()
        return AdaptiveRow(alignment: .center) {
            Text(title).font(Grundriss.body)
            Spacer(minLength: 0)
            Picker(title, selection: selection) { choices }.labelsHidden().tint(Grundriss.accent)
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
