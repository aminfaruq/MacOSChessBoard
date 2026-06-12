import XCTest
import AppKit
@testable import MacOSChessBoard

@MainActor
final class MacOSChessBoardTests: XCTestCase {
    
    // MARK: - UI Initialization Tests
    
    func test_init_creates64SquaresAndContainers() {
        // Given
        let sut = makeSUT()
        
        // When
        sut.layoutSubtreeIfNeeded() // Force UI rendering
        
        // Then
        XCTAssertEqual(sut.squareViews.count, 64, "The board should generate exactly 64 square views.")
        XCTAssertEqual(sut.highlightViews.count, 64, "Each square should have a corresponding highlight view.")
        XCTAssertNotNil(sut.subviews.first, "Board container should be added as a subview.")
    }
    
    func test_setBoardTheme_updatesSquareColors() {
        // Given
        let sut = makeSUT()
        let lightTheme = NSColor.white
        let darkTheme = NSColor.black
        
        // When
        sut.setBoardTheme(light: lightTheme, dark: darkTheme)
        
        // Then
        // "a1" is a dark square, "a2" is a light square
        let a1Color = sut.squareViews["a1"]?.layer?.backgroundColor
        let a2Color = sut.squareViews["a2"]?.layer?.backgroundColor
        
        XCTAssertEqual(a1Color, darkTheme.cgColor, "A1 should be painted with the dark theme color.")
        XCTAssertEqual(a2Color, lightTheme.cgColor, "A2 should be painted with the light theme color.")
    }
    
    // MARK: - Integration Tests (State & Callbacks)
    
    func test_startPuzzle_triggersOnPuzzleReadyWithCorrectColor() {
        // Given
        let sut = makeSUT()
        // FEN starts with 'w' (White to move). Engine plays White, user plays Black.
        let standardFEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
        let expectedMoves = ["e2e4"]
        
        let expectation = expectation(description: "Wait for onPuzzleReady callback")
        var receivedColor: String?
        
        sut.onPuzzleReady = { color in
            receivedColor = color
            expectation.fulfill()
        }
        
        // When
        sut.startPuzzle(fen: standardFEN, moves: expectedMoves)
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(receivedColor, "Black", "The user should play as Black because the FEN starts with White to move.")
        XCTAssertEqual(sut.userColorName, "Black")
        XCTAssertFalse(sut.isPuzzleCompleted)
    }
    
    func test_showHint_highlightsExpectedNextSquare() {
        // Given
        let sut = makeSUT()
        let standardFEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
        let expectedMoves = ["e2e4"] // "e2" is the source square
        sut.startPuzzle(fen: standardFEN, moves: expectedMoves)
        
        // When
        sut.showHint()
        
        // Then
        let e2SquareView = sut.squareViews["e2"]
        XCTAssertEqual(e2SquareView?.layer?.borderWidth, 4.0, "The hint should draw a border on the expected source square.")
    }
    
    // MARK: - User Interaction Tests
    
    func test_interactionHandler_tapOnOwnPiece_selectsPieceAndShowsHighlights() {
        // Given
        let sut = makeSUT()
        let standardFEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
        sut.startPuzzle(fen: standardFEN, moves: ["e2e4"])
        
        // Ensure initial state
        XCTAssertNil(sut.selectedSquareString)
        XCTAssertTrue(sut.highlightViews["e2"]?.isHidden == true)
        
        // Open Board
        sut.isBoardLocked = false
        
        // When: User taps on their own pawn at e2
        // We simulate this directly through the interaction handler
        sut.interactionHandler.simulateTap(on: "e2")
        
        // Then
        XCTAssertEqual(sut.selectedSquareString, "e2", "Tapping an own piece should select it.")
        XCTAssertFalse(sut.highlightViews["e2"]?.isHidden == true, "Selecting a piece should unhide its highlight view.")
    }
    
    func test_interactionHandler_wrongMove_triggersOnPuzzleWrong() {
        // Given
        let sut = makeSUT()
        let standardFEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
        sut.startPuzzle(fen: standardFEN, moves: ["e2e4"]) // Expecting e2 to e4
        
        let expectation = expectation(description: "Wait for onPuzzleWrong callback")
        var didFail = false
        
        sut.onPuzzleWrong = {
            didFail = true
            expectation.fulfill()
        }
        
        // When: User drags a2 to a3 (Legal chess move, but wrong puzzle move)
        sut.interactionHandler.simulateDragEnded(source: "a2", target: "a3")
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertTrue(didFail, "Making a move that is not in the expected sequence should trigger onPuzzleWrong.")
    }
    
    func test_startPuzzle_userColorIsOppositeOfFEN_andDoesNotFlipMidGame() {
        // Given
        let sut = makeSUT()
        // FEN: White to move. Therefore, opponent is White, user is Black.
        let puzzleFEN = "r1bk4/pppp3p/2n5/2b1prN1/8/1B6/PPPP2PP/RNB2RK1 w - - 1 14"
        let expectedMoves = ["g1h1", "f5f1"]
        
        let expectation = expectation(description: "Wait for onPuzzleReady")
        var readyColor: String?
        sut.onPuzzleReady = { color in
            readyColor = color
            expectation.fulfill()
        }
        
        // When
        sut.startPuzzle(fen: puzzleFEN, moves: expectedMoves)
        wait(for: [expectation], timeout: 1.0)
        
        // Then
        XCTAssertEqual(readyColor, "Black", "The user should play as Black because the FEN starts with White to move.")
        XCTAssertEqual(sut.userColorName, "Black")
        
        // When Engine makes its move
        sut.makeOpponentMove() // Force engine to move (g1h1)
        
        // Then geometry should NOT flip
        XCTAssertEqual(sut.userColorName, "Black", "User color must remain static for the entire puzzle.")
    }
    
    func test_makeOpponentMove_unlocksBoardAfterCompletion() {
        // Given
        let sut = makeSUT()
        let puzzleFEN = "r1bk4/pppp3p/2n5/2b1prN1/8/1B6/PPPP2PP/RNB2RK1 w - - 1 14"
        sut.startPuzzle(fen: puzzleFEN, moves: ["g1h1", "f5f1"])
        
        // When opponent moves
        sut.makeOpponentMove()
        
        // Force layout and animations to complete instantly for testing
        sut.layer?.removeAllAnimations()
        sut.layoutSubtreeIfNeeded()
        
        // We simulate the animation completion block manually since UIView.animate is async
        let expectation = expectation(description: "Wait for animation async block")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            // Then
            XCTAssertFalse(sut.isBoardLocked, "The board must be unlocked after the opponent's move completes.")
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Helpers
    
    private func makeSUT(file: StaticString = #filePath, line: UInt = #line) -> MacOSChessBoardView {
        let sut = MacOSChessBoardView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        
        // Memory leak tracking
        addTeardownBlock { [weak sut] in
            XCTAssertNil(sut, "Instance should have been deallocated. Potential memory leak.", file: file, line: line)
        }
        
        return sut
    }
}
