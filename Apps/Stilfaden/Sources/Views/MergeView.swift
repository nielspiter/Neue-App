import SwiftUI
import PhotoCore

/// Vor dem Zusammenlegen: beide Teile im Bild, denn danach gibt es kein Zurück.
struct MergeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let old: Garment
    let target: Garment
    let onMerge: () -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("merge.title")).font(Face.title).tracking(-0.4).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                layout {
                    side(old, note: T("merge.goes"))
                    side(target, note: T("merge.stays"))
                }
                .padding(.top, 24)
                Text(T("merge.body")).font(Face.body).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
            }
            .padding(.horizontal, 24).padding(.top, 32).padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button(T("merge.yes"), action: onMerge).buttonStyle(.ink)
                Button(T("common.cancel")) { dismiss() }.buttonStyle(.quietInk)
            }
            .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
        }
        .pageGround()
        .presentationDetents([.large])
        .presentationBackground(Tone.page)
    }

    private func side(_ garment: Garment, note: String) -> some View {
        VStack(spacing: 8) {
            GarmentPiece(garment: garment).frame(height: 160)
            Text(garment.name).font(Face.strong).foregroundStyle(Tone.ink)
            Text(note + ", " + T("worn.times", garment.wearCount)).font(Face.small).foregroundStyle(Tone.muted)
        }
        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
