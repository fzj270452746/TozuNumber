import SpriteKit
import UIKit

// MARK: - Arena: Build & Layout

extension AbyssalPlayfieldScene {

    func buildArena(for digitCount: Int) {
        omenGlyphs.removeAll()
        diceGlyphs.removeAll()

        for idx in 0..<digitCount {
            let omen = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
            omen.text = "?"
            omen.fontColor = ChromaticMythos.solaris
            omen.verticalAlignmentMode = .center
            omen.horizontalAlignmentMode = .center
            omen.name = "omen_\(idx)"
            arenaNode.addChild(omen)
            omenGlyphs.append(omen)

            let die = SKSpriteNode(texture: SKTexture(imageNamed: "dnum-1"))
            die.alpha = 0
            die.name = "die_\(idx)"
            arenaNode.addChild(die)
            diceGlyphs.append(die)
        }

        layoutArena()
    }

    func layoutArena() {
        guard !omenGlyphs.isEmpty else { return }

        let count = omenGlyphs.count
        let widthFactor: CGFloat = count == 7 ? 0.96 : 0.90
        let safeWidth = min(arenaSpanWidth, size.width * widthFactor)
        let textureW = SKTexture(imageNamed: "dnum-1").size().width
        let slot = safeWidth / CGFloat(count)
        let edgePadding: CGFloat = count == 7 ? 20 : 16
        let minScale: CGFloat = count == 7 ? 0.10 : 0.18
        let maxDiceScaleBySlot = max(minScale, (slot - edgePadding) / max(1, textureW))
        let maxDiceScaleByWidth = max(minScale, (size.width * 0.50 / CGFloat(count)) / max(1, textureW))
        let countCap: CGFloat
        switch count {
        case 7:
            countCap = 0.20
        case 6:
            countCap = 0.33
        case 5:
            countCap = 0.36
        default:
            countCap = 0.40
        }
        var diceScale = min(countCap, max(minScale, min(maxDiceScaleBySlot, maxDiceScaleByWidth)))
        var diceWidth = textureW * diceScale
        let fixedGap: CGFloat = count == 7 ? 4 : 8
        let requiredWidth = (diceWidth * CGFloat(count)) + (fixedGap * CGFloat(max(0, count - 1)))
        if requiredWidth > safeWidth {
            let fitRatio = safeWidth / requiredWidth
            diceScale *= fitRatio
            diceWidth = textureW * diceScale
        }
        let stride = diceWidth + fixedGap
        let contentWidth = (diceWidth * CGFloat(count)) + (fixedGap * CGFloat(max(0, count - 1)))
        let originX = -contentWidth * 0.5 + diceWidth * 0.5

        for idx in 0..<count {
            let px = originX + CGFloat(idx) * stride
            omenGlyphs[idx].fontSize = clamp(28, size.width * 0.078, 44)
            omenGlyphs[idx].position = CGPoint(x: px, y: arenaOmenY)

            diceGlyphs[idx].setScale(diceScale)
            diceGlyphs[idx].position = CGPoint(x: px, y: arenaDiceY)
        }
    }

    func runTargetAnimation() {
        var pending = omenGlyphs.count
        for idx in 0..<omenGlyphs.count {
            let label = omenGlyphs[idx]
            let wait = SKAction.wait(forDuration: Double(idx) * 0.22)

            let jitter: SKAction
            if kineticPulseEnabled {
                jitter = SKAction.customAction(withDuration: 0.56) { node, _ in
                    (node as? SKLabelNode)?.text = String(Int.random(in: 1...6))
                }
            } else {
                jitter = SKAction.wait(forDuration: 0.2)
            }

            let settle = SKAction.run { [weak self] in
                guard let self else { return }
                label.text = String(self.targumDigits[idx])
                let die = self.diceGlyphs[idx]
                die.alpha = 1
                if self.kineticPulseEnabled {
                    let bounce = SKAction.sequence([
                        SKAction.scale(to: die.xScale * 1.1, duration: 0.08),
                        SKAction.scale(to: die.xScale, duration: 0.09)
                    ])
                    die.run(bounce)
                }

                pending -= 1
                if pending == 0 {
                    self.runicFluxState = .primed
                    self.applyGameChrome(homeVisible: true, rollVisible: true, rollDormant: false)
                    self.guidanceGlyph.text = "Tap ROLL. Dice start left-to-right and stop after 3s."
                }
            }

            label.run(.sequence([wait, jitter, settle]))
        }
    }
}
