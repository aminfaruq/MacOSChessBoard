import XCTest
@testable import MacOSChessBoard

@MainActor
final class MacOSBoardInteractionHandlerTests: XCTestCase {
    
    func test_tapGesture_triggersOnSquareTapped() {
        // Given
        let sut = MacOSBoardInteractionHandler()
        var tappedSquare: String?
        
        sut.onSquareTapped = { square in
            tappedSquare = square
        }
        
        // When
        sut.simulateTap(on: "e4")
        
        // Then
        XCTAssertEqual(tappedSquare, "e4", "Handler should emit the tapped square string.")
    }
    
    func test_panGesture_ended_triggersOnPieceMoved() {
        // Given
        let sut = MacOSBoardInteractionHandler()
        var moveSource: String?
        var moveTarget: String?
        
        sut.onPieceMoved = { source, target in
            moveSource = source
            moveTarget = target
        }
        
        // When
        sut.simulateDragEnded(source: "e2", target: "e4")
        
        // Then
        XCTAssertEqual(moveSource, "e2", "Handler should emit the correct source square.")
        XCTAssertEqual(moveTarget, "e4", "Handler should emit the correct target square.")
    }
    
    func test_panGesture_cancelled_triggersOnDragCancelled() {
        // Given
        let sut = MacOSBoardInteractionHandler()
        var didCancel = false
        
        sut.onDragCancelled = {
            didCancel = true
        }
        
        // When
        sut.simulateDragCancelled()
        
        // Then
        XCTAssertTrue(didCancel, "Handler should emit a cancellation event if drag fails or ends out of bounds.")
    }
}
