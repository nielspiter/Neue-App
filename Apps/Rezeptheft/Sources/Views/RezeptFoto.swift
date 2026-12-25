import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import PhotoCore

// Eigenes Foto je Rezept: aus der Fotomediathek gewählt, verkleinert und nur auf diesem iPhone im Rezept gespeichert.
// Der Bildwähler läuft außerhalb der App: Sie sieht nur das gewählte Bild und braucht keine Freigabe.

private struct FotoWahl: ViewModifier {
    let recipe: SavedRecipe
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var context
    @State private var item: PhotosPickerItem?
    @State private var failed = false

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $isPresented, selection: $item, matching: .images)
            .onChange(of: item) { _, picked in
                guard let picked else { return }
                Task { await use(picked) }
            }
            .saveFailedAlert(isPresented: $failed)
    }

    @MainActor
    private func use(_ picked: PhotosPickerItem) async {
        let raw = try? await picked.loadTransferable(type: Data.self)
        item = nil
        guard let data = raw.flatMap({ RezeptFoto.prepared($0) }) else {
            failed = true
            return
        }
        recipe.imageData = data
        do { try context.save() } catch { failed = true }
    }
}

enum RezeptFoto {
    /// Bilddaten der Mediathek klein genug für die Ablage im Rezept (JPEG, längste Seite 1200).
    static func prepared(_ data: Data) -> Data? {
        UIImage(data: data).flatMap { Importer.shrink($0) }
    }
}

extension View {
    /// Bildwähler für das Foto eines Rezepts.
    func fotoWahl(for recipe: SavedRecipe, isPresented: Binding<Bool>) -> some View {
        modifier(FotoWahl(recipe: recipe, isPresented: isPresented))
    }
}

/// „Foto hinzufügen“ bzw. „Foto ändern“ und „Foto entfernen“: Einträge für Menüs.
struct FotoMenuItems: View {
    let recipe: SavedRecipe
    let onPick: () -> Void
    @Environment(\.modelContext) private var context

    var body: some View {
        Button(action: onPick) {
            Label(recipe.imageData == nil ? T("photo.add") : T("photo.change"), systemImage: "photo")
        }
        if recipe.imageData != nil {
            Button {
                recipe.imageData = nil
                try? context.save()
            } label: {
                Label(T("photo.remove"), systemImage: "photo.badge.minus")
            }
        }
    }
}
