import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) für zwei unsichere Antworten: „Kein Tier erkannt“ und „Schon gefressen, steht nicht auf der Gift-Liste“.

/// Höchstens drei nummerierte Schritte.
struct NumberedSteps: View {
    let items: [String]
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1)").font(AppFont.text(.footnote, .semibold)).foregroundStyle(Palette.ink)
                        .frame(minWidth: size, minHeight: size)
                        .background(Palette.field, in: Circle())
                    Text(item).font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Auf dem Foto ist kein Tier zu erkennen. Ohne Warnzeichen führt die Seite zum nächsten Foto; sagen die eigenen Angaben „heute“ oder
/// „sofort“, ist das die Überschrift, und ein neues Foto ist nur noch der zweite Weg.
struct NoAnimalPage: View {
    let image: UIImage
    /// Dringlichkeit aus den eigenen Angaben, ohne Foto.
    let told: Urgency
    /// Hinweis der Auswertung zum Foto; leer = keiner.
    let hint: String
    let noteLine: String?
    let hasPoison: Bool
    let tips: [String]
    let onRetake: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    static func isUrgent(_ told: Urgency) -> Bool { told >= .today }
    private var isUrgent: Bool { Self.isUrgent(told) }

    /// Das Bild gibt nach, damit die Notfallknöpfe ohne Rollen zu sehen sind.
    static func pictureHeight(page: CGSize, isLarge: Bool) -> CGFloat {
        guard !isLarge else { return 100 }
        return min(page.width * 0.74, max(100, page.height - 465))
    }

    /// Der eigene Hinweis nennt das Zählen nicht, der feste Satz schon.
    static func text(hint: String) -> String {
        hint.isEmpty ? T("result.none.body") : hint.sentence + " " + T("result.poor.free")
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(width: geo.size.width, height: Self.pictureHeight(page: geo.size, isLarge: isLarge))
                    VStack(alignment: .leading, spacing: 14) {
                        head
                        if isUrgent || isLarge {
                            help
                            if !isUrgent { NumberedSteps(items: tips) }
                        } else {
                            NumberedSteps(items: tips)
                            help
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                    .padding(.bottom, 16)
                }
            }
        }
        .bottomAction {
            if isUrgent {
                Button(T("result.retake"), action: onRetake).buttonStyle(.secondary)
            } else {
                Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            }
        }
    }

    /// Grau heißt: keine Einschätzung. Farbe gibt es nur, wenn die eigenen Angaben eine Stufe ergeben, und dann steht sie darunter.
    private func picture(width: CGFloat, height: CGFloat) -> some View {
        Color.clear
            .frame(width: width, height: height)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(LensArc())
            .overlay { LensArc().stroke(Palette.rim, lineWidth: 12) }
            .overlay { LensArc().stroke(isUrgent ? told.color : Palette.done, lineWidth: 7) }
            .clipped()
            .accessibilityHidden(true)
    }

    private var head: some View {
        let title: String = isUrgent ? told.title : T("result.none.title")
        return VStack(alignment: .leading, spacing: 6) {
            if isUrgent { Text(T("result.none.title")).font(AppFont.small).foregroundStyle(Palette.muted) }
            Text(title).font(AppFont.title).foregroundStyle(Palette.ink)
                .wholeWords(title, isTitle: true)
                .accessibilityAddTraits(.isHeader)
            Text(isUrgent ? told.advice : Self.text(hint: hint)).font(AppFont.body).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Der Weg zum Notfall steht immer da.
    private var help: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let noteLine { Text(noteLine).font(AppFont.body).foregroundStyle(Palette.ink) }
            Text(T("result.none.emergency")).font(AppFont.strong).foregroundStyle(Palette.ink)
            EmergencyActions()
            if hasPoison { PoisonHelpRow() }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Schon gefressen und nicht auf der Liste: erst der Anruf, dann ein Spickzettel fürs Telefon aus dem, was die App schon weiß.
struct FoodCallPage: View {
    let pet: Pet?
    let species: Species
    let food: String
    let onCamera: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    /// „Bello, Hund, erwachsen, 24 kg“. Nur, was eingetragen ist.
    static func who(_ pet: Pet?, species: Species) -> String {
        guard let pet else { return T("species.\(species.rawValue)") }
        var parts: [String] = pet.name.isEmpty ? [pet.kind] : [pet.name, pet.kind]
        if pet.weightKg > 0 { parts.append(Weight.text(pet.weightKg) + " kg") }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                eaten
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("food.call.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                        .wholeWords(T("food.call.title"), isTitle: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("food.call.unknown")).font(AppFont.body).foregroundStyle(Palette.ink)
                    Text(T("food.call.risky")).font(AppFont.strong).foregroundStyle(Palette.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                EmergencyActions()
                PoisonHelpRow()
                TextSection(title: T("food.call.say")) {
                    NumberedSteps(items: [T("food.call.what", food), T("food.call.amount"), T("food.call.who", Self.who(pet, species: species))])
                }
                Text(T("food.listNote")).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 8) {
                    Button(T("food.camera"), action: onCamera).buttonStyle(SoftButtonStyle())
                    Text(T("food.sub")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(alignment: .leading, spacing: 4) {
                    VetDisclaimer()
                    SourceLink(title: T("food.source"), url: FoodSafety.sourceURL)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }

    private var eaten: some View {
        HStack(alignment: .center, spacing: 14) {
            if let pet, !typeSize.isAccessibilitySize {
                PetFace(pet: pet, diameter: 72)
                    .clipShape(Circle().inset(by: 2))
                    .overlay { SpotRing(color: Urgency.soon.color, diameter: 67, width: 4) }
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(food).font(AppFont.section).foregroundStyle(Palette.ink).lineLimit(3)
                Text(T("food.ate")).font(AppFont.small).foregroundStyle(Palette.muted)
                Text(FoodVerdict.Level.unclear.title).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
