import AppKit
internal import SnapKit

/// A custom, highly interactive chess board view built natively with AppKit.
/// Acts purely as a UI Orchestrator, delegating business logic to the Domain layer.
public final class MacOSChessBoardView: NSView {
    
    public override var isFlipped: Bool { true }
    
    // MARK: - Callbacks
    public var onPuzzleCompleted: (() -> Void)?
    public var onPuzzleWrong: (() -> Void)?
    public var onPuzzleReady: ((String) -> Void)?
    
    // MARK: - Internal Dependencies & State
    var userColor: EngineColor = .white
    
    // MARK: - Internal Dependencies & State (Accessible by Extensions)
    var engine: ChessEngine?
    var puzzleValidator: PuzzleValidator?
    let interactionHandler = MacOSBoardInteractionHandler()
    
    var isPuzzleCompleted = false
    var isBoardLocked = true
    var selectedSquareString: String?
    
    var squareViews: [String: NSView] = [:]
    var pieceImageViews: [String: NSImageView] = [:]
    var highlightViews: [String: NSView] = [:]
    var checkHighlightViews: [String: NSView] = [:]
    var legalMoveHintViews: [NSView] = []
    
    var ghostPieceView: NSImageView?
    var dragStartOriginalFrame: CGRect = .zero
    var dragStartClickLocation: CGPoint = .zero
    
    // MARK: - Theme & Geometry
    var lightSquareColor = NSColor(red: 0.94, green: 0.85, blue: 0.71, alpha: 1.0)
    var darkSquareColor = NSColor(red: 0.71, green: 0.53, blue: 0.39, alpha: 1.0)
    var highlightColor = NSColor.systemYellow.withAlphaComponent(0.35)
    var currentPieceTheme: String = "default"
    
    let boardContainer = NSView()
    let overlayView = PassThroughView()
    
    var geometry: BoardGeometry {
        // STATIC orientation: The board is flipped ONLY if the user is playing Black.
        let flipped = userColor == .black
        let currentSize = boardContainer.bounds.isEmpty ? bounds.size : boardContainer.bounds.size
        return BoardGeometry(bounds: currentSize, isFlipped: flipped)
    }
    
    public var userColorName: String {
        return userColor == .black ? "Black" : "White"
    }
    
    // MARK: - Initialization
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupContainers()
        setupBoardGrid()
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupContainers()
        setupBoardGrid()
        setupGestures()
    }
    
    // MARK: - Public API
    public func startPuzzle(fen: String, moves: [String]) {
        self.engine = ChessEngine(fen: fen)
        self.puzzleValidator = PuzzleValidator(expectedMoves: moves)
        
        // The user plays the opposite of the starting FEN's turn.
        self.userColor = self.engine?.sideToMove == .white ? .black : .white
        
        setupBoardGrid()
        
        self.isPuzzleCompleted = false
        self.selectedSquareString = nil
        self.isBoardLocked = true
        
        cleanupGhost()
        clearLegalMoveHints()
        clearHighlights()
        renderPieces()
        
        onPuzzleReady?(self.userColorName)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.makeOpponentMove()
        }
    }
    
    public func setPieceTheme(_ themePrefix: String) {
        self.currentPieceTheme = themePrefix
        renderPieces()
    }
    
    public func setBoardTheme(light: NSColor, dark: NSColor) {
        self.lightSquareColor = light
        self.darkSquareColor = dark
        setupBoardGrid()
        renderPieces()
    }
    
    public func setHighlightColor(_ baseColor: NSColor, alpha: CGFloat = 0.35) {
        self.highlightColor = baseColor.withAlphaComponent(alpha)
        highlightViews.values.forEach { $0.layer?.backgroundColor = self.highlightColor.cgColor }
    }
    
    public func showHint() {
        guard let expectedMove = puzzleValidator?.peekNextMove(), !isPuzzleCompleted else { return }
        if let view = squareViews[String(expectedMove.prefix(2))] {
            view.layer?.borderWidth = 4
            view.layer?.borderColor = NSColor.systemBlue.withAlphaComponent(0.8).cgColor
        }
    }
}

class PassThroughView: NSView {
    override var isFlipped: Bool { true }
    override func hitTest(_ point: NSPoint) -> NSView? {
        let view = super.hitTest(point)
        return view === self ? nil : view
    }
}
