//
//  PuzzleValidatorTests.swift
//  NativeChessBoard
//
//  Created by Amin faruq on 08/06/26.
//

import XCTest
@testable import MacOSChessBoard

@MainActor
final class PuzzleValidatorTests: XCTestCase {
    
    func test_init_startsWithZeroIndexAndNotCompleted() {
        let expectedMoves = ["e2e4", "e7e5", "g1f3"]
        let sut = makeSUT(expectedMoves: expectedMoves)
        
        XCTAssertEqual(sut.currentIndex, 0)
        XCTAssertFalse(sut.isCompleted)
    }
    
    func test_validateMove_withCorrectFirstMove_advancesIndexAndReturnsTrue() {
        let expectedMoves = ["e2e4", "e7e5"]
        let sut = makeSUT(expectedMoves: expectedMoves)
        
        let isCorrect = sut.validate(move: "e2e4")
        
        XCTAssertTrue(isCorrect)
        XCTAssertEqual(sut.currentIndex, 1)
        XCTAssertFalse(sut.isCompleted)
    }
    
    func test_validateMove_withIncorrectMove_doesNotAdvanceIndexAndReturnsFalse() {
        let expectedMoves = ["e2e4", "e7e5"]
        let sut = makeSUT(expectedMoves: expectedMoves)
        
        let isCorrect = sut.validate(move: "a2a3")
        
        XCTAssertFalse(isCorrect)
        XCTAssertEqual(sut.currentIndex, 0)
    }
    
    func test_consumeNextMove_returnsMoveAndAdvancesIndex() {
        let expectedMoves = ["e2e4", "e7e5"]
        let sut = makeSUT(expectedMoves: expectedMoves)
        
        let move = sut.consumeNextMove()
        
        XCTAssertEqual(move, "e2e4")
        XCTAssertEqual(sut.currentIndex, 1)
    }
    
    func test_peekNextMove_returnsMoveWithoutAdvancingIndex() {
        let expectedMoves = ["e2e4", "e7e5"]
        let sut = makeSUT(expectedMoves: expectedMoves)
        
        let move = sut.peekNextMove()
        
        XCTAssertEqual(move, "e2e4")
        XCTAssertEqual(sut.currentIndex, 0) // Index stays the same
    }
    
    //MARK: - Helpers
    private func makeSUT(expectedMoves: [String], file: StaticString = #filePath, line: UInt = #line) -> PuzzleValidator {
        let sut = PuzzleValidator(expectedMoves: expectedMoves)
        
        // Memory leak tracking (Essential Developer standard)
        addTeardownBlock { [weak sut] in
            XCTAssertNil(sut, "Instance should have been deallocated. Potential memory leak.", file: file, line: line)
        }
        
        return sut
    }
}
