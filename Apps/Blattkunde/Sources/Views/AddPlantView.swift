import PhotosUI
import SwiftUI
import SwiftData
import PhotoCore

/// Pflanze ohne Bestimmung anlegen: eigenes Foto, Name und Gießabstand. Kein Dienst, kein Gratis-Zähler; Pflege und Giftigkeit bleiben offen,
/// statt etwas zu erfinden.
struct AddPlantView: View {
    @Query private var specimens: [Specimen]
    @Query private var cases: [DoctorCase]
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var photo: UIImage?
    /// 0 = kein Gießplan. Nichts ist vorgewählt: Ein Abstand wäre schon eine Pflegeangabe.
    @State private var everyDays = 0
    @State private var pickerItem: PhotosPickerItem?
    @State private var showsCamera = false
    @State private var asksWatered = false
    @State private var saveFailed = false
    @State private var loadFailed = false
    @State private var asksDiscard = false

    static let intervals = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30, 60]

    /// Etwas eingegeben? Dann geht es nicht still verloren: kein Wegwischen, Schließen fragt nach.
    static func isDraft(name: String, hasPhoto: Bool, everyDays: Int) -> Bool {
        hasPhoto || everyDays > 0 || !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var isDraft: Bool { Self.isDraft(name: name, hasPhoto: photo != nil, everyDays: everyDays) }

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(T("add.intro")).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute).fixedSize(horizontal: false, vertical: true)
                    photoBlock
                    Sheet {
                        FieldLabel(T("add.name"))
                        TextField(T("add.name.hint"), text: $name)
                            .font(HerbFont.scaled(17))
                            .textInputAutocapitalization(.sentences)
                            .submitLabel(.done)
                            .accessibilityIdentifier("add.name")
                            .padding(.top, 4)
                    }
                    Sheet {
                        HStack {
                            Text(T("add.water")).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink)
                            Spacer(minLength: 8)
                            Picker(T("add.water"), selection: $everyDays) {
                                Text(T("water.noplan")).tag(0)
                                ForEach(Self.intervals, id: \.self) { days in Text(TN("care.every", days, days)).tag(days) }
                            }
                            .labelsHidden()
                            .tint(Herb.jade)
                            .accessibilityIdentifier("add.interval")
                        }
                        Text(T("add.water.note")).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                    }
                    Button { if everyDays > 0 { asksWatered = true } else { save() } } label: { Text(T("result.garden")) }
                        .buttonStyle(BlockButtonStyle())
                        .disabled(!canSave)
                        .accessibilityIdentifier("add.save")
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            .herbSheet()
            .navigationTitle(T("add.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(coreText("common.close")) { if isDraft { asksDiscard = true } else { dismiss() } }
                }
            }
        }
        .interactiveDismissDisabled(isDraft)
        .confirmationDialog(T("discard.input"), isPresented: $asksDiscard, titleVisibility: .visible) {
            Button(T("discard.confirm"), role: .destructive) { dismiss() }
        }
        .modifier(LastWateredQuestion(isPresented: $asksWatered) { save(wateredDaysAgo: $0) })
        .alert(T("save.failed.title"), isPresented: $saveFailed) {
            Button(coreText("common.ok")) {}
        } message: { Text(T("save.failed.body")) }
        .fullScreenCover(isPresented: $showsCamera) {
            PhotoCapture { image in
                showsCamera = false
                if let image { photo = image; loadFailed = false }
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    private var photoBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let photo {
                WaterPhoto(image: photo, level: nil, shade: 0)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous))
            }
            Adaptive(spacing: 10) {
                Button { showsCamera = true } label: { Label(T("add.photo"), systemImage: "camera") }
                    .buttonStyle(OutlineButtonStyle())
                PhotosPicker(selection: $pickerItem, matching: .images) { Text(T("add.photo.library")) }
                    .buttonStyle(OutlineButtonStyle())
            }
            if loadFailed {
                Text(coreText("capture.loadFailed")).font(HerbFont.scaled(15)).foregroundStyle(Herb.warn).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @MainActor private func load(_ item: PhotosPickerItem) async {
        defer { pickerItem = nil }
        if let data = try? await item.loadTransferable(type: Data.self), let image = PhotoCache.image(data, maxPixels: 2048) {
            photo = image
            loadFailed = false
        } else {
            loadFailed = true
        }
    }

    /// `daysAgo` = vor so vielen Tagen gegossen; `nil` = nicht angegeben, der Plan zählt ab heute.
    private func save(wateredDaysAgo daysAgo: Int? = nil) {
        guard canSave else { return }
        let specimen = Specimen(ownName: name, photo: photo.flatMap { PhotoStore.jpeg($0) }, waterEveryDays: everyDays)
        if let daysAgo { specimen.begin(wateredDaysAgo: daysAgo) }
        guard Keep.insert(specimen, context: context) else {
            saveFailed = true
            return
        }
        Achievements.evaluate(specimens: specimens + [specimen], cases: cases, badges: badges)
        Haptics.success()
        let store = context, hasPlan = everyDays > 0
        Task {
            if hasPlan { await Watering.offerRemindersIfNeeded() }
            await Watering.scheduleAll(context: store)
        }
        dismiss()
    }
}

/// Steht dort, wo sonst Giftigkeit und Pflege stehen: Die App weiß beides nicht.
struct UnidentifiedNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("plant.unidentified")).font(HerbFont.scaled(17, weight: .semibold)).foregroundStyle(Herb.ink)
            Text(T("plant.unidentified.body")).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
