import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis „Bestimmen“ nach Entwurf Platz 1: Giftband zuerst, Nutzerfoto mit nummerierten Merkmalen, Beleg-Nummer, Name,
/// Sicherheit in drei Balken, gezielte Foto-Bitte bei Unsicherheit, „Nicht verwechseln mit“, Grundpflege; unten Garten oder Herbar.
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
    /// Ziel-Reiter nach dem Speichern (nil = nur schließen).
    let onDone: (String?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query private var specimens: [Specimen]
    @Query private var cases: [DoctorCase]
    @State private var showCare = false
    @State private var showsCamera = false
    @State private var addedPhoto: UIImage?
    /// Vergebene Belegnummer nach dem Speichern: Ein zweites Tippen legt keinen zweiten Beleg an.
    @State private var savedNumber: Int?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var nextNumber: Int { savedNumber ?? Ledger.nextNumber(existing: specimens.map(\.number)) }

    /// Höhe des weichen Übergangs über dem Knopfblock (`bottomBarBackground`).
    static let fadeHeight: CGFloat = 28

    var body: some View {
        GeometryReader { viewport in
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Kopf in einer Fläche, Name höher (Blattkunde-D11): Gift, Foto 16:10 mit „Beispiel“-Marke, Name, dann Merkmale.
                // Der Kopf füllt die erste Bildschirmseite (Blattkunde-D14): Die nächste Karte beginnt erst unter dem Knopfblock,
                // statt halb darunter zu liegen. Ist der Kopf höher (große Schrift), läuft er einfach weiter.
                VStack(alignment: .leading, spacing: 16) {
                    if let note {
                        Text(note)
                            .font(HerbFont.text(14))
                            .foregroundStyle(Herb.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ToxicBand(toxicity: analysis.shownToxicity, withholdsSafe: analysis.withholdsSafe)
                    photo
                    nameBlock
                    features
                }
                .frame(minHeight: max(0, viewport.size.height - 12 - 16), alignment: .top)
                if analysis.asksForMorePhotos { morePhotoCard }
                if !analysis.lookalikes.isEmpty { lookalikes }
                careRow
                careSheet
                if !analysis.toxicity.source.isEmpty {
                    Text(T("tox.source", analysis.toxicity.source))
                        .font(HerbFont.mono(11))
                        .foregroundStyle(Herb.mute)
                }
                Text(T("result.disclaimer"))
                    .font(HerbFont.text(12))
                    .foregroundStyle(Herb.mute)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            // Unten so viel Platz wie der Übergang über dem Knopfblock plus 16 pt (der Knopfblock selbst ist über
            // `safeAreaInset` schon abgezogen): Die letzte Zeile liegt am Ende ganz frei (Blattkunde-D14).
            .padding(.bottom, Self.fadeHeight + 16)
        }
        }
        .safeAreaInset(edge: .bottom) { actions }
        .herbSheet()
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

    // MARK: Foto mit Merkmalen

    private var photo: some View {
        Color.clear
            .aspectRatio(16.0 / 10.0, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(alignment: .topLeading) {
                if isDemo { DemoMark(onPhoto: true).padding(10) }
            }
            .overlay(alignment: .bottomLeading) {
                // Im Beispiel kein „Ihr Foto“: Das Foto ist keins des Nutzers, die Marke „Beispiel“ steht schon darauf.
                if !isDemo {
                Text(T("result.yourphoto"))
                    .font(HerbFont.mono(10))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(.black.opacity(0.45)))
                    .padding(10)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isDemo ? T("demo.pill") + ", " + T("result.photo.a11y") : T("result.photo.a11y"))
    }

    @ViewBuilder private var features: some View {
        if !analysis.features.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("result.features"), color: Herb.ink)
                ForEach(Array(analysis.features.enumerated()), id: \.offset) { index, feature in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Herb.onNight)
                            .frame(width: 22, height: 22)
                            .background(Circle().fill(Herb.violet))
                        Text(feature)
                            .font(HerbFont.text(15))
                            .foregroundStyle(Herb.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(T("result.features.a11y", analysis.features.joined(separator: ", ")))
        }
    }

    private var nameBlock: some View {
        Adaptive(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("label.number.full", Ledger.format(nextNumber), Date.now.formatted(.dateTime.day().month(.twoDigits).year().locale(PlantLanguage.locale))))
                    .font(HerbFont.mono(11))
                    .foregroundStyle(Herb.violet)
                Text(analysis.commonName)
                    .font(HerbFont.name(30))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(Herb.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(analysis.botanicalName)
                    .font(HerbFont.botanical(17))
                    .foregroundStyle(Herb.mute)
                if !analysis.family.isEmpty {
                    Text(T("result.family", analysis.family))
                        .font(HerbFont.mono(11))
                        .foregroundStyle(Herb.mute)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ConfidenceBars(level: analysis.confidenceLevel).frame(width: typeSize.isAccessibilitySize ? 220 : 110)
        }
    }

    /// Soll V1: unter „sicher“ gezielt um den Teil bitten, der die Bestimmung entscheidet.
    private var morePhotoCard: some View {
        Sheet(dashed: true) {
            FieldLabel(T("more.label"), color: Herb.violet)
            Text(T("more.title", partName(analysis.needMore)))
                .font(HerbFont.text(16, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .padding(.top, 4)
            Text(onAddPhoto == nil ? T("more.body") : T("more.add.body"))
                .font(HerbFont.text(14))
                .foregroundStyle(Herb.mute)
                .padding(.top, 2)
            Button { if onAddPhoto == nil { onRetake() } else { showsCamera = true } } label: {
                Label(onAddPhoto == nil ? T("more.button") : T("more.add.button"), systemImage: "camera")
            }
            .buttonStyle(OutlineButtonStyle())
            .padding(.top, 10)
        }
    }

    private var lookalikes: some View {
        VStack(alignment: .leading, spacing: 8) {
            FieldLabel(T("result.lookalike"), color: Herb.ink)
            ForEach(analysis.lookalikes, id: \.self) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Adaptive(alignment: .firstTextBaseline, spacing: 6) {
                        Text(item.commonName).font(HerbFont.text(15, weight: .bold))
                        Text(item.botanicalName).font(HerbFont.botanical(14)).foregroundStyle(Herb.mute)
                    }
                    Text(item.difference).font(HerbFont.text(14))
                }
                .foregroundStyle(Herb.ink)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Herb.line, lineWidth: 1))
    }

    /// Kurz untereinander: Gießen, Licht, Temperatur (immer gratis).
    private var careRow: some View {
        VStack(alignment: .leading, spacing: 6) { careItems }
        .font(HerbFont.text(14))
        .foregroundStyle(Herb.ink)
    }

    @ViewBuilder private var careItems: some View {
        if analysis.care.waterEveryDays > 0 {
            Label(TN("care.every", analysis.care.waterEveryDays, analysis.care.waterEveryDays), systemImage: "drop")
        }
        if !analysis.care.light.isEmpty { Label(analysis.care.light, systemImage: "sun.max") }
        if !analysis.care.temperature.isEmpty { Label(analysis.care.temperature, systemImage: "thermometer.medium") }
    }

    private var careSheet: some View {
        DisclosureGroup(isExpanded: $showCare) {
            VStack(alignment: .leading, spacing: 10) {
                careLine(T("care.water"), analysis.care.water)
                careLine(T("care.light"), analysis.care.light)
                careLine(T("care.soil"), analysis.care.soil)
                careLine(T("care.temperature"), analysis.care.temperature)
                careLine(T("care.fertilize"), analysis.care.fertilize)
                if !analysis.tip.isEmpty { careLine(T("care.tip"), analysis.tip) }
            }
            .padding(.top, 8)
        } label: {
            FieldLabel(T("care.sheet"), color: Herb.ink)
        }
        .tint(Herb.ink)
    }

    @ViewBuilder private func careLine(_ label: String, _ value: String) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                FieldLabel(label)
                Text(value).font(HerbFont.text(15)).foregroundStyle(Herb.ink)
            }
        }
    }

    // MARK: Aktionen

    private var actions: some View {
        // Ein Hauptknopf, „Ins Herbar“ als Textlink darunter (Prüfung 22.12., Blattkunde-D4).
        VStack(spacing: 6) {
            Button { save(inGarden: true) } label: {
                Label(T("result.garden"), systemImage: "plus")
            }
            .buttonStyle(BlockButtonStyle())
            Button { save(inGarden: false) } label: {
                Text(T("result.herbar"))
                    .font(HerbFont.scaled(15, weight: .medium))
                    .foregroundStyle(Herb.violet)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .bottomBarBackground()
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
        onDone(inGarden ? "garden" : "start")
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

/// Kleines Etikett „Beispiel“ im Demo-Modus; auf dem Foto als weiße Marke (Blattkunde-D11).
struct DemoMark: View {
    var onPhoto = false

    var body: some View {
        if onPhoto {
            Text(T("demo.pill"))
                .font(HerbFont.scaled(12, weight: .semibold))
                // Die Marke ist auch im Dunkeln weiß, darum hier immer das dunkle Grün.
                .foregroundStyle(Color(hex: 0x12805C))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.white.opacity(0.92)))
        } else {
            Stamp(text: T("demo.pill"), color: Herb.violet)
        }
    }
}

extension View {
    /// Ruhige Fläche unter festen Knöpfen mit kurzem weichem Übergang nach oben (Blattkunde-D8):
    /// Inhalt läuft weich aus, statt als halbe Zeile am Knopfblock abzubrechen.
    func bottomBarBackground() -> some View {
        background {
            VStack(spacing: 0) {
                LinearGradient(colors: [Herb.sheet.opacity(0), Herb.sheet], startPoint: .top, endPoint: .bottom)
                    .frame(height: PlantResultView.fadeHeight)
                Herb.sheet
            }
            .padding(.top, -PlantResultView.fadeHeight)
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
