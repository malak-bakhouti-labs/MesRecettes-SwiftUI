import XCTest

final class MesRecettesUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testRecipeWorkflow() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Mes Recettes"].waitForExistence(timeout: 10))
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        for name in ["pancakes", "salade", "pesto", "tacos"] {
            XCTAssertTrue(app.descendants(matching: .any)["recipe-link-\(name)"].firstMatch.exists)
        }
        capture("01-RecipeList")

        searchField.tap()
        searchField.typeText("pesto")
        let pesto = app.descendants(matching: .any)["recipe-link-pesto"].firstMatch
        XCTAssertTrue(pesto.waitForExistence(timeout: 5))
        let hidden = app.descendants(matching: .any)["recipe-link-pancakes"].firstMatch
        let filtered = NSPredicate(format: "exists == false")
        expectation(for: filtered, evaluatedWith: hidden)
        waitForExpectations(timeout: 5)
        capture("02-Search")

        pesto.tap()
        XCTAssertTrue(app.staticTexts["Ingrédients"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["250 g de pâtes"].exists)
        let favoriteButton = app.buttons["detail-favorite-button"]
        XCTAssertTrue(favoriteButton.exists)
        XCTAssertEqual(favoriteButton.label, "Ajouter aux favoris")
        capture("03-RecipeDetail")

        if !favoriteButton.isHittable {
            app.swipeUp()
        }
        favoriteButton.tap()
        let isFavorite = NSPredicate(format: "label == %@", "Retirer des favoris")
        expectation(for: isFavorite, evaluatedWith: favoriteButton)
        waitForExpectations(timeout: 5)
        XCTAssertTrue(app.staticTexts["Recette favorite"].exists ||
                      app.descendants(matching: .any)["favorite-status"].firstMatch.exists)
        capture("04-FavoriteToggle")

        let back = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(back.exists)
        back.tap()
        let favoriteInList = app.buttons["favorite-pesto"]
        XCTAssertTrue(favoriteInList.waitForExistence(timeout: 5))
        XCTAssertEqual(favoriteInList.label, "Retirer des favoris")
    }
}
