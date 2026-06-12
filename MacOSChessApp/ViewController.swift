//
//  ViewController.swift
//  MacOSChessApp
//
//  Created by Amin faruq on 12/06/26.
//

import Cocoa
import SnapKit
import AppKit
import MacOSChessBoard

struct ChessPuzzle {
    let name: String
    let fen: String
    let moves: [String]
}

class ViewController: NSViewController {
    
    private let chessView = MacOSChessBoardView()
    
    private let hintButton: NSButton = {
        let button = NSButton(title: "💡 Hint", target: nil, action: nil)
        button.bezelStyle = .rounded
        button.font = .systemFont(ofSize: 16, weight: .bold)
        return button
    }()
    
    private let changeThemeButton: NSButton = {
        let button = NSButton(title: "Change Theme", target: nil, action: nil)
        button.bezelStyle = .rounded
        button.font = .systemFont(ofSize: 16, weight: .bold)
        return button
    }()
    
    private let puzzles: [ChessPuzzle] = [
        ChessPuzzle(
            name: "Scholar's Mate",
            fen: "r1bk4/pppp3p/2n5/2b1prN1/8/1B6/PPPP2PP/RNB2RK1 w - - 1 14",
            moves: ["g1h1", "f5f1"]
        ),
        ChessPuzzle(
            name: "Smothered Mate",
            fen: "7k/p5rP/1p3n2/8/6b1/1KPR4/P4q2/7R b - - 9 44",
            moves: ["g4f5",
                    "d3d8",
                    "f6e8",
                    "d8e8",
                    "g7g8",
                    "h7g8q"]
        ),
        ChessPuzzle(
            name: "Anastasia's Mate",
            fen: "r2q1rk1/3bbpp1/p1n1pn2/1p5p/3PN2P/3Q1NB1/PP3PP1/1B1R1RK1 b - - 2 18",
            moves: [ "c6b4",
                     "e4f6",
                     "g7f6",
                     "d3h7"]
        ),
        ChessPuzzle(
            name: "Mating Net",
            fen: "8/8/8/1pk5/6P1/3K4/8/8 b - - 5 71",
            moves: [ "c5b4",
                     "g4g5",
                     "b4c5",
                     "g5g6"]
        )
    ]
    
    private var currentPuzzleIndex = 0
    
    override func loadView() {
        // Set the initial canvas simulating a standard iPad portrait screen (768 x 1024)
        self.view = NSView(frame: NSRect(x: 0, y: 0, width: 768, height: 1024))
        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadCurrentPuzzle()
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        if let window = self.view.window {
            // Define standard iPad size bounds
            let standardiPadSize = NSSize(width: 768, height: 1024)
            
            // Apply standard size upon launching
            window.setContentSize(standardiPadSize)
            
            // Lock the minimum size so the user cannot squish the board
            window.minSize = standardiPadSize
            
            // Re-enable resizing capability if previously disabled
            window.styleMask.insert(.resizable)
            
            // Center elegantly on the user's monitor
            window.center()
        }
    }
    
    private func setupUI() {
        view.addSubview(chessView)
        view.addSubview(hintButton)
        view.addSubview(changeThemeButton)
        
        chessView.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-40)
            make.centerX.equalToSuperview()
            
            // Responsive constraints: The board takes up 85% of the window width...
            make.width.equalToSuperview().multipliedBy(0.85).priority(.high)
            // ...but caps out at 800 width so it doesn't get excessively huge on ultrawide monitors
            make.width.lessThanOrEqualTo(800)
            
            // CRITICAL FIX: Lock aspect ratio perfectly to 1:1
            make.height.equalTo(chessView.snp.width)
        }
        
        hintButton.snp.makeConstraints { make in
            make.top.equalTo(chessView.snp.bottom).offset(30)
            make.trailing.equalTo(chessView.snp.trailing)
            make.width.equalTo(120)
            make.height.equalTo(40)
        }
        
        changeThemeButton.snp.makeConstraints { make in
            make.top.equalTo(chessView.snp.bottom).offset(30)
            make.leading.equalTo(chessView.snp.leading)
            make.width.equalTo(140)
            make.height.equalTo(40)
        }
        
        // Setup event targets
        hintButton.target = self
        hintButton.action = #selector(didTapHint)
        
        changeThemeButton.target = self
        changeThemeButton.action = #selector(didTapChangeTheme)
        
        // Set puzzle callbacks
        chessView.onPuzzleCompleted = { [weak self] in
            self?.showNextPuzzleDialog()
        }
        
        chessView.onPuzzleWrong = {
            NSSound.beep()
            print("Native Log: The player made an incorrect move!")
        }
        
        applyTheme(name: "Default")
    }
    
    private func loadCurrentPuzzle() {
        guard currentPuzzleIndex < puzzles.count else { return }
        
        let puzzle = puzzles[currentPuzzleIndex]
        print("Load Puzzle: \(puzzle.name)")
        
        chessView.startPuzzle(fen: puzzle.fen, moves: puzzle.moves)
    }
    
    @objc private func didTapHint() {
        chessView.showHint()
    }
    
    @objc private func didTapChangeTheme() {
        let alert = NSAlert()
        alert.messageText = "Theme Selection"
        alert.informativeText = "Pick a board and piece theme:"
        
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Neo")
        alert.addButton(withTitle: "Blue")
        alert.addButton(withTitle: "Green")
        alert.addButton(withTitle: "Default")
        
        if let window = self.view.window {
            alert.beginSheetModal(for: window) { [weak self] response in
                switch response {
                case .alertFirstButtonReturn: break
                case .alertSecondButtonReturn: self?.applyTheme(name: "Neo")
                case .alertThirdButtonReturn: self?.applyTheme(name: "Blue")
                case NSApplication.ModalResponse(rawValue: 1003): self?.applyTheme(name: "Green")
                case NSApplication.ModalResponse(rawValue: 1004): self?.applyTheme(name: "Default")
                default: break
                }
            }
        }
    }
    
    private func applyTheme(name: String) {
        switch name {
        case "Default":
            chessView.setBoardTheme(
                light: NSColor(red: 0.94, green: 0.85, blue: 0.71, alpha: 1.0),
                dark: NSColor(red: 0.71, green: 0.53, blue: 0.39, alpha: 1.0)
            )
            chessView.setHighlightColor(.systemYellow)
            chessView.setPieceTheme("default")
            
        case "Green":
            chessView.setBoardTheme(
                light: NSColor(red: 0.93, green: 0.93, blue: 0.82, alpha: 1.0),
                dark: NSColor(red: 0.46, green: 0.59, blue: 0.34, alpha: 1.0)
            )
            chessView.setHighlightColor(.systemBlue)
            chessView.setPieceTheme("default")
            
        case "Blue":
            chessView.setBoardTheme(
                light: NSColor(red: 0.93, green: 0.93, blue: 0.93, alpha: 1.0),
                dark: NSColor(red: 0.43, green: 0.55, blue: 0.68, alpha: 1.0)
            )
            chessView.setHighlightColor(.systemGreen)
            chessView.setPieceTheme("default")
            
        case "Neo":
            chessView.setBoardTheme(
                light: NSColor(red: 0.91, green: 0.93, blue: 0.98, alpha: 1.0),
                dark: NSColor(red: 0.72, green: 0.75, blue: 0.85, alpha: 1.0)
            )
            chessView.setHighlightColor(NSColor(red: 0.48, green: 0.38, blue: 1.0, alpha: 1.0))
            chessView.setPieceTheme("neo")
            
        default: break
        }
    }
    
    private func showNextPuzzleDialog() {
        let completedPuzzle = puzzles[currentPuzzleIndex]
        let isLastPuzzle = currentPuzzleIndex == puzzles.count - 1
        
        let alert = NSAlert()
        alert.messageText = "Great!"
        alert.informativeText = "You have successfully completed the \(completedPuzzle.name) puzzle."
        
        if isLastPuzzle {
            alert.addButton(withTitle: "Finish")
            if let window = self.view.window {
                alert.beginSheetModal(for: window) { [weak self] _ in
                    self?.currentPuzzleIndex = 0
                    self?.loadCurrentPuzzle()
                }
            }
        } else {
            alert.addButton(withTitle: "Next Puzzle")
            if let window = self.view.window {
                alert.beginSheetModal(for: window) { [weak self] _ in
                    self?.currentPuzzleIndex += 1
                    self?.loadCurrentPuzzle()
                }
            }
        }
    }
}

