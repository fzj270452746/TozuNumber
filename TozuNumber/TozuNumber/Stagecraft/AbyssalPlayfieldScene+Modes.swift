import SpriteKit
import UIKit

// MARK: - Mode Picker & Digit Picker

extension AbyssalPlayfieldScene {

    func showModePicker() {
        runicFluxState = .modePicker
        hideModal()
        clearRoundBoard()
        clearLeaderboardPage()
        clearHowToPage()
        setMenuVisible(false)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)

        let runeW2 = min(size.width * 0.72, 340)
        let runeH: CGFloat = 40
        let runeGap: CGFloat = 10
        let btnCount = 5
        let firstBtnY: CGFloat = 10
        let btnTotalSpan = runeH * CGFloat(btnCount) + runeGap * CGFloat(btnCount - 1)
        let lastBtnCenter = firstBtnY - btnTotalSpan + runeH
        let lastBtnBottom = lastBtnCenter - runeH * 0.5
        let closeReserve: CGFloat = 46
        let neededCardHalfH = ceil(-lastBtnBottom + closeReserve)
        let modalH = min(max(neededCardHalfH * 2, 380), min(size.height * 0.88, 520))

        let modal = ObsidianModalNode(
            canvasSize: size,
            title: "Choose Mode",
            body: "Select one.",
            preferredCardHeight: modalH,
            bodyOffsetY: 30
        )
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let randomRune = LiminalRuneButton(
            glyphName: "Random Dice Number",
            size: CGSize(width: runeW2, height: runeH),
            fill: ChromaticMythos.ember,
            edge: ChromaticMythos.solaris
        )
        randomRune.position = CGPoint(x: 0, y: firstBtnY)
        randomRune.onInvoke = { [weak self] in
            self?.aetherMode = .randomDigits
            self?.runicFluxState = .digitPicker
            self?.showDigitPicker()
        }
        modal.actionHost.addChild(randomRune)

        let pokerRune = LiminalRuneButton(
            glyphName: "Dice Poker",
            size: CGSize(width: runeW2, height: runeH),
            fill: UIColor(red: 0.39, green: 0.45, blue: 0.93, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        pokerRune.position = CGPoint(x: 0, y: firstBtnY - (runeH + runeGap))
        pokerRune.onInvoke = { [weak self] in
            self?.aetherMode = .pokerForge
            self?.ignitePokerForge()
        }
        modal.actionHost.addChild(pokerRune)

        let towerRune = LiminalRuneButton(
            glyphName: "Tower Climb",
            size: CGSize(width: runeW2, height: runeH),
            fill: UIColor(red: 0.22, green: 0.68, blue: 0.48, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        towerRune.position = CGPoint(x: 0, y: firstBtnY - (runeH + runeGap) * 2)
        towerRune.onInvoke = { [weak self] in
            self?.aetherMode = .towerAscend
            self?.zenithTier = 1
            self?.beginTowerFloor()
        }
        modal.actionHost.addChild(towerRune)

        let oddEvenRune = LiminalRuneButton(
            glyphName: "Odd Even Siege",
            size: CGSize(width: runeW2, height: runeH),
            fill: UIColor(red: 0.78, green: 0.22, blue: 0.52, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        oddEvenRune.position = CGPoint(x: 0, y: firstBtnY - (runeH + runeGap) * 3)
        oddEvenRune.onInvoke = { [weak self] in
            self?.igniteOddEvenSiege()
        }
        modal.actionHost.addChild(oddEvenRune)

        let blitzRune = LiminalRuneButton(
            glyphName: "Blitz Countdown",
            size: CGSize(width: runeW2, height: runeH),
            fill: UIColor(red: 0.92, green: 0.60, blue: 0.12, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        blitzRune.position = CGPoint(x: 0, y: firstBtnY - (runeH + runeGap) * 4)
        blitzRune.onInvoke = { [weak self] in
            self?.igniteBlitzCountdown()
        }
        modal.actionHost.addChild(blitzRune)

        modal.loomReveal()
    }

    func showDigitPicker() {
        guard runicFluxState == .digitPicker else { return }
        clearLeaderboardPage()
        clearHowToPage()
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)

        hideModal()
        let modal = ObsidianModalNode(
            canvasSize: size,
            title: "Choose Digit Count",
            body: "Each digit maps to one die. Choose 3 to 7 digits."
        )
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let count = 5
        let rowW = min(size.width * 0.78, 440)
        let unit = rowW / CGFloat(count)
        let origin = -rowW * 0.5 + unit * 0.5

        for idx in 0..<count {
            let value = idx + 3
            let rune = LiminalRuneButton(
                glyphName: "\(value)",
                size: CGSize(width: min(64, unit - 8), height: 46),
                fill: ChromaticMythos.ember,
                edge: ChromaticMythos.solaris
            )
            rune.position = CGPoint(x: origin + CGFloat(idx) * unit, y: -46)
            rune.onInvoke = { [weak self] in
                self?.aetherMode = .randomDigits
                self?.igniteRound(with: value)
            }
            modal.actionHost.addChild(rune)
        }

        let closeRune = LiminalRuneButton(
            glyphName: "Back",
            size: CGSize(width: min(size.width * 0.42, 180), height: 48),
            fill: UIColor(white: 0.24, alpha: 1),
            edge: ChromaticMythos.ivory
        )
        closeRune.position = CGPoint(x: 0, y: -128)
        closeRune.onInvoke = { [weak self] in
            self?.showHome()
        }
        modal.actionHost.addChild(closeRune)

        modal.loomReveal()
    }
}

// MARK: - Roll Dispatch (commenceTumble / concludeTumble)

extension AbyssalPlayfieldScene {

    func commenceTumble() {
        switch runicFluxState {
        case .siegeGuessing, .siegeRolling, .siegeVerdict,
             .blitzVerdict:
            return
        case .blitzTumbling:
            return
        case .blitzActive:
            break
        case .primed:
            break
        default:
            return
        }

        switch aetherMode {
        case .oddEvenSiege:
            startSiegeRoll()
            return
        case .blitzCountdown:
            if blitzTimerStarted && blitzTimeLeft <= 0 {
                concludeBlitzRound()
            } else if !blitzTimerStarted {
                startBlitzCountdown()
                commenceBlitzRoll()
            } else {
                commenceBlitzRoll()
            }
            return
        default:
            break
        }

        runicFluxState = .tumbling
        applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: true)
        guidanceGlyph.text = "Rolling left to right..."

        let dieCount = diceGlyphs.count
        let perDieSpan = max(0.40, min(0.62, tumbleSpan / Double(max(1, dieCount))))
        var finalDigits = Array(repeating: 1, count: dieCount)

        for (idx, die) in diceGlyphs.enumerated() {
            let wait = SKAction.wait(forDuration: Double(idx) * perDieSpan)
            let cycle = SKAction.customAction(withDuration: perDieSpan) { node, _ in
                let value = Int.random(in: 1...6)
                (node as? SKSpriteNode)?.texture = SKTexture(imageNamed: "dnum-\(value)")
            }
            let settle = SKAction.run {
                let value = Int.random(in: 1...6)
                finalDigits[idx] = value
                die.texture = SKTexture(imageNamed: "dnum-\(value)")
            }
            die.run(.sequence([wait, cycle, settle]), withKey: "tumble")
        }

        let totalRollingTime = Double(dieCount) * perDieSpan
        run(.sequence([
            .wait(forDuration: totalRollingTime + 1.0),
            .run { [weak self] in self?.concludeTumble(with: finalDigits) }
        ]))
    }

    func concludeTumble(with finalDigits: [Int]) {
        guard runicFluxState == .tumbling else { return }

        for die in diceGlyphs {
            die.removeAction(forKey: "tumble")
        }

        switch aetherMode {
        case .randomDigits:
            let digest = helixOracle.conjureScore(
                target: targumDigits,
                rolled: finalDigits,
                streak: vesperLedger.streakGimbal
            )
            vesperLedger.siphonDigest(digest)
            refreshScoreboard()

            let targetSeq = digest.targumDigits.map(String.init).joined()
            let rolledSeq = digest.rolledDigits.map(String.init).joined()
            let targetValue = Int(targetSeq) ?? 0
            let rolledValue = Int(rolledSeq) ?? 0
            let summary = """
            Target: \(targetSeq)  (\(targetValue))
            Rolled: \(rolledSeq)  (\(rolledValue))
            Delta: \(digest.riftDelta)    Score +\(digest.emberScore)
            """

            guidanceGlyph.text = digest.riftDelta == 0 ? "Perfect Lock!" : "Round complete"
            runicFluxState = .verdict
            applyGameChrome(homeVisible: true, rollVisible: false, rollDormant: true)
            showVerdict(summary: summary)

        case .pokerForge:
            concludePokerForge(with: finalDigits)

        case .towerAscend:
            concludeTowerFloor(with: finalDigits)

        case .oddEvenSiege:
            break

        case .blitzCountdown:
            break
        }
    }
}

// MARK: - Shared Verdict

extension AbyssalPlayfieldScene {

    func showVerdict(summary: String) {
        hideModal()
        let modal = ObsidianModalNode(canvasSize: size, title: "Round Verdict", body: summary)
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let duoOffset = min(96, size.width * 0.22)
        let duoWidth = min(180, max(132, size.width * 0.38))
        let replayGlyph: String
        let altGlyph: String

        switch aetherMode {
        case .randomDigits:
            replayGlyph = "Play Again"
            altGlyph = "Change Digits"
        case .pokerForge:
            replayGlyph = "Play Again"
            altGlyph = "Choose Mode"
        case .towerAscend:
            replayGlyph = "Play Again"
            altGlyph = "Home"
        case .oddEvenSiege:
            replayGlyph = "Play Again"
            altGlyph = "Choose Mode"
        case .blitzCountdown:
            replayGlyph = "Play Again"
            altGlyph = "Choose Mode"
        }

        let replayRune = LiminalRuneButton(
            glyphName: replayGlyph,
            size: CGSize(width: duoWidth, height: 52),
            fill: ChromaticMythos.mintflare,
            edge: ChromaticMythos.solaris
        )
        replayRune.position = CGPoint(x: -duoOffset, y: -128)
        replayRune.onInvoke = { [weak self] in
            guard let self else { return }
            switch self.aetherMode {
            case .randomDigits:
                self.igniteRound(with: self.selectedMagnitude)
            case .pokerForge:
                self.ignitePokerForge()
            case .towerAscend:
                self.beginTowerFloor()
            case .oddEvenSiege:
                self.igniteOddEvenSiege()
            case .blitzCountdown:
                self.igniteBlitzCountdown()
            }
        }
        modal.actionHost.addChild(replayRune)

        let pickRune = LiminalRuneButton(
            glyphName: altGlyph,
            size: CGSize(width: duoWidth, height: 52),
            fill: ChromaticMythos.ember,
            edge: ChromaticMythos.solaris
        )
        pickRune.position = CGPoint(x: duoOffset, y: -128)
        pickRune.onInvoke = { [weak self] in
            guard let self else { return }
            switch self.aetherMode {
            case .randomDigits:
                self.runicFluxState = .digitPicker
                self.showDigitPicker()
            case .pokerForge:
                self.showModePicker()
            case .towerAscend:
                self.showHome()
            case .oddEvenSiege:
                self.showModePicker()
            case .blitzCountdown:
                self.showModePicker()
            }
        }
        modal.actionHost.addChild(pickRune)

        modal.loomReveal()
    }
}
