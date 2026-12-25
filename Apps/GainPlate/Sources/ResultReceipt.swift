import Foundation

// Foto-Ergebnis nach dem Gegenlesen Aufgaben-2 (Abschnitt 4): eine Hauptzahl mit „ca.“, bezogen auf den gewählten
// Anteil; „Weiß ich nicht“ nennt die Annahme in Worten; nach der Buchung ein kurzer Beleg (Platz, Anteil, Wert) statt
// des verblassten Formulars. Fest ist die Buchung, nicht die Genauigkeit des Fotos: Der Wert behält „ca.“
// (Messlatte 38a, Klarstellung des Prüfers). Reine Texte, getestet (`ResultReceiptTests`).
enum ResultWording {
    /// „Für deine gewählte Hälfte“, „Für den ganzen Teller“, „Für deine gewählte Menge (1½ ×)“.
    static func prefix(eaten: EatenShare, portion: Double) -> String {
        switch eaten {
        case .all: return T("astra2.res.forAll")
        case .threeQuarters: return T("astra2.res.forAmount", PortionScale.label(eaten.factor))
        case .half: return T("astra2.res.forHalf")
        case .custom: return T("astra2.res.forAmount", PortionScale.label(portion))
        }
    }

    /// „Für deine gewählte Hälfte: ca. 400 kcal“ (eine Zeile, auch zum Vorlesen).
    static func mainLine(eaten: EatenShare, portion: Double, kcal: Double) -> String {
        T("astra2.res.line", prefix(eaten: eaten, portion: portion), ApproxDisplay.kcalText(kcal))
    }

    /// Annahme bei „Weiß ich nicht“, in Worten: was tatsächlich gerechnet wird.
    static func assumption(for question: PlateQuestion) -> String? {
        switch question {
        case .fat: return T("astra2.res.assume.fat")
        case .portion: return T("astra2.res.assume.portion")
        case .plate: return T("astra2.res.assume.plate")
        case .none: return nil
        }
    }

    /// Anteil im Beleg: „Hälfte des servierten Tellers“, „Ganzer servierter Teller“ oder die gewählte Menge.
    static func shareText(eaten: EatenShare, portion: Double) -> String {
        switch eaten {
        case .all: return T("astra2.res.share.all")
        case .threeQuarters: return T("result.portion.of", PortionScale.label(eaten.factor))
        case .half: return T("astra2.res.share.half")
        case .custom: return T("result.portion.of", PortionScale.label(portion))
        }
    }

    /// Wert im Beleg: immer mit „ca.“, auch nach der Buchung (Messlatte 38a).
    static func receiptValue(kcal: Double) -> String { ApproxDisplay.kcalText(kcal) }

    /// Statuszeile oben nach der Buchung. Stufe 2 (DA-0028, „ca.“ höchstens einmal je Bildschirm): der Beleg darunter
    /// trägt schon das „ca.“ am Wert, darum steht in der Statuszeile nur der Platz. Stufe 1 bleibt wie bisher.
    static func savedStatusKey(showsNumbers: Bool, stage2: Bool) -> String {
        showsNumbers && !stage2 ? "astra1.result.loggedInKcal" : "astra1.result.loggedIn"
    }

    /// Herkunft einer gebuchten Foto-Schätzung, nie „bestätigt“.
    static var bookedOrigin: String { T("gp2.origin.photo") }
}

/// Nach Buchen oder Berichtigen (Gegenlesen Aufgaben-2, Anmutung Rang 1): die ganze Zielzeile in den freien
/// Sichtbereich rollen, oberhalb der Buchungsleiste mit „Rückgängig“. Reine Regeln, getestet.
enum DiaryScrollRule {
    /// Ziel im oberen Drittel: Die Leiste unten (Eintragen, „Rückgängig“) verdeckt die Zeile so nie.
    static let anchorY: CGFloat = 0.3

    /// Platz unter der Liste, solange die Leiste mit „Rückgängig“ steht (Höhe der Leiste plus Abstand).
    static func bottomMargin(undoBarShown: Bool) -> CGFloat { undoBarShown ? 96 : 0 }

    /// Erste hervorgehobene Zeile des Tags (nach Uhrzeit) oder `nil`.
    static func target(highlighted: Set<UUID>, dayMeals: [Meal]) -> Meal? {
        guard !highlighted.isEmpty else { return nil }
        let sorted: [Meal] = dayMeals.sorted { $0.date < $1.date }
        return sorted.first { highlighted.contains($0.id) }
    }

    /// Steht die Zeile hinter „weitere anzeigen“? Dann wird der Platz vorher aufgeklappt.
    static func needsExpand(_ meal: Meal, slotMeals: [Meal], visiblePerSlot: Int) -> Bool {
        let sorted: [Meal] = slotMeals.sorted { $0.date < $1.date }
        guard let index = sorted.firstIndex(where: { $0.id == meal.id }) else { return false }
        return index >= visiblePerSlot
    }
}
