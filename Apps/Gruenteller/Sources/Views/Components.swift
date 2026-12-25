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

    init(plates: [Plate], logs: [SupplementLog], targets: NutrientTargets, weekOf day: Date = AppClock.now) {
        let week = WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targets, weekOf: day)
        let end = Calendar.current.date(byAdding: .day, value: 7, to: week.weekStart) ?? week.weekStart
        let covered = Set(logs.filter { $0.date >= week.weekStart && $0.date < end }.compactMap { $0.supplement?.covers })
        let fields = PlateFill.week(week, meals: plates.meals, covered: covered)
        var pictures: [Nutrient: UIImage] = [:]
        for (nutrient, field) in fields {
            guard case .photo(let id) = field.source, let plate = plates.first(where: { $0.id == id }) else { continue }
            pictures[nutrient] = PlatePhotos.image(plate)
        }
        self.week = week
        self.fields = fields
        self.pictures = pictures
    }

    var levels: [Nutrient: Int] { fields.mapValues(\.level) }

    /// „gut erfasst“, „etwas erfasst“, „noch Platz“.
    var words: [Nutrient: String] {
        Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { ($0, (week.coverage(for: $0)?.light ?? .empty).label) })
    }

    /// Dasselbe kurz, am Teller: „gut“, „etwas“, „noch Platz“.
    var shortWords: [Nutrient: String] {
        levels.mapValues { T($0 == 2 ? "light.short.full" : $0 == 1 ? "light.short.some" : "light.red") }
    }

    /// Was hinter einem Feld steckt: die abgehakte Ergänzung oder die Mahlzeit mit ihrem Beitrag.
    func story(_ nutrient: Nutrient, plates: [Plate], logs: [SupplementLog]) -> FieldStory? {
        let end = Calendar.current.date(byAdding: .day, value: 7, to: week.weekStart) ?? week.weekStart
        let taken = logs.filter { $0.date >= week.weekStart && $0.date < end && $0.supplement?.covers == nutrient }
        if let supplement = taken.first?.supplement { return .supplement(supplement, times: taken.count) }
        guard let share = PlateFill.share(of: nutrient, field: fields[nutrient] ?? .empty, week: week, meals: plates.meals),
              let plate = plates.first(where: { $0.id == share.meal.id }) else { return nil }
        return .meal(plate, times: share.times)
    }

    /// Größte Lücke zuerst.
    var order: [Nutrient] {
        week.coverage.sorted { $0.ratio == $1.ratio ? $0.nutrient.rawValue < $1.nutrient.rawValue : $0.ratio < $1.ratio }.map(\.nutrient)
    }

    func view(radius: CGFloat, gap: CGFloat = 5, plus: Set<Nutrient> = [], plusRadius: CGFloat = 17, plusAt: CGFloat = 0.6,
              marked: Nutrient? = nil, onTap: ((Nutrient) -> Void)? = nil) -> PlateView {
        PlateView(radius: radius, fields: fields, pictures: pictures, gap: gap, plus: plus, plusRadius: plusRadius, plusAt: plusAt,
                  marked: marked, words: words, onTap: onTap)
    }

    /// Welche Nährstoffe heute durch abgehakte Ergänzungen gedeckt sind (B12 auch durch die Wochendosis).
    static func coveredToday(logs: [SupplementLog], targets: NutrientTargets) -> Set<Nutrient> {
        let calendar = Calendar.current
        var out: Set<Nutrient> = []
        for log in logs {
            guard let supplement = log.supplement else { continue }
            let weekly = supplement == .b12 && targets.b12Weekly
                && calendar.isDate(log.date, equalTo: AppClock.now, toGranularity: .weekOfYear)
            if weekly || AppClock.isToday(log.date) { out.insert(supplement.covers) }
        }
        return out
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
                RowText(title: plate.name, detail: T(times == 1 ? "field.once" : "field.times", share(plate), times))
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

    /// Eine Menge nur, wo sie sich schätzen lässt (Protein, Eisen) oder aus der Tabelle stammt, sonst ein Wort.
    private func share(_ plate: Plate) -> String {
        let amount = plate.amounts[nutrient]
        if nutrient.photoEstimable || plate.source == "table" {
            return nutrient.shown(amount, source: plate.source, confidence: plate.confidence) + " " + nutrient.inSentence
        }
        switch NutrientInsight.level(for: amount / max(targetsStore.current.daily[nutrient], 0.0001)) {
        case .much: return T("row.much", nutrient.inSentence)
        case .some: return T("row.some", nutrient.inSentence)
        case .little: return T("row.little", nutrient.inSentence)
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

/// Erklärung der Füllungen: Foto = geschätzt, Grün = selbst angegeben, kleines Stück = erst etwas erfasst.
struct PlateLegend: View {
    let sample: UIImage?

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 6) {
                Group {
                    if let sample {
                        Image(uiImage: sample).resizable().scaledToFill()
                    } else {
                        Gruen.quiet
                    }
                }
                .frame(width: 14, height: 14)
                .clipShape(Circle())
                Text(T("plate.legend.photo"))
            }
            HStack(spacing: 6) {
                Circle().fill(Gruen.field).overlay(Circle().strokeBorder(Gruen.green, lineWidth: 1)).frame(width: 14, height: 14)
                Text(T("plate.legend.green"))
            }
            HStack(spacing: 5) {
                ZStack {
                    PlateWedge(index: 0, gap: 0.5, corner: 2).fill(Gruen.hole)
                    PlateWedge(index: 0, reach: 0.64, gap: 0.5, corner: 1.5).fill(Gruen.mute)
                }
                .frame(width: 32, height: 32)
                .frame(width: 18, height: 16, alignment: .top)
                Text(T("plate.legend.half"))
            }
        }
        .font(.footnote)
        .foregroundStyle(Gruen.mute)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Rundes Vorschaubild eines Tellers; ohne Foto ein grüner Kreis mit Haken (selbst eingetragen).
struct PlateThumb: View {
    let plate: Plate
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let image = PlatePhotos.image(plate) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Gruen.field.overlay {
                    Image(systemName: "checkmark").font(.system(size: size * 0.36, weight: .semibold)).foregroundStyle(Gruen.onField)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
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
                if plate.veganStatus != "vegan" {
                    Label(T(plate.veganStatus == "not_vegan" ? "vegan.not" : "vegan.unsure"), systemImage: "exclamationmark.triangle")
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
