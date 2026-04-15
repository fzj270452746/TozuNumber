import SpriteKit
import StoreKit
import UIKit

// MARK: - Modals & Panels

extension AbyssalPlayfieldScene {

    private struct HowToSection {
        let title: String
        let bullets: [String]
    }

    // MARK: - How To

    func showHowTo() {
        runicFluxState = .howTo
        clearLeaderboardPage()
        clearHowToPage()
        setMenuVisible(false)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)
        hideModal()

        let root = SKNode()
        root.zPosition = 120
        addChild(root)
        howToPageRoot = root

        let frameW = min(size.width * 0.90, 580)
        let frameH = min(size.height * 0.76, 660)
        let frame = SKShapeNode(rectOf: CGSize(width: frameW, height: frameH), cornerRadius: 24)
        frame.fillColor = UIColor(red: 0.10, green: 0.13, blue: 0.28, alpha: 0.96)
        frame.strokeColor = ChromaticMythos.solaris
        frame.lineWidth = 2
        frame.glowWidth = 8
        root.addChild(frame)

        let titleGlyph = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
        titleGlyph.text = "How To Play"
        titleGlyph.fontColor = ChromaticMythos.solaris
        titleGlyph.fontSize = clamp(22, frameW * 0.055, 28)
        titleGlyph.horizontalAlignmentMode = .center
        titleGlyph.verticalAlignmentMode = .center
        titleGlyph.position = CGPoint(x: 0, y: frameH * 0.40)
        root.addChild(titleGlyph)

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

        renderHowToPage()
    }

    func renderHowToPage() {
        guard let root = howToPageRoot else { return }
        root.childNode(withName: "howto_rows")?.removeFromParent()

        let frameW = min(size.width * 0.90, 580)
        let frameH = min(size.height * 0.76, 660)
        let layer = SKNode()
        layer.name = "howto_rows"
        layer.zPosition = 2
        root.addChild(layer)

        let sections: [HowToSection] = [
            .init(title: "Random Dice Number", bullets: [
                "Choose 3-7 digits.",
                "Watch target digits forge left-to-right.",
                "Tap ROLL and match positional value.",
                "Smaller delta gives more score."
            ]),
            .init(title: "Dice Poker", bullets: [
                "Roll 5 dice.",
                "Build hand rank from Pair to Five of a Kind.",
                "Better hand gives higher score."
            ]),
            .init(title: "Tower Climb", bullets: [
                "Each floor sets a required total.",
                "Roll and hit or exceed the requirement.",
                "Clear floors to climb higher."
            ]),
            .init(title: "Odd Even Siege", bullets: [
                "System announces Odd or Even wins.",
                "Guess your total before rolling.",
                "Roll and verify your guess."
            ]),
            .init(title: "Blitz Countdown", bullets: [
                "Race against a 12-second timer.",
                "Keep rolling to get as close as possible to target.",
                "Closer to target means higher score."
            ])
        ]

        let pageSize = 2
        let pageCount = max(1, Int(ceil(Double(sections.count) / Double(pageSize))))
        howToPageIndex = min(max(0, howToPageIndex), pageCount - 1)
        let start = howToPageIndex * pageSize
        let end = min(sections.count, start + pageSize)
        let pageSections = Array(sections[start..<end])

        let topY = frameH * 0.23
        let cardH: CGFloat = min(170, frameH * 0.30)
        let cardGap: CGFloat = 18
        let cardW = frameW * 0.84

        for (idx, section) in pageSections.enumerated() {
            let sectionY = topY - CGFloat(idx) * (cardH + cardGap)

            let card = SKShapeNode(rectOf: CGSize(width: cardW, height: cardH), cornerRadius: 14)
            card.fillColor = UIColor(red: 0.13, green: 0.17, blue: 0.35, alpha: 0.84)
            card.strokeColor = ChromaticMythos.ivory.withAlphaComponent(0.2)
            card.lineWidth = 1
            card.position = CGPoint(x: 0, y: sectionY)
            layer.addChild(card)

            let title = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
            title.text = section.title
            title.fontSize = 17
            title.fontColor = ChromaticMythos.solaris
            title.horizontalAlignmentMode = .left
            title.verticalAlignmentMode = .center
            title.position = CGPoint(x: -cardW * 0.42, y: sectionY + cardH * 0.34)
            layer.addChild(title)

            let bullet = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
            bullet.text = section.bullets.map { "• \($0)" }.joined(separator: "\n")
            bullet.fontSize = 13
            bullet.fontColor = ChromaticMythos.ivory
            bullet.horizontalAlignmentMode = .left
            bullet.verticalAlignmentMode = .top
            bullet.numberOfLines = section.bullets.count
            bullet.preferredMaxLayoutWidth = cardW * 0.82
            bullet.position = CGPoint(x: -cardW * 0.42, y: sectionY + cardH * 0.20)
            layer.addChild(bullet)
        }

        let pagerY = -frameH * 0.5 + 62
        let pageGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
        pageGlyph.text = "Page \(howToPageIndex + 1) / \(pageCount)"
        pageGlyph.fontSize = 13
        pageGlyph.fontColor = ChromaticMythos.ivory.withAlphaComponent(0.85)
        pageGlyph.horizontalAlignmentMode = .center
        pageGlyph.verticalAlignmentMode = .center
        pageGlyph.position = CGPoint(x: 0, y: pagerY + 40)
        layer.addChild(pageGlyph)

        let pagerX = min(frameW * 0.26, 98)
        let prevRune = LiminalRuneButton(
            glyphName: "Prev",
            size: CGSize(width: 110, height: 44),
            fill: UIColor(red: 0.24, green: 0.33, blue: 0.60, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        prevRune.position = CGPoint(x: -pagerX, y: pagerY)
        prevRune.setDormant(howToPageIndex == 0)
        prevRune.onInvoke = { [weak self] in
            guard let self, self.howToPageIndex > 0 else { return }
            self.howToPageIndex -= 1
            self.renderHowToPage()
        }
        layer.addChild(prevRune)

        let nextRune = LiminalRuneButton(
            glyphName: "Next",
            size: CGSize(width: 110, height: 44),
            fill: UIColor(red: 0.24, green: 0.60, blue: 0.46, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        nextRune.position = CGPoint(x: pagerX, y: pagerY)
        nextRune.setDormant(howToPageIndex >= pageCount - 1)
        nextRune.onInvoke = { [weak self] in
            guard let self, self.howToPageIndex < pageCount - 1 else { return }
            self.howToPageIndex += 1
            self.renderHowToPage()
        }
        layer.addChild(nextRune)
    }

    // MARK: - Settings

    func showSettings() {
        runicFluxState = .settings
        clearLeaderboardPage()
        clearHowToPage()
        setMenuVisible(false)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)

        hideModal()
        let modal = ObsidianModalNode(
            canvasSize: size,
            title: "Settings",
            body: "",
            preferredCardHeight: min(size.height * 0.68, 540)
        )
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        let tipGlyph = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)
        tipGlyph.text = "Control visuals, reset score, and open help tools."
        tipGlyph.fontSize = 14
        tipGlyph.fontColor = ChromaticMythos.ivory
        tipGlyph.horizontalAlignmentMode = .center
        tipGlyph.verticalAlignmentMode = .center
        tipGlyph.preferredMaxLayoutWidth = modal.cardSize.width * 0.76
        tipGlyph.numberOfLines = 2
        tipGlyph.position = CGPoint(x: 0, y: modal.cardSize.height * 0.20)
        modal.actionHost.addChild(tipGlyph)

        let buttonW = min(size.width * 0.7, 320)
        let buttonH: CGFloat = 50
        let buttonGap: CGFloat = 14
        let buttonCount: CGFloat = 5
        let stride = buttonH + buttonGap
        let bottomInset: CGFloat = 40
        let firstButtonY = (-modal.cardSize.height * 0.5) + bottomInset + (buttonH * 0.5) + (buttonCount - 1) * stride

        let fxRune = LiminalRuneButton(
            glyphName: chromaPulseEnabled ? "Visual FX: ON" : "Visual FX: OFF",
            size: CGSize(width: buttonW, height: buttonH),
            fill: UIColor(red: 0.28, green: 0.56, blue: 0.90, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        fxRune.isHidden = true
        fxRune.position = CGPoint(x: 0, y: firstButtonY)
        fxRune.onInvoke = { [weak self, weak fxRune] in
            guard let self else { return }
            self.chromaPulseEnabled.toggle()
            fxRune?.removeFromParent()
            self.showSettings()
        }
        modal.actionHost.addChild(fxRune)

        let motionRune = LiminalRuneButton(
            glyphName: kineticPulseEnabled ? "Motion: ON" : "Motion: OFF",
            size: CGSize(width: buttonW, height: buttonH),
            fill: UIColor(red: 0.25, green: 0.70, blue: 0.48, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        motionRune.isHidden = true
        motionRune.position = CGPoint(x: 0, y: firstButtonY - stride)
        motionRune.onInvoke = { [weak self] in
            guard let self else { return }
            self.kineticPulseEnabled.toggle()
            self.showSettings()
        }
        modal.actionHost.addChild(motionRune)

        let resetRune = LiminalRuneButton(
            glyphName: "Reset Session Score",
            size: CGSize(width: buttonW, height: buttonH),
            fill: ChromaticMythos.ember,
            edge: ChromaticMythos.solaris
        )
        resetRune.position = CGPoint(x: 0, y: firstButtonY - stride * 2)
        resetRune.onInvoke = { [weak self] in
            self?.vesperLedger.cleaveSession()
            self?.refreshScoreboard()
            self?.showSettings()
        }
        modal.actionHost.addChild(resetRune)

        let howToRune = LiminalRuneButton(
            glyphName: "How To Play",
            size: CGSize(width: buttonW, height: buttonH),
            fill: UIColor(red: 0.27, green: 0.44, blue: 0.93, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        howToRune.position = CGPoint(x: 0, y: firstButtonY - stride * 3)
        howToRune.onInvoke = { [weak self] in
            self?.showHowTo()
        }
        modal.actionHost.addChild(howToRune)

        let rateRune = LiminalRuneButton(
            glyphName: "Rate App",
            size: CGSize(width: buttonW, height: buttonH),
            fill: UIColor(red: 0.24, green: 0.71, blue: 0.52, alpha: 1),
            edge: ChromaticMythos.solaris
        )
        rateRune.position = CGPoint(x: 0, y: firstButtonY - stride * 4)
        rateRune.onInvoke = { [weak self] in
            self?.showRatePanel()
        }
        modal.actionHost.addChild(rateRune)

        modal.loomReveal()
    }

    // MARK: - Rate Panel

    func showRatePanel() {
        runicFluxState = .rate
        clearLeaderboardPage()
        clearHowToPage()
        setMenuVisible(false)
        applyGameChrome(homeVisible: false, rollVisible: false, rollDormant: true)

        showTextModal(
            title: "Rate Dice Number",
            body: "If you enjoy the game, tap the button below to open the App Store rating sheet.",
            includeBottomClose: false
        )

        guard let modal = modalNode else { return }
        let rateNow = LiminalRuneButton(
            glyphName: "Rate Now",
            size: CGSize(width: min(size.width * 0.55, 220), height: 52),
            fill: ChromaticMythos.mintflare,
            edge: ChromaticMythos.solaris
        )
        rateNow.position = CGPoint(x: 0, y: -128)
        rateNow.onInvoke = { [weak self] in
            self?.invokeRatingSheet()
        }
        modal.actionHost.addChild(rateNow)
    }

    private func invokeRatingSheet() {
        if #available(iOS 14.0, *) {
            if let windowScene = view?.window?.windowScene {
                SKStoreReviewController.requestReview(in: windowScene)
            }
        }
    }

    // MARK: - Generic Text Modal

    func showTextModal(title: String, body: String, includeBottomClose: Bool = true) {
        hideModal()
        let modal = ObsidianModalNode(canvasSize: size, title: title, body: body)
        modal.zPosition = 120
        addChild(modal)
        modalNode = modal
        installModalCloseGlyph(on: modal) { [weak self] in
            self?.showHome()
        }

        guard includeBottomClose else {
            modal.loomReveal()
            return
        }

        let closeRune = LiminalRuneButton(
            glyphName: "Close",
            size: CGSize(width: min(size.width * 0.42, 180), height: 50),
            fill: UIColor(white: 0.24, alpha: 1),
            edge: ChromaticMythos.ivory
        )
        closeRune.position = CGPoint(x: 0, y: -154)
        closeRune.onInvoke = { [weak self] in
            self?.showHome()
        }
        modal.actionHost.addChild(closeRune)

        modal.loomReveal()
    }

    // MARK: - First Launch Guide

    func maybeShowFirstGuide() {
        let shown = UserDefaults.standard.bool(forKey: tutorialVaultKey)
        guard !shown, !firstGuideShown else { return }
        firstGuideShown = true
        runicFluxState = .howTo
        showTextModal(
            title: "Welcome",
            body: "Quick start:\n• Tap Play\n• Choose a mode: Random, Poker, or Tower\n• Tap ROLL\n• Improve precision and hand quality for higher score\n\nThis guide appears only once."
        )
        UserDefaults.standard.set(true, forKey: tutorialVaultKey)
    }
}
