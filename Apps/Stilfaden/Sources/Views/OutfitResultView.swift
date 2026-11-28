import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Stil-Note, drei Fäden (Farben, Stimmigkeit, Anlass), Teile für den Schrank, Kombis.
struct OutfitResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]

    let image: UIImage
    let analysis: OutfitAnalysis
    let isDemo: Bool
    let isPiece: Bool
    let occasion: Occasion
    let onRetake: () -> Void
    /// Schließen; optional mit Bereich, der danach offen sein soll.
    let onDone: (String?) -> Void

    @State private var selected: Set<Int> = []
    @State private var saved = false
    @State private var prepared = false

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved ? (isPiece ? "closet" : nil) : nil) }
                }
            }
            .onAppear(perform: prepare)
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero
                if isDemo { DemoPill() }
                LookReport(analysis: analysis, isPiece: isPiece, ownedNames: Set(garments.map { $0.name.lowercased() }))
                piecesCard
                Text(T("result.only.clothes")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var hero: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .stitched(.white, inset: 8)
            Label(isPiece ? T("result.badge.piece") : T("result.badge"), systemImage: "hanger")
                .font(theme.font(.footnote, weight: .semibold))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(.regularMaterial, in: Capsule())
                .padding(16)
        }
        .padding(.top, 4)
    }

    private var piecesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(isPiece ? T("result.pieces.piece") : T("result.pieces"))
            Card(padding: 14) {
                VStack(spacing: 12) {
                    ForEach(Array(analysis.items.enumerated()), id: \.offset) { index, item in
                        let match = Wardrobe.match(item, in: garments)
                        let owned = match != nil
                        Button {
                            guard !saved else { return }
                            Haptics.tick()
                            if selected.contains(index) { selected.remove(index) } else { selected.insert(index) }
                        } label: {
                            HStack(spacing: 12) {
                                Swatch(hex: item.colorHex, category: item.garmentCategory, size: 40)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                                    Text(match.map { T("result.piece.owned", $0.name) } ?? "\(item.garmentCategory.title) · \(item.colorName)")
                                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                                    Label(confidenceText(item.confidence), systemImage: item.confidence == "unsure" ? "questionmark.circle" : "scope")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(item.confidence == "unsure" ? Color.orange : theme.accent.opacity(0.8))
                                }
                                Spacer()
                                Image(systemName: selected.contains(index) ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(selected.contains(index) ? theme.accent : Color.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(owned && !isPiece && saved)
                        .accessibilityAddTraits(selected.contains(index) ? .isSelected : [])
                        if index < analysis.items.count - 1 { SeamDivider() }
                    }
                }
            }
            Text(isPiece ? T("result.pieces.hint.piece") : T("result.pieces.hint"))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if saved {
                Button { onDone(isPiece ? "closet" : nil) } label: {
                    Label(isPiece ? T("result.saved.piece") : T("result.saved"), systemImage: "checkmark")
                }
                .buttonStyle(.primary)
            } else {
                Button(action: save) {
                    Label(isPiece ? T("result.save.piece") : T("result.save"), systemImage: isPiece ? "plus" : "hanger")
                }
                .buttonStyle(.primary)
                .disabled(isPiece && selected.isEmpty)
            }
            Button(T("result.retake"), action: onRetake).buttonStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func confidenceText(_ value: String) -> String {
        switch value {
        case "sure": return T("item.conf.sure")
        case "unsure": return T("item.conf.unsure")
        default: return T("item.conf.medium")
        }
    }

    /// Neue Teile sind vorausgewählt, vorhandene nicht.
    private func prepare() {
        guard !prepared else { return }
        prepared = true
        selected = Set(analysis.items.indices.filter { Wardrobe.match(analysis.items[$0], in: garments) == nil })
    }

    private func save() {
        let photo = image.jpegData(compressionQuality: 0.7)
        let thumb = image.preparingThumbnail(of: CGSize(width: 480, height: 640))?.jpegData(compressionQuality: 0.75)
        var worn: [Garment] = []
        for (index, item) in analysis.items.enumerated() {
            if let existing = Wardrobe.match(item, in: garments) {
                if !isPiece { worn.append(existing) }
                continue
            }
            guard selected.contains(index) else { continue }
            // Einzelteil-Fotos zeigen nur dieses Teil und taugen als Bild im Schrank.
            let garment = Garment(item: item, photo: isPiece && analysis.items.count == 1 ? thumb : nil)
            context.insert(garment)
            if !isPiece { worn.append(garment) }
        }
        if !isPiece {
            context.insert(Look(analysis: analysis, occasion: occasion, isPiece: false, photo: thumb ?? photo))
        }
        try? context.save()
        if !worn.isEmpty {
            Wardrobe.wear(worn, occasion: occasion, context: context, badges: badges)
        } else {
            Wardrobe.evaluate(context: context, badges: badges)
            Haptics.success()
        }
        core.notePositiveMoment()
        withAnimation(.spring) { saved = true }
    }
}

/// Die eigentliche Auswertung; auch im Verlauf wiederverwendet.
struct LookReport: View {
    @Environment(\.theme) private var theme
    let analysis: OutfitAnalysis
    let isPiece: Bool
    let ownedNames: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.rating.verdict).font(theme.heading(.title))
                Text(analysis.rating.summary).font(theme.font(.body)).foregroundStyle(.secondary)
                FlowLayout(spacing: 6) {
                    if let occ = Occasion(rawValue: analysis.detectedOccasion) {
                        InfoPill(T("result.detected", occ.title), systemImage: occ.symbol, tint: theme.accent)
                    }
                    InfoPill(confidenceText, systemImage: "scope", tint: analysis.rating.confidence == "low" ? .orange : theme.accentSecondary)
                }
            }
            Card {
                VStack(spacing: 16) {
                    ThreadMeter(title: T("result.colors"), value: analysis.rating.colors, systemImage: "paintpalette.fill", why: analysis.rating.colorsWhy)
                    ThreadMeter(title: T("result.coherence"), value: analysis.rating.coherence, systemImage: "link", why: analysis.rating.coherenceWhy)
                    ThreadMeter(title: T("result.occasion"), value: analysis.rating.occasionMatch, systemImage: "calendar", why: analysis.rating.occasionWhy)
                }
            }
            .stitched()

            if !analysis.strengths.isEmpty {
                SectionHeader(T("result.strengths"))
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(analysis.strengths, id: \.self) { text in
                            Label { Text(text) } icon: { Image(systemName: "checkmark").foregroundStyle(theme.accent) }
                                .font(theme.font(.subheadline))
                        }
                    }
                }
            }

            if !analysis.improvements.isEmpty {
                SectionHeader(T("result.improve"))
                VStack(spacing: 10) {
                    ForEach(analysis.improvements, id: \.self) { item in
                        Card(padding: 14) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(item.tip).font(theme.font(.subheadline, weight: .semibold))
                                if !item.swapTo.isEmpty {
                                    HStack(spacing: 8) {
                                        Text(item.swapFrom.isEmpty ? T("result.add") : item.swapFrom)
                                            .strikethrough(!item.swapFrom.isEmpty)
                                            .foregroundStyle(.secondary)
                                        Image(systemName: "arrow.right").foregroundStyle(theme.accentSecondary)
                                        Text(item.swapTo).fontWeight(.semibold)
                                        if ownedNames.contains(item.swapTo.lowercased()) {
                                            Image(systemName: "hanger").foregroundStyle(theme.accent)
                                                .accessibilityLabel(T("result.inCloset"))
                                        }
                                    }
                                    .font(theme.font(.footnote))
                                }
                            }
                        }
                    }
                }
            }

            if !analysis.pairings.isEmpty {
                SectionHeader(T("result.pairings"))
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(analysis.pairings.enumerated()), id: \.offset) { index, pairing in
                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 6) {
                                    Text(pairing.ownedPiece).font(theme.font(.subheadline, weight: .semibold))
                                    if ownedNames.contains(pairing.ownedPiece.lowercased()) {
                                        Text(T("result.inCloset"))
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(theme.accent.opacity(0.12), in: Capsule())
                                            .foregroundStyle(theme.accent)
                                    }
                                }
                                Text(pairing.idea).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                            if index < analysis.pairings.count - 1 { SeamDivider() }
                        }
                    }
                }
            }

            if !analysis.careTip.isEmpty {
                KeyValueRow(T("result.care"), value: analysis.careTip, systemImage: "drop.fill")
            }
            if !analysis.note.isEmpty {
                Label(analysis.note, systemImage: "info.circle").font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }
}

extension LookReport {
    var confidenceText: String {
        switch analysis.rating.confidence {
        case "high": return T("result.conf.high")
        case "low": return T("result.conf.low")
        default: return T("result.conf.medium")
        }
    }
}

/// Gespeicherter Look aus dem Verlauf.
struct LookDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    let look: Look

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let data = look.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(maxWidth: .infinity).frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        .stitched(.white, inset: 8)
                }
                HStack {
                    InfoPill(look.occasion.title, systemImage: look.occasion.symbol, tint: theme.accentSecondary)
                }
                if let analysis = look.analysis {
                    LookReport(analysis: analysis, isPiece: look.isPiece, ownedNames: Set(garments.map { $0.name.lowercased() }))
                }
                Button(role: .destructive) {
                    context.delete(look)
                    try? context.save()
                    dismiss()
                } label: {
                    Label(T("look.delete"), systemImage: "trash")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(look.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }
}
