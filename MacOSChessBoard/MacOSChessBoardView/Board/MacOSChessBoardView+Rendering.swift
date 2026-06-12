import AppKit
internal import SnapKit

extension MacOSChessBoardView {
    
    func renderPieces() {
        guard let engine = engine else { return }
        
        pieceImageViews.values.forEach { $0.removeFromSuperview() }
        pieceImageViews.removeAll()
        checkHighlightViews.values.forEach { $0.isHidden = true }
        
        let checkColor = engine.kingInCheckColor
        
        for rank in 1...8 {
            for file in ["a", "b", "c", "d", "e", "f", "g", "h"] {
                let squareString = "\(file)\(rank)"
                guard let piece = engine.piece(at: squareString),
                      let squareView = squareViews[squareString] else { continue }
                
                if piece.kind == .king && piece.color == checkColor {
                    checkHighlightViews[squareString]?.isHidden = false
                }
                
                let colorLetter = piece.color == .white ? "w" : "b"
                let pieceLetter: String
                switch piece.kind {
                case .pawn: pieceLetter = "p"; case .knight: pieceLetter = "n"; case .bishop: pieceLetter = "b"
                case .rook: pieceLetter = "r"; case .queen: pieceLetter = "q"; case .king: pieceLetter = "k"
                }
                
                if let image = NSImage(named: "\(currentPieceTheme)_\(colorLetter)\(pieceLetter)") {
                    let imageView = NSImageView(image: image)
                    imageView.imageScaling = .scaleProportionallyUpOrDown
                    squareView.addSubview(imageView)
                    imageView.snp.makeConstraints { make in make.edges.equalToSuperview().inset(4) }
                    pieceImageViews[squareString] = imageView
                }
            }
        }
    }
    
    func cleanupGhost() {
        ghostPieceView?.removeFromSuperview()
        ghostPieceView = nil
    }
    
    func animateSnapback(completion: (() -> Void)? = nil) {
        guard let ghost = ghostPieceView else { completion?(); return }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            ghost.animator().frame = self.dragStartOriginalFrame
        }, completionHandler: {
            self.renderPieces()
            ghost.removeFromSuperview()
            self.ghostPieceView = nil
            completion?()
        })
    }
    
    func isPromotionMove(from source: String, to target: String) -> Bool {
        guard let piece = engine?.piece(at: source), piece.kind == .pawn else { return false }
        let targetRank = target.last
        return (piece.color == .white && targetRank == "8") || (piece.color == .black && targetRank == "1")
    }
    
    func showPromotionDialog(from sourceStr: String, to targetStr: String, completion: @escaping (String?) -> Void) {
        guard let engine = engine else { return }
        self.isBoardLocked = true
        let colorLetter = engine.sideToMove == .white ? "w" : "b"
        
        let promotionView = MacOSPromotionOverlayView(colorLetter: colorLetter, themePrefix: currentPieceTheme) { [weak self] choice in
            self?.overlayView.subviews.compactMap { $0 as? MacOSPromotionOverlayView }.forEach { $0.removeFromSuperview() }
            self?.isBoardLocked = false
            completion(choice)
        }
        
        promotionView.alphaValue = 0
        overlayView.addSubview(promotionView)
        promotionView.snp.makeConstraints { make in make.edges.equalToSuperview() }
        
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            promotionView.animator().alphaValue = 1.0
        }, completionHandler: nil)
    }
    
    func clearHighlights() {
        highlightViews.values.forEach { $0.isHidden = true }
        squareViews.values.forEach { $0.layer?.borderWidth = 0 }
    }
    
    func showLegalMoveHints(for squareStr: String) {
        clearLegalMoveHints()
        let legalSquares = engine?.legalMoves(for: squareStr) ?? []
        
        let squareSize = bounds.width / 8.0
        let dotSize = squareSize * 0.25
        let captureRingWidth = squareSize * 0.08
        
        for sqStr in legalSquares {
            if let sqView = squareViews[sqStr] {
                let hint = NSView()
                hint.wantsLayer = true
                
                if engine?.piece(at: sqStr) != nil {
                    hint.layer?.borderColor = NSColor.black.withAlphaComponent(0.25).cgColor
                    hint.layer?.borderWidth = captureRingWidth
                    hint.layer?.cornerRadius = squareSize / 2.0
                } else {
                    hint.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.25).cgColor
                    hint.layer?.cornerRadius = dotSize / 2.0
                }
                
                sqView.addSubview(hint)
                if engine?.piece(at: sqStr) != nil {
                    hint.snp.makeConstraints { make in make.edges.equalToSuperview() }
                } else {
                    hint.snp.makeConstraints { make in make.center.equalToSuperview(); make.width.height.equalTo(dotSize) }
                }
                legalMoveHintViews.append(hint)
            }
        }
    }
    
    func clearLegalMoveHints() {
        legalMoveHintViews.forEach { $0.removeFromSuperview() }
        legalMoveHintViews.removeAll()
    }
    
    func drawNativeRedArrow(from sourceStr: String, to targetStr: String) {
        guard let srcView = squareViews[sourceStr], let tgtView = squareViews[targetStr] else { return }
        let startPoint = overlayView.convert(CGPoint(x: srcView.bounds.midX, y: srcView.bounds.midY), from: srcView)
        let endPoint = overlayView.convert(CGPoint(x: tgtView.bounds.midX, y: tgtView.bounds.midY), from: tgtView)
        let angle = atan2(endPoint.y - startPoint.y, endPoint.x - startPoint.x)
        
        let offset: CGFloat = 10.0
        let tipPoint = CGPoint(x: endPoint.x - cos(angle) * offset, y: endPoint.y - sin(angle) * offset)
        let headLength: CGFloat = 16.0
        let headAngle = CGFloat.pi / 6
        
        let p1 = CGPoint(x: tipPoint.x - headLength * cos(angle - headAngle), y: tipPoint.y - headLength * sin(angle - headAngle))
        let p2 = CGPoint(x: tipPoint.x - headLength * cos(angle + headAngle), y: tipPoint.y - headLength * sin(angle + headAngle))
        let midBasePoint = CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2)
        
        let path = CGMutablePath()
        path.move(to: startPoint)
        path.addLine(to: midBasePoint)
        
        let arrowContainer = PassThroughView(frame: overlayView.bounds)
        arrowContainer.wantsLayer = true
        overlayView.addSubview(arrowContainer)
        
        let arrowLayer = CAShapeLayer()
        arrowLayer.path = path
        arrowLayer.strokeColor = NSColor.systemRed.withAlphaComponent(0.8).cgColor
        arrowLayer.lineWidth = 6
        arrowLayer.lineCap = .round
        
        let headPath = CGMutablePath()
        headPath.move(to: tipPoint)
        headPath.addLine(to: p1)
        headPath.addLine(to: p2)
        headPath.closeSubpath()
        
        let headLayer = CAShapeLayer()
        headLayer.path = headPath
        headLayer.fillColor = NSColor.systemRed.withAlphaComponent(0.8).cgColor
        
        arrowLayer.addSublayer(headLayer)
        arrowContainer.layer?.addSublayer(arrowLayer)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.3
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                arrowContainer.animator().alphaValue = 0
            }, completionHandler: {
                arrowContainer.removeFromSuperview()
            })
        }
    }
}
