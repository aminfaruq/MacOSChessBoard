import AppKit
internal import SnapKit

extension MacOSChessBoardView {
    
    func setupContainers() {
        addSubview(boardContainer)
        boardContainer.wantsLayer = true
        boardContainer.snp.makeConstraints { make in make.edges.equalToSuperview() }
        
        addSubview(overlayView)
        overlayView.wantsLayer = true
        overlayView.snp.makeConstraints { make in make.edges.equalToSuperview() }
    }
    
    func setupBoardGrid() {
        boardContainer.subviews.forEach { $0.removeFromSuperview() }
        squareViews.removeAll()
        highlightViews.removeAll()
        checkHighlightViews.removeAll()
        
        var previousRowView: NSView? = nil
        
        for rank in geometry.ranks {
            let rowStack = NSStackView()
            rowStack.wantsLayer = true
            rowStack.orientation = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 0
            boardContainer.addSubview(rowStack)
            
            rowStack.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview()
                if let prev = previousRowView { make.top.equalTo(prev.snp.bottom) }
                else { make.top.equalToSuperview() }
                make.height.equalToSuperview().multipliedBy(1.0 / 8.0)
            }
            previousRowView = rowStack
            
            for file in geometry.files {
                let squareString = "\(file)\(rank)"
                let squareView = NSView()
                squareView.wantsLayer = true
                let isLight = (Int(file.unicodeScalars.first!.value) + rank) % 2 != 0
                squareView.layer?.backgroundColor = isLight ? lightSquareColor.cgColor : darkSquareColor.cgColor
                
                rowStack.addArrangedSubview(squareView)
                squareViews[squareString] = squareView
                squareView.setAccessibilityIdentifier(squareString)
                
                let highlightOverlay = NSView()
                highlightOverlay.wantsLayer = true
                highlightOverlay.layer?.backgroundColor = highlightColor.cgColor
                highlightOverlay.isHidden = true
                squareView.addSubview(highlightOverlay)
                highlightOverlay.snp.makeConstraints { make in make.edges.equalToSuperview() }
                highlightViews[squareString] = highlightOverlay
                
                let checkOverlay = NSView()
                checkOverlay.wantsLayer = true
                checkOverlay.layer?.backgroundColor = NSColor(red: 0.89, green: 0.15, blue: 0.15, alpha: 0.7).cgColor
                checkOverlay.isHidden = true
                squareView.addSubview(checkOverlay)
                checkOverlay.snp.makeConstraints { make in make.edges.equalToSuperview() }
                checkHighlightViews[squareString] = checkOverlay
                
                if file == geometry.files.first {
                    let label = NSTextField(labelWithString: "\(rank)")
                    label.font = .boldSystemFont(ofSize: 12)
                    label.textColor = isLight ? darkSquareColor : lightSquareColor
                    squareView.addSubview(label)
                    label.snp.makeConstraints { make in make.top.leading.equalToSuperview().inset(3) }
                }
                
                if rank == geometry.ranks.last {
                    let label = NSTextField(labelWithString: file)
                    label.font = .boldSystemFont(ofSize: 12)
                    label.textColor = isLight ? darkSquareColor : lightSquareColor
                    squareView.addSubview(label)
                    label.snp.makeConstraints { make in make.bottom.trailing.equalToSuperview().inset(3) }
                }
            }
        }
    }
    
    func setupGestures() {
        interactionHandler.setup(in: boardContainer) { [weak self] point in
            return self?.geometry.squareString(at: point)
        }
        
        interactionHandler.onSquareTapped = { [weak self] sq in self?.processTap(on: sq) }
        interactionHandler.onDragBegan = { [weak self] sq, loc in self?.processDragBegan(at: sq, location: loc) }
        interactionHandler.onDragChanged = { [weak self] trans in self?.processDragChanged(translation: trans) }
        interactionHandler.onPieceMoved = { [weak self] src, tgt in self?.processDragEnded(from: src, to: tgt) }
        interactionHandler.onDragCancelled = { [weak self] in
            self?.clearLegalMoveHints()
            self?.animateSnapback { self?.clearHighlights() }
        }
    }
}
