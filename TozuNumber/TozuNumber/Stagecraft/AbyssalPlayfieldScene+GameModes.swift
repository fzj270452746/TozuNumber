import SpriteKit
import UIKit

// MARK: - Mode A: Random Dice Number

extension AbyssalPlayfieldScene {

    func igniteRound(with digitCount: Int) {
        selectedMagnitude = digitCount
        hideModal()
        clearRoundBoard()

        runicFluxState = .omenAnimating
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        targumDigits = (0..<digitCount).map { _ in Int.random(in: 1...6) }
        guidanceGlyph.text = "Target digits are forging..."

        buildArena(for: digitCount)
        runTargetAnimation()
    }
}

// MARK: - Mode B: Dice Poker

extension AbyssalPlayfieldScene {

    func ignitePokerForge() {
        hideModal()
        clearRoundBoard()
        runicFluxState = .primed
        aetherMode = .pokerForge
        selectedMagnitude = 5
        buildArena(for: 5)

        for idx in 0..<omenGlyphs.count {
            omenGlyphs[idx].text = "D\(idx + 1)"
            omenGlyphs[idx].fontSize = clamp(18, size.width * 0.05, 24)
            diceGlyphs[idx].alpha = 1
            diceGlyphs[idx].texture = SKTexture(imageNamed: "dnum-1")
        }

        guidanceGlyph.text = "Dice Poker: tap ROLL to deal 5 dice."
        applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: false)
    }

    func concludePokerForge(with finalDigits: [Int]) {
        let hand = invokePokerSigil(for: finalDigits)
        let handScore = hand.runeScore + finalDigits.reduce(0, +)
        let digest = VesperRoundDigest(
            targumDigits: finalDigits,
            rolledDigits: finalDigits,
            riftDelta: hand.deltaMark,
            emberScore: handScore,
            modeSigil: "poker"
        )
        vesperLedger.siphonDigest(digest)
        refreshScoreboard()

        let rolledText = finalDigits.map(String.init).joined(separator: " ")
        let summary = """
        Hand: \(hand.runeName)
        Dice: \(rolledText)
        Score +\(handScore)
        """
        guidanceGlyph.text = "Poker result: \(hand.runeName)"
        runicFluxState = .verdict
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        showVerdict(summary: summary)
    }

    private func invokePokerSigil(for dice: [Int]) -> (runeName: String, runeScore: Int, deltaMark: Int) {
        let counts = Dictionary(grouping: dice, by: { $0 }).mapValues(\.count)
        let tuples = counts.values.sorted(by: >)
        let sorted = dice.sorted()
        let isStraight = sorted == [1, 2, 3, 4, 5] || sorted == [2, 3, 4, 5, 6]

        if tuples == [5] { return ("Five of a Kind", 140, 0) }
        if tuples == [4, 1] { return ("Four of a Kind", 112, 1) }
        if tuples == [3, 2] { return ("Full House", 96, 2) }
        if isStraight { return ("Straight", 86, 3) }
        if tuples == [3, 1, 1] { return ("Three of a Kind", 72, 4) }
        if tuples == [2, 2, 1] { return ("Two Pair", 58, 5) }
        if tuples == [2, 1, 1, 1] { return ("One Pair", 44, 6) }
        return ("High Dice", 26, 7)
    }
}

// MARK: - Mode C: Tower Climb

extension AbyssalPlayfieldScene {

    func beginTowerFloor() {
        hideModal()
        clearRoundBoard()
        runicFluxState = .primed
        aetherMode = .towerAscend

        let diceCount = min(6, 3 + ((zenithTier - 1) / 2))
        selectedMagnitude = diceCount
        zenithNeed = (diceCount * 3) + zenithTier + 1
        buildArena(for: diceCount)

        for idx in 0..<omenGlyphs.count {
            omenGlyphs[idx].text = "•"
            omenGlyphs[idx].fontSize = clamp(20, size.width * 0.052, 28)
            diceGlyphs[idx].alpha = 1
            diceGlyphs[idx].texture = SKTexture(imageNamed: "dnum-1")
        }

        guidanceGlyph.text = "Tower floor \(zenithTier): roll total >= \(zenithNeed)."
        applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: false)
    }

    func concludeTowerFloor(with finalDigits: [Int]) {
        let total = finalDigits.reduce(0, +)
        let delta = abs(zenithNeed - total)
        let success = total >= zenithNeed
        let baseScore = success
            ? (30 + zenithTier * 12 + max(0, total - zenithNeed) * 4)
            : max(6, 14 - delta)
        let digest = VesperRoundDigest(
            targumDigits: [zenithNeed],
            rolledDigits: [total],
            riftDelta: delta,
            emberScore: baseScore,
            modeSigil: "tower"
        )
        vesperLedger.siphonDigest(digest)
        refreshScoreboard()

        runicFluxState = .verdict
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        hideModal()
        let modal = ObsidianModalNode(
            canvasSize: size,
            title: success ? "Floor Cleared" : "Tower Halted",
            body: "Need \(zenithNeed)  •  Rolled \(total)\nDelta \(delta)  •  Score +\(baseScore)"
        )
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let leftRune = LiminalRuneButton(
            glyphName: success ? "Next Floor" : "Retry Floor",
            size: CGSize(width: min(180, size.width * 0.4), height: 50),
            fill: ChromaticMythos.mintflare,
            edge: ChromaticMythos.solaris
        )
        leftRune.position = CGPoint(x: -88, y: -128)
        leftRune.onInvoke = { [weak self] in
            guard let self else { return }
            if success { self.zenithTier += 1 }
            self.beginTowerFloor()
        }
        modal.actionHost.addChild(leftRune)

        let rightRune = LiminalRuneButton(
            glyphName: "Home",
            size: CGSize(width: min(180, size.width * 0.4), height: 50),
            fill: UIColor(white: 0.24, alpha: 1),
            edge: ChromaticMythos.ivory
        )
        rightRune.position = CGPoint(x: 88, y: -128)
        rightRune.onInvoke = { [weak self] in
            self?.showHome()
        }
        modal.actionHost.addChild(rightRune)

        guidanceGlyph.text = success ? "Tower floor \(zenithTier) conquered." : "Tower run ended."
        modal.loomReveal()
    }
}

// MARK: - Mode D: Odd Even Siege

extension AbyssalPlayfieldScene {

    func igniteOddEvenSiege() {
        hideModal()
        clearRoundBoard()
        runicFluxState = .siegeGuessing
        aetherMode = .oddEvenSiege
        selectedMagnitude = 3

        siegeParityRule = Int.random(in: 0...1)
        siegeGuess = -1

        siegeTargetDigits = (0..<selectedMagnitude).map { _ in Int.random(in: 1...6) }
        let targetTotal = siegeTargetDigits.reduce(0, +)
        let parityLabel = siegeParityRule == 0 ? "EVEN" : "ODD"
        let parityColor = siegeParityRule == 0
            ? UIColor(red: 0.40, green: 0.72, blue: 1.0, alpha: 1)
            : UIColor(red: 1.0, green: 0.58, blue: 0.78, alpha: 1)

        buildArena(for: selectedMagnitude)
        for idx in 0..<selectedMagnitude {
            omenGlyphs[idx].text = String(siegeTargetDigits[idx])
            omenGlyphs[idx].fontColor = ChromaticMythos.solaris
            diceGlyphs[idx].alpha = 0
        }

        guidanceGlyph.text = "\(parityLabel) wins this round!"
        guidanceGlyph.fontColor = parityColor
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)

        let modal = ObsidianModalNode(
            canvasSize: size,
            title: "Odd Even Siege",
            body: "Target total will be \(targetTotal).\nRule: \(parityLabel) wins.\nPlace your guess before rolling!",
            preferredCardHeight: 300
        )
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let buttonW = min(size.width * 0.58, 240)
        let evenRune = LiminalRuneButton(
            glyphName: "EVEN",
            size: CGSize(width: buttonW, height: 54),
            fill: UIColor(red: 0.40, green: 0.72, blue: 1.0, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        evenRune.position = CGPoint(x: 0, y: -44)
        evenRune.onInvoke = { [weak self] in
            self?.siegeGuess = 0
            self?.hideModal()
            self?.startSiegeRoll()
        }
        modal.actionHost.addChild(evenRune)

        let oddRune = LiminalRuneButton(
            glyphName: "ODD",
            size: CGSize(width: buttonW, height: 54),
            fill: UIColor(red: 1.0, green: 0.58, blue: 0.78, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        oddRune.position = CGPoint(x: 0, y: -110)
        oddRune.onInvoke = { [weak self] in
            self?.siegeGuess = 1
            self?.hideModal()
            self?.startSiegeRoll()
        }
        modal.actionHost.addChild(oddRune)

        modal.loomReveal()
    }

    func startSiegeRoll() {
        runicFluxState = .siegeRolling
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        guidanceGlyph.text = "Rolling... Place your fate!"

        let dieCount = diceGlyphs.count
        let perDieSpan = max(0.38, min(0.58, tumbleSpan / Double(max(1, dieCount))))
        siegeRolledDigits = Array(repeating: 1, count: dieCount)

        for idx in 0..<dieCount {
            diceGlyphs[idx].alpha = 1
            let wait = SKAction.wait(forDuration: Double(idx) * perDieSpan)
            let cycle = SKAction.customAction(withDuration: perDieSpan) { node, _ in
                let val = Int.random(in: 1...6)
                (node as? SKSpriteNode)?.texture = SKTexture(imageNamed: "dnum-\(val)")
            }
            let settle = SKAction.run { [weak self] in
                guard let self else { return }
                let val = Int.random(in: 1...6)
                self.siegeRolledDigits[idx] = val
                self.diceGlyphs[idx].texture = SKTexture(imageNamed: "dnum-\(val)")
                if self.kineticPulseEnabled {
                    let bounce = SKAction.sequence([
                        SKAction.scale(to: self.diceGlyphs[idx].xScale * 1.12, duration: 0.07),
                        SKAction.scale(to: self.diceGlyphs[idx].xScale, duration: 0.08)
                    ])
                    self.diceGlyphs[idx].run(bounce)
                }
            }
            diceGlyphs[idx].run(.sequence([wait, cycle, settle]), withKey: "siegeTumble")
        }

        let totalRollingTime = Double(dieCount) * perDieSpan
        run(.sequence([
            .wait(forDuration: totalRollingTime + 0.9),
            .run { [weak self] in self?.concludeSiegeRoll() }
        ]))
    }

    func concludeSiegeRoll() {
        guard runicFluxState == .siegeRolling else { return }

        for die in diceGlyphs {
            die.removeAction(forKey: "siegeTumble")
        }

        let rolledTotal = siegeRolledDigits.reduce(0, +)
        let rolledParity = rolledTotal % 2
        let guessCorrect = (siegeGuess == rolledParity)
        let wonParity = siegeParityRule == 0 ? "Even" : "Odd"
        let actualParityStr = rolledParity == 0 ? "Even" : "Odd"

        let baseScore = guessCorrect ? 80 : 12
        let delta = abs(rolledTotal - siegeTargetDigits.reduce(0, +))
        let precisionBonus = max(0, 30 - delta * 3)
        let totalScore = baseScore + (guessCorrect ? precisionBonus : 0)

        let digest = VesperRoundDigest(
            targumDigits: siegeTargetDigits,
            rolledDigits: siegeRolledDigits,
            riftDelta: delta,
            emberScore: totalScore,
            modeSigil: "siege"
        )
        vesperLedger.siphonDigest(digest)
        refreshScoreboard()

        let guessStr = siegeGuess == 0 ? "Even" : "Odd"
        let summary: String
        if guessCorrect {
            summary = """
            Your guess: \(guessStr)
            Rolled total: \(rolledTotal) (\(actualParityStr))
            Rule: \(wonParity) wins ✓
            Precision delta: \(delta)
            Score +\(totalScore)
            """
        } else {
            summary = """
            Your guess: \(guessStr)
            Rolled total: \(rolledTotal) (\(actualParityStr))
            Rule: \(wonParity) wins ✗
            Precision delta: \(delta)
            Score +\(totalScore)
            """
        }

        guidanceGlyph.text = guessCorrect ? "Siege Victory!" : "Siege failed..."
        runicFluxState = .siegeVerdict
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        showSiegeVerdict(summary: summary, won: guessCorrect)
    }

    func showSiegeVerdict(summary: String, won: Bool) {
        hideModal()
        let titleText = won ? "Siege Victory!" : "Siege Failed"
        let modal = ObsidianModalNode(canvasSize: size, title: titleText, body: summary)
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let duoOffset = min(96, size.width * 0.22)
        let duoWidth = min(180, max(132, size.width * 0.38))

        let replayRune = LiminalRuneButton(
            glyphName: "Play Again",
            size: CGSize(width: duoWidth, height: 52),
            fill: ChromaticMythos.mintflare,
            edge: ChromaticMythos.solaris
        )
        replayRune.position = CGPoint(x: -duoOffset, y: -148)
        replayRune.onInvoke = { [weak self] in
            self?.igniteOddEvenSiege()
        }
        modal.actionHost.addChild(replayRune)

        let modeRune = LiminalRuneButton(
            glyphName: "Choose Mode",
            size: CGSize(width: duoWidth, height: 52),
            fill: ChromaticMythos.ember,
            edge: ChromaticMythos.solaris
        )
        modeRune.position = CGPoint(x: duoOffset, y: -148)
        modeRune.onInvoke = { [weak self] in
            self?.showModePicker()
        }
        modal.actionHost.addChild(modeRune)

        modal.loomReveal()
    }
}

// MARK: - Mode E: Blitz Countdown

extension AbyssalPlayfieldScene {

    func igniteBlitzCountdown() {
        hideModal()
        clearRoundBoard()
        clearBlitzTimer()
        runicFluxState = .blitzActive
        aetherMode = .blitzCountdown
        selectedMagnitude = 4

        blitzTarget = Int.random(in: 14...30)
        blitzRolledDigits = []
        blitzCurDigits = []
        blitzSequenceCount = 0
        blitzRoundActive = true

        buildArena(for: selectedMagnitude)
        for idx in 0..<selectedMagnitude {
            omenGlyphs[idx].text = "?"
            omenGlyphs[idx].fontColor = ChromaticMythos.solaris.withAlphaComponent(0.5)
            diceGlyphs[idx].alpha = 0
        }

        createBlitzTimer()

        guidanceGlyph.text = "Target: \(blitzTarget)  — Tap ROLL to start!"
        guidanceGlyph.fontColor = ChromaticMythos.solaris
        applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: false)
    }

    func createBlitzTimer() {
        clearBlitzTimer()
        let node = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
        node.text = "--.-s"
        node.fontColor = ChromaticMythos.ember
        node.fontSize = clamp(18, size.width * 0.06, 26)
        node.verticalAlignmentMode = .center
        node.horizontalAlignmentMode = .center
        node.zPosition = 6
        node.name = "blitzTimer"
        node.alpha = 0
        panelNode.addChild(node)
        blitzTimerNode = node

        let topSafeInset = view?.safeAreaInsets.top ?? 0
        let halfH = size.height * 0.5
        let timerY = halfH - topSafeInset - 90
        node.position = CGPoint(x: 0, y: timerY)
    }

    func clearBlitzTimer() {
        blitzTimerNode?.removeFromParent()
        blitzTimerNode = nil
        blitzRoundActive = false
        blitzTimerStarted = false
        removeAction(forKey: "blitzCountdown")
    }

    func startBlitzCountdown() {
        blitzTimeLeft = blitzTotalSpan
        blitzTimerStarted = true
        runicFluxState = .blitzActive

        let tick = SKAction.run { [weak self] in
            guard let self else { return }
            self.blitzTimeLeft -= 0.1
            if self.blitzTimeLeft <= 0 {
                self.blitzTimeLeft = 0
                self.concludeBlitzRound()
            }
            let secs = max(0, self.blitzTimeLeft)
            if secs <= 3 {
                self.blitzTimerNode?.fontColor = ChromaticMythos.ember
            } else {
                self.blitzTimerNode?.fontColor = ChromaticMythos.solaris
            }
            self.blitzTimerNode?.text = String(format: "%.1fs", secs)
        }

        let seq = SKAction.sequence([tick, SKAction.wait(forDuration: 0.1)])
        run(.repeatForever(seq), withKey: "blitzCountdown")
    }

    func commenceBlitzRoll() {
        guard runicFluxState == .blitzActive || runicFluxState == .blitzTumbling else { return }
        runicFluxState = .blitzTumbling
        applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: true)
        guidanceGlyph.text = "Rolling..."

        let dieCount = selectedMagnitude
        let perDieSpan = max(0.28, min(0.48, blitzPerRollSpan / Double(max(1, dieCount))))
        var roundDigits = Array(repeating: 1, count: dieCount)

        for idx in 0..<dieCount {
            diceGlyphs[idx].alpha = 1
            let wait = SKAction.wait(forDuration: Double(idx) * perDieSpan)
            let cycle = SKAction.customAction(withDuration: perDieSpan) { node, _ in
                let val = Int.random(in: 1...6)
                (node as? SKSpriteNode)?.texture = SKTexture(imageNamed: "dnum-\(val)")
            }
            let settle = SKAction.run { [weak self] in
                guard let self else { return }
                let val = Int.random(in: 1...6)
                roundDigits[idx] = val
                self.diceGlyphs[idx].texture = SKTexture(imageNamed: "dnum-\(val)")
            }
            diceGlyphs[idx].run(.sequence([wait, cycle, settle]), withKey: "blitzTumble")
        }

        let totalRollingTime = Double(dieCount) * perDieSpan
        run(.sequence([
            .wait(forDuration: totalRollingTime + 0.5),
            .run { [weak self] in self?.concludeBlitzRoll(digits: roundDigits) }
        ]))
    }

    func concludeBlitzRoll(digits: [Int]) {
        guard runicFluxState == .blitzTumbling else { return }

        for die in diceGlyphs {
            die.removeAction(forKey: "blitzTumble")
        }

        let rollTotal = digits.reduce(0, +)

        blitzSequenceCount += 1
        blitzRolledDigits.append(rollTotal)
        blitzCurDigits = digits

        let rolledTotal = blitzRolledDigits.reduce(0, +)
        let avgCount = blitzRolledDigits.count
        let avgStr = avgCount > 0 ? String(format: "%.1f", Double(rolledTotal) / Double(avgCount)) : "—"

        guidanceGlyph.text = "Roll \(blitzSequenceCount): \(rollTotal)  |  Best avg: \(avgStr)"

        runicFluxState = .blitzActive
        applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: false)

        if blitzTimeLeft <= 0 {
            concludeBlitzRound()
        }
    }

    func concludeBlitzRound() {
        guard runicFluxState == .blitzActive || runicFluxState == .blitzTumbling else { return }
        clearBlitzTimer()

        removeAction(forKey: "blitzTumbling")
        for die in diceGlyphs {
            die.removeAction(forKey: "blitzTumble")
        }

        guard !blitzRolledDigits.isEmpty else {
            let zeroScore = VesperRoundDigest(
                targumDigits: [blitzTarget],
                rolledDigits: [0],
                riftDelta: blitzTarget,
                emberScore: 5,
                modeSigil: "blitz"
            )
            vesperLedger.siphonDigest(zeroScore)
            refreshScoreboard()
            runicFluxState = .blitzVerdict
            applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
            guidanceGlyph.text = "No rolls — time expired!"
            showBlitzVerdict(summary: "Time ran out before any roll.\nScore +5", total: 5, won: false)
            return
        }

        var bestScore = 0
        var bestDelta = Int.max
        var bestRoll = 0
        for r in blitzRolledDigits {
            let d = abs(blitzTarget - r)
            let sc = 20 + max(0, 30 - d * 2)
            if sc > bestScore {
                bestScore = sc
                bestDelta = d
                bestRoll = r
            }
        }

        let finalScore = bestScore + blitzSequenceCount * 3
        let won = bestDelta <= 2

        let digest = VesperRoundDigest(
            targumDigits: [blitzTarget],
            rolledDigits: [bestRoll],
            riftDelta: bestDelta,
            emberScore: finalScore,
            modeSigil: "blitz"
        )
        vesperLedger.siphonDigest(digest)
        refreshScoreboard()

        let allRolls = blitzRolledDigits.map(String.init).joined(separator: " → ")
        let summary = """
        Target: \(blitzTarget)
        Rolls: \(allRolls)
        Best: \(bestRoll)  (Δ\(bestDelta))
        Rounds: \(blitzSequenceCount)
        Score +\(finalScore)
        """

        guidanceGlyph.text = won ? "Blitz hit! \(bestRoll)" : "Best: \(bestRoll)  Δ\(bestDelta)"
        runicFluxState = .blitzVerdict
        applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
        showBlitzVerdict(summary: summary, total: finalScore, won: won)
    }

    func showBlitzVerdict(summary: String, total: Int, won: Bool) {
        hideModal()
        let titleText = won ? "Blitz Precision!" : "Time's Up!"
        let modal = ObsidianModalNode(canvasSize: size, title: titleText, body: summary)
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let duoOffset = min(96, size.width * 0.22)
        let duoWidth = min(180, max(132, size.width * 0.38))

        let replayRune = LiminalRuneButton(
            glyphName: "Play Again",
            size: CGSize(width: duoWidth, height: 52),
            fill: ChromaticMythos.mintflare,
            edge: ChromaticMythos.solaris
        )
        replayRune.position = CGPoint(x: -duoOffset, y: -168)
        replayRune.onInvoke = { [weak self] in
            self?.igniteBlitzCountdown()
        }
        modal.actionHost.addChild(replayRune)

        let modeRune = LiminalRuneButton(
            glyphName: "Choose Mode",
            size: CGSize(width: duoWidth, height: 52),
            fill: ChromaticMythos.ember,
            edge: ChromaticMythos.solaris
        )
        modeRune.position = CGPoint(x: duoOffset, y: -168)
        modeRune.onInvoke = { [weak self] in
            self?.showModePicker()
        }
        modal.actionHost.addChild(modeRune)

        modal.loomReveal()
    }
}
