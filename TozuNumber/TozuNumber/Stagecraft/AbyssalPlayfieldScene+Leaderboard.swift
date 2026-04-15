import SpriteKit
import UIKit

// MARK: - Leaderboard

extension AbyssalPlayfieldScene {

    private struct LeaderboardModeSpec {
        let title: String
        let sigil: String?
        let fill: UIColor
    }

    func showLeaderboardPage() {
        runicFluxState = .leaderboard
        clearLeaderboardPage()
        clearHowToPage()
        leaderboardModeSigil = nil
        setMenuVisible(false)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)
        guidanceGlyph.text = "Delta leaderboard by best precision."

        hideModal()
        let root = SKNode()
        root.zPosition = 120
        addChild(root)
        leaderboardPageRoot = root

        let frameW = min(size.width * 0.90, 580)
        let frameH = min(size.height * 0.72, 620)
        let frame = SKShapeNode(rectOf: CGSize(width: frameW, height: frameH), cornerRadius: 24)
        frame.fillColor = UIColor(red: 0.10, green: 0.13, blue: 0.28, alpha: 0.96)
        frame.strokeColor = ChromaticMythos.solaris
        frame.lineWidth = 2
        frame.glowWidth = 8
        root.addChild(frame)

        let titleGlyph = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
        titleGlyph.text = "Delta Leaderboard"
        titleGlyph.fontColor = ChromaticMythos.solaris
        titleGlyph.fontSize = clamp(21, frameW * 0.055, 28)
        titleGlyph.horizontalAlignmentMode = .center
        titleGlyph.verticalAlignmentMode = .center
        titleGlyph.position = CGPoint(x: 0, y: frameH * 0.40)
        root.addChild(titleGlyph)

        let hintGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
        hintGlyph.text = "Smaller delta ranks higher."
        hintGlyph.fontSize = 13
        hintGlyph.fontColor = ChromaticMythos.ivory.withAlphaComponent(0.88)
        hintGlyph.horizontalAlignmentMode = .center
        hintGlyph.verticalAlignmentMode = .center
        hintGlyph.position = CGPoint(x: 0, y: frameH * 0.33)
        root.addChild(hintGlyph)

        let modeSpecs: [LeaderboardModeSpec] = [
            .init(title: "All", sigil: nil, fill: UIColor(red: 0.38, green: 0.43, blue: 0.66, alpha: 1)),
            .init(title: "Random", sigil: "random", fill: UIColor(red: 0.74, green: 0.42, blue: 0.25, alpha: 1)),
            .init(title: "Poker", sigil: "poker", fill: UIColor(red: 0.34, green: 0.44, blue: 0.88, alpha: 1)),
            .init(title: "Tower", sigil: "tower", fill: UIColor(red: 0.20, green: 0.62, blue: 0.46, alpha: 1)),
            .init(title: "Siege", sigil: "siege", fill: UIColor(red: 0.78, green: 0.22, blue: 0.52, alpha: 1)),
            .init(title: "Blitz", sigil: "blitz", fill: UIColor(red: 0.92, green: 0.60, blue: 0.12, alpha: 1))
        ]

        let modeColumns = frameW >= 520 ? 6 : 3
        let modeGapX: CGFloat = 10
        let modeGapY: CGFloat = 10
        let modeHorizontalPadding: CGFloat = 28
        let modeButtonW = min(
            94,
            max(64, (frameW - modeHorizontalPadding * 2 - CGFloat(modeColumns - 1) * modeGapX) / CGFloat(modeColumns))
        )
        let modeButtonH: CGFloat = 36
        let modeTopY = frameH * 0.24

        for (index, spec) in modeSpecs.enumerated() {
            let col = index % modeColumns
            let row = index / modeColumns
            let rowItemCount = min(modeColumns, modeSpecs.count - row * modeColumns)
            let rowWidth = CGFloat(rowItemCount) * modeButtonW + CGFloat(max(rowItemCount - 1, 0)) * modeGapX
            let startX = -rowWidth * 0.5 + modeButtonW * 0.5

            let rune = LiminalRuneButton(
                glyphName: spec.title,
                size: CGSize(width: modeButtonW, height: modeButtonH),
                fill: spec.fill,
                edge: ChromaticMythos.solaris
            )
            rune.position = CGPoint(
                x: startX + CGFloat(col) * (modeButtonW + modeGapX),
                y: modeTopY - CGFloat(row) * (modeButtonH + modeGapY)
            )
            rune.onInvoke = { [weak self] in
                self?.leaderboardModeSigil = spec.sigil
                self?.leaderboardPageIndex = 0
                self?.renderLeaderboardPage()
            }
            root.addChild(rune)
        }

        let closeRune = LiminalRuneButton(
            glyphName: "X",
            size: CGSize(width: 40, height: 40),
            fill: UIColor(white: 0.18, alpha: 1.0),
            edge: ChromaticMythos.ivory
        )
        closeRune.position = CGPoint(x: frameW * 0.5 - 30, y: frameH * 0.5 - 30)
        closeRune.onInvoke = { [weak self] in
            self?.showHome()
        }
        root.addChild(closeRune)

        renderLeaderboardPage()
    }

    func renderLeaderboardPage() {
        guard let root = leaderboardPageRoot else { return }
        root.childNode(withName: "lb_rows")?.removeFromParent()

        let frameW = min(size.width * 0.90, 580)
        let frameH = min(size.height * 0.72, 620)
        let rowLayer = SKNode()
        rowLayer.name = "lb_rows"
        rowLayer.zPosition = 2
        root.addChild(rowLayer)

        let entries = vesperLedger.summonTopLaurels(limit: 200, modeSigil: leaderboardModeSigil)
        let forge = DateFormatter()
        forge.dateFormat = "MM-dd HH:mm"
        forge.locale = Locale(identifier: "en_US_POSIX")

        let rowWidth = frameW * 0.84
        let modeColumns = frameW >= 520 ? 6 : 3
        let modeRows = Int(ceil(6.0 / Double(modeColumns)))
        let modeButtonH: CGFloat = 36
        let modeGapY: CGFloat = 10
        let modeTopY = frameH * 0.24
        let modeBottomY = modeTopY - CGFloat(modeRows - 1) * (modeButtonH + modeGapY) - modeButtonH * 0.5
        let rowStartY = modeBottomY - 24
        let rowGap: CGFloat = 42
        let pagerY = -frameH * 0.5 + 62
        let pageGlyphY = pagerY + 40
        let rowBottomY = pageGlyphY + 26
        let pageSize = max(1, Int(((rowStartY - rowBottomY) / rowGap).rounded(.down)) + 1)
        let pageCount = max(1, Int(ceil(Double(max(entries.count, 1)) / Double(pageSize))))
        leaderboardPageIndex = min(max(0, leaderboardPageIndex), pageCount - 1)

        let start = leaderboardPageIndex * pageSize
        let end = min(entries.count, start + pageSize)
        let pageEntries = Array(entries[start..<end])

        if pageEntries.isEmpty {
            let emptyGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
            emptyGlyph.text = "No rounds yet. Play to create ranks."
            emptyGlyph.fontSize = 15
            emptyGlyph.fontColor = ChromaticMythos.ivory
            emptyGlyph.horizontalAlignmentMode = .center
            emptyGlyph.verticalAlignmentMode = .center
            emptyGlyph.position = CGPoint(x: 0, y: 30)
            rowLayer.addChild(emptyGlyph)
        } else {
            for (idx, item) in pageEntries.enumerated() {
                let rowY = rowStartY - CGFloat(idx) * rowGap
                let rank = start + idx + 1
                let stamp = forge.string(from: Date(timeIntervalSince1970: item.epochStamp))

                let plate = SKShapeNode(rectOf: CGSize(width: rowWidth, height: 36), cornerRadius: 10)
                plate.fillColor = UIColor(red: 0.13, green: 0.17, blue: 0.35, alpha: 0.84)
                plate.strokeColor = ChromaticMythos.ivory.withAlphaComponent(0.2)
                plate.lineWidth = 1
                plate.position = CGPoint(x: 0, y: rowY + 1)
                rowLayer.addChild(plate)

                let leftGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
                leftGlyph.text = "#\(rank)   Δ\(item.delta)   \(item.modeSigil.uppercased())"
                leftGlyph.fontSize = 13
                leftGlyph.fontColor = ChromaticMythos.ivory
                leftGlyph.horizontalAlignmentMode = .left
                leftGlyph.verticalAlignmentMode = .center
                leftGlyph.position = CGPoint(x: -rowWidth * 0.44, y: rowY + 1)
                rowLayer.addChild(leftGlyph)

                let timeGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
                timeGlyph.text = stamp
                timeGlyph.fontSize = 12
                timeGlyph.fontColor = ChromaticMythos.ivory.withAlphaComponent(0.95)
                timeGlyph.horizontalAlignmentMode = .right
                timeGlyph.verticalAlignmentMode = .center
                timeGlyph.position = CGPoint(x: rowWidth * 0.44, y: rowY + 1)
                rowLayer.addChild(timeGlyph)
            }
        }

        let pageGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
        let filterTag = leaderboardModeSigil?.uppercased() ?? "ALL"
        pageGlyph.text = "\(filterTag)  •  Page \(leaderboardPageIndex + 1) / \(pageCount)"
        pageGlyph.fontSize = 13
        pageGlyph.fontColor = ChromaticMythos.ivory.withAlphaComponent(0.85)
        pageGlyph.horizontalAlignmentMode = .center
        pageGlyph.verticalAlignmentMode = .center
        pageGlyph.position = CGPoint(x: 0, y: pageGlyphY)
        rowLayer.addChild(pageGlyph)

        let prevRune = LiminalRuneButton(
            glyphName: "Prev",
            size: CGSize(width: 110, height: 44),
            fill: UIColor(red: 0.24, green: 0.33, blue: 0.60, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        let pagerX = min(frameW * 0.26, 98)
        prevRune.position = CGPoint(x: -pagerX, y: pagerY)
        prevRune.setDormant(leaderboardPageIndex == 0)
        prevRune.onInvoke = { [weak self] in
            guard let self, self.leaderboardPageIndex > 0 else { return }
            self.leaderboardPageIndex -= 1
            self.renderLeaderboardPage()
        }
        rowLayer.addChild(prevRune)

        let nextRune = LiminalRuneButton(
            glyphName: "Next",
            size: CGSize(width: 110, height: 44),
            fill: UIColor(red: 0.24, green: 0.60, blue: 0.46, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        nextRune.position = CGPoint(x: pagerX, y: pagerY)
        nextRune.setDormant(leaderboardPageIndex >= pageCount - 1)
        nextRune.onInvoke = { [weak self] in
            guard let self, self.leaderboardPageIndex < pageCount - 1 else { return }
            self.leaderboardPageIndex += 1
            self.renderLeaderboardPage()
        }
        rowLayer.addChild(nextRune)
    }
}
