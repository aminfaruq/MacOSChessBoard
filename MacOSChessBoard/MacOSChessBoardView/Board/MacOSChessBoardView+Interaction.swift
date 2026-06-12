import AppKit

extension MacOSChessBoardView {
    
    func processTap(on clickedSquareStr: String) {
        guard !isBoardLocked, !isPuzzleCompleted, let engine = engine else { return }
        
        if let sourceStr = selectedSquareString {
            if sourceStr == clickedSquareStr {
                selectedSquareString = nil
                clearLegalMoveHints(); clearHighlights(); return
            }
            
            if isPromotionMove(from: sourceStr, to: clickedSquareStr) {
                showPromotionDialog(from: sourceStr, to: clickedSquareStr) { [weak self] choice in
                    if let choice = choice { self?.processUserMove(from: sourceStr, to: clickedSquareStr, promotionChar: choice) }
                }
            } else {
                processUserMove(from: sourceStr, to: clickedSquareStr)
            }
        } else {
            if let piece = engine.piece(at: clickedSquareStr), piece.color == engine.sideToMove {
                selectedSquareString = clickedSquareStr
                clearHighlights()
                highlightViews[clickedSquareStr]?.isHidden = false
                showLegalMoveHints(for: clickedSquareStr)
            }
        }
    }
    
    func processDragBegan(at startSquareStr: String, location: CGPoint) {
        guard !isBoardLocked, !isPuzzleCompleted, let engine = engine else { return }
        guard let piece = engine.piece(at: startSquareStr), piece.color == engine.sideToMove,
              let originalPieceView = pieceImageViews[startSquareStr] else { return }
        
        showLegalMoveHints(for: startSquareStr)
        
        let ghost = NSImageView(image: originalPieceView.image ?? NSImage())
        ghost.imageScaling = .scaleProportionallyUpOrDown
        
        let convertedFrame = overlayView.convert(originalPieceView.bounds, from: originalPieceView)
        ghost.frame = convertedFrame
        overlayView.addSubview(ghost)
        ghostPieceView = ghost
        dragStartOriginalFrame = ghost.frame
        
        originalPieceView.isHidden = true
        
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.1
            let newWidth = ghost.frame.width * 1.3
            let newHeight = ghost.frame.height * 1.3
            let newX = ghost.frame.midX - newWidth / 2.0
            let newY = ghost.frame.midY - newHeight / 2.0
            ghost.animator().frame = CGRect(x: newX, y: newY, width: newWidth, height: newHeight)
        }, completionHandler: nil)
        
        selectedSquareString = nil
        clearHighlights()
        highlightViews[startSquareStr]?.isHidden = false
    }
    
    func processDragChanged(translation: CGPoint) {
        guard let ghost = ghostPieceView else { return }
        let currentScaleFrame = ghost.frame
        let newX = dragStartOriginalFrame.midX + translation.x - currentScaleFrame.width / 2.0
        let newY = dragStartOriginalFrame.midY + translation.y - currentScaleFrame.height / 2.0
        ghost.frame = CGRect(x: newX, y: newY, width: currentScaleFrame.width, height: currentScaleFrame.height)
    }
    
    func processDragEnded(from sourceStr: String, to targetStr: String) {
        clearLegalMoveHints()
        if isPromotionMove(from: sourceStr, to: targetStr) {
            if let targetView = squareViews[targetStr] {
                let targetCenter = overlayView.convert(CGPoint(x: targetView.bounds.midX, y: targetView.bounds.midY), from: targetView)
                NSAnimationContext.runAnimationGroup({ context in
                    context.duration = 0.1
                    if let ghost = self.ghostPieceView {
                        let newX = targetCenter.x - ghost.frame.width / 2.0
                        let newY = targetCenter.y - ghost.frame.height / 2.0
                        ghost.animator().frame = CGRect(x: newX, y: newY, width: ghost.frame.width, height: ghost.frame.height)
                    }
                }, completionHandler: nil)
            }
            showPromotionDialog(from: sourceStr, to: targetStr) { [weak self] choice in
                if let choice = choice { self?.processUserMove(from: sourceStr, to: targetStr, promotionChar: choice) }
                else { self?.animateSnapback { self?.clearHighlights() } }
            }
        } else {
            processUserMove(from: sourceStr, to: targetStr)
        }
    }
}
