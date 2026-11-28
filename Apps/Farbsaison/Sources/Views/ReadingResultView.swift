import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis des Selfies: erst groß der Farbtyp, dann warum (Merkmale), dann die Palette.
/// Ein klarer nächster Schritt: "Zu meinen Farben". Das Selfie wird nicht gespeichert.
struct ReadingResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: ColorAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void

    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var reading: TypeReading?
    /// Typ vor diesem Selfie (für das Festschreiben).
    @State private var previousType: SeasonType?
    @State private var keepPhoto = false
    @State private var revealed = false
    @State private var shown: ShownColor?

    private var face: FaceReading { analysis.face }
    private var type: SeasonType { reading?.type ?? face.type ?? .softSummer }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsableFace {
                    content
                } else {
                    if analysis.face.found && analysis.isPoorLight {
                        EmptyStateView(systemImage: "sun.haze", title: T("reading.poor.title"),
                                       message: ([T("reading.poor.body")] + analysis.photo.issues).joined(separator: "\n"),
                                       actionTitle: T("reading.none.retake"), action: onRetake)
                    } else {
                        EmptyStateView(systemImage: "face.dashed", title: T("reading.none.title"),
                                       message: analysis.tip.isEmpty ? T("reading.none.body") : analysis.tip,
                                       actionTitle: T("reading.none.retake"), action: onRetake)
                    }
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close"), action: onDone) }
            }
        }
        .onAppear(perform: save)
        .fullScreenCover(item: $shown) { color in
            ColorShowView(color: color.value) { shown = nil }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                reveal
                if analysis.photo.lighting == "ok" { lightingWarning }
                stability
                if let other = face.runnerUpType, previousType == nil { runnerUp(other) }
                DrapeView(image: image, type: type)
                keepPhotoToggle
                traits
                features
                paletteCard
                if isDemo { DemoPill() }
                MedicalDisclaimer(text: T("reading.estimate"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: onDone) { Label(T("reading.done"), systemImage: "swatchpalette.fill") }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.2)) { revealed = true }
        }
    }

    // MARK: Großer Moment

    private var reveal: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AngularGradient(gradient: Gradient(colors: type.palette.map { Color(hex: $0) } + [Color(hex: type.palette[0])]), center: .center))
                    .frame(width: 190, height: 190)
                    .rotationEffect(.degrees(revealed ? 0 : -120))
                    .scaleEffect(revealed ? 1 : 0.6)
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(width: 140, height: 140)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.cardBackground, lineWidth: 4))
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            VStack(spacing: 6) {
                Text(T("reading.kicker", type.season.title)).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                Text(type.title).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                Text(type.short).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                InfoPill(T("palette.confidence", ColorInsights.confidenceWord(face.confidence)), systemImage: "scope", tint: theme.accent)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .opacity(revealed ? 1 : 0)
            .offset(y: revealed ? 0 : 16)
            if !face.why.isEmpty {
                Text(face.why).font(theme.font(.body)).frame(maxWidth: .infinity, alignment: .leading)
            }
            Label(keepPhoto ? T("reading.savedLocal") : T("reading.notSaved"), systemImage: "lock.fill")
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
        }
    }

    private var lightingWarning: some View {
        Card {
            Label {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("reading.light.\(analysis.photo.lighting == "poor" ? "poor" : "ok")")).font(theme.font(.subheadline, weight: .semibold))
                    if !analysis.photo.issues.isEmpty {
                        Text(analysis.photo.issues.joined(separator: " · ")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    Button(T("reading.light.retake"), action: onRetake).font(theme.font(.footnote, weight: .semibold))
                }
            } icon: {
                Image(systemName: "sun.haze.fill").foregroundStyle(.orange)
            }
        }
    }

    // MARK: Typ festschreiben

    @ViewBuilder
    private var stability: some View {
        if let previousType, let detected = face.type {
            let confirmations = ColorInsights.confirmations(readings, for: previousType)
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    if detected == previousType {
                        Label(T("reading.confirmed", confirmations), systemImage: "checkmark.seal.fill")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(theme.accent)
                        Text(T("reading.confirmed.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    } else {
                        Label(T("reading.differs", detected.title, previousType.title), systemImage: "lock.fill")
                            .font(theme.font(.subheadline, weight: .semibold))
                        Text(T("reading.differs.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        let usingNew = reading?.chosenRaw.isEmpty ?? false
                        Button(usingNew ? T("reading.keep.old", previousType.title) : T("reading.take.new", detected.title)) {
                            guard let reading else { return }
                            reading.chosenRaw = usingNew ? previousType.rawValue : ""
                            try? context.save()
                            Haptics.tick()
                        }
                        .font(theme.font(.footnote, weight: .semibold))
                    }
                }
            }
        }
    }

    private var keepPhotoToggle: some View {
        Toggle(isOn: $keepPhoto) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("reading.keepPhoto")).font(theme.font(.subheadline, weight: .semibold))
                Text(T("reading.keepPhoto.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .tint(theme.accent)
        .padding(16)
        .cardSurface()
        .onChange(of: keepPhoto) { _, keep in
            reading?.photo = keep ? ImagePrep.resized(image, maxSide: 1200).jpegData(compressionQuality: 0.8) : nil
            try? context.save()
        }
    }

    private func runnerUp(_ other: SeasonType) -> some View {
        let chosenOther = reading?.chosenRaw == other.rawValue
        return Card {
            HStack(spacing: 14) {
                HStack(spacing: -6) {
                    ForEach(Array(other.palette.prefix(3).enumerated()), id: \.offset) { _, color in
                        Circle().fill(Color(hex: color)).frame(width: 24, height: 24)
                            .overlay(Circle().stroke(Color.cardBackground, lineWidth: 2))
                    }
                }
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("reading.runner", other.title)).font(theme.font(.subheadline, weight: .semibold))
                    Text(T("reading.runner.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Button(chosenOther ? T("reading.runner.undo") : T("reading.runner.take")) {
                    guard let reading else { return }
                    reading.chosenRaw = chosenOther ? "" : other.rawValue
                    try? context.save()
                    Haptics.tick()
                }
                .font(theme.font(.footnote, weight: .semibold))
            }
        }
    }

    // MARK: Merkmale

    private var traits: some View {
        Card {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(T("reading.traits")).font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    InfoPill(T("label.ai"), systemImage: "sparkles", tint: .secondary)
                }
                TraitScale(title: T("trait.undertone"), left: T("trait.cool"), right: T("trait.warm"),
                           position: ColorInsights.scale(face.undertone), value: T("undertone.\(face.undertone)"))
                TraitScale(title: T("trait.depth"), left: T("trait.light"), right: T("trait.deep"),
                           position: ColorInsights.scale(face.depth), value: T("depth.\(face.depth)"))
                TraitScale(title: T("trait.chroma"), left: T("trait.soft"), right: T("trait.bright"),
                           position: ColorInsights.scale(face.chroma), value: T("chroma.\(face.chroma)"))
                TraitScale(title: T("trait.contrast"), left: T("trait.low"), right: T("trait.high"),
                           position: ColorInsights.scale(face.contrast), value: T("contrast.\(face.contrast)"))
            }
        }
    }

    private var features: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("reading.seen")).font(theme.font(.headline, weight: .semibold))
                if !face.skin.isEmpty { feature(T("reading.skin"), face.skin, "hand.raised.fill") }
                if !face.eyes.isEmpty { feature(T("reading.eyes"), face.eyes, "eye.fill") }
                if !face.hair.isEmpty { feature(T("reading.hair"), face.hair, "scissors") }
                feature(T("reading.metal"), T("metal.\(face.metal)"), "sparkle")
            }
        }
    }

    private func feature(_ title: String, _ text: String, _ symbol: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(theme.accent).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Text(text).font(theme.font(.subheadline))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var paletteCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("reading.palette")).font(theme.font(.headline, weight: .semibold))
                SwatchGrid(colors: type.palette, size: 46) { shown = ShownColor(value: $0) }
                Text(T("reading.palette.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    // MARK: Speichern (nur das Ergebnis, nie das Foto)

    private func save() {
        guard reading == nil, analysis.isUsableFace, let detected = face.type else { return }
        let previous = readings.first?.type
        previousType = previous
        let new = TypeReading(analysis: analysis)
        if let locked = ColorInsights.lockedChoice(previous: previous, detected: detected) {
            new.chosenRaw = locked.rawValue
        }
        context.insert(new)
        try? context.save()
        reading = new
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges)
    }
}
