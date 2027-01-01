import ImageIO
import SwiftUI
import SwiftData
import PhotoCore

extension PhotoDate {
    /// Aufnahmedatum aus einer Bilddatei, nur auf dem iPhone gelesen. `nil`, wenn das Bild keines trägt.
    static func read(from data: Data, now: Date = .now) -> PhotoDate? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let all = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let exif = all[kCGImagePropertyExifDictionary] as? [CFString: Any] else { return nil }
        return PhotoDate(original: exif[kCGImagePropertyExifDateTimeOriginal] as? String,
                         offset: exif[kCGImagePropertyExifOffsetTimeOriginal] as? String, now: now)
    }
}

/// „Wann ist das Foto entstanden?“ Bekanntes Datum zeigen und ändern lassen, sonst fragen.
struct PhotoDateField: View {
    @Binding var value: PhotoDate?
    /// „An einem anderen Tag“ getippt, aber noch kein Tag gewählt.
    @State private var isChoosing = ScreenshotSupport.openSheet == "date"
    @State private var day: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ReportLabel(text: T("photo.date.title"))
            if isChoosing {
                // Bleibt auch nach der Wahl stehen, damit der Kalender nicht unter dem Finger verschwindet.
                DatePicker(T("photo.date.taken"), selection: Binding(get: { day ?? .now }, set: { day = $0 }), in: ...Date.now, displayedComponents: .date)
                    .datePickerStyle(.graphical).tint(Style.ink)
                    .softCard(padding: 14)
                    .onChange(of: day) { _, new in value = PhotoDate.chosen(new) }
                Text(day.map { T("photo.date.chosen", $0.longDay) } ?? T("photo.date.pick")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("photo.date.now")) { isChoosing = false; value = PhotoDate(date: .now, source: .camera) }.buttonStyle(.chalkOutline)
            } else if let value {
                DatePicker(T("photo.date.taken"), selection: Binding(get: { value.date }, set: { self.value = PhotoDate(date: $0, source: .user) }),
                           in: ...Date.now, displayedComponents: .date)
                    .font(Style.text()).foregroundStyle(Style.ink).tint(Style.ink)
                    .softCard(padding: 14)
                if value.source == .exif {
                    Text(T("photo.date.fromFile")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(T("photo.date.why")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("photo.date.now")) { value = PhotoDate(date: .now, source: .camera) }.buttonStyle(.chalkOutline)
                Button(T("photo.date.other")) { isChoosing = true }.buttonStyle(.chalkOutline)
            }
        }
    }
}

/// Die Frage nach dem Datum als eigenes Blatt: vor dem Speichern eines Kontrollfotos und später an der Stelle.
struct PhotoDateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var value: PhotoDate?
    let onDone: (PhotoDate) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    PhotoDateField(value: $value)
                    Button(T("measure.save")) { finish() }.buttonStyle(.chalkPrimary).disabled(value == nil)
                }
                .padding(20)
            }
            .wandBackground()
            .navigationTitle(T("photo.date.taken"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
            // „Gerade eben“ ist mit einem Tipp erledigt.
            .onChange(of: value) { _, new in if new?.source == .camera { finish() } }
        }
    }

    private func finish() {
        guard let value else { return }
        onDone(value)
        dismiss()
    }
}

/// Die Auswertung ist gescheitert: Das Foto kommt ohne Befund in den Verlauf, statt verloren zu gehen.
struct KeepPhotoSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(ReminderCenter.self) private var reminders
    let photo: KeptPhoto
    /// Gespeichert oder verworfen: Der Entwurf auf dem iPhone wird nicht mehr gebraucht.
    var onSettled: () -> Void = {}
    let onSaved: (Spot) -> Void
    @State private var room: Room?
    @State private var label = ""
    @State private var date: PhotoDate?
    @State private var confirmDiscard = false
    @State private var isSaved = false

    init(photo: KeptPhoto, onSettled: @escaping () -> Void = {}, onSaved: @escaping (Spot) -> Void) {
        self.photo = photo
        self.onSettled = onSettled
        self.onSaved = onSaved
        _room = State(initialValue: photo.room)
        _date = State(initialValue: photo.date)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Image(uiImage: photo.image).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 200)
                        .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
                        .accessibilityHidden(true)
                    Text(photo.analysis == nil ? T("keep.body") : T("keep.body.rated")).font(Style.text(17)).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !photo.isStored {
                        Text(T("keep.unsafe")).font(Style.text(17)).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading).softCard(padding: 12)
                    }
                    if let target = photo.target {
                        Text(target.title).font(Style.heading(17)).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
                    } else {
                        ReportLabel(text: T("save.room"))
                        RoomGrid(room: $room)
                        ReportLabel(text: T("save.label"))
                        TextField(T("save.label.placeholder"), text: $label).font(Style.text()).softCard(padding: 14)
                    }
                    PhotoDateField(value: $date)
                    Button(T("keep.save"), action: save).buttonStyle(.chalkPrimary)
                        .disabled(date == nil || (photo.target == nil && room == nil))
                    Button(T("result.discard")) { confirmDiscard = true }.buttonStyle(.chalkOutline)
                }
                .padding(20)
            }
            .wandBackground()
            .navigationTitle(T("keep.title"))
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled()
            .confirmationDialog(T("keep.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("result.discard"), role: .destructive) { onSettled(); dismiss() }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
    }

    private func save() {
        guard let date, !isSaved else { return }
        // Ohne Befund bleibt das Foto so groß, wie es zur Auswertung ginge: Sie lässt sich dann nachholen.
        // Nie still ohne das Foto speichern: Das Blatt bleibt offen, und die App sagt es.
        guard let data = photo.analysis == nil ? ImagePrep.uploadJPEG(photo.image) : ImagePrep.thumbnailJPEG(photo.image) else {
            SaveNotice.show()
            return
        }
        let spot: Spot
        if let target = photo.target {
            spot = target
        } else {
            guard let room else { return }
            spot = Spot(room: room, label: label.trimmingCharacters(in: .whitespacesAndNewlines), kind: .other)
            context.insert(spot)
        }
        let days = photo.analysis.map { Rules.recheckDays($0, sensitive: AppRecipe.isSensitive) } ?? 7
        SpotStore.add(photo.analysis, photo: data, outline: photo.outline, date: date, to: spot,
                      nextCheck: Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now, context: context)
        // Nicht gespeichert: Das Foto bleibt behalten, und das Blatt bleibt offen.
        guard context.keep() else { return }
        isSaved = true
        onSettled()
        Haptics.success()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? [], center = reminders
        Task { await center.sync(spots: all) }
        dismiss()
        onSaved(spot)
    }
}
