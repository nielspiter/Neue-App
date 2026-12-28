import SwiftUI
import PhotoCore

/// Fotos der Teller, einmal entpackt und im Speicher gehalten (die Woche zeigt dieselben Bilder auf mehreren Seiten).
@MainActor
enum PlatePhotos {
    private static let cache = NSCache<NSUUID, UIImage>()

    static func image(_ plate: Plate) -> UIImage? {
        if let known = cache.object(forKey: plate.id as NSUUID) { return known }
        guard let data = plate.photo, let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: plate.id as NSUUID)
        return image
    }

    static func clear() { cache.removeAllObjects() }

    /// Quadrat um den Teller: der Kreis der Kamera, sonst die Mitte des Fotos.
    static func square(_ image: UIImage, focus: CGRect?) -> UIImage {
        let part = PlateCrop.rect(size: image.size, focus: focus)
        guard part.width > 0, part.height > 0 else { return image }
        let side = min(part.width, 1200)
        let scale = side / part.width
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            image.draw(in: CGRect(x: -part.minX * scale, y: -part.minY * scale,
                                  width: image.size.width * scale, height: image.size.height * scale))
        }
    }

    /// Mitgeliefertes Beispielfoto.
    static func sample(_ name: String) -> UIImage? {
        Bundle.main.path(forResource: name, ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    private static var ingredients: [IngredientPicture: UIImage] = [:]

    /// Zutatenbild, einmal geladen.
    static func ingredient(_ picture: IngredientPicture) -> UIImage? {
        if let known = ingredients[picture] { return known }
        guard let path = Bundle.main.path(forResource: picture.rawValue, ofType: picture.fileType),
              let image = UIImage(contentsOfFile: path) else { return nil }
        ingredients[picture] = image
        return image
    }

    private static var foods: [String: UIImage] = [:]

    /// Kleines Foto eines Lebensmittels aus der festen Liste; `nil`, wenn es keines gibt, auf dem genau dieses Essen zu sehen ist.
    static func food(_ id: String) -> UIImage? {
        if let known = foods[id] { return known }
        guard let photo = FoodPhoto.of(id),
              let path = Bundle.main.path(forResource: photo.file, ofType: photo.type),
              let image = UIImage(contentsOfFile: path) else { return nil }
        let shown = photo.part.map { square(image, focus: $0) } ?? image
        foods[id] = shown
        return shown
    }
}

enum PlateCrop {
    /// Quadratischer Ausschnitt in Bildpunkten. `focus` in Anteilen (0 bis 1); ohne Angabe die Bildmitte.
    static func rect(size: CGSize, focus: CGRect?) -> CGRect {
        var side = min(size.width, size.height)
        var center = CGPoint(x: size.width / 2, y: size.height / 2)
        if let focus, focus.width > 0, focus.height > 0 {
            side = min(side, max(focus.width * size.width, focus.height * size.height))
            center = CGPoint(x: focus.midX * size.width, y: focus.midY * size.height)
        }
        let x = min(max(center.x - side / 2, 0), size.width - side)
        let y = min(max(center.y - side / 2, 0), size.height - side)
        return CGRect(x: x, y: y, width: side, height: side)
    }
}

/// Eine Woche als Teller: Stand, Felder und die Fotos darin.
@MainActor
struct WeekPlate {
    let week: WeekStatus
    let fields: [Nutrient: PlateField]
    let pictures: [Nutrient: UIImage]
    let motifs: [Nutrient: FieldMotif]

    init(plates: [Plate], logs: [SupplementLog], targets: NutrientTargets, weekOf day: Date = AppClock.now) {
        let week = WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targets, weekOf: day)
        let meals = plates.meals
        let covered = Set(Supplement.allCases.filter { !Self.doses($0, in: week, logs: logs, targets: targets).isEmpty }.map(\.covers))
        let fields = PlateFill.week(week, meals: meals, covered: covered)
        var pictures: [Nutrient: UIImage] = [:]
        for (nutrient, field) in fields {
            guard case .photo(let id) = field.source, let plate = plates.first(where: { $0.id == id }) else { continue }
            pictures[nutrient] = PlatePhotos.image(plate)
        }
        var motifs: [Nutrient: FieldMotif] = [:]
        for (nutrient, field) in fields where field.level > 0 && field.source == .own {
            if covered.contains(nutrient) {
                motifs[nutrient] = FieldMotif.supplement(for: nutrient)
                continue
            }
            guard let share = PlateFill.share(of: nutrient, field: field, week: week, meals: meals),
                  let plate = plates.first(where: { $0.id == share.meal.id }) else { continue }
            motifs[nutrient] = plate.motif(nutrient)
        }
        self.week = week
        self.fields = fields
        self.pictures = pictures
        self.motifs = motifs
    }

    var levels: [Nutrient: Int] { fields.mapValues(\.level) }

    /// Noch gar nichts auf dem Teller.
    var isBlank: Bool { fields.values.allSatisfy { $0.level == 0 } }

    var words: [Nutrient: String] { fields.mapValues(\.word) }

    /// Was hinter einem Feld steckt: die abgehakte Ergänzung oder die Mahlzeit mit ihrem Beitrag.
    func story(_ nutrient: Nutrient, plates: [Plate], logs: [SupplementLog], targets: NutrientTargets) -> FieldStory? {
        for supplement in Supplement.allCases where supplement.covers == nutrient {
            let taken = Self.doses(supplement, in: week, logs: logs, targets: targets)
            if !taken.isEmpty { return .supplement(supplement, times: taken.count) }
        }
        guard let share = PlateFill.share(of: nutrient, field: fields[nutrient] ?? .empty, week: week, meals: plates.meals),
              let plate = plates.first(where: { $0.id == share.meal.id }) else { return nil }
        return .meal(plate, times: share.times)
    }

    /// Größte Lücke zuerst.
    var order: [Nutrient] {
        week.coverage.sorted { $0.ratio == $1.ratio ? $0.nutrient.rawValue < $1.nutrient.rawValue : $0.ratio < $1.ratio }.map(\.nutrient)
    }

    func view(radius: CGFloat, gap: CGFloat = 5, plus: Set<Nutrient> = [], plusRadius: CGFloat = 17, plusAt: CGFloat = 0.6,
              marked: Nutrient? = nil, outlined: Set<Nutrient> = [], onTap: ((Nutrient) -> Void)? = nil) -> PlateView {
        PlateView(radius: radius, fields: fields, pictures: pictures, motifs: motifs, gap: gap, plus: plus, plusRadius: plusRadius,
                  plusAt: plusAt, marked: marked, outlined: outlined, words: words, onTap: onTap)
    }

    /// Einnahmen, die in dieser Woche gelten: auch eine Wochendosis vom Ende der Vorwoche.
    private static func doses(_ supplement: Supplement, in week: WeekStatus, logs: [SupplementLog], targets: NutrientTargets) -> [SupplementLog] {
        let calendar = Calendar.current
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.weekStart) }
        return logs.filter { log in
            log.supplement == supplement && days.contains {
                SupplementCover.covers(dose: log.date, supplement: supplement, day: $0, targets: targets, calendar: calendar)
            }
        }
    }

    /// Einnahmen, die an diesem Tag gelten.
    static func active(_ supplement: Supplement, on day: Date, logs: [SupplementLog], targets: NutrientTargets) -> [SupplementLog] {
        logs.filter { $0.supplement == supplement && SupplementCover.covers(dose: $0.date, supplement: supplement, day: day, targets: targets) }
    }

    /// Welche Nährstoffe an diesem Tag durch abgehakte Ergänzungen gedeckt sind (B12 auch durch die Wochendosis).
    static func covered(on day: Date, logs: [SupplementLog], targets: NutrientTargets) -> Set<Nutrient> {
        Set(Supplement.allCases.filter { !active($0, on: day, logs: logs, targets: targets).isEmpty }.map(\.covers))
    }

    static func coveredToday(logs: [SupplementLog], targets: NutrientTargets) -> Set<Nutrient> {
        covered(on: AppClock.now, logs: logs, targets: targets)
    }
}

/// Woher der Stand eines Felds kommt.
enum FieldStory {
    case meal(Plate, times: Int)
    case supplement(Supplement, times: Int)
}

/// Zeile zum angetippten Feld: Mahlzeit und ihr Beitrag oder die abgehakte Ergänzung.
struct FieldStoryRow: View {
    @Environment(TargetsStore.self) private var targetsStore
    let nutrient: Nutrient
    let story: FieldStory

    var body: some View {
        HStack(spacing: 12) {
            switch story {
            case .meal(let plate, let times):
                PlateThumb(plate: plate, size: 52)
                RowText(title: plate.name, detail: detail(plate, times: times))
            case .supplement(let supplement, let times):
                CheckDot(on: true).frame(width: 52)
                RowText(title: supplement.title, detail: T(times == 1 ? "field.ticked.once" : "field.ticked", times))
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Beitrag und Herkunft in einem Absatz.
    private func detail(_ plate: Plate, times: Int) -> String {
        let amount = T(times == 1 ? "field.once" : "field.times", share(plate), times)
        return amount + ". " + origin(plate) + "."
    }

    /// Woher die Angabe kommt: erkannt, angenommen oder selbst eingetragen. Auf dem Teller selbst steht das nicht.
    private func origin(_ plate: Plate) -> String {
        if plate.source == "table" { return T("field.source.table") }
        if PlateFill.isInvisible(nutrient) { return T("field.source.unseen") }
        return T("field.source.photo") + ", " + Certainty.from(plate.confidence).label
    }

    /// Eine Menge nur, wo sie sich schätzen lässt (Protein, Eisen) oder aus der Tabelle stammt, sonst ein Wort.
    private func share(_ plate: Plate) -> String {
        let amount = plate.amounts[nutrient]
        if nutrient.photoEstimable || plate.source == "table" {
            return nutrient.shown(amount, source: plate.source, confidence: plate.confidence) + " " + nutrient.inSentence
        }
        if nutrient == .iodine, plate.seaweed { return T("row.unclear", nutrient.inSentence) }
        switch NutrientInsight.level(for: amount / max(targetsStore.current.daily[nutrient], 0.0001)) {
        case .much: return T("row.much", nutrient.inSentence)
        case .some: return T("row.some", nutrient.inSentence)
        case .little: return T("row.little", nutrient.inSentence)
        case .unclear: return T("row.unclear", nutrient.inSentence)
        }
    }
}

/// Zeitraum einer Woche, z. B. „11.–17. Januar“.
enum WeekLabel {
    static func range(from start: Date, wide: Bool = false) -> String {
        let end = Calendar.current.date(byAdding: .day, value: 6, to: start) ?? start
        // Über Silvester schriebe das System beide Jahre dazu; in der App reichen Tag und Monat.
        if !Calendar.current.isDate(start, equalTo: end, toGranularity: .year) {
            let day = Date.FormatStyle().day().month(wide ? .wide : .abbreviated)
            return start.formatted(day) + " – " + end.formatted(day)
        }
        let style = Date.IntervalFormatStyle().day().month(wide ? .wide : .abbreviated)
        return (start..<max(end, start.addingTimeInterval(1))).formatted(style)
    }
}

/// Rundes Vorschaubild eines Tellers; ohne Foto die Zutat, sonst ein Besteck-Zeichen.
struct PlateThumb: View {
    let plate: Plate
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let image = PlatePhotos.image(plate) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Gruen.tray.overlay { withoutPhoto }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var withoutPhoto: some View {
        if let picture = plate.thumbPicture, let image = PlatePhotos.ingredient(picture) {
            Image(uiImage: image).resizable().scaledToFit().padding(picture.isSingle ? size * 0.14 : 0)
        } else {
            Image(systemName: "fork.knife").font(.system(size: size * 0.36, weight: .medium)).foregroundStyle(Gruen.ink)
        }
    }
}

/// Rundes Foto eines Lebensmittels in Einkauf und Nährstoffblatt. Ohne passendes Foto steht nur der Text da.
struct FoodThumb: View {
    let id: String
    var size: CGFloat = 40

    var body: some View {
        if let image = PlatePhotos.food(id) {
            let isSingle = FoodPhoto.of(id)?.part == nil
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .padding(isSingle ? size * 0.12 : 0)
                .frame(width: size, height: size)
                .background(Gruen.soft)
                .clipShape(Circle())
                .accessibilityHidden(true)
        }
    }
}

/// Zeile eines Tellers: Foto, Name, Uhrzeit und der stärkste Nährstoff in Worten.
struct PlateRow: View {
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(\.dynamicTypeSize) private var typeSize
    let plate: Plate

    private var detail: String {
        let time = plate.date.formatted(date: .omitted, time: .shortened)
        let parts = [time, PlateStory.strongest(plate.amounts, targets: targetsStore.current),
                     plate.confidence == "low" ? T("row.uncertain") : nil]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }

    var body: some View {
        HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
            PlateThumb(plate: plate, size: typeSize.isAccessibilitySize ? 60 : 44)
            VStack(alignment: .leading, spacing: 1) {
                RowText(title: plate.name, detail: detail)
                if plate.needsVeganCheck {
                    Label(VeganStatus.label(plate.veganStatus, source: plate.source), systemImage: "exclamationmark.triangle")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Gruen.ink)
                }
            }
            Spacer(minLength: 8)
            if !typeSize.isAccessibilitySize {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Gruen.mute).accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Ruhiger Hinweis auf zartem Grund; `strong` mit Rand, wenn es um Vorsicht geht.
struct NoteCard: View {
    let text: String
    var strong = false

    init(_ text: String, strong: Bool = false) {
        self.text = text
        self.strong = strong
    }

    var body: some View {
        Text(text)
            .foregroundStyle(Gruen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                if strong { RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Gruen.ink, lineWidth: 1.5) }
            }
    }
}

/// Vorsicht bei Jod, Eisen und in der Schwangerschaft. Leer, wenn es nichts zu sagen gibt.
enum CareNotes {
    static func week(_ week: WeekStatus, targets: NutrientTargets) -> [String] {
        var out: [String] = []
        if week.hasSeaweed { out.append(T("care.seaweed")) } else if week.highIodine { out.append(T("care.iodine")) }
        if week.highIron { out.append(T("care.iron")) }
        if targets.stage != nil { out.append(T("care.pregnant")) }
        return out
    }

    static func meal(_ amounts: NutrientAmounts, seaweed: Bool, targets: NutrientTargets) -> [String] {
        var out: [String] = []
        if seaweed { out.append(T("care.seaweed")) } else if amounts.iodine >= SafetyLimit.iodine { out.append(T("care.iodine")) }
        if amounts.iron > SafetyLimit.iron { out.append(T("care.iron")) }
        if targets.stage != nil { out.append(T("care.pregnant")) }
        return out
    }
}
