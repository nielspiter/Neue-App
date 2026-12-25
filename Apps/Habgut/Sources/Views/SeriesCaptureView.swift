import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Serienaufnahme: Die Kamera bleibt offen, jeder Auslöser legt einen Gegenstand im Raum an.
/// Keine KI, kein Pflichtfeld; Name, Wert und Beleg kommen später. Fotos bleiben auf dem iPhone.
struct SeriesCaptureView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let room: Room

    @State private var handle = CameraHandle()
    @State private var count = 0
    @State private var last: UIImage?
    @State private var flash = false

    private var hasCamera: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if hasCamera {
                CameraView(handle: handle) { save($0) }
                    .ignoresSafeArea()
            } else {
                Text(T("series.nocamera")).font(theme.font(.body)).foregroundStyle(.white)
                    .multilineTextAlignment(.center).padding(32)
            }
            if flash { Color.white.opacity(0.5).ignoresSafeArea().allowsHitTesting(false) }
            VStack {
                HStack {
                    Button(T("common.done")) { dismiss() }
                        .font(theme.font(.body, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                    Spacer()
                    Text(T("series.count", "\(count)", room.name))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .accessibilityAddTraits(.updatesFrequently)
                }
                .padding(.horizontal, 16)
                Spacer()
                Text(T("series.hint")).font(theme.font(.footnote)).foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24).padding(.bottom, 8)
                HStack {
                    Group {
                        if let last {
                            Image(uiImage: last).resizable().scaledToFill()
                        } else {
                            Color.white.opacity(0.15)
                        }
                    }
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityHidden(true)
                    Spacer()
                    Button { handle.shoot() } label: {
                        Circle().fill(.white).frame(width: 70, height: 70)
                            .overlay(Circle().stroke(.white.opacity(0.6), lineWidth: 4).padding(-6))
                    }
                    .disabled(!hasCamera)
                    .accessibilityLabel(T("series.shoot"))
                    Spacer()
                    Color.clear.frame(width: 52, height: 52)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
        .statusBarHidden()
    }

    private func save(_ image: UIImage) {
        let item = Item(name: "", category: .other)
        item.photo = Photo.small(image, maxSide: 1_400)
        context.insert(item)
        item.room = room
        try? context.save()
        count += 1
        last = image
        Haptics.tick()
        flash = true
        withAnimation(.easeOut(duration: 0.25)) { flash = false }
    }
}

/// Verbindung zum Kamera-Fenster, damit der eigene Auslöser ein Foto auslösen kann.
final class CameraHandle {
    weak var picker: UIImagePickerController?
    func shoot() { picker?.takePicture() }
}

/// System-Kamera ohne eigene Bedienelemente; sie bleibt nach jedem Foto offen.
struct CameraView: UIViewControllerRepresentable {
    let handle: CameraHandle
    let onPhoto: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.showsCameraControls = false
        picker.delegate = context.coordinator
        handle.picker = picker
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPhoto: onPhoto) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPhoto: (UIImage) -> Void
        init(onPhoto: @escaping (UIImage) -> Void) { self.onPhoto = onPhoto }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onPhoto(image) }
        }
    }
}

/// Stille Sicherung in den Ordner der App (in der Dateien-App unter „Auf meinem iPhone“ sichtbar).
/// Schützt vor Fehlern in der App, nicht vor Verlust des iPhones; dafür die Sicherungsdatei außer Haus ablegen.
enum AutoBackup {
    static let fileName = "Habgut-Sicherung.habgut"

    static var url: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(fileName)
    }

    @MainActor
    static func write(context: ModelContext) {
        guard let url, let rooms = try? context.fetch(FetchDescriptor<Room>(sortBy: [SortDescriptor(\.createdAt)])),
              rooms.contains(where: { !$0.items.isEmpty }) else { return }
        let file = BackupFile.make(rooms: rooms, livingArea: Household.area, insuredSum: Household.insured)
        guard let data = try? file.encoded() else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
        UserDefaults.standard.set(Date.now, forKey: lastKey)
    }

    static let lastKey = "habgut.autoBackup"
    static var last: Date? { UserDefaults.standard.object(forKey: lastKey) as? Date }
}
