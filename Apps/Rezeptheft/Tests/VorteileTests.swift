import SwiftData
import UIKit
import XCTest
@testable import Rezeptheft

/// Sicherung mit Fotos: ausgeben und auf einem zweiten Gerät vollständig einlesen.
@MainActor
final class SicherungTests: XCTestCase {
    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: SavedRecipe.self, Cookbook.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, ModelContext(container))
    }

    private func recipe(_ number: Int, books: [UUID]) -> SavedRecipe {
        var d = RecipeDraft()
        d.title = "Rezept \(number)"
        d.ingredients = ["200 g Mehl", "\(number) Eier"]
        d.steps = ["Alles verrühren."]
        d.imageData = Data(repeating: UInt8(number % 250), count: 2000)
        d.person = "Oma"
        let made = SavedRecipe(draft: d, cookbookIDs: books)
        made.notes = "Notiz \(number)"
        made.favorite = number % 2 == 0
        return made
    }

    func testHundredRecipesArriveComplete() throws {
        let book = Cookbook(name: "Sonntag", sortIndex: 0)
        let recipes = (1...100).map { recipe($0, books: [book.id]) }
        let url = try RecipeArchiveFile.write(RecipeArchiveFile.snapshot(recipes: recipes, books: [book]), now: .now)
        defer { RecipeBackup.removeFiles() }
        let archive = try RecipeArchiveFile.read(try Data(contentsOf: url))

        let (container, context) = try store()
        let outcome = try RecipeArchiveFile.merge(archive, into: context)
        XCTAssertEqual(outcome, RecipeArchiveFile.Outcome(added: 100, kept: 0))
        let all = try context.fetch(FetchDescriptor<SavedRecipe>())
        XCTAssertEqual(all.count, 100)
        let books = try context.fetch(FetchDescriptor<Cookbook>())
        XCTAssertEqual(books.map(\.name), ["Sonntag"])
        for original in recipes {
            let copy = try XCTUnwrap(all.first { $0.id == original.id })
            XCTAssertEqual(copy.title, original.title)
            XCTAssertEqual(copy.ingredients, original.ingredients)
            XCTAssertEqual(copy.steps, original.steps)
            XCTAssertEqual(copy.notes, original.notes)
            XCTAssertEqual(copy.imageData, original.imageData)
            XCTAssertEqual(copy.favorite, original.favorite)
            XCTAssertEqual(copy.person, "Oma")
            XCTAssertEqual(copy.cookbookIDs, [book.id])
        }
        _ = container
    }

    func testReadingTwiceChangesNothing() throws {
        let archive = RecipeArchiveFile.snapshot(recipes: [recipe(1, books: [])], books: [])
        let (container, context) = try store()
        _ = try RecipeArchiveFile.merge(archive, into: context)
        let saved = try XCTUnwrap(try context.fetch(FetchDescriptor<SavedRecipe>()).first)
        saved.title = "Geändert"
        try context.save()
        let second = try RecipeArchiveFile.merge(archive, into: context)
        XCTAssertEqual(second, RecipeArchiveFile.Outcome(added: 0, kept: 1))
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).map(\.title), ["Geändert"])
        _ = container
    }

    func testBookWithSameNameIsReused() throws {
        let (container, context) = try store()
        let mine = Cookbook(name: "Sonntag")
        context.insert(mine)
        try context.save()
        let other = Cookbook(name: "sonntag")
        let archive = RecipeArchiveFile.snapshot(recipes: [recipe(1, books: [other.id])], books: [other])
        _ = try RecipeArchiveFile.merge(archive, into: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Cookbook>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).first?.cookbookIDs, [mine.id])
        _ = container
    }

    /// Kommt eines der gewählten Bilder nicht an, wird nichts gelesen und die App sagt es, statt eine Seite still wegzulassen.
    func testMissingPictureIsNotDroppedSilently() throws {
        let picture = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { $0.fill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
        let data = try XCTUnwrap(picture.pngData())
        XCTAssertEqual(RezeptFoto.complete([data, data])?.count, 2)
        XCTAssertNil(RezeptFoto.complete([data, nil]))
        XCTAssertNil(RezeptFoto.complete([Data([1, 2, 3])]))
    }

    func testForeignFilesAreRefused() {
        XCTAssertThrowsError(try RecipeArchiveFile.read(Data("kein json".utf8)))
        XCTAssertThrowsError(try RecipeArchiveFile.read(Data(#"{"app":"andere","version":1,"recipes":[],"books":[]}"#.utf8)))
    }

    /// Fehlen Angaben, gelten die Vorgaben.
    func testSparseEntryStaysReadable() throws {
        let json = #"{"app":"cooktab","version":1,"books":[],"recipes":[{"id":"00000000-0000-0000-0000-000000000001","title":"Suppe"}]}"#
        let (container, context) = try store()
        _ = try RecipeArchiveFile.merge(try RecipeArchiveFile.read(Data(json.utf8)), into: context)
        let saved = try XCTUnwrap(try context.fetch(FetchDescriptor<SavedRecipe>()).first)
        XCTAssertEqual(saved.title, "Suppe")
        XCTAssertEqual(saved.servings, 2)
        XCTAssertEqual(saved.ingredients, [])
        _ = container
    }
}

final class LineMoveTests: XCTestCase {
    func testSentenceAmongIngredientsIsAsked() {
        let line = IngredientParser.parse("Die Zwiebeln in einer Pfanne glasig dünsten.")
        XCTAssertEqual(ReviewQuestion.make(for: line)?.kind, .step)
        for plain in ["200 g Mehl", "Salz", "Für den Teig:", "400 g Tomaten aus der Dose", "Allergiehinweis: enthält Nüsse und Ei."] {
            XCTAssertFalse(LineMove.looksLikeStep(IngredientParser.parse(plain)), plain)
        }
    }

    func testIngredientAmongStepsIsFound() {
        XCTAssertTrue(LineMove.looksLikeIngredient("200 g Mehl"))
        XCTAssertTrue(LineMove.looksLikeIngredient("3 Eier"))
        for step in ["20 Minuten backen", "180 °C 60 Min.", "Alles gut verrühren.", ""] {
            XCTAssertFalse(LineMove.looksLikeIngredient(step), step)
        }
    }

    func testMovingLosesNothing() {
        var draft = RecipeDraft()
        draft.ingredients = ["Mehl sieben.", "Eier trennen.", "200 g Mehl"]
        draft.steps = ["Backen.", "3 Eier"]
        LineMove.toSteps(&draft, index: 0, position: 0)
        LineMove.toSteps(&draft, index: 0, position: 1)
        XCTAssertEqual(draft.steps, ["Mehl sieben.", "Eier trennen.", "Backen.", "3 Eier"])
        LineMove.toIngredients(&draft, index: 3)
        XCTAssertEqual(draft.ingredients, ["200 g Mehl", "3 Eier"])
        LineMove.toSteps(&draft, index: 9, position: 0)
        LineMove.toIngredients(&draft, index: -1)
        XCTAssertEqual(draft.ingredients.count + draft.steps.count, 5)
    }
}

@MainActor
final class VorschauTests: XCTestCase {
    func testListPictureIsSmall() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let large = UIGraphicsImageRenderer(size: CGSize(width: 1200, height: 800), format: format).image { context in
            UIColor.orange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 1200, height: 800))
        }
        let data = try XCTUnwrap(large.jpegData(compressionQuality: 0.8))
        let small = try XCTUnwrap(FotoCache.bild(data, id: UUID(), pixel: 300))
        XCTAssertEqual(max(small.size.width, small.size.height), 300, accuracy: 1)
        XCTAssertNil(FotoCache.bild(Data([1, 2, 3]), id: UUID(), pixel: 300))
    }
}
