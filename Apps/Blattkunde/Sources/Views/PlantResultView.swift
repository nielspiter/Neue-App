import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis „Bestimmen“: Foto randlos mit Name und Sicherheit, direkt darunter das Giftfeld, dann was zu tun ist: wie oft gießen.
/// Merkmale, Pflege, Doppelgänger, Quelle und Haftungssatz folgen beim Rollen. Unten ein Hauptknopf: in den Garten oder, solange die
/// Bestimmung unsicher ist, erst das fehlende Foto.
struct PlantResultView: View {
    let image: UIImage
    let analysis: PlantID
    let isDemo: Bool
    /// Hinweis ganz oben, z. B. wenn ein ergänztes Foto kein neues Ergebnis gebracht hat.
    var note: String?
    /// „Foto ergänzen“: bekommt das neue Foto; `nil`, wenn das hier nicht (mehr) geht.
    let onAddPhoto: ((UIImage) -> Void)?
    let onRetake: () -> Void
    /// Das Ergebnis ist auf dem Bildschirm.
    var onShown: () -> Void = {}
    /// Wo der Beleg jetzt liegt, „garden“ oder „herbar“ (nil = nur schließen).
    let onDone: (String?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query private var specimens: [Specimen]
    @Query private var cases: [DoctorCase]
    @State private var showsCamera = false
    @State private var addedPhoto: UIImage?
    /// Vergebene Belegnummer nach dem Speichern: Ein zweites Tippen legt keinen zweiten Beleg an.
    @State private var savedNumber: Int?
    @State private var isScrolled = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var nextNumber: Int { savedNumber ?? Ledger.nextNumber(existing: specimens.map(\.number)) }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private static let careID = "care"

    var body: some View {
        ScrollViewReader { reader in
            PhotoPage(headerHeight: isLarge ? 316 : 404, isScrolled: $isScrolled, firstBlock: isLarge ? 0 : 290) { top in
                photo(top: top)
            } content: {
                VStack(alignment: .leading, spacing: 0) {
                    FirstBlock {
                        ToxicBand(toxicity: analysis.shownToxicity, withholdsSafe: analysis.withholdsSafe)
                        VStack(alignment: .leading, spacing: 20) {
                            if let note { quiet(note) }
                            if analysis.asksForMorePhotos { morePhoto }
                            careLink(reader)
                            if isLarge { actions }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                    details
                        .id(Self.careID)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                actions
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                    .bottomBarBackground()
            } else if !isScrolled {
                moreBelow
            }
        }
        .onAppear(perform: onShown)
        .fullScreenCover(isPresented: $showsCamera, onDismiss: {
            // Erst nach dem Schließen der Kamera weiter: Die neue Auswertung ersetzt diese Seite.
            guard let photo = addedPhoto else { return }
            addedPhoto = nil
            onAddPhoto?(photo)
        }) {
            PhotoCapture { image in
                addedPhoto = image
                showsCamera = false
            }
            .ignoresSafeArea()
        }
    }

    // MARK: Foto

    private func photo(top: CGFloat) -> some View {
        WaterPhoto(image: image, level: nil)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 3) {
                    if isDemo { ExamplePill().dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.bottom, 6) }
                    Text(analysis.commonName)
                        .herbFont(44, cap: 52)
                        .tracking(-1)
                        .lineLimit(3)
                        .minimumScaleFactor(0.5)
                        .accessibilityAddTraits(.isHeader)
                    if !analysis.botanicalName.isEmpty { Text(analysis.botanicalName).italic().lineLimit(2).minimumScaleFactor(0.6) }
                    Text(Certainty.label(analysis.confidenceLevel))
                        .accessibilityLabel(T("conf.a11y", Certainty.label(analysis.confidenceLevel)))
                }
                .font(HerbFont.scaled(17))
                .foregroundStyle(.white)
                // Größer reichte der Name bis in die hellen Blätter oben, wo Weiß schlecht zu lesen ist.
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .overlay(alignment: .topTrailing) {
                CloseCircle(onPhoto: true) { onDone(nil) }
                    .padding(.trailing, 16)
                    .padding(.top, top + 8)
            }
    }

    /// Sehr große Schrift: Endet das erste Bild genau zwischen zwei Feldern, zeigt der Pfeil, dass es weitergeht. Das Foto ist dafür
    /// niedriger, damit alle drei Gift-Felder über ihm Platz haben. Er verschwindet beim Rollen.
    private var moreBelow: some View {
        VStack(spacing: 0) {
            HairLine()
            Image(systemName: "chevron.down")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .frame(maxWidth: .infinity, minHeight: 40)
        }
        .background(Herb.sheet.ignoresSafeArea(edges: .bottom))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Inhalt

    private func quiet(_ text: String) -> some View {
        Text(text)
            .font(HerbFont.scaled(15))
            .foregroundStyle(Herb.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „Erkannt an: Löcher im Blatt, Luftwurzeln“: ein Satz, keine Nummern, denn im Foto ist nichts eingezeichnet.
    @ViewBuilder private var recognised: some View {
        if !analysis.features.isEmpty {
            Text(T("result.features.a11y", analysis.features.joined(separator: ", ")))
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Soll V1: unter der höchsten Stufe gezielt um den Teil bitten, der die Bestimmung entscheidet.
    private var morePhoto: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("more.title", partName(analysis.needMore)))
                .font(HerbFont.scaled(20, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
            quiet(onAddPhoto == nil ? T("more.body") : T("more.add.body"))
        }
    }

    private func careLink(_ reader: ScrollViewProxy) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) { reader.scrollTo(Self.careID, anchor: .top) }
        } label: {
            VStack(spacing: 0) {
                HairLine()
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 1) {
                        if analysis.care.waterEveryDays > 0 {
                            Text(TN("result.water", analysis.care.waterEveryDays, analysis.care.waterEveryDays))
                                .font(HerbFont.scaled(20, weight: .semibold)).foregroundStyle(Herb.ink)
                        }
                        Text(analysis.lookalikes.isEmpty ? T("result.more.care") : T("result.more"))
                            .font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(HerbFont.scaled(13, weight: .semibold)).foregroundStyle(Herb.mute)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 10)
                .frame(minHeight: 62)
                HairLine()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                recognised
                SectionTitle(T("care.sheet"))
                careLine(T("care.water"), analysis.care.water)
                careLine(T("care.light"), analysis.care.light)
                careLine(T("care.soil"), analysis.care.soil)
                careLine(T("care.temperature"), analysis.care.temperature)
                careLine(T("care.fertilize"), analysis.care.fertilize)
                careLine(T("care.tip"), analysis.tip)
            }
            if !analysis.lookalikes.isEmpty { lookalikes }
            VStack(alignment: .leading, spacing: 6) {
                if !analysis.family.isEmpty { quiet(T("result.family", analysis.family)) }
                if !analysis.toxicity.source.isEmpty { quiet(T("tox.source", analysis.toxicity.source)) }
                quiet(T("result.disclaimer"))
            }
        }
        .padding(.top, 8)
    }

    private var lookalikes: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(T("result.lookalike"))
            ForEach(analysis.lookalikes, id: \.self) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.commonName).font(HerbFont.scaled(17, weight: .semibold))
                    if !item.botanicalName.isEmpty { Text(item.botanicalName).font(HerbFont.botanical(15)).foregroundStyle(Herb.mute) }
                    Text(item.difference).font(HerbFont.scaled(17))
                }
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Herb.ink)
            }
        }
    }

    @ViewBuilder private func careLine(_ label: String, _ value: String) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                FieldLabel(label)
                Text(value).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Aktionen

    /// Ein Hauptknopf. Ist die Bestimmung unsicher, ist es das fehlende Foto; der Garten rückt an die zweite Stelle.
    private var actions: some View {
        VStack(spacing: 4) {
            if analysis.asksForMorePhotos {
                Button { if onAddPhoto == nil { onRetake() } else { showsCamera = true } } label: {
                    Label(onAddPhoto == nil ? T("more.button") : T("more.add.button"), systemImage: "camera")
                }
                .buttonStyle(BlockButtonStyle())
                Button { save(inGarden: true) } label: { Text(T("result.garden")) }
                    .buttonStyle(OutlineButtonStyle())
                    .padding(.top, 6)
            } else {
                Button { save(inGarden: true) } label: { Text(T("result.garden")) }
                    .buttonStyle(BlockButtonStyle())
            }
            Button { save(inGarden: false) } label: {
                Text(T("result.herbar"))
                    .font(HerbFont.scaled(17, weight: .semibold))
                    .foregroundStyle(Herb.jade)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func save(inGarden: Bool) {
        guard savedNumber == nil else { return }
        let number = nextNumber
        savedNumber = number
        let specimen = Specimen(number: number, analysis: analysis, photo: PhotoStore.jpeg(image), inGarden: inGarden)
        context.insert(specimen)
        try? context.save()
        Achievements.evaluate(specimens: specimens + [specimen], cases: cases, badges: badges)
        core.notePositiveMoment()
        Task {
            if inGarden { await Watering.offerRemindersIfNeeded() }
            await Watering.scheduleAll(context: context)
        }
        onDone(inGarden ? "garden" : "herbar")
    }

    /// Beim Namen genannt wird nur, was die KI verlangt hat; ohne Angabe hilft die ganze Pflanze.
    private func partName(_ part: String) -> String {
        switch part {
        case "flower": return T("part.flower")
        case "leaf_underside": return T("part.leaf_underside")
        case "whole_plant": return T("part.whole_plant")
        case "bark": return T("part.bark")
        case "fruit": return T("part.fruit")
        default: return T("part.whole_plant")
        }
    }
}

extension View {
    /// Ruhige Fläche unter festen Knöpfen mit kurzem weichem Übergang nach oben: Inhalt läuft aus, statt als halbe Zeile abzubrechen.
    func bottomBarBackground() -> some View {
        background {
            VStack(spacing: 0) {
                LinearGradient(colors: [Herb.sheet.opacity(0), Herb.sheet], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                Herb.sheet
            }
            .padding(.top, -24)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
    }
}

/// Fotos verkleinert speichern (nur auf dem Gerät).
enum PhotoStore {
    static func jpeg(_ image: UIImage, maxSide: CGFloat = 1200) -> Data? {
        let size = image.size
        let scale = min(1, maxSide / max(size.width, size.height, 1))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.72)
    }
}
