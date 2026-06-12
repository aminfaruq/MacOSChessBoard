import AppKit
internal import SnapKit

/// A standalone modal view that presents pawn promotion choices to the user.
public final class MacOSPromotionOverlayView: NSView {
    
    public override var isFlipped: Bool { true }
    
    // MARK: - Callbacks
    
    /// Triggered when the user selects a piece (returns "q", "n", "r", "b") or taps outside to cancel (returns nil).
    private let onSelection: (String?) -> Void
    
    // MARK: - Initialization
    
    public init(colorLetter: String, themePrefix: String, onSelection: @escaping (String?) -> Void) {
        self.onSelection = onSelection
        super.init(frame: .zero)
        setupUI(colorLetter: colorLetter, themePrefix: themePrefix)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI(colorLetter: String, themePrefix: String) {
        self.wantsLayer = true
        self.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.4).cgColor
        
        let cancelClick = NSClickGestureRecognizer(target: self, action: #selector(handleBackgroundTap))
        self.addGestureRecognizer(cancelClick)
        
        let stackContainer = NSView()
        stackContainer.wantsLayer = true
        stackContainer.layer?.backgroundColor = NSColor(white: 0.15, alpha: 0.95).cgColor
        stackContainer.layer?.cornerRadius = 12
        self.addSubview(stackContainer)
        
        stackContainer.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        let stack = NSStackView()
        stack.orientation = .horizontal
        stack.spacing = 16
        stack.distribution = .fillEqually
        stackContainer.addSubview(stack)
        
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
        
        let choices = ["q", "n", "r", "b"]
        
        for choice in choices {
            let pieceImageName = "\(themePrefix)_\(colorLetter)\(choice)"
            let imageView = NSImageView(image: NSImage(named: pieceImageName) ?? NSImage())
            imageView.imageScaling = .scaleProportionallyUpOrDown
            
            imageView.snp.makeConstraints { make in
                make.width.height.equalTo(60)
            }
            
            let click = PromotionClickGesture(target: self, action: #selector(handlePieceTap(_:)))
            click.choice = choice
            imageView.addGestureRecognizer(click)
            
            stack.addArrangedSubview(imageView)
        }
    }
    
    // MARK: - Actions
    
    @objc private func handleBackgroundTap() {
        simulateCancellation()
    }
    
    @objc private func handlePieceTap(_ sender: PromotionClickGesture) {
        if let choice = sender.choice {
            simulateSelection(choice: choice)
        }
    }
    
    // MARK: - Testable Interface
    
    /// Simulates a piece selection (used primarily for testing).
    public func simulateSelection(choice: String) {
        onSelection(choice)
    }
    
    /// Simulates a background tap cancellation (used primarily for testing).
    public func simulateCancellation() {
        onSelection(nil)
    }
    
    private class PromotionClickGesture: NSClickGestureRecognizer {
        var choice: String?
    }
}
