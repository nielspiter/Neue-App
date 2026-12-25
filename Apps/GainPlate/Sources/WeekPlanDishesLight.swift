import Foundation

/// Restliste Nr. 17 (Paket P3): weitere leichtere Gerichte für den Wochenplan beim Abnehmen, damit je Ziel mindestens
/// 40 Gerichte zur Wahl stehen (Halten nutzt die übrigen Gerichte der Liste). Gleiches Muster wie die ersten zwölf
/// leichten Gerichte in `WeekPlan.swift`: Werte aus den Zutaten (je 100 g aus `Resources/Ingredients.json`, USDA
/// FoodData Central, nachgerechnet mit `tools/dish_values.py`), gerundet; jedes Gericht 350 bis 600 kcal, Eiweiß mindestens 20 % und Fett höchstens
/// 40 % der Energie. Die Spannen je Mahlzeit bleiben so, dass die Abnehm-Tage ihr Ziel genau treffen (Frühstück, Mittag
/// und Abend zusammen höchstens 1600 kcal, alle vier zusammen mindestens 1749 kcal).
extension PlanDish {
    static let leanMore: [PlanDish] = [
        // Frühstück
        PlanDish(id: "leanporridge", slot: .breakfast, kcal: 367, protein: 19, carbs: 53, fat: 10, ingredients: [
            .init(id: "oats", grams: 55), .init(id: "soydrink", grams: 360), .init(id: "berries", grams: 125)], easy: true, lean: true),
        PlanDish(id: "leancottagebread", slot: .breakfast, kcal: 407, protein: 29, carbs: 51, fat: 10, ingredients: [
            .init(id: "bread", grams: 90), .init(id: "cottagecheese", grams: 150), .init(id: "cucumber", grams: 100), .init(id: "tomatoes", grams: 100)], easy: false, lean: true),
        PlanDish(id: "leanturkeybread", slot: .breakfast, kcal: 402, protein: 30, carbs: 63, fat: 5, ingredients: [
            .init(id: "bread", grams: 90), .init(id: "turkey", grams: 70), .init(id: "cucumber", grams: 100), .init(id: "tomatoes", grams: 100), .init(id: "apple", grams: 120)], easy: false, lean: true),
        PlanDish(id: "leanomelette", slot: .breakfast, kcal: 405, protein: 29, carbs: 38, fat: 17, ingredients: [
            .init(id: "eggs", grams: 110), .init(id: "mushrooms", grams: 100), .init(id: "spinach", grams: 100), .init(id: "bread", grams: 70), .init(id: "oil", grams: 3)], easy: true, lean: true),
        PlanDish(id: "leanquarkbanana", slot: .breakfast, kcal: 404, protein: 28, carbs: 67, fat: 4, ingredients: [
            .init(id: "quark", grams: 200), .init(id: "banana", grams: 100), .init(id: "oats", grams: 45)], easy: true, lean: true),
        PlanDish(id: "leantofuscramble", slot: .breakfast, kcal: 402, protein: 37, carbs: 37, fat: 15, ingredients: [
            .init(id: "tofu", grams: 150), .init(id: "tomatoes", grams: 100), .init(id: "mushrooms", grams: 100), .init(id: "onions", grams: 50), .init(id: "bread", grams: 50)], easy: false, lean: true),
        PlanDish(id: "leansalmonbread", slot: .breakfast, kcal: 402, protein: 28, carbs: 46, fat: 12, ingredients: [
            .init(id: "bread", grams: 90), .init(id: "salmon", grams: 50), .init(id: "cucumber", grams: 150), .init(id: "cottagecheese", grams: 50)], easy: false, lean: true),
        PlanDish(id: "leaneggwrap", slot: .breakfast, kcal: 396, protein: 30, carbs: 40, fat: 13, ingredients: [
            .init(id: "wraps", grams: 64), .init(id: "eggs", grams: 55), .init(id: "turkey", grams: 40), .init(id: "tomatoes", grams: 80), .init(id: "spinach", grams: 80), .init(id: "cottagecheese", grams: 50)], easy: false, lean: true),
        // Mittag
        PlanDish(id: "leanturkeypasta", slot: .lunch, kcal: 551, protein: 43, carbs: 75, fat: 9, ingredients: [
            .init(id: "pasta", grams: 80), .init(id: "turkey", grams: 120), .init(id: "tomatosauce", grams: 200), .init(id: "zucchini", grams: 150), .init(id: "oil", grams: 5)], easy: true, lean: true),
        PlanDish(id: "leanbeanchili", slot: .lunch, kcal: 570, protein: 30, carbs: 110, fat: 4, ingredients: [
            .init(id: "beans", grams: 200), .init(id: "lentils", grams: 30), .init(id: "tomatosauce", grams: 200), .init(id: "peppers", grams: 150), .init(id: "onions", grams: 50), .init(id: "rice", grams: 30)], easy: true, lean: true),
        PlanDish(id: "leancodpotato", slot: .lunch, kcal: 566, protein: 44, carbs: 73, fat: 12, ingredients: [
            .init(id: "cod", grams: 180), .init(id: "potatoes", grams: 330), .init(id: "spinach", grams: 150), .init(id: "carrots", grams: 100), .init(id: "oil", grams: 10)], easy: true, lean: true),
        PlanDish(id: "leanlentilsalad", slot: .lunch, kcal: 582, protein: 31, carbs: 91, fat: 13, ingredients: [
            .init(id: "lentils", grams: 90), .init(id: "cucumber", grams: 150), .init(id: "tomatoes", grams: 150), .init(id: "peppers", grams: 100), .init(id: "oil", grams: 10), .init(id: "bread", grams: 40)], easy: false, lean: true),
        PlanDish(id: "leanchickenwraps", slot: .lunch, kcal: 572, protein: 36, carbs: 75, fat: 14, ingredients: [
            .init(id: "wraps", grams: 128), .init(id: "chicken", grams: 100), .init(id: "peppers", grams: 100), .init(id: "cucumber", grams: 100), .init(id: "yoghurt", grams: 50)], easy: false, lean: true),
        PlanDish(id: "leanpotatosalad", slot: .lunch, kcal: 559, protein: 31, carbs: 77, fat: 15, ingredients: [
            .init(id: "potatoes", grams: 350), .init(id: "eggs", grams: 110), .init(id: "cucumber", grams: 150), .init(id: "yoghurt", grams: 100), .init(id: "skyr", grams: 50), .init(id: "onions", grams: 30)], easy: false, lean: true),
        PlanDish(id: "leantofuveg", slot: .lunch, kcal: 589, protein: 36, carbs: 76, fat: 19, ingredients: [
            .init(id: "tofu", grams: 150), .init(id: "rice", grams: 65), .init(id: "broccoli", grams: 150), .init(id: "carrots", grams: 100), .init(id: "oil", grams: 5)], easy: false, lean: true),
        PlanDish(id: "leanturkeycurry", slot: .lunch, kcal: 548, protein: 41, carbs: 71, fat: 11, ingredients: [
            .init(id: "turkey", grams: 130), .init(id: "rice", grams: 70), .init(id: "zucchini", grams: 150), .init(id: "peppers", grams: 100), .init(id: "yoghurt", grams: 80), .init(id: "oil", grams: 5)], easy: true, lean: true),
        // Abend
        PlanDish(id: "leanturkeypan", slot: .dinner, kcal: 542, protein: 45, carbs: 67, fat: 11, ingredients: [
            .init(id: "turkey", grams: 150), .init(id: "potatoes", grams: 320), .init(id: "zucchini", grams: 200), .init(id: "onions", grams: 50), .init(id: "oil", grams: 8)], easy: false, lean: true),
        PlanDish(id: "leanmushroompasta", slot: .dinner, kcal: 537, protein: 33, carbs: 89, fat: 7, ingredients: [
            .init(id: "pasta", grams: 95), .init(id: "mushrooms", grams: 200), .init(id: "spinach", grams: 100), .init(id: "cottagecheese", grams: 100), .init(id: "onions", grams: 50)], easy: true, lean: true),
        PlanDish(id: "leanfishcurry", slot: .dinner, kcal: 545, protein: 42, carbs: 79, fat: 8, ingredients: [
            .init(id: "cod", grams: 160), .init(id: "rice", grams: 70), .init(id: "spinach", grams: 200), .init(id: "tomatosauce", grams: 150), .init(id: "onions", grams: 80), .init(id: "oil", grams: 5)], easy: true, lean: true),
        PlanDish(id: "leanlentilbolo", slot: .dinner, kcal: 541, protein: 28, carbs: 107, fat: 2, ingredients: [
            .init(id: "pasta", grams: 50), .init(id: "lentils", grams: 70), .init(id: "tomatosauce", grams: 200), .init(id: "carrots", grams: 100), .init(id: "onions", grams: 50)], easy: true, lean: true),
        PlanDish(id: "leanchickensalad", slot: .dinner, kcal: 534, protein: 43, carbs: 54, fat: 17, ingredients: [
            .init(id: "chicken", grams: 130), .init(id: "cucumber", grams: 150), .init(id: "tomatoes", grams: 150), .init(id: "peppers", grams: 100), .init(id: "oil", grams: 10), .init(id: "bread", grams: 85)], easy: false, lean: true),
        PlanDish(id: "leanbakedpotato", slot: .dinner, kcal: 543, protein: 34, carbs: 87, fat: 8, ingredients: [
            .init(id: "potatoes", grams: 400), .init(id: "cottagecheese", grams: 150), .init(id: "broccoli", grams: 150), .init(id: "skyr", grams: 50)], easy: true, lean: true),
        PlanDish(id: "leantofuzucchini", slot: .dinner, kcal: 581, protein: 36, carbs: 74, fat: 20, ingredients: [
            .init(id: "tofu", grams: 150), .init(id: "rice", grams: 60), .init(id: "zucchini", grams: 200), .init(id: "tomatosauce", grams: 200), .init(id: "onions", grams: 50), .init(id: "oil", grams: 5)], easy: true, lean: true),
        PlanDish(id: "leanshakshuka", slot: .dinner, kcal: 557, protein: 36, carbs: 62, fat: 20, ingredients: [
            .init(id: "eggs", grams: 165), .init(id: "tomatosauce", grams: 250), .init(id: "peppers", grams: 150), .init(id: "onions", grams: 50), .init(id: "bread", grams: 80)], easy: true, lean: true),
        // Zwischendurch
        PlanDish(id: "leancottageveg", slot: .snack, kcal: 371, protein: 30, carbs: 40, fat: 11, ingredients: [
            .init(id: "cottagecheese", grams: 200), .init(id: "cucumber", grams: 150), .init(id: "peppers", grams: 100), .init(id: "bread", grams: 50)], easy: false, lean: true),
        PlanDish(id: "leanskyrshake", slot: .snack, kcal: 379, protein: 29, carbs: 54, fat: 7, ingredients: [
            .init(id: "skyr", grams: 250), .init(id: "banana", grams: 100), .init(id: "berries", grams: 100), .init(id: "oats", grams: 20)], easy: true, lean: true),
        PlanDish(id: "leansoyshake", slot: .snack, kcal: 368, protein: 20, carbs: 52, fat: 10, ingredients: [
            .init(id: "soydrink", grams: 500), .init(id: "banana", grams: 100), .init(id: "oats", grams: 30)], easy: true, lean: true),
        PlanDish(id: "leaneggsbread", slot: .snack, kcal: 376, protein: 25, carbs: 40, fat: 13, ingredients: [
            .init(id: "eggs", grams: 110), .init(id: "bread", grams: 70), .init(id: "tomatoes", grams: 150), .init(id: "cucumber", grams: 100)], easy: false, lean: true),
        PlanDish(id: "leantunabread", slot: .snack, kcal: 389, protein: 39, carbs: 46, fat: 6, ingredients: [
            .init(id: "tuna", grams: 100), .init(id: "bread", grams: 80), .init(id: "cucumber", grams: 150), .init(id: "yoghurt", grams: 50), .init(id: "tomatoes", grams: 100)], easy: false, lean: true),
        PlanDish(id: "leanchickpeasnack", slot: .snack, kcal: 525, protein: 34, carbs: 73, fat: 14, ingredients: [
            .init(id: "chickpeas", grams: 200), .init(id: "carrots", grams: 200), .init(id: "cucumber", grams: 150), .init(id: "tofu", grams: 100)], easy: false, lean: true),
        PlanDish(id: "leanbeansalad", slot: .snack, kcal: 417, protein: 24, carbs: 75, fat: 4, ingredients: [
            .init(id: "beans", grams: 200), .init(id: "peppers", grams: 100), .init(id: "onions", grams: 30), .init(id: "tomatoes", grams: 100), .init(id: "bread", grams: 45)], easy: false, lean: true),
        PlanDish(id: "leanturkeysandwich", slot: .snack, kcal: 378, protein: 36, carbs: 45, fat: 6, ingredients: [
            .init(id: "bread", grams: 85), .init(id: "turkey", grams: 80), .init(id: "cottagecheese", grams: 40), .init(id: "tomatoes", grams: 100), .init(id: "cucumber", grams: 100)], easy: false, lean: true)
    ]

    /// Günstig unter den neuen leichten Gerichten (ohne Pute, Hähnchen, Fisch, Lachs und Tofu).
    static let leanMoreCheapIDs: Set<String> = [
        "leanporridge", "leancottagebread", "leanomelette", "leanquarkbanana", "leanbeanchili", "leanlentilsalad",
        "leanpotatosalad", "leanmushroompasta", "leanlentilbolo", "leanbakedpotato", "leanshakshuka",
        "leancottageveg", "leanskyrshake", "leansoyshake", "leaneggsbread", "leantunabread", "leanchickpeasnack",
        "leanbeansalad"
    ]

    /// Ungefähre Zubereitungszeit in Minuten.
    static let leanMoreMinutes: [String: Int] = [
        "leanporridge": 10, "leancottagebread": 5, "leanturkeybread": 5, "leanomelette": 15, "leanquarkbanana": 3,
        "leantofuscramble": 15, "leansalmonbread": 5, "leaneggwrap": 15, "leanturkeypasta": 25, "leanbeanchili": 30,
        "leancodpotato": 30, "leanlentilsalad": 30, "leanchickenwraps": 20, "leanpotatosalad": 30, "leantofuveg": 25,
        "leanturkeycurry": 25, "leanturkeypan": 25, "leanmushroompasta": 20, "leanfishcurry": 25,
        "leanlentilbolo": 30, "leanchickensalad": 20, "leanbakedpotato": 45, "leantofuzucchini": 25,
        "leanshakshuka": 20, "leancottageveg": 5, "leanskyrshake": 3, "leansoyshake": 3, "leaneggsbread": 12,
        "leantunabread": 5, "leanchickpeasnack": 30, "leanbeansalad": 10, "leanturkeysandwich": 5
    ]

    /// Anzahl der Zubereitungsschritte (3 bis 5).
    static let leanMoreStepCounts: [String: Int] = [
        "leanporridge": 3, "leancottagebread": 3, "leanturkeybread": 3, "leanomelette": 4, "leanquarkbanana": 3,
        "leantofuscramble": 4, "leansalmonbread": 3, "leaneggwrap": 4, "leanturkeypasta": 4, "leanbeanchili": 5,
        "leancodpotato": 4, "leanlentilsalad": 4, "leanchickenwraps": 4, "leanpotatosalad": 5, "leantofuveg": 4,
        "leanturkeycurry": 4, "leanturkeypan": 4, "leanmushroompasta": 4, "leanfishcurry": 5, "leanlentilbolo": 4,
        "leanchickensalad": 4, "leanbakedpotato": 4, "leantofuzucchini": 4, "leanshakshuka": 4, "leancottageveg": 3,
        "leanskyrshake": 3, "leansoyshake": 3, "leaneggsbread": 3, "leantunabread": 3, "leanchickpeasnack": 4,
        "leanbeansalad": 3, "leanturkeysandwich": 3
    ]
}
