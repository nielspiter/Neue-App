import SwiftUI
import PhotoCore

/// Gibt es gerade eine Auswertung? Ohne Adresse des Vermittlers sagt die App das, bevor jemand ein Foto macht.
enum ServiceGate {
    /// Nur automatische Bildschirmfotos bekommen das mitgelieferte Beispiel als Ergebnis.
    static var isShot: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotScan") || UserDefaults.standard.bool(forKey: "shotCameraPreview")
        #else
        return false
        #endif
    }

    static func demoResult(isShot: Bool = ServiceGate.isShot) -> Data? { isShot ? Demo.json("DemoPlan") : nil }

    static func isOpen(_ proxy: ProxyConfig, isShot: Bool = ServiceGate.isShot) -> Bool { proxy.isConfigured || isShot }
}

/// Die zwei Fotos des Nachher-Vergleichs in fester Reihenfolge: zuerst Nachher, dann Vorher (so steht es auch in der Anweisung an die KI).
@Observable
final class AfterShots {
    var images: [UIImage] = []
    /// Zählt die Auswertungen mit beiden Fotos; jede beginnt mit einem frischen Ablauf.
    private(set) var round = 0
    /// Die Auswertung mit beiden Fotos läuft schon. Was danach aus dem Ablauf kommt, ist ein neues Foto oder ein neuer Versuch.
    var isRunning = false
    private var isHandedOver = false

    /// Fotos aus dem Ablauf übernehmen: Ein einzelnes neues Foto bekommt immer das Vorher-Foto dazu, nie geht es allein hinaus.
    func take(_ new: [UIImage], before: UIImage) {
        images = new.count > 1 ? new : Self.pair(after: new, before: before)
        round += 1
        isRunning = false
        isHandedOver = true
    }

    /// Der Kern schließt nach jeder Übergabe; dieses eine Mal bleibt die Seite offen. Jedes andere Schließen gilt.
    func shouldClose() -> Bool {
        defer { isHandedOver = false }
        return !isHandedOver
    }

    func reset() {
        images = []
        isRunning = false
        isHandedOver = false
    }

    static func pair(after: [UIImage], before: UIImage) -> [UIImage] { Array(after.prefix(1)) + [before] }

    /// Ein Urteil über Veränderungen gilt nur, wenn die KI beide Fotos gesehen hat.
    static func verdict(_ plan: DeclutterPlan, photos: Int, isDemo: Bool) -> SameSpace { photos >= 2 || isDemo ? plan.sameSpace : .unclear }
}

/// Zurzeit keine Auswertung: ehrlich sagen, nichts speichern, nichts zählen.
struct NoServicePage: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: T("service.none.title")) { RoundButton(symbol: "xmark", label: T("common.close")) { dismiss() } }
                Text(T("service.none.body")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 14)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea { Button(T("common.close")) { dismiss() }.buttonStyle(.yellow) }
    }
}

/// Ist das derselbe Raum? Beide Fotos stehen nebeneinander, entscheiden tut der Mensch. Vorher wird nichts gespeichert.
struct SameRoomPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let name: String
    let before: UIImage?
    let after: UIImage
    let onYes: () -> Void
    let onRetake: () -> Void
    let onClose: () -> Void

    var body: some View {
        let pair = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 2)) : AnyLayout(HStackLayout(alignment: .top, spacing: 2))
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: T("after.same.title", name)) { RoundButton(symbol: "xmark", label: T("common.close"), action: onClose) }
                pair {
                    if let before { picture(before, "compare.before") }
                    picture(after, "compare.after")
                }
                .padding(.top, 14)
                Text(T("after.same.body")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 16)
            }
            .padding(.bottom, 28)
        }
        .leichtPage()
        .bottomArea {
            Button(T("after.same.yes"), action: onYes).buttonStyle(.yellow)
            Button(T("result.none.retake"), action: onRetake).font(.body.weight(.semibold)).foregroundStyle(Style.ink).frame(minHeight: 44)
        }
    }

    private func picture(_ image: UIImage, _ key: String) -> some View {
        PhotoSlice(image: image)
            .overlay(alignment: .bottomLeading) { PhotoTag(text: T(key)).padding(12) }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T(key))
    }
}
