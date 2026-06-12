import AppKit

extension MacOSChessBoardView {
    
    func processUserMove(from sourceStr: String, to targetStr: String, promotionChar: String? = nil) {
        clearLegalMoveHints()
        guard let engine = engine, let validator = puzzleValidator else { return }
        
        if !engine.legalMoves(for: sourceStr).contains(targetStr) {
            selectedSquareString = nil
            animateSnapback { self.clearHighlights() }
            return
        }
        
        self.isBoardLocked = true
        let promoSuffix = promotionChar ?? ""
        let moveStringUCI = "\(sourceStr)\(targetStr)\(promoSuffix)"
        
        if validator.validate(move: moveStringUCI) {
            if engine.move(from: sourceStr, to: targetStr, promotion: promotionChar) {
                cleanupGhost()
                selectedSquareString = nil
                clearHighlights()
                renderPieces()
                
                highlightViews[sourceStr]?.isHidden = false
                highlightViews[targetStr]?.isHidden = false
                
                if validator.isCompleted {
                    isPuzzleCompleted = true
                    onPuzzleCompleted?()
                    return
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                    self?.makeOpponentMove()
                }
            }
        } else {
            drawNativeRedArrow(from: sourceStr, to: targetStr)
            selectedSquareString = nil
            animateSnapback { self.clearHighlights() }
            self.isBoardLocked = false
            onPuzzleWrong?()
        }
    }
    
    func makeOpponentMove() {
        guard let opMoveStringUCI = puzzleValidator?.consumeNextMove() else { return }
        
        self.isBoardLocked = true
        let sourceStr = String(opMoveStringUCI.prefix(2))
        let targetStr = String(opMoveStringUCI.dropFirst(2).prefix(2))
        let promoStr = opMoveStringUCI.count == 5 ? String(opMoveStringUCI.last!) : nil
        
        if let sourcePieceView = pieceImageViews[sourceStr], let targetSquareView = squareViews[targetStr] {
            let ghost = NSImageView(image: sourcePieceView.image ?? NSImage())
            ghost.imageScaling = .scaleProportionallyUpOrDown
            ghost.frame = overlayView.convert(sourcePieceView.bounds, from: sourcePieceView)
            overlayView.addSubview(ghost)
            sourcePieceView.isHidden = true
            
            let targetCenterInOverlay = overlayView.convert(CGPoint(x: targetSquareView.bounds.midX, y: targetSquareView.bounds.midY), from: targetSquareView)
            
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.3
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                let newX = targetCenterInOverlay.x - ghost.frame.width / 2.0
                let newY = targetCenterInOverlay.y - ghost.frame.height / 2.0
                ghost.animator().frame = CGRect(x: newX, y: newY, width: ghost.frame.width, height: ghost.frame.height)
            }, completionHandler: { [weak self] in
                ghost.removeFromSuperview()
                _ = self?.engine?.move(from: sourceStr, to: targetStr, promotion: promoStr)
                self?.clearHighlights()
                self?.renderPieces()
                self?.highlightViews[sourceStr]?.isHidden = false
                self?.highlightViews[targetStr]?.isHidden = false
                
                if self?.puzzleValidator?.isCompleted == true {
                    self?.isPuzzleCompleted = true
                    self?.onPuzzleCompleted?()
                } else {
                    self?.isBoardLocked = false
                }
            })
        } else {
            _ = self.engine?.move(from: sourceStr, to: targetStr, promotion: promoStr)
            self.clearHighlights()
            self.renderPieces()
            self.isBoardLocked = false
        }
    }
}
