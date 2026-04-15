import SpriteKit
import StoreKit
import UIKit

// swiftlint:disable type_body_length file_length

// MARK: - Main Scene (Entry Point & Layout Orchestrator)

final class AbyssalPlayfieldScene: SKScene {

    // MARK: Vesper Services
    let vesperLedger = VesperLedger()
    let helixOracle = HelixScoringOracle()

    // MARK: Scene Nodes
    let backdropNode = SKNode()
    let panelNode = SKNode()
    let arenaNode = SKNode()
    let duelHudPlate = SKShapeNode(rectOf: CGSize(width: 100, height: 50), cornerRadius: 20)
    var duelHudWidth: CGFloat = 260
    var arenaOmenY: CGFloat = 0
    var arenaDiceY: CGFloat = -90
    var arenaSpanWidth: CGFloat = 320

    // MARK: HUD Glyphs
    let mastheadGlyph = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
    let subheadGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
    let guidanceGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)

    let tallyGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
    let apexGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
    let streakGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
    let roundsGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)

    // MARK: Buttons
    var playRune: LiminalRuneButton?
    var dailyRune: LiminalRuneButton?
    var settingsRune: LiminalRuneButton?
    var leaderboardRune: LiminalRuneButton?
    var homeRune: LiminalRuneButton?
    var rollRune: LiminalRuneButton?

    // MARK: State
    var modalNode: ObsidianModalNode?
    var leaderboardPageRoot: SKNode?
    var leaderboardPageIndex: Int = 0
    var leaderboardModeSigil: String? = nil
    var howToPageRoot: SKNode?
    var howToPageIndex: Int = 0

    var runicFluxState: RunicFluxState = .home
    var aetherMode: AetherDiceMode = .randomDigits
    var selectedMagnitude: Int = 4
    var targumDigits: [Int] = []
    var omenGlyphs: [SKLabelNode] = []
    var diceGlyphs: [SKSpriteNode] = []
    var zenithTier: Int = 1
    var zenithNeed: Int = 0

    var chromaPulseEnabled = true
    var kineticPulseEnabled = true
    var firstGuideShown = false

    // Odd Even Siege
    var siegeParityRule: Int = 0
    var siegeGuess: Int = -1
    var siegeRolledDigits: [Int] = []
    var siegeTargetDigits: [Int] = []

    // Blitz Countdown
    var blitzTarget: Int = 0
    var blitzRolledDigits: [Int] = []
    var blitzTimerNode: SKLabelNode?
    var blitzTimeLeft: TimeInterval = 0
    var blitzSequenceCount: Int = 0
    var blitzCurDigits: [Int] = []
    var blitzRoundActive: Bool = false
    var blitzTimerStarted: Bool = false
    let blitzTotalSpan: TimeInterval = 12.0
    let blitzPerRollSpan: TimeInterval = 1.6

    let tumbleSpan: TimeInterval = 3.0
    let tutorialVaultKey = "tozu.onboard.guideShown"

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = .black
        buildBackdropIfNeeded()
        buildStaticHUDIfNeeded()
        applyLayout()
        showHome()
        maybeShowFirstGuide()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        applyLayout()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let pt = touches.first?.location(in: self) else { return }
        let hit = atPoint(pt)
        guard let rune = traverseRune(from: hit), rune.alpha > 0.7 else { return }
        rune.reactPulse()
    }

    // MARK: - Scene Setup

    private func buildBackdropIfNeeded() {
        guard backdropNode.parent == nil else { return }
        addChild(backdropNode)

        let nebula = SKShapeNode(rectOf: CGSize(width: 2200, height: 3000))
        nebula.fillColor = UIColor(red: 0.06, green: 0.07, blue: 0.20, alpha: 1)
        nebula.strokeColor = .clear
        backdropNode.addChild(nebula)

        for _ in 0..<42 {
            let shard = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...2.7))
            shard.fillColor = Bool.random() ? ChromaticMythos.solaris : ChromaticMythos.mintflare
            shard.strokeColor = .clear
            shard.alpha = CGFloat.random(in: 0.18...0.82)
            shard.position = CGPoint(x: CGFloat.random(in: -1100...1100), y: CGFloat.random(in: -1400...1400))
            let flicker = SKAction.sequence([
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.1...0.85), duration: Double.random(in: 0.8...1.6)),
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.2...0.9), duration: Double.random(in: 0.9...1.8))
            ])
            shard.run(SKAction.repeatForever(flicker))
            backdropNode.addChild(shard)
        }
    }

    private func buildStaticHUDIfNeeded() {
        guard panelNode.parent == nil else { return }
        addChild(panelNode)
        addChild(arenaNode)

        duelHudPlate.fillColor = UIColor(red: 0.09, green: 0.15, blue: 0.34, alpha: 0.92)
        duelHudPlate.strokeColor = ChromaticMythos.solaris
        duelHudPlate.lineWidth = 2
        duelHudPlate.glowWidth = 6
        duelHudPlate.alpha = 0
        duelHudPlate.zPosition = 4
        panelNode.addChild(duelHudPlate)

        mastheadGlyph.text = "DICE NUMBER"
        mastheadGlyph.fontColor = ChromaticMythos.solaris
        mastheadGlyph.zPosition = 5
        panelNode.addChild(mastheadGlyph)

        subheadGlyph.text = "A casual puzzle of precision and luck"
        subheadGlyph.fontColor = ChromaticMythos.ivory
        subheadGlyph.zPosition = 5
        panelNode.addChild(subheadGlyph)

        guidanceGlyph.fontColor = ChromaticMythos.mintflare
        guidanceGlyph.numberOfLines = 0
        guidanceGlyph.horizontalAlignmentMode = .center
        guidanceGlyph.verticalAlignmentMode = .center
        guidanceGlyph.zPosition = 5
        panelNode.addChild(guidanceGlyph)

        [tallyGlyph, apexGlyph, streakGlyph, roundsGlyph].forEach {
            $0.fontColor = ChromaticMythos.ivory
            $0.horizontalAlignmentMode = .left
            $0.verticalAlignmentMode = .center
            $0.zPosition = 5
            panelNode.addChild($0)
        }

        playRune = forgeRune(title: "Play", width: 220, fill: ChromaticMythos.ember) { [weak self] in
            self?.showGameEntry()
        }
        dailyRune = forgeRune(title: "Daily Challenge", width: 220, fill: UIColor(red: 0.93, green: 0.53, blue: 0.24, alpha: 1)) { [weak self] in
            self?.startDailyChallenge()
        }
        settingsRune = forgeRune(title: "Settings", width: 220, fill: UIColor(red: 0.29, green: 0.62, blue: 0.88, alpha: 1)) { [weak self] in
            self?.showSettings()
        }
        leaderboardRune = forgeRune(title: "Leaderboard", width: 220, fill: UIColor(red: 0.58, green: 0.43, blue: 0.90, alpha: 1)) { [weak self] in
            self?.showLeaderboardPage()
        }
        homeRune = forgeRune(title: "Home", width: 144, fill: UIColor(white: 0.2, alpha: 1)) { [weak self] in
            self?.showHome()
        }
        rollRune = forgeRune(title: "ROLL", width: 190, fill: ChromaticMythos.mintflare) { [weak self] in
            self?.commenceTumble()
        }
        rollRune?.setDormant(true)

        refreshScoreboard()
    }

    // MARK: - Layout

    func applyLayout() {
        let panelW = min(size.width * 0.92, 660)
        let duoColumnGap = min(220, panelW * 0.56)
        let leftColX = -duoColumnGap * 0.5
        let rightColX = duoColumnGap * 0.5
        let halfH = size.height * 0.5
        let topSafeInset = view?.safeAreaInsets.top ?? 0
        let bottomSafeInset = view?.safeAreaInsets.bottom ?? 0
        let topLimit = halfH - topSafeInset - 16
        let bottomLimit = -halfH + bottomSafeInset + 16
        let isGameStage = isGameplayState()

        mastheadGlyph.fontSize = clamp(22, halfH * 0.09, 38)
        mastheadGlyph.position = CGPoint(x: 0, y: topLimit - 24)

        subheadGlyph.fontSize = clamp(13, size.width * 0.038, 18)
        subheadGlyph.position = CGPoint(x: 0, y: topLimit - 58)

        let scoreBaseY: CGFloat
        let scoreGap: CGFloat = clamp(16, size.height * 0.024, 22)

        if isGameStage {
            let hudW = min(size.width * 0.9, 390)
            duelHudWidth = hudW
            duelHudPlate.path = CGPath(
                roundedRect: CGRect(x: -hudW * 0.5, y: -33, width: hudW, height: 66),
                cornerWidth: 20, cornerHeight: 20,
                transform: nil
            )
            duelHudPlate.position = CGPoint(x: 0, y: topLimit - 34)

            guidanceGlyph.fontSize = clamp(13, size.width * 0.034, 16)
            guidanceGlyph.preferredMaxLayoutWidth = hudW - 28
            guidanceGlyph.position = duelHudPlate.position

            scoreBaseY = topLimit - 98

            arenaOmenY = scoreBaseY - scoreGap - 62
            arenaDiceY = arenaOmenY - 102
            arenaSpanWidth = min(size.width * 0.94, 620)
        } else {
            let hudW = min(size.width * 0.9, 390)
            duelHudWidth = hudW
            duelHudPlate.path = CGPath(
                roundedRect: CGRect(x: -hudW * 0.5, y: -33, width: hudW, height: 66),
                cornerWidth: 20, cornerHeight: 20,
                transform: nil
            )
            duelHudPlate.position = CGPoint(x: 0, y: topLimit - 34)

            guidanceGlyph.fontSize = clamp(12, size.width * 0.035, 17)
            guidanceGlyph.preferredMaxLayoutWidth = panelW - 20
            guidanceGlyph.position = CGPoint(x: 0, y: topLimit - 106)

            scoreBaseY = topLimit - 154

            arenaOmenY = scoreBaseY - scoreGap - 56
            arenaDiceY = arenaOmenY - 100
            arenaSpanWidth = min(size.width * 0.86, 580)
        }

        tallyGlyph.fontSize = clamp(11, size.width * 0.03, 15)
        apexGlyph.fontSize = tallyGlyph.fontSize
        streakGlyph.fontSize = tallyGlyph.fontSize
        roundsGlyph.fontSize = tallyGlyph.fontSize

        tallyGlyph.horizontalAlignmentMode = .center
        streakGlyph.horizontalAlignmentMode = .center
        apexGlyph.horizontalAlignmentMode = .center
        roundsGlyph.horizontalAlignmentMode = .center

        tallyGlyph.position = CGPoint(x: leftColX, y: scoreBaseY)
        apexGlyph.position = CGPoint(x: rightColX, y: scoreBaseY)
        streakGlyph.position = CGPoint(x: leftColX, y: scoreBaseY - scoreGap)
        roundsGlyph.position = CGPoint(x: rightColX, y: scoreBaseY - scoreGap)

        let menuStartY = scoreBaseY - scoreGap * 2 - 22 - 80
        let menuButtonHeight: CGFloat = 58
        let menuGap = max(menuButtonHeight + 8, clamp(58, size.height * 0.082, 74))
        playRune?.position = CGPoint(x: 0, y: menuStartY)
        dailyRune?.position = CGPoint(x: 0, y: menuStartY - menuGap)
        settingsRune?.position = CGPoint(x: 0, y: menuStartY - menuGap * 2)
        leaderboardRune?.position = CGPoint(x: 0, y: menuStartY - menuGap * 3)

        let controlY = bottomLimit + 40
        homeRune?.position = CGPoint(x: -panelW * 0.30, y: controlY)
        rollRune?.position = CGPoint(x: panelW * 0.22, y: controlY)

        layoutArena()

        if runicFluxState == .digitPicker {
            showDigitPicker()
        } else if runicFluxState == .modePicker {
            showModePicker()
        }
    }

    // MARK: - Scene Navigation

    func showHome() {
        runicFluxState = .home
        clearRoundBoard()
        clearLeaderboardPage()
        clearHowToPage()
        hideModal()

        setMenuVisible(true)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)
        guidanceGlyph.text = "Select Play to begin. Explore How To Play and Settings before your first round."
    }

    func showGameEntry() {
        runicFluxState = .modePicker
        clearLeaderboardPage()
        clearHowToPage()
        setMenuVisible(false)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)
        showModePicker()
    }

    func startDailyChallenge() {
        let weekday = Calendar.current.component(.weekday, from: Date())
        selectedMagnitude = 3 + (weekday % 5)
        aetherMode = .randomDigits
        runicFluxState = .digitPicker
        clearLeaderboardPage()
        clearHowToPage()
        setMenuVisible(false)
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        igniteRound(with: selectedMagnitude)
        guidanceGlyph.text = "Daily Challenge active: \(selectedMagnitude)-digit round."
    }

    // MARK: - Board & Modal Cleanup

    func hideModal() {
        modalNode?.removeFromParent()
        modalNode = nil
    }

    func clearRoundBoard() {
        for omen in omenGlyphs { omen.removeFromParent() }
        for die in diceGlyphs {
            die.removeAction(forKey: "tumble")
            die.removeAction(forKey: "siegeTumble")
            die.removeAction(forKey: "blitzTumble")
            die.removeFromParent()
        }
        omenGlyphs.removeAll()
        diceGlyphs.removeAll()
        targumDigits.removeAll()
        removeAllActions()
        clearBlitzTimer()
        siegeGuess = -1
        siegeRolledDigits.removeAll()
        siegeTargetDigits.removeAll()
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)
    }

    func clearLeaderboardPage() {
        leaderboardPageRoot?.removeFromParent()
        leaderboardPageRoot = nil
        leaderboardPageIndex = 0
        leaderboardModeSigil = nil
    }

    func clearHowToPage() {
        howToPageRoot?.removeFromParent()
        howToPageRoot = nil
        howToPageIndex = 0
    }

    func refreshScoreboard() {
        tallyGlyph.text = "Session: \(vesperLedger.cumulativeGleam)"
        apexGlyph.text = "Best: \(vesperLedger.apexGleam)"
        streakGlyph.text = "Streak: \(vesperLedger.streakGimbal)"
        roundsGlyph.text = "Rounds: \(vesperLedger.roundTally)"
    }

    // MARK: - Chrome & State Helpers

    func applyGameChrome(homeVisible: Bool, rollVisible: Bool, rollDormant: Bool) {
        homeRune?.setDormant(!homeVisible)
        homeRune?.alpha = homeVisible ? 1.0 : 0.0

        rollRune?.setDormant(rollDormant)
        rollRune?.alpha = rollVisible ? (rollDormant ? 0.55 : 1.0) : 0.0

        let isGameStage = isGameplayState()
        mastheadGlyph.alpha = isGameStage ? 0.0 : 1.0
        subheadGlyph.alpha = isGameStage ? 0.0 : 1.0
        duelHudPlate.alpha = isGameStage ? 1.0 : 0.0
        guidanceGlyph.fontColor = isGameStage ? ChromaticMythos.ivory : ChromaticMythos.mintflare
        let halfH = size.height * 0.5
        let topSafeInset = view?.safeAreaInsets.top ?? 0
        let topLimit = halfH - topSafeInset - 16
        if isGameStage {
            guidanceGlyph.fontSize = clamp(13, size.width * 0.034, 16)
            guidanceGlyph.preferredMaxLayoutWidth = duelHudWidth - 28
            guidanceGlyph.position = duelHudPlate.position
        } else {
            guidanceGlyph.fontSize = clamp(12, size.width * 0.035, 17)
            guidanceGlyph.preferredMaxLayoutWidth = min(size.width * 0.92, 660) - 20
            guidanceGlyph.position = CGPoint(x: 0, y: topLimit - 106)
        }
    }

    func isGameplayState() -> Bool {
        switch runicFluxState {
        case .omenAnimating, .primed, .tumbling, .verdict,
             .siegeGuessing, .siegeRolling, .siegeVerdict,
             .blitzActive, .blitzTumbling, .blitzVerdict:
            return true
        default:
            return false
        }
    }

    func setMenuVisible(_ visible: Bool) {
        let alpha: CGFloat = visible ? 1 : 0
        [playRune, dailyRune, settingsRune, leaderboardRune].forEach { $0?.alpha = alpha }
    }
}
