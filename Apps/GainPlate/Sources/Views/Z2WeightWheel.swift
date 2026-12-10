import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// GP-0355 Stufe 3 (Video 10.12., H29): Gewicht eintragen mit Rädchen und kg/lb-Umschalter. Gespeichert wird wie bisher
/// eine `WeightEntry` in kg (`Z2WeightEntry.storedKg`); die Einheit ist dieselbe Wahl wie im Profil (`Units.massKey`).
struct Z2WeightWheel: View {
    @Binding var kg: Double
    @AppStorage(Units.massKey) private var massRaw = Units.Mass.kg.rawValue
    @ScaledMetric(relativeTo: .body) private var wheelHeight: CGFloat = 150
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var unit: Units.Mass { Units.Mass(rawValue: massRaw) ?? .kg }

    var body: some View {
        let parts: (whole: Int, tenth: Int) = Z2ProgressTen.wheelParts(kg: kg, unit)
        VStack(spacing: style.spacing.s) {
            Picker(T("gp355c.entry.unit"), selection: $massRaw) {
                ForEach(Units.Mass.allCases) { item in
                    Text(Units.symbol(item)).tag(item.rawValue)
                }
            }
            .pickerStyle(.segmented)
            HStack(spacing: 0) {
                Picker(T("gp355c.entry.wheel.whole"), selection: Binding(
                    get: { parts.whole },
                    set: { value in kg = Z2ProgressTen.kg(whole: value, tenth: Z2ProgressTen.wheelParts(kg: kg, unit).tenth, unit) })) {
                    ForEach(Array(Z2ProgressTen.wholeRange(unit)), id: \.self) { value in
                        Text("\(value)").monospacedDigit().tag(value)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                // Zwei Rädchen nebeneinander: jedes nur in seiner Breite antippbar.
                .clipped()
                .contentShape(Rectangle())
                Text(Locale.current.decimalSeparator ?? ",")
                    .font(.title2.weight(.bold))
                    .accessibilityHidden(true)
                Picker(T("gp355c.entry.wheel.tenth"), selection: Binding(
                    get: { parts.tenth },
                    set: { value in kg = Z2ProgressTen.kg(whole: Z2ProgressTen.wheelParts(kg: kg, unit).whole, tenth: value, unit) })) {
                    ForEach(0..<10, id: \.self) { value in
                        Text("\(value)").monospacedDigit().tag(value)
                    }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: .infinity)
                // Zwei Rädchen nebeneinander: jedes nur in seiner Breite antippbar.
                .clipped()
                .contentShape(Rectangle())
                Text(Units.symbol(unit))
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(height: wheelHeight)
            .clipped()
        }
        .onChange(of: massRaw) { _, _ in Haptics.tick() }
    }
}

/// H29: Foto zur Wiegung (freiwillig). Liegt danach als Fortschrittsfoto (vorne) mit dem Datum der Wiegung nur im
/// App-Ordner auf dem iPhone (`ProgressPhotoFiles`); es geht nie zur Auswertung und an keinen Server. Vor dem ersten
/// Fortschrittsfoto erst die Seite „Wo deine Fotos liegen“ (`Z2PhotoPrivacy`), wie auf der Fotokarte.
struct Z2WeightPhotoField: View {
    @Binding var jpeg: Data?
    @Query private var photos: [ProgressPhoto]
    @State private var item: PhotosPickerItem?
    @State private var showsPicker = false
    @State private var showsPrivacy = false
    @State private var privacyConfirmed = false
    @State private var failed = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            HStack(spacing: style.spacing.s) {
                if let jpeg, let image = UIImage(data: jpeg) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: style.cardRadius / 2, style: .continuous))
                        .accessibilityHidden(true)
                }
                Button {
                    if Z2PhotoPrivacy.shows(photoCount: photos.count) { showsPrivacy = true } else { showsPicker = true }
                } label: {
                    Label(jpeg == nil ? T("gp355c.entry.photo") : T("gp355c.entry.photo.change"), systemImage: "camera")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
                if jpeg != nil {
                    Button {
                        jpeg = nil
                    } label: {
                        Image(systemName: "xmark.circle")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityLabel(T("gp355c.entry.photo.remove"))
                }
            }
            Text(failed ? T("gp355c.entry.photo.failed") : T("gp355c.entry.photo.note"))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .sheet(isPresented: $showsPrivacy, onDismiss: {
            // Erst wenn die Seite zu ist, die Fotoauswahl öffnen (zwei Blätter gleichzeitig gehen verloren).
            if privacyConfirmed { privacyConfirmed = false; showsPicker = true }
        }) {
            Z2PhotoPrivacyPage {
                Z2PhotoPrivacy.markSeen()
                privacyConfirmed = true
                showsPrivacy = false
            }
        }
        .photosPicker(isPresented: $showsPicker, selection: $item, matching: .images)
        .onChange(of: item) { _, picked in
            guard let picked else { return }
            Task { await load(picked) }
        }
    }

    /// Wie bei der Fotokarte: neu gerechnet (ohne Ort und Kameradaten, kleiner), gespeichert erst mit der Wiegung.
    private func load(_ picked: PhotosPickerItem) async {
        defer { item = nil }
        guard let data = try? await picked.loadTransferable(type: Data.self), let image = UIImage(data: data),
              let small = ImagePrep.uploadJPEG(image, fine: false) else {
            failed = true
            return
        }
        failed = false
        jpeg = small
    }
}

enum Z2WeightPhoto {
    /// Legt das Foto als Fortschrittsfoto mit dem Datum der Wiegung an; false, wenn die Datei nicht geschrieben werden kann.
    @discardableResult
    static func attach(_ jpeg: Data, date: Date, in context: ModelContext,
                       files: ProgressPhotoFiles = .standard) -> Bool {
        guard let name = files.save(jpeg) else { return false }
        EntryService(context: context).addAndSave(ProgressPhoto(date: date, fileName: name, angle: .front))
        return true
    }
}
