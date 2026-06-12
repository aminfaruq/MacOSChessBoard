import XCTest
@testable import MacOSChessBoard

@MainActor
final class MacOSPromotionOverlayViewTests: XCTestCase {
    
    func test_pieceSelection_triggersCallbackWithCorrectChoice() {
        // Given
        var selectedChoice: String?
        let sut = MacOSPromotionOverlayView(colorLetter: "w", themePrefix: "default") { choice in
            selectedChoice = choice
        }
        
        // When
        sut.simulateSelection(choice: "q")
        
        // Then
        XCTAssertEqual(selectedChoice, "q", "The callback should return the selected piece string (e.g., 'q').")
    }
    
    func test_cancelSelection_triggersCallbackWithNil() {
        // Given
        var selectedChoice: String? = "dummy"
        let sut = MacOSPromotionOverlayView(colorLetter: "w", themePrefix: "default") { choice in
            selectedChoice = choice
        }
        
        // When
        sut.simulateCancellation()
        
        // Then
        XCTAssertNil(selectedChoice, "The callback should return nil when the user cancels the promotion.")
    }
}
