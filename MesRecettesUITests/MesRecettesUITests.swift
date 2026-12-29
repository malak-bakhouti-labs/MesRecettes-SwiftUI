import Foundation
import XCTest

final class MesRecettesUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func capture(_ name: String) throws {
        // The Mac host can capture the actual simulator display using simctl.
        // Keep the live UI unchanged until the host confirms the capture.
        let root = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
            .appendingPathComponent("Documents/MesRecettesCaptureRequests", isDirectory: true)
        let manager = FileManager.default
        try manager.createDirectory(at: root, withIntermediateDirectories: true)
        let request = root.appendingPathComponent(name + ".request")
        let claimed = root.appendingPathComponent(name + ".claimed")
        let done = root.appendingPathComponent(name + ".done")
        let failed = root.appendingPathComponent(name + ".failed")
        for url in [request, claimed, done, failed] where manager.fileExists(atPath: url.path) {
            try manager.removeItem(at: url)
        }
        try Data(name.utf8).write(to: request, options: .atomic)
        let claimDeadline = Date().addingTimeInterval(15)
        while Date() < claimDeadline && !manager.fileExists(atPath: claimed.path) {
            Thread.sleep(forTimeInterval: 0.25)
        }
        if manager.fileExists(atPath: claimed.path) {
            let deadline = Date().addingTimeInterval(130)
            while Date() < deadline {
                if manager.fileExists(atPath: done.path) {
                    print("Capture réelle simctl : \(name)")
                    return
                }
                if manager.fileExists(atPath: failed.path) {
                    XCTFail("Le Mac n'a pas pu capturer l'écran : \(name)")
                    return
                }
                Thread.sleep(forTimeInterval: 0.25)
            }
            XCTFail("Le Mac n'a pas confirmé la capture : \(name)")
            return
        }
        // Running directly from Xcode without the shell helper remains supported.
        try? manager.removeItem(at: request)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testRecipeWorkflow() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Mes Recettes"].waitForExistence(timeout: 30))
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 20))
        for name in ["pancakes", "salade", "pesto", "tacos"] {
            XCTAssertTrue(app.descendants(matching: .any)["recipe-link-\(name)"].firstMatch.exists)
        }
        try capture("01-RecipeList")

        searchField.tap()
        searchField.typeText("pesto")
        let pesto = app.descendants(matching: .any)["recipe-link-pesto"].firstMatch
        XCTAssertTrue(pesto.waitForExistence(timeout: 20))
        let hidden = app.descendants(matching: .any)["recipe-link-pancakes"].firstMatch
        let filtered = NSPredicate(format: "exists == false")
        expectation(for: filtered, evaluatedWith: hidden)
        waitForExpectations(timeout: 20)
        try capture("02-Search")

        pesto.tap()
        XCTAssertTrue(app.staticTexts["Ingrédients"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.staticTexts["250 g de pâtes"].exists)
        let favoriteButton = app.buttons["detail-favorite-button"]
        XCTAssertTrue(favoriteButton.exists)
        XCTAssertEqual(favoriteButton.label, "Ajouter aux favoris")
        try capture("03-RecipeDetail")

        if !favoriteButton.isHittable {
            app.swipeUp()
        }
        favoriteButton.tap()
        let isFavorite = NSPredicate(format: "label == %@", "Retirer des favoris")
        expectation(for: isFavorite, evaluatedWith: favoriteButton)
        waitForExpectations(timeout: 20)
        XCTAssertTrue(app.staticTexts["Recette favorite"].exists ||
                      app.descendants(matching: .any)["favorite-status"].firstMatch.exists)
        try capture("04-FavoriteToggle")

        let back = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(back.exists)
        back.tap()
        let favoriteInList = app.buttons["favorite-pesto"]
        XCTAssertTrue(favoriteInList.waitForExistence(timeout: 20))
        XCTAssertEqual(favoriteInList.label, "Retirer des favoris")
    }
}
