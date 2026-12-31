import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Fortschrittsfotos im Fortschritt: erstes und letztes Foto nebeneinander, darunter alle Fotos.
/// Die Waage schwankt; ein Foto alle zwei bis vier Wochen zeigt, wo das Zunehmen ankommt (Vorlagen: MacroFactor, BULKR).
/// Paket P6 (Nr. 31): drei Winkel (vorne, Seite, hinten). Die Auswahl oben filtert die Galerie, der Vergleich und das
/// Vorher-Nachher-Bild nehmen nur Fotos desselben Winkels, und ein neues Foto bekommt den gewählten Winkel.
struct ProgressPhotosCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \ProgressPhoto.date) private var photos: [ProgressPhoto]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Environment(PlanStore.self) private var planStore
    /// Vorher-Nachher-Bild (164): entsteht nur auf Tipp, geteilt wird nur über „Teilen“.
    @State private var showsBeforeAfter = false

    @State private var pickerItem: PhotosPickerItem?
    @State private var opened: ProgressPhoto?
    @State private var saveFailed = false
    /// Paket P6: selbst gewählter Winkel; ohne Wahl `ProgressPhotoGallery.defaultAngle`.
    @State private var chosenAngle: ProgressPhotoAngle?
    /// GP-0061 (D231): Seite vor dem ersten Foto (nur Stufe 2) und die danach geöffnete Fotoauswahl.
    @State private var showsPrivacyPage = false
    @State private var privacyConfirmed = false
    @State private var showsPicker = false

    private let files = ProgressPhotoFiles.standard

    private var angle: ProgressPhotoAngle {
        chosenAngle ?? ScreenshotSupport.p6PhotoAngle ?? ProgressPhotoGallery.defaultAngle(photos, angleOf: { $0.photoAngle })
    }

    /// Fotos des gewählten Winkels, ältestes zuerst.
    private var shown: [ProgressPhoto] {
        ProgressPhotoGallery.photos(photos, angle: angle, angleOf: { $0.photoAngle }, date: { $0.date })
    }

    var body: some View {
        SurfaceOrCard(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("photos.title"), systemImage: "person.crop.rectangle.stack")
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(ink)
                anglePicker
                let list: [ProgressPhoto] = shown
                if let first = list.first, let last = list.last, list.count > 1 {
                    compare(first, last)
                    strip(list)
                    if BeforeAfter.allowed(GateState.current(plan: planStore.plan)),
                       BeforeAfter.pair(list, date: { $0.date }) != nil {
                        Button {
                            showsBeforeAfter = true
                        } label: {
                            Label(T("dec5.ba.make"), systemImage: "rectangle.split.2x1")
                                .frame(maxWidth: .infinity)
                        }
                        .modifier(PhotoButtonLook())
                    }
                } else if let only = list.first {
                    thumbnail(only, height: 220)
                    // Paket P6: Aufforderung zum nächsten Foto nur ohne Schutzfall (wie P9 beim Messen).
                    if Protection.promptsMeasuring(plan: planStore.plan) {
                        Text(T("photos.one")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else if photos.isEmpty {
                    if Protection.promptsMeasuring(plan: planStore.plan) {
                        Text(T("photos.empty")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text(T("p6.photos.none", angle.title)).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Tipp für faire Vergleiche nur ohne Schutzfall (P9: dort keine Aufforderung zu Fotos oder Messen).
                if Protection.promptsMeasuring(plan: planStore.plan) {
                    Text(T("p6.photos.hint")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // GP-0061: Stufe 2 nennt den Löschweg im Profil und keinen Pauschalsatz; Stufe 1 bleibt beim alten Satz.
                Text(Z2PhotoPrivacy.caption()).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if saveFailed {
                    Text(T("photos.failed")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
                if Z2PhotoPrivacy.shows(photoCount: photos.count) {
                    // GP-0061 (D231): Stufe 2, noch kein Foto: erst die Seite „wo die Fotos liegen“, dann die Auswahl.
                    Button {
                        showsPrivacyPage = true
                    } label: {
                        addLabel
                    }
                    .modifier(PhotoButtonLook())
                } else {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        addLabel
                    }
                    .modifier(PhotoButtonLook())
                }
            }
        }
        .sheet(isPresented: $showsPrivacyPage, onDismiss: {
            // Erst wenn die Seite zu ist, die Fotoauswahl öffnen (zwei Blätter gleichzeitig gehen verloren).
            if privacyConfirmed { privacyConfirmed = false; showsPicker = true }
        }) {
            Z2PhotoPrivacyPage {
                Z2PhotoPrivacy.markSeen()
                privacyConfirmed = true
                showsPrivacyPage = false
            }
        }
        .photosPicker(isPresented: $showsPicker, selection: $pickerItem, matching: .images)
        .task {
            // Nur Bildpaar (`-shotPhotoPrivacy YES`): Seite sichtbar, nur Stufe 2 der neuen Oberfläche.
            guard ScreenshotSupport.showsPhotoPrivacy, Z2PhotoPrivacy.isStage2() else { return }
            try? await Task.sleep(nanoseconds: 800_000_000)
            showsPrivacyPage = true
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            // Der Winkel gilt, der beim Auswählen zu sehen war.
            let target: ProgressPhotoAngle = angle
            Task { await add(item, angle: target) }
        }
        .sheet(item: $opened) { photo in
            PhotoDetail(photo: photo, files: files)
        }
        .task {
            // Nur Bildschirmfotos (`-shotBeforeAfter YES`, Bild 15k): gleiche Prüfung wie der Knopf.
            guard ScreenshotSupport.showsBeforeAfter else { return }
            try? await Task.sleep(nanoseconds: 800_000_000)
            if BeforeAfter.allowed(GateState.current(plan: planStore.plan)),
               BeforeAfter.pair(shown, date: { $0.date }) != nil {
                showsBeforeAfter = true
            }
        }
        .sheet(isPresented: $showsBeforeAfter) {
            // Paket P6: Vorher und Nachher immer aus demselben Winkel.
            if let pair = BeforeAfter.pair(shown, date: { $0.date }) {
                let samples: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
                BeforeAfterSheet(before: pair.before, after: pair.after,
                                 beforeKg: ProgressPhotoCompare.weight(near: pair.before.date, in: samples),
                                 afterKg: ProgressPhotoCompare.weight(near: pair.after.date, in: samples),
                                 files: files)
            }
        }
    }

    /// GP-0382: das Nachtblau der App statt Schwarz; die alte Oberfläche bleibt, wie sie war.
    private var ink: Color { NewSurface.isOn ? SurfaceStyle.current.primaryText.color : Color.primary }

    private var addLabel: some View {
        Label(T("p6.photos.add", angle.title), systemImage: "plus")
            .frame(maxWidth: .infinity)
    }

    private func compare(_ first: ProgressPhoto, _ last: ProgressPhoto) -> some View {
        let samples = weights.map { (date: $0.date, kg: $0.kg) }
        let weeks = ProgressPhotoCompare.weeks(from: first.date, to: last.date)
        let before = ProgressPhotoCompare.weight(near: first.date, in: samples)
        let after = ProgressPhotoCompare.weight(near: last.date, in: samples)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                labeled(first, title: T("photos.first"), kg: before)
                labeled(last, title: T("photos.last"), kg: after)
            }
            Group {
                if let before, let after {
                    Text(T("photos.between.kg", "\(weeks)", (after - before >= 0 ? "+" : "") + (after - before).oneDecimal))
                } else {
                    Text(T("photos.between", "\(weeks)"))
                }
            }
            .font(.subheadline)
            .foregroundStyle(ink)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func labeled(_ photo: ProgressPhoto, title: String, kg: Double?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            thumbnail(photo, height: 200)
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(ink)
            Text(photo.date.shown(date: .abbreviated, time: .omitted) + (kg.map { " · " + Units.massText($0) } ?? ""))
                .font(.caption).foregroundStyle(Color.surfaceSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Paket P6: Winkel wählen; zeigt je Winkel, wie viele Fotos es gibt.
    @ViewBuilder private var anglePicker: some View {
        let counts: [ProgressPhotoAngle: Int] = ProgressPhotoGallery.counts(photos, angleOf: { $0.photoAngle })
        if NewSurface.isOn {
            // Derselbe Umschalter wie auf den übrigen Seiten, statt des neutralgrauen von iOS.
            Z2Segments(items: ProgressPhotoAngle.allCases.map { .init(value: $0, title: angleText($0, counts)) },
                       selection: angle) { chosenAngle = $0 }
                .accessibilityLabel(T("p6.photos.angle"))
        } else {
            Picker(T("p6.photos.angle"), selection: Binding(get: { angle }, set: { chosenAngle = $0 })) {
                ForEach(ProgressPhotoAngle.allCases) { option in
                    Text(angleText(option, counts)).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel(T("p6.photos.angle"))
        }
    }

    private func angleText(_ option: ProgressPhotoAngle, _ counts: [ProgressPhotoAngle: Int]) -> String {
        T("p6.photos.angle.count", option.title, "\(counts[option] ?? 0)")
    }

    private func strip(_ list: [ProgressPhoto]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(list.reversed()) { photo in
                    thumbnail(photo, height: 72).frame(width: 54)
                }
            }
        }
    }

    private func thumbnail(_ photo: ProgressPhoto, height: CGFloat) -> some View {
        Button {
            opened = photo
        } label: {
            ZStack {
                Rectangle().fill(theme.accent.opacity(0.08))
                if let image = ThumbnailCache.image(photo.fileName, files: files) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "photo").foregroundStyle(Color.surfaceSecondary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("p6.photos.a11y", photo.photoAngle.title, photo.date.shown(date: .long, time: .omitted)))
    }

    private func add(_ item: PhotosPickerItem, angle: ProgressPhotoAngle) async {
        defer { pickerItem = nil }
        // Neu gerechnet wie beim Foto für die Auswertung: ohne Ort und Kameradaten, kleiner. Bleibt aber hier.
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data),
              let jpeg = ImagePrep.uploadJPEG(image, fine: false),
              let name = files.save(jpeg) else {
            saveFailed = true
            return
        }
        saveFailed = false
        chosenAngle = angle
        EntryService(context: context).addProgressPhoto(fileName: name, angle: angle)
        Haptics.success()
    }
}

/// Knöpfe der Karte: auf der neuen Oberfläche der zartblaue Nebenknopf, sonst wie bisher.
private struct PhotoButtonLook: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.surfaceSecondaryButton()
        } else {
            content.buttonStyle(.bordered).tint(Color.primary)
        }
    }
}

/// Ein Foto groß, mit Datum, Winkel (Paket P6: nachträglich änderbar, etwa für ältere Fotos) und Löschen.
private struct PhotoDetail: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let photo: ProgressPhoto
    let files: ProgressPhotoFiles
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            VStack {
                if let data = files.load(photo.fileName), let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                Picker(T("p6.photos.angle"), selection: Binding(get: { photo.photoAngle }, set: { value in
                    photo.photoAngle = value
                    EntryService(context: context).save()
                })) {
                    ForEach(ProgressPhotoAngle.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(T("p6.photos.angle"))
                Spacer(minLength: 0)
            }
            .padding(20)
            .navigationTitle(photo.date.shown(date: .abbreviated, time: .omitted))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                ToolbarItem(placement: .destructiveAction) {
                    Button(T("photos.delete"), role: .destructive) { confirmDelete = true }
                }
            }
            .confirmationDialog(T("photos.delete.ask"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("photos.delete"), role: .destructive) {
                    let files = self.files, name = photo.fileName
                    EntryService(context: context).removeAndSave(photo)
                    // Die Datei geht erst, wenn das Löschen gesichert ist.
                    SaveTrouble.whenSaved { files.remove(name) }
                    dismiss()
                }
            }
        }
    }
}

/// Kleine Vorschaubilder im Speicher, damit die Leiste nicht bei jedem Neuzeichnen volle 1280-px-Fotos dekodiert.
@MainActor
enum ThumbnailCache {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 120
        return cache
    }()

    static func image(_ name: String, files: ProgressPhotoFiles) -> UIImage? {
        if let hit = cache.object(forKey: name as NSString) { return hit }
        guard let data = files.load(name), let full = UIImage(data: data) else { return nil }
        let scale = 480 / max(full.size.width, full.size.height, 1)
        let small = scale < 1
            ? full.preparingThumbnail(of: CGSize(width: full.size.width * scale, height: full.size.height * scale)) ?? full
            : full
        cache.setObject(small, forKey: name as NSString)
        return small
    }
}
