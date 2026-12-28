import Foundation

/// Wochenplan mit Einkaufsliste (Vorlage BULKR „Meal Plan“, Yazio „Rezepte und Einkaufsliste“), ganz ohne KI und auf dem Gerät.
/// Reine Rechenteile ohne Ansicht, damit sie später in den Familien-Baustein wandern können (APP.md).
struct PlanIngredient: Hashable {
    let id: String
    let grams: Double
}

struct PlanDish: Identifiable, Hashable {
    enum Slot: Int, CaseIterable { case breakfast, lunch, dinner, snack }
    let id: String
    let slot: Slot
    let kcal: Double
    let protein: Double
    /// Kohlenhydrate und Fett in Gramm, aus denselben Zutaten (USDA, `Resources/Ingredients.json`, gerundet).
    let carbs: Double
    let fat: Double
    let ingredients: [PlanIngredient]
    /// Leicht zu essen bei kleinem Appetit (flüssig, weich, wenig kauen).
    let easy: Bool
    /// Leichtere Gerichte fürs Abnehmen (3.12.2026): sättigend, weniger dicht. Kommen nur beim Abnehmen in den Wochenplan,
    /// in der Rezeptliste stehen sie für alle.
    var lean: Bool = false

    /// Passt zum Abnehmen: Eiweiß mindestens 20 % und Fett höchstens 40 % der Energie.
    var fitsLosing: Bool { kcal > 0 && protein * 4 / kcal >= 0.2 && fat * 9 / kcal <= 0.4 }

    /// Feste Liste für eine Portion. Alle vier Werte sind aus den Zutaten-Gramm nachgerechnet (Messlatte Nr. 38):
    /// Werte je 100 g aus `Resources/Ingredients.json` (USDA FoodData Central, SR Legacy 2018-04), erzeugt und geprüft mit
    /// `tools/dish_values.py`; kcal der leichten Gerichte ganz, der übrigen auf 5 gerundet, Gramm-Werte ganz. Nie von Hand
    /// ändern, sondern Gramm ändern und das Skript mit `--write` laufen lassen.
    static let all: [PlanDish] = [
        PlanDish(id: "oatbowl", slot: .breakfast, kcal: 850, protein: 30, carbs: 116, fat: 32, ingredients: [
            .init(id: "oats", grams: 100), .init(id: "milk", grams: 300), .init(id: "banana", grams: 120), .init(id: "peanutbutter", grams: 30)], easy: true),
        PlanDish(id: "eggtoast", slot: .breakfast, kcal: 770, protein: 46, carbs: 53, fat: 41, ingredients: [
            .init(id: "eggs", grams: 165), .init(id: "bread", grams: 120), .init(id: "cheese", grams: 40), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "skyrbowl", slot: .breakfast, kcal: 685, protein: 39, carbs: 81, fat: 25, ingredients: [
            .init(id: "skyr", grams: 250), .init(id: "oats", grams: 60), .init(id: "berries", grams: 100), .init(id: "honey", grams: 20), .init(id: "nuts", grams: 30)], easy: true),
        PlanDish(id: "chickenrice", slot: .lunch, kcal: 765, protein: 52, carbs: 90, fat: 21, ingredients: [
            .init(id: "chicken", grams: 180), .init(id: "rice", grams: 100), .init(id: "broccoli", grams: 150), .init(id: "oil", grams: 15)], easy: false),
        PlanDish(id: "bolognese", slot: .lunch, kcal: 835, protein: 53, carbs: 102, fat: 23, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "beef", grams: 150), .init(id: "tomatosauce", grams: 150), .init(id: "cheese", grams: 20)], easy: true),
        PlanDish(id: "beanwrap", slot: .lunch, kcal: 905, protein: 36, carbs: 140, fat: 22, ingredients: [
            .init(id: "wraps", grams: 120), .init(id: "beans", grams: 150), .init(id: "cheese", grams: 40), .init(id: "rice", grams: 60)], easy: false),
        PlanDish(id: "salmonpotato", slot: .dinner, kcal: 785, protein: 48, carbs: 71, fat: 35, ingredients: [
            .init(id: "salmon", grams: 180), .init(id: "potatoes", grams: 350), .init(id: "broccoli", grams: 150), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "chickenpasta", slot: .dinner, kcal: 770, protein: 52, carbs: 101, fat: 16, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "chicken", grams: 150), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "potatoeggpan", slot: .dinner, kcal: 780, protein: 38, carbs: 63, fat: 42, ingredients: [
            .init(id: "potatoes", grams: 350), .init(id: "eggs", grams: 165), .init(id: "cheese", grams: 40), .init(id: "oil", grams: 15)], easy: true),
        PlanDish(id: "shake", slot: .snack, kcal: 720, protein: 27, carbs: 87, fat: 32, ingredients: [
            .init(id: "milk", grams: 400), .init(id: "banana", grams: 120), .init(id: "oats", grams: 50), .init(id: "peanutbutter", grams: 30)], easy: true),
        PlanDish(id: "yoghurtnuts", slot: .snack, kcal: 455, protein: 17, carbs: 37, fat: 29, ingredients: [
            .init(id: "yoghurt", grams: 250), .init(id: "nuts", grams: 40), .init(id: "honey", grams: 20)], easy: true),
        PlanDish(id: "cheesebread", slot: .snack, kcal: 430, protein: 25, carbs: 44, fat: 17, ingredients: [
            .init(id: "bread", grams: 100), .init(id: "cheese", grams: 50)], easy: false),
        // Frühstück
        PlanDish(id: "semolinapudding", slot: .breakfast, kcal: 695, protein: 23, carbs: 102, fat: 22, ingredients: [
            .init(id: "milk", grams: 400), .init(id: "semolina", grams: 80), .init(id: "butter", grams: 10), .init(id: "honey", grams: 20), .init(id: "berries", grams: 100)], easy: true),
        PlanDish(id: "pancakes", slot: .breakfast, kcal: 865, protein: 30, carbs: 111, fat: 33, ingredients: [
            .init(id: "flour", grams: 100), .init(id: "milk", grams: 200), .init(id: "eggs", grams: 110), .init(id: "oil", grams: 15), .init(id: "honey", grams: 30)], easy: false),
        PlanDish(id: "quarkbowl", slot: .breakfast, kcal: 605, protein: 36, carbs: 88, fat: 14, ingredients: [
            .init(id: "quark", grams: 250), .init(id: "banana", grams: 120), .init(id: "oats", grams: 40), .init(id: "nuts", grams: 20), .init(id: "honey", grams: 15)], easy: true),
        PlanDish(id: "avocadotoast", slot: .breakfast, kcal: 690, protein: 31, carbs: 61, fat: 37, ingredients: [
            .init(id: "bread", grams: 120), .init(id: "avocado", grams: 100), .init(id: "eggs", grams: 110), .init(id: "butter", grams: 10)], easy: false),
        // Mittag
        PlanDish(id: "lentilstew", slot: .lunch, kcal: 870, protein: 38, carbs: 142, fat: 19, ingredients: [
            .init(id: "lentils", grams: 100), .init(id: "potatoes", grams: 250), .init(id: "carrots", grams: 100), .init(id: "oil", grams: 15), .init(id: "bread", grams: 60)], easy: true),
        PlanDish(id: "cheesespaetzle", slot: .lunch, kcal: 835, protein: 35, carbs: 91, fat: 37, ingredients: [
            .init(id: "spaetzle", grams: 125), .init(id: "cheese", grams: 70), .init(id: "butter", grams: 15)], easy: true),
        PlanDish(id: "chiliconcarne", slot: .lunch, kcal: 830, protein: 49, carbs: 96, fat: 28, ingredients: [
            .init(id: "beef", grams: 150), .init(id: "beans", grams: 150), .init(id: "rice", grams: 70), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "tunapasta", slot: .lunch, kcal: 775, protein: 49, carbs: 102, fat: 19, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "tuna", grams: 100), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 10), .init(id: "cheese", grams: 20)], easy: true),
        // Abend
        PlanDish(id: "fishmash", slot: .dinner, kcal: 940, protein: 26, carbs: 90, fat: 54, ingredients: [
            .init(id: "fishfingers", grams: 150), .init(id: "potatoes", grams: 300), .init(id: "milk", grams: 100), .init(id: "butter", grams: 20), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "spinachpotato", slot: .dinner, kcal: 805, protein: 28, carbs: 71, fat: 48, ingredients: [
            .init(id: "potatoes", grams: 350), .init(id: "spinach", grams: 200), .init(id: "cream", grams: 50), .init(id: "eggs", grams: 110), .init(id: "butter", grams: 10), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "chickpeacurry", slot: .dinner, kcal: 975, protein: 26, carbs: 118, fat: 48, ingredients: [
            .init(id: "chickpeas", grams: 200), .init(id: "coconutmilk", grams: 150), .init(id: "rice", grams: 80), .init(id: "spinach", grams: 100), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "creamchicken", slot: .dinner, kcal: 935, protein: 43, carbs: 75, fat: 51, ingredients: [
            .init(id: "chicken", grams: 150), .init(id: "cream", grams: 100), .init(id: "rice", grams: 90), .init(id: "oil", grams: 10)], easy: true),
        // Zwischendurch
        PlanDish(id: "ricepudding", slot: .snack, kcal: 595, protein: 16, carbs: 89, fat: 20, ingredients: [
            .init(id: "puddingrice", grams: 70), .init(id: "milk", grams: 350), .init(id: "honey", grams: 20), .init(id: "butter", grams: 10)], easy: true),
        PlanDish(id: "cocoashake", slot: .snack, kcal: 585, protein: 32, carbs: 70, fat: 24, ingredients: [
            .init(id: "milk", grams: 300), .init(id: "skyr", grams: 150), .init(id: "banana", grams: 120), .init(id: "cocoa", grams: 10), .init(id: "peanutbutter", grams: 20), .init(id: "honey", grams: 15)], easy: true),
        PlanDish(id: "smoothie", slot: .snack, kcal: 525, protein: 19, carbs: 69, fat: 22, ingredients: [
            .init(id: "yoghurt", grams: 250), .init(id: "berries", grams: 125), .init(id: "oats", grams: 40), .init(id: "nuts", grams: 20), .init(id: "honey", grams: 20)], easy: true),
        PlanDish(id: "tunabread", slot: .snack, kcal: 485, protein: 35, carbs: 45, fat: 18, ingredients: [
            .init(id: "bread", grams: 100), .init(id: "tuna", grams: 80), .init(id: "creamcheese", grams: 40)], easy: false),
        // Erweiterung auf 12 je Mahlzeit: einfache Alltagsgerichte (Werte aus denselben Zutaten, USDA gerundet).
        PlanDish(id: "muesli", slot: .breakfast, kcal: 730, protein: 24, carbs: 106, fat: 26, ingredients: [
            .init(id: "oats", grams: 80), .init(id: "milk", grams: 300), .init(id: "apple", grams: 150), .init(id: "nuts", grams: 20), .init(id: "honey", grams: 15)], easy: false),
        PlanDish(id: "rolljam", slot: .breakfast, kcal: 570, protein: 27, carbs: 101, fat: 6, ingredients: [
            .init(id: "rolls", grams: 120), .init(id: "quark", grams: 150), .init(id: "jam", grams: 40)], easy: false),
        PlanDish(id: "hamegg", slot: .breakfast, kcal: 580, protein: 36, carbs: 46, fat: 27, ingredients: [
            .init(id: "bread", grams: 100), .init(id: "eggs", grams: 110), .init(id: "ham", grams: 60), .init(id: "butter", grams: 10)], easy: false),
        PlanDish(id: "frenchtoast", slot: .breakfast, kcal: 705, protein: 33, carbs: 77, fat: 30, ingredients: [
            .init(id: "bread", grams: 120), .init(id: "eggs", grams: 110), .init(id: "milk", grams: 100), .init(id: "butter", grams: 15), .init(id: "berries", grams: 100), .init(id: "honey", grams: 15)], easy: true),
        PlanDish(id: "pbtoast", slot: .breakfast, kcal: 680, protein: 25, carbs: 96, fat: 25, ingredients: [
            .init(id: "bread", grams: 120), .init(id: "peanutbutter", grams: 40), .init(id: "banana", grams: 120), .init(id: "honey", grams: 10)], easy: false),
        PlanDish(id: "potatosoup", slot: .lunch, kcal: 750, protein: 22, carbs: 73, fat: 42, ingredients: [
            .init(id: "potatoes", grams: 350), .init(id: "carrots", grams: 100), .init(id: "sausages", grams: 100), .init(id: "cream", grams: 50)], easy: true),
        PlanDish(id: "friedrice", slot: .lunch, kcal: 770, protein: 29, carbs: 101, fat: 27, ingredients: [
            .init(id: "rice", grams: 100), .init(id: "eggs", grams: 110), .init(id: "peas", grams: 150), .init(id: "oil", grams: 15)], easy: false),
        PlanDish(id: "pestochicken", slot: .lunch, kcal: 870, protein: 52, carbs: 99, fat: 28, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "chicken", grams: 120), .init(id: "pesto", grams: 50), .init(id: "cheese", grams: 15)], easy: true),
        PlanDish(id: "meatballs", slot: .lunch, kcal: 905, protein: 50, carbs: 71, fat: 47, ingredients: [
            .init(id: "beef", grams: 150), .init(id: "eggs", grams: 55), .init(id: "bread", grams: 30), .init(id: "potatoes", grams: 300), .init(id: "milk", grams: 100), .init(id: "butter", grams: 15), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "pastabake", slot: .lunch, kcal: 1115, protein: 45, carbs: 100, fat: 59, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "ham", grams: 80), .init(id: "cream", grams: 100), .init(id: "cheese", grams: 50)], easy: true),
        PlanDish(id: "omelette", slot: .dinner, kcal: 700, protein: 43, carbs: 45, fat: 38, ingredients: [
            .init(id: "eggs", grams: 165), .init(id: "cheese", grams: 40), .init(id: "butter", grams: 10), .init(id: "bread", grams: 100)], easy: true),
        PlanDish(id: "pizzabread", slot: .dinner, kcal: 710, protein: 44, carbs: 72, fat: 27, ingredients: [
            .init(id: "bread", grams: 150), .init(id: "tomatosauce", grams: 80), .init(id: "ham", grams: 60), .init(id: "cheese", grams: 60)], easy: false),
        PlanDish(id: "chickenwrap", slot: .dinner, kcal: 760, protein: 53, carbs: 62, fat: 33, ingredients: [
            .init(id: "wraps", grams: 120), .init(id: "chicken", grams: 150), .init(id: "yoghurt", grams: 50), .init(id: "cheese", grams: 30), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "gnocchitomato", slot: .dinner, kcal: 730, protein: 36, carbs: 63, fat: 38, ingredients: [
            .init(id: "potatoes", grams: 300), .init(id: "tomatosauce", grams: 150), .init(id: "mozzarella", grams: 125), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "ricepan", slot: .dinner, kcal: 720, protein: 38, carbs: 81, fat: 26, ingredients: [
            .init(id: "rice", grams: 90), .init(id: "beef", grams: 150), .init(id: "peppers", grams: 150), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "bananabutter", slot: .snack, kcal: 455, protein: 12, carbs: 64, fat: 21, ingredients: [
            .init(id: "banana", grams: 240), .init(id: "peanutbutter", grams: 40)], easy: true),
        PlanDish(id: "trailmix", slot: .snack, kcal: 425, protein: 11, carbs: 43, fat: 27, ingredients: [
            .init(id: "nuts", grams: 50), .init(id: "raisins", grams: 40)], easy: false),
        PlanDish(id: "hamroll", slot: .snack, kcal: 520, protein: 22, carbs: 65, fat: 19, ingredients: [
            .init(id: "rolls", grams: 120), .init(id: "butter", grams: 10), .init(id: "ham", grams: 60)], easy: false),
        PlanDish(id: "berryquark", slot: .snack, kcal: 220, protein: 21, carbs: 33, fat: 1, ingredients: [
            .init(id: "quark", grams: 200), .init(id: "berries", grams: 100), .init(id: "honey", grams: 15)], easy: true),
        PlanDish(id: "eggwrap", slot: .snack, kcal: 450, protein: 24, carbs: 31, fat: 25, ingredients: [
            .init(id: "wraps", grams: 60), .init(id: "eggs", grams: 110), .init(id: "cheese", grams: 20), .init(id: "oil", grams: 5)], easy: false),
        // G-43 (2.12.2026): ohne Fleisch, Fisch, Milch und Ei; viele auch ohne Gluten und Nüsse.
        PlanDish(id: "milletbowl", slot: .breakfast, kcal: 765, protein: 28, carbs: 112, fat: 25, ingredients: [
            .init(id: "milletflakes", grams: 100), .init(id: "soydrink", grams: 300), .init(id: "banana", grams: 120), .init(id: "peanutbutter", grams: 30)], easy: true),
        PlanDish(id: "tofuscramble", slot: .breakfast, kcal: 650, protein: 42, carbs: 57, fat: 33, ingredients: [
            .init(id: "tofu", grams: 200), .init(id: "potatoes", grams: 250), .init(id: "peppers", grams: 100), .init(id: "spinach", grams: 50), .init(id: "oil", grams: 15)], easy: false),
        PlanDish(id: "soyyoghurtbowl", slot: .breakfast, kcal: 615, protein: 21, carbs: 86, fat: 23, ingredients: [
            .init(id: "soydrink", grams: 250), .init(id: "milletflakes", grams: 60), .init(id: "berries", grams: 100), .init(id: "nuts", grams: 30), .init(id: "raisins", grams: 30)], easy: true),
        PlanDish(id: "ricepuddingsoy", slot: .breakfast, kcal: 570, protein: 18, carbs: 106, fat: 7, ingredients: [
            .init(id: "puddingrice", grams: 90), .init(id: "soydrink", grams: 400), .init(id: "berries", grams: 100), .init(id: "jam", grams: 30)], easy: true),
        // Nachprüfung 28.12. (K5): Frühstück ohne Fleisch, Fisch, Milch, Ei, Gluten, Nüsse und Soja, damit der Platz bei allen
        // Ausschlüssen belegt bleibt.
        PlanDish(id: "coconutrice", slot: .breakfast, kcal: 635, protein: 9, carbs: 102, fat: 22, ingredients: [
            .init(id: "puddingrice", grams: 90), .init(id: "coconutmilk", grams: 100), .init(id: "berries", grams: 100), .init(id: "jam", grams: 30)], easy: true),
        PlanDish(id: "lentilcurry", slot: .lunch, kcal: 1025, protein: 37, carbs: 150, fat: 34, ingredients: [
            .init(id: "lentils", grams: 100), .init(id: "coconutmilk", grams: 100), .init(id: "rice", grams: 100), .init(id: "spinach", grams: 100), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "tofuricebowl", slot: .lunch, kcal: 930, protein: 48, carbs: 115, fat: 34, ingredients: [
            .init(id: "tofu", grams: 200), .init(id: "rice", grams: 110), .init(id: "peas", grams: 100), .init(id: "carrots", grams: 80), .init(id: "oil", grams: 15)], easy: false),
        PlanDish(id: "beanchili", slot: .lunch, kcal: 965, protein: 31, carbs: 153, fat: 28, ingredients: [
            .init(id: "beans", grams: 250), .init(id: "rice", grams: 100), .init(id: "peppers", grams: 100), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 15), .init(id: "avocado", grams: 60)], easy: true),
        PlanDish(id: "peanutrice", slot: .lunch, kcal: 910, protein: 41, carbs: 105, fat: 40, ingredients: [
            .init(id: "rice", grams: 110), .init(id: "tofu", grams: 150), .init(id: "peanutbutter", grams: 30), .init(id: "peppers", grams: 100), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "chickpeapotato", slot: .dinner, kcal: 800, protein: 28, carbs: 119, fat: 27, ingredients: [
            .init(id: "chickpeas", grams: 250), .init(id: "potatoes", grams: 300), .init(id: "spinach", grams: 100), .init(id: "tomatosauce", grams: 100), .init(id: "oil", grams: 20)], easy: true),
        PlanDish(id: "tofucurry", slot: .dinner, kcal: 875, protein: 45, carbs: 94, fat: 40, ingredients: [
            .init(id: "tofu", grams: 200), .init(id: "coconutmilk", grams: 100), .init(id: "rice", grams: 100), .init(id: "peppers", grams: 100)], easy: true),
        PlanDish(id: "lentilshepherd", slot: .dinner, kcal: 865, protein: 34, carbs: 139, fat: 22, ingredients: [
            .init(id: "lentils", grams: 90), .init(id: "potatoes", grams: 350), .init(id: "carrots", grams: 100), .init(id: "peas", grams: 80), .init(id: "oil", grams: 20)], easy: true),
        PlanDish(id: "beanavocadorice", slot: .dinner, kcal: 880, protein: 26, carbs: 136, fat: 28, ingredients: [
            .init(id: "beans", grams: 200), .init(id: "rice", grams: 100), .init(id: "avocado", grams: 100), .init(id: "peppers", grams: 80), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "soyshake", slot: .snack, kcal: 440, protein: 22, carbs: 47, fat: 24, ingredients: [
            .init(id: "soydrink", grams: 400), .init(id: "banana", grams: 120), .init(id: "peanutbutter", grams: 30), .init(id: "cocoa", grams: 10)], easy: true),
        PlanDish(id: "hummusveg", slot: .snack, kcal: 560, protein: 17, carbs: 67, fat: 28, ingredients: [
            .init(id: "hummus", grams: 150), .init(id: "carrots", grams: 150), .init(id: "peppers", grams: 100), .init(id: "ricecakes", grams: 30)], easy: false),
        PlanDish(id: "berrysoyyoghurt", slot: .snack, kcal: 355, protein: 14, carbs: 60, fat: 7, ingredients: [
            .init(id: "soydrink", grams: 300), .init(id: "berries", grams: 150), .init(id: "milletflakes", grams: 40), .init(id: "jam", grams: 20)], easy: true),
        PlanDish(id: "bananaricecakes", slot: .snack, kcal: 500, protein: 14, carbs: 68, fat: 22, ingredients: [
            .init(id: "ricecakes", grams: 40), .init(id: "peanutbutter", grams: 40), .init(id: "banana", grams: 120)], easy: false),

        // Abnehmen (3.12.2026): je Mahlzeit drei leichtere Gerichte, je eines ohne Fleisch und Fisch. Werte aus den
        // Zutaten (je 100 g aus Resources/Ingredients.json, USDA), gerundet.
        PlanDish(id: "leanskyr", slot: .breakfast, kcal: 405, protein: 31, carbs: 55, fat: 8, ingredients: [
            .init(id: "skyr", grams: 250), .init(id: "oats", grams: 40), .init(id: "berries", grams: 125), .init(id: "honey", grams: 10)], easy: true, lean: true),
        PlanDish(id: "leaneggtoast", slot: .breakfast, kcal: 400, protein: 26, carbs: 41, fat: 15, ingredients: [
            .init(id: "eggs", grams: 120), .init(id: "bread", grams: 80), .init(id: "tomatoes", grams: 150)], easy: false, lean: true),
        PlanDish(id: "leantofutoast", slot: .breakfast, kcal: 406, protein: 35, carbs: 38, fat: 16, ingredients: [
            .init(id: "tofu", grams: 150), .init(id: "bread", grams: 65), .init(id: "peppers", grams: 100)], easy: false, lean: true),
        PlanDish(id: "leanchickenrice", slot: .lunch, kcal: 589, protein: 45, carbs: 79, fat: 10, ingredients: [
            .init(id: "chicken", grams: 150), .init(id: "rice", grams: 70), .init(id: "broccoli", grams: 200), .init(id: "carrots", grams: 100), .init(id: "oil", grams: 5)], easy: false, lean: true),
        PlanDish(id: "leantunasalad", slot: .lunch, kcal: 533, protein: 43, carbs: 72, fat: 8, ingredients: [
            .init(id: "tuna", grams: 120), .init(id: "pasta", grams: 80), .init(id: "tomatoes", grams: 150), .init(id: "peppers", grams: 100), .init(id: "oil", grams: 5)], easy: false, lean: true),
        PlanDish(id: "leanlentilsoup", slot: .lunch, kcal: 584, protein: 30, carbs: 107, fat: 7, ingredients: [
            .init(id: "lentils", grams: 95), .init(id: "potatoes", grams: 125), .init(id: "carrots", grams: 150), .init(id: "tomatosauce", grams: 200), .init(id: "oil", grams: 5)], easy: true, lean: true),
        PlanDish(id: "leansalmon", slot: .dinner, kcal: 551, protein: 36, carbs: 67, fat: 17, ingredients: [
            .init(id: "salmon", grams: 120), .init(id: "potatoes", grams: 250), .init(id: "broccoli", grams: 200), .init(id: "carrots", grams: 100)], easy: false, lean: true),
        PlanDish(id: "leanchickenpan", slot: .dinner, kcal: 595, protein: 47, carbs: 79, fat: 11, ingredients: [
            .init(id: "chicken", grams: 150), .init(id: "rice", grams: 60), .init(id: "peppers", grams: 150), .init(id: "peas", grams: 100), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 5)], easy: false, lean: true),
        PlanDish(id: "leanchickpea", slot: .dinner, kcal: 584, protein: 38, carbs: 85, fat: 14, ingredients: [
            .init(id: "chickpeas", grams: 240), .init(id: "tomatosauce", grams: 200), .init(id: "spinach", grams: 150), .init(id: "rice", grams: 15), .init(id: "tofu", grams: 80)], easy: false, lean: true),
        PlanDish(id: "leanquark", slot: .snack, kcal: 372, protein: 30, carbs: 58, fat: 3, ingredients: [
            .init(id: "quark", grams: 250), .init(id: "apple", grams: 150), .init(id: "oats", grams: 30)], easy: true, lean: true),
        PlanDish(id: "leanwrap", slot: .snack, kcal: 367, protein: 30, carbs: 43, fat: 8, ingredients: [
            .init(id: "wraps", grams: 64), .init(id: "chicken", grams: 80), .init(id: "peppers", grams: 100), .init(id: "tomatoes", grams: 100), .init(id: "skyr", grams: 50)], easy: false, lean: true),
        PlanDish(id: "leansoyoat", slot: .snack, kcal: 370, protein: 19, carbs: 52, fat: 10, ingredients: [
            .init(id: "soydrink", grams: 400), .init(id: "berries", grams: 150), .init(id: "oats", grams: 50)], easy: true, lean: true)
    ] + leanMore
}

struct WeekPlan: Equatable {
    struct Day: Equatable {
        let date: Date
        let dishes: [PlanDish]
        /// Portionsfaktor für den Tag (`WeekPlan.portionRange`), damit der Tag zum Ziel passt.
        let factor: Double
        /// Tagesziel (an Trainingstagen höher).
        var target: Double = 0
        var kcal: Double { dishes.reduce(0) { $0 + $1.kcal } * factor }
        var protein: Double { dishes.reduce(0) { $0 + $1.protein } * factor }
        var carbs: Double { dishes.reduce(0) { $0 + $1.carbs } * factor }
        var fat: Double { dishes.reduce(0) { $0 + $1.fat } * factor }
        /// Nachprüfung 28.12. (N3): Der Tag liegt mehr als 10 % neben dem Ziel; die Ansicht sagt es dann ehrlich.
        var missesTarget: Bool { WeekPlan.misses(target: target, kcal: kcal) }
        /// Nachprüfung 28.12. (K15): So viel Eiweiß fehlt dem Tag zum eigenen Ziel, wenn es mehr als 10 % sind; sonst nil.
        /// Kleine Tagesziele verkleinern alle Gerichte, das Eiweißziel je kg bleibt aber gleich.
        func proteinGap(target: Double) -> Double? {
            guard target > 0, protein < target * (1 - WeekPlan.maxDeviation) else { return nil }
            return target - protein
        }
    }

    struct ShoppingItem: Identifiable, Equatable {
        let id: String
        let grams: Double
    }

    let weekStart: Date
    let days: [Day]

    /// Kennung der Woche für gespeicherte Häkchen der Einkaufsliste.
    var key: String {
        let c = Calendar(identifier: .iso8601).dateComponents([.yearForWeekOfYear, .weekOfYear], from: weekStart)
        return "\(c.yearForWeekOfYear ?? 0)-\(c.weekOfYear ?? 0)"
    }

    /// Plan für die Woche ab `start` (Montag). Gerichte wechseln sich ab, jede Woche anders begonnen.
    /// Kleiner Appetit: leicht zu essende Gerichte bevorzugt.
    /// Gerichte zur Auswahl für einen Platz (bei kleinem Appetit nur leicht zu essende, solange es welche gibt).
    /// Ausgeschlossenes (G-A19, „Das esse ich nicht“ im Profil) fehlt immer; bleibt nichts übrig, ist die Liste leer
    /// und der Platz fällt an dem Tag weg. Standard ist die gespeicherte Auswahl, damit jeder Aufruf sie beachtet.
    /// `setup` („Plan anpassen“): Kochaufwand und Budget. Diese Wünsche gelten nur, solange danach noch ein Gericht
    /// übrig bleibt; dann kommt das Gericht, das am besten passt.
    static func options(slot: PlanDish.Slot, appetite: String?, setup: PlanSetup = PlanSetup(),
                        excluding: Set<FoodExclusion> = FoodExclusion.saved,
                        disliked: Set<String> = FoodDislikes.saved, losing: Bool = false) -> [PlanDish] {
        var options = PlanDish.all.filter { $0.slot == slot && !$0.isExcluded(by: excluding) }
        func narrow(_ keep: (PlanDish) -> Bool) {
            let kept = options.filter(keep)
            if !kept.isEmpty { options = kept }
        }
        // Abnehmen: nur die leichteren Gerichte, sonst die, die zum Abnehmen passen. Sonst nie die leichteren.
        if losing {
            narrow { $0.fitsLosing }
            narrow { $0.lean }
        } else {
            narrow { !$0.lean }
        }
        // Abneigungen: meiden, solange ein Gericht bleibt (nie fällt deswegen ein Platz weg).
        narrow { !$0.containsDisliked(disliked) }
        if appetite == "hard" { narrow { $0.easy } }
        if let limit = setup.maxMinutes { narrow { $0.minutes <= limit } }
        if setup.cheapOnly { narrow { $0.cheap } }
        return options
    }

    /// Nächstes Gericht für denselben Platz (ein Tipper „anderes Gericht“).
    static func alternative(to id: String, slot: PlanDish.Slot, appetite: String?, setup: PlanSetup = PlanSetup(),
                            excluding: Set<FoodExclusion> = FoodExclusion.saved, losing: Bool = false) -> PlanDish? {
        let options = options(slot: slot, appetite: appetite, setup: setup, excluding: excluding, losing: losing)
        guard options.count > 1 else { return nil }
        let i = options.firstIndex { $0.id == id } ?? -1
        return options[(i + 1) % options.count]
    }

    /// Schlüssel eines getauschten Platzes: „Tag-Platz“, z. B. „2-1“ für Mittwoch Mittag.
    static func swapKey(day: Int, slot: PlanDish.Slot) -> String { "\(day)-\(slot.rawValue)" }

    /// `swaps`: vom Nutzer getauschte Gerichte (Schlüssel `swapKey`, Wert Gericht-Kennung); der Faktor rechnet neu.
    static func make(kcalTarget: Double, appetite: String?, start: Date = .now, swaps: [String: String] = [:],
                     targetOn: ((Date) -> Double)? = nil, setup: PlanSetup = PlanSetup(),
                     excluding: Set<FoodExclusion> = FoodExclusion.saved, losing: Bool = false,
                     calendar: Calendar = Calendar(identifier: .iso8601)) -> WeekPlan {
        let monday = calendar.dateInterval(of: .weekOfYear, for: start)?.start ?? calendar.startOfDay(for: start)
        let week = calendar.component(.weekOfYear, from: monday)
        let small = appetite == "hard"
        let days: [Day] = (0..<7).map { i in
            let date = calendar.date(byAdding: .day, value: i, to: monday) ?? monday
            let dishes = PlanDish.Slot.allCases.compactMap { slot -> PlanDish? in
                // Ein früher getauschtes Gericht gilt nur, solange es nicht ausgeschlossen ist.
                if let id = swaps[swapKey(day: i, slot: slot)],
                   let swapped = PlanDish.all.first(where: { $0.id == id && $0.slot == slot }),
                   !swapped.isExcluded(by: excluding) {
                    return swapped
                }
                let options = options(slot: slot, appetite: small ? "hard" : appetite, setup: setup, excluding: excluding,
                                      losing: losing)
                guard !options.isEmpty else { return nil }
                // Vorkochen: jeden Tag dasselbe; sonst wechseln die Gerichte täglich. `seed` = „Anderer Plan“.
                let day = setup.sameEveryDay ? 0 : i
                return options[(day + week + slot.rawValue + max(setup.seed, 0)) % options.count]
            }
            let target = targetOn?(date) ?? kcalTarget
            if losing { return loseDay(date: date, dishes: dishes, target: target) }
            let base = dishes.reduce(0) { $0 + $1.kcal }
            return Day(date: date, dishes: dishes, factor: factor(target: target, base: base), target: target)
        }
        return WeekPlan(weekStart: monday, days: days)
    }

    /// Abnehm-Tag: die Summe liegt nie über dem Tagesziel. Portionen nie unter 0,75; reicht das nicht, fällt zuerst
    /// „Zwischendurch“ weg.
    /// Die leichteren Gerichte sind kleiner; bei großen Menschen mit hohem Ziel darf die Portion bis aufs Doppelte gehen.
    static let maxLoseFactor = 2.0

    static func loseDay(date: Date, dishes: [PlanDish], target: Double) -> Day {
        var list: [PlanDish] = dishes
        func base() -> Double { list.reduce(0) { $0 + $1.kcal } }
        if target > 0, base() * 0.75 > target, list.count > 1 { list.removeAll { $0.slot == .snack } }
        guard base() > 0, target > 0 else { return Day(date: date, dishes: list, factor: 1, target: target) }
        // Ungerundet: der Tag trifft das Ziel genau (nie darüber, nie unter der Untergrenze, die das Ziel schon einhält).
        return Day(date: date, dishes: list, factor: min(max(target / base(), 0.75), maxLoseFactor), target: target)
    }

    /// Nachprüfung 28.12. (N3): Portionen von einem Viertel bis zum Doppelten. Vorher 0,75 bis 1,5: Damit lag der Plan bei
    /// Zielen unter etwa 2.400 kcal bis zu 100 % über dem Tagesziel.
    static let portionRange: ClosedRange<Double> = 0.25...2.0
    /// So weit darf ein Tag oder eine Portion neben dem Ziel liegen, ohne dass die App es dazusagt.
    static let maxDeviation = 0.10

    static func misses(target: Double, kcal: Double) -> Bool {
        target > 0 && abs(kcal - target) > target * maxDeviation
    }

    /// Portionsfaktor zum Ziel. Kleine Faktoren feiner gerundet, damit das Runden allein nie über 10 % ausmacht.
    static func factor(target: Double, base: Double) -> Double {
        guard base > 0, target > 0 else { return 1 }
        let raw: Double = min(max(target / base, portionRange.lowerBound), portionRange.upperBound)
        let steps: Double = raw >= 0.8 ? 10 : (raw >= 0.5 ? 20 : 100)
        return (raw * steps).rounded() / steps
    }

    /// Einkaufsliste für die ganzen 7 Tage: Mengen addiert, auf 50 g aufgerundet, größte zuerst.
    var shopping: [ShoppingItem] {
        var sum: [String: Double] = [:]
        for day in days {
            for dish in day.dishes {
                for ing in dish.ingredients { sum[ing.id, default: 0] += ing.grams * day.factor }
            }
        }
        return sum.map { ShoppingItem(id: $0.key, grams: (($0.value / 50).rounded(.up)) * 50) }
            .sorted { $0.grams != $1.grams ? $0.grams > $1.grams : $0.id < $1.id }
    }
}

// MARK: Rezept-Angaben und Ladenbereiche (Vorlage BULKR: Dauer und Etiketten je Rezept, Einkaufswagen)

/// Hinweise je Gericht, aus den Zutaten abgeleitet (keine Allergie-Garantie, nur übliche Zutaten).
enum DishTag: String, CaseIterable {
    case vegetarian, lactose, gluten, nuts, eggs, fish, soy

    var title: String { T("tag.\(rawValue)") }

    static let ingredients: [DishTag: Set<String>] = [
        .lactose: ["milk", "cheese", "skyr", "yoghurt", "quark", "butter", "cream", "creamcheese", "mozzarella", "pesto",
                   "cottagecheese"],
        .gluten: ["oats", "bread", "pasta", "wraps", "semolina", "flour", "spaetzle", "fishfingers", "rolls", "gnocchi"],
        .nuts: ["nuts", "peanutbutter", "pesto"],
        .eggs: ["eggs", "spaetzle"],
        .fish: ["salmon", "tuna", "fishfingers", "cod"],
        .soy: ["tofu", "soydrink", "soyyoghurt"]
    ]
    static let meat: Set<String> = ["chicken", "beef", "ham", "sausages", "turkey"]
    static let meatAndFish: Set<String> = meat.union(ingredients[.fish] ?? [])
}

extension PlanDish {
    /// Günstig: Grundzutaten, die es überall preiswert gibt (kein Lachs, keine Hähnchenbrust, keine Avocado).
    var cheap: Bool { Self.cheapIDs.contains(id) }

    static let cheapIDs: Set<String> = cheapBase.union(leanMoreCheapIDs)
    private static let cheapBase: Set<String> = [
        "oatbowl", "eggtoast", "skyrbowl", "semolinapudding", "pancakes", "quarkbowl", "bolognese", "beanwrap", "lentilstew",
        "cheesespaetzle", "chiliconcarne", "tunapasta", "potatoeggpan", "fishmash", "spinachpotato", "chickpeacurry",
        "shake", "cheesebread", "ricepudding", "cocoashake", "tunabread",
        "muesli", "rolljam", "hamegg", "frenchtoast", "pbtoast", "potatosoup", "friedrice", "meatballs", "pastabake",
        "omelette", "pizzabread", "gnocchitomato", "ricepan", "bananabutter", "hamroll", "berryquark", "eggwrap",
        "milletbowl", "ricepuddingsoy", "coconutrice", "lentilcurry", "beanchili", "chickpeapotato", "lentilshepherd", "beanavocadorice", "soyshake", "berrysoyyoghurt", "bananaricecakes",
        "leanskyr", "leaneggtoast", "leanlentilsoup", "leanquark", "leansoyoat"
    ]

    /// Ungefähre Zubereitungszeit in Minuten.
    var minutes: Int { Self.minutesByID[id] ?? 15 }

    /// „Vegetarisch“ zuerst, dann enthaltene Hauptallergene.
    var tags: [DishTag] {
        let ids = Set(ingredients.map(\.id))
        var result: [DishTag] = ids.isDisjoint(with: DishTag.meatAndFish) ? [.vegetarian] : []
        for tag in [DishTag.fish, .lactose, .gluten, .eggs, .nuts, .soy] where !ids.isDisjoint(with: DishTag.ingredients[tag] ?? []) {
            result.append(tag)
        }
        return result
    }

    static let minutesByID: [String: Int] = minutesBase.merging(leanMoreMinutes) { old, _ in old }
    private static let minutesBase: [String: Int] = [
        "oatbowl": 5, "eggtoast": 10, "skyrbowl": 3, "chickenrice": 25, "bolognese": 25, "beanwrap": 15,
        "salmonpotato": 30, "chickenpasta": 20, "potatoeggpan": 25, "shake": 3, "yoghurtnuts": 2, "cheesebread": 3,
        "semolinapudding": 10, "pancakes": 20, "quarkbowl": 3, "avocadotoast": 10, "lentilstew": 30, "cheesespaetzle": 20,
        "chiliconcarne": 30, "tunapasta": 15, "fishmash": 25, "spinachpotato": 30, "chickpeacurry": 25, "creamchicken": 25,
        "ricepudding": 30, "cocoashake": 3, "smoothie": 5, "tunabread": 5,
        "muesli": 3, "rolljam": 3, "hamegg": 10, "frenchtoast": 15, "pbtoast": 3, "potatosoup": 30, "friedrice": 20,
        "pestochicken": 15, "meatballs": 30, "pastabake": 30, "omelette": 10, "pizzabread": 15, "chickenwrap": 20,
        "gnocchitomato": 25, "ricepan": 25, "bananabutter": 2, "trailmix": 1, "hamroll": 3, "berryquark": 3, "eggwrap": 8,
        "milletbowl": 5, "tofuscramble": 20, "soyyoghurtbowl": 3, "ricepuddingsoy": 30, "coconutrice": 30, "lentilcurry": 25, "tofuricebowl": 20, "beanchili": 20, "peanutrice": 20, "chickpeapotato": 25, "tofucurry": 20, "lentilshepherd": 45, "beanavocadorice": 20, "soyshake": 3, "hummusveg": 5, "berrysoyyoghurt": 3, "bananaricecakes": 2,
        "leanskyr": 3, "leaneggtoast": 10, "leantofutoast": 15, "leanchickenrice": 25, "leantunasalad": 20,
        "leanlentilsoup": 30, "leansalmon": 35, "leanchickenpan": 25, "leanchickpea": 25, "leanquark": 3, "leanwrap": 10,
        "leansoyoat": 3
    ]
}

/// Einkauf nach Ladenbereichen, in der üblichen Reihenfolge eines Supermarkts.
enum ShopArea: Int, CaseIterable {
    case produce, bakery, dairy, meatFish, frozen, pantry

    var title: String {
        switch self {
        case .produce: return T("area.produce")
        case .bakery: return T("area.bakery")
        case .dairy: return T("area.dairy")
        case .meatFish: return T("area.meatFish")
        case .frozen: return T("area.frozen")
        case .pantry: return T("area.pantry")
        }
    }

    static func of(_ ingredient: String) -> ShopArea {
        switch ingredient {
        case "banana", "berries", "broccoli", "potatoes", "avocado", "carrots", "apple", "peppers", "tomatoes",
             "cucumber", "zucchini", "mushrooms", "onions": return .produce
        case "bread", "wraps", "rolls": return .bakery
        case "milk", "cheese", "skyr", "yoghurt", "quark", "butter", "cream", "creamcheese", "eggs", "mozzarella", "gnocchi",
             "soydrink", "tofu", "soyyoghurt", "hummus", "cottagecheese": return .dairy
        case "chicken", "beef", "salmon", "ham", "sausages", "turkey": return .meatFish
        case "fishfingers", "spinach", "peas", "cod": return .frozen
        default: return .pantry
        }
    }
}

extension WeekPlan {
    /// Einkaufsliste gruppiert nach Ladenbereich; leere Bereiche fehlen.
    var shoppingByArea: [(area: ShopArea, items: [ShoppingItem])] {
        let all = shopping
        var groups: [(area: ShopArea, items: [ShoppingItem])] = []
        for area in ShopArea.allCases {
            let items = all.filter { ShopArea.of($0.id) == area }
            if !items.isEmpty { groups.append((area: area, items: items)) }
        }
        return groups
    }

    /// Stelle des Tages `date` in dieser Woche (0 = Montag), sonst nil.
    func dayIndex(of date: Date, calendar: Calendar = .current) -> Int? {
        days.firstIndex { calendar.isDate($0.date, inSameDayAs: date) }
    }
}

// MARK: Rezepte (Vorlage BULKR „Recipes“: Liste mit Filtern, Zubereitung Schritt für Schritt)

extension PlanDish {
    /// Schlüssel der Zubereitungsschritte (`step.<id>.<n>`, 1 bis Anzahl), für Ansicht und Tests.
    var stepKeys: [String] {
        let count = Self.stepCounts[id] ?? 0
        return (0..<count).map { "step.\(id).\($0 + 1)" }
    }

    /// Zubereitungsschritte in der Sprache des iPhones.
    var steps: [String] { stepKeys.map { T($0) } }

    /// Anzahl der Zubereitungsschritte je Gericht (3 bis 5).
    static let stepCounts: [String: Int] = stepCountsBase.merging(leanMoreStepCounts) { old, _ in old }
    private static let stepCountsBase: [String: Int] = [
        "oatbowl": 4, "eggtoast": 4, "skyrbowl": 3, "chickenrice": 5, "bolognese": 4, "beanwrap": 4,
        "salmonpotato": 4, "chickenpasta": 4, "potatoeggpan": 4, "shake": 3, "yoghurtnuts": 3, "cheesebread": 3,
        "semolinapudding": 4, "pancakes": 4, "quarkbowl": 3, "avocadotoast": 4, "lentilstew": 5, "cheesespaetzle": 4,
        "chiliconcarne": 5, "tunapasta": 4, "fishmash": 4, "spinachpotato": 5, "chickpeacurry": 5, "creamchicken": 4,
        "ricepudding": 4, "cocoashake": 3, "smoothie": 3, "tunabread": 3,
        "muesli": 3, "rolljam": 3, "hamegg": 4, "frenchtoast": 4, "pbtoast": 3, "potatosoup": 5, "friedrice": 4,
        "pestochicken": 4, "meatballs": 5, "pastabake": 4, "omelette": 4, "pizzabread": 4, "chickenwrap": 4,
        "gnocchitomato": 4, "ricepan": 4, "bananabutter": 3, "trailmix": 3, "hamroll": 3, "berryquark": 3, "eggwrap": 4,
        "milletbowl": 4, "tofuscramble": 4, "soyyoghurtbowl": 3, "ricepuddingsoy": 3, "coconutrice": 3, "lentilcurry": 4, "tofuricebowl": 4, "beanchili": 4, "peanutrice": 4, "chickpeapotato": 4, "tofucurry": 4, "lentilshepherd": 4, "beanavocadorice": 3, "soyshake": 3, "hummusveg": 3, "berrysoyyoghurt": 3, "bananaricecakes": 3,
        "leanskyr": 3, "leaneggtoast": 3, "leantofutoast": 3, "leanchickenrice": 4, "leantunasalad": 3,
        "leanlentilsoup": 4, "leansalmon": 4, "leanchickenpan": 4, "leanchickpea": 4, "leanquark": 3, "leanwrap": 3,
        "leansoyoat": 3
    ]
}

/// Filter der Rezeptliste. Reine Regel ohne Ansicht, damit Tests sie festhalten.
struct RecipeFilter: Equatable {
    var slot: PlanDish.Slot? = nil
    /// Nur leicht zu essende Gerichte (kleiner Appetit).
    var easyOnly = false
    var vegetarianOnly = false
    /// Höchstens so viele Minuten Zubereitung; nil = egal.
    var maxMinutes: Int? = nil
    /// Gerichte mit diesen Hinweisen weglassen (z. B. ohne Laktose).
    var excluded: Set<DishTag> = []
    /// Nur günstige Gerichte (Grundzutaten aus dem Discounter).
    var cheapOnly = false
    /// „Passt zu mir“: filtert nicht, zeigt aber Mengen und Werte für das eigene Tagesziel.
    var fitsMe = false

    /// Hinweise, die man ausschließen kann (Vegetarisch ist ein eigener Filter).
    static let excludable: [DishTag] = [.lactose, .gluten, .nuts, .eggs, .fish, .soy]
    /// Auswahl für die Zeit.
    static let minuteSteps: [Int] = [15, 30]

    var isActive: Bool { self != RecipeFilter() }

    func matches(_ dish: PlanDish) -> Bool {
        if let wanted = slot, dish.slot != wanted { return false }
        if easyOnly && !dish.easy { return false }
        let tags = Set(dish.tags)
        if vegetarianOnly && !tags.contains(.vegetarian) { return false }
        if let limit = maxMinutes, dish.minutes > limit { return false }
        if cheapOnly && !dish.cheap { return false }
        return tags.isDisjoint(with: excluded)
    }

    /// Anteil einer Mahlzeit am Tagesziel: Frühstück 25 %, Mittag 30 %, Abend 30 %, Zwischendurch 15 %.
    static func share(_ slot: PlanDish.Slot) -> Double {
        switch slot {
        case .breakfast: return 0.25
        case .lunch, .dinner: return 0.30
        case .snack: return 0.15
        }
    }

    /// Trifft auch die angepasste Portion den Anteil dieser Mahlzeit nicht (mehr als 10 % daneben)? Dann diesen Anteil nennen.
    static func missedShare(for dish: PlanDish, kcalTarget: Double) -> Double? {
        let wanted: Double = kcalTarget * share(dish.slot)
        return WeekPlan.misses(target: wanted, kcal: dish.kcal * goalFactor(for: dish, kcalTarget: kcalTarget)) ? wanted : nil
    }

    /// Portionsfaktor „für dein Ziel“: gleiche Regel wie im Plan (`WeekPlan.factor`).
    static func goalFactor(for dish: PlanDish, kcalTarget: Double) -> Double {
        WeekPlan.factor(target: kcalTarget * share(dish.slot), base: dish.kcal)
    }

    /// Passende Gerichte, nach Mahlzeit sortiert, sonst in der festen Reihenfolge der Liste.
    /// `excluding`: „Das esse ich nicht“ aus dem Profil; solche Gerichte fehlen immer.
    func apply(_ dishes: [PlanDish] = PlanDish.all, excluding: Set<FoodExclusion> = []) -> [PlanDish] {
        let matching = Array(dishes.enumerated()).filter { matches($0.element) && !$0.element.isExcluded(by: excluding) }
        let sorted = matching.sorted { a, b in
            if a.element.slot.rawValue != b.element.slot.rawValue {
                return a.element.slot.rawValue < b.element.slot.rawValue
            }
            return a.offset < b.offset
        }
        return sorted.map { $0.element }
    }
}

/// Einstellungen des Wochenplans („Plan anpassen“), nur auf dem iPhone gespeichert.
struct PlanSetup: Equatable {
    /// Höchstens so viele Minuten je Gericht; nil = egal.
    var maxMinutes: Int? = nil
    var cheapOnly = false
    /// Vorkochen: jeden Tag dieselben Gerichte.
    var sameEveryDay = false
    /// „Anderer Plan“: verschiebt die Reihenfolge der Gerichte.
    var seed = 0

    enum Keys {
        static let effort = "gain.plan.effort"
        static let cheap = "gain.plan.cheap"
        static let same = "gain.plan.same"
        static let seed = "gain.plan.seed"
        static let all = [effort, cheap, same, seed]
    }

    init(maxMinutes: Int? = nil, cheapOnly: Bool = false, sameEveryDay: Bool = false, seed: Int = 0) {
        self.maxMinutes = maxMinutes
        self.cheapOnly = cheapOnly
        self.sameEveryDay = sameEveryDay
        self.seed = seed
    }

    /// Aus den gespeicherten Werten: `effort` 0 = egal, sonst Minuten (15 oder 30).
    init(effort: Int, cheapOnly: Bool, sameEveryDay: Bool, seed: Int) {
        self.init(maxMinutes: effort > 0 ? effort : nil, cheapOnly: cheapOnly, sameEveryDay: sameEveryDay, seed: seed)
    }
}

// MARK: Kein passendes Gericht (G-39) und gespeicherter Tausch

extension WeekPlan {
    /// Plätze (Frühstück, Mittag, Abend, Zwischendurch), für die nach den Ausschlüssen kein Gericht bleibt. Dort fällt der
    /// Platz im Plan weg; die Seite nennt dann den Grund und zwei Auswege (Filter ändern, eigenes Gericht).
    /// Kochaufwand und Budget leeren nie einen Platz (`options` lässt sie dann fallen), also ist der Grund ein Ausschluss.
    static func missingSlots(appetite: String?, setup: PlanSetup = PlanSetup(),
                             excluding: Set<FoodExclusion> = FoodExclusion.saved) -> [PlanDish.Slot] {
        PlanDish.Slot.allCases.filter { slot in
            options(slot: slot, appetite: appetite, setup: setup, excluding: excluding).isEmpty
        }
    }

    /// Gespeicherter Tausch der laufenden Woche („Wochen-Kennung|2-1=bolognese;…“). Gehört er zu einer anderen Woche: leer.
    static func swaps(from raw: String, weekKey: String) -> [String: String] {
        let parts: [String] = raw.split(separator: "|", maxSplits: 1).map(String.init)
        guard parts.count == 2, parts[0] == weekKey else { return [:] }
        var out: [String: String] = [:]
        for pair in parts[1].split(separator: ";") {
            let kv: [String] = pair.split(separator: "=").map(String.init)
            if kv.count == 2 { out[kv[0]] = kv[1] }
        }
        return out
    }
}
