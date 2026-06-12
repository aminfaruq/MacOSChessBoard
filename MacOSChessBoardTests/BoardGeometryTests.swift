//
//  BoardGeometryTests.swift
//  NativeChessBoard
//
//  Created by Amin faruq on 08/06/26.
//

import XCTest
@testable import MacOSChessBoard

final class BoardGeometryTests: XCTestCase {

    func test_init_whiteAtBottom_setsStandardRanksAndFiles() {
        // Given
        let sut = BoardGeometry(bounds: CGSize(width: 800, height: 800), isFlipped: false)
        
        // Then
        XCTAssertEqual(sut.ranks, [8,7,6,5,4,3,2,1], "White at bottom should have rank 8 at the top.")
        XCTAssertEqual(sut.files, ["a", "b", "c", "d", "e", "f", "g", "h"], "White at bottom should have file 'a' on the left.")
    }

    func test_init_blackAtBottom_setsFlippedRanksAndFiles() {
        // Given
        let sut = BoardGeometry(bounds: CGSize(width: 800, height: 800), isFlipped: true)
        
        // Then
        XCTAssertEqual(sut.ranks, [1,2,3,4,5,6,7,8], "Black at bottom should have rank 1 at the top.")
        XCTAssertEqual(sut.files, ["h", "g", "f", "e", "d", "c", "b", "a"], "Black at bottom should have file 'h' on the left.")
    }

    func test_squareStringAtPoint_returnsCorrectSquare() {
        // Given a simulated 800x800 board (each square is 100x100)
        let sut = BoardGeometry(bounds: CGSize(width: 800, height: 800), isFlipped: false)

        // When tapping top-left corner (x: 50, y: 50)
        let topLeftSquare = sut.squareString(at: CGPoint(x: 50, y: 50))
        
        // When tapping bottom-right corner (x: 750, y: 750)
        let bottomRightSquare = sut.squareString(at: CGPoint(x: 750, y: 750))
        
        // When tapping out of bounds
        let outOfBoundsSquare = sut.squareString(at: CGPoint(x: 900, y: 50))

        // Then
        XCTAssertEqual(topLeftSquare, "a8")
        XCTAssertEqual(bottomRightSquare, "h1")
        XCTAssertNil(outOfBoundsSquare)
    }
    
    func test_squareSize_isCalculatedCorrectly() {
        // Given
        let sut = BoardGeometry(bounds: CGSize(width: 400, height: 400), isFlipped: false)
        
        // Then
        XCTAssertEqual(sut.squareWidth, 50.0) // 400 / 8
        XCTAssertEqual(sut.squareHeight, 50.0) // 400 / 8
    }
}
