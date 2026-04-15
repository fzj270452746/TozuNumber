import SpriteKit
import UIKit

// MARK: - UI Utilities

extension AbyssalPlayfieldScene {

    // MARK: Rune Factory

    func forgeRune(title: String, width: CGFloat, fill: UIColor, action: @escaping () -> Void) -> LiminalRuneButton {
        let button = LiminalRuneButton(
            glyphName: title,
            size: CGSize(width: width, height: 58),
            fill: fill,
            edge: ChromaticMythos.solaris
        )
        button.onInvoke = action
        panelNode.addChild(button)
        return button
    }

    // MARK: Modal Helpers

    func installModalCloseGlyph(on modal: ObsidianModalNode, action: @escaping () -> Void) {
        let closeRune = LiminalRuneButton(
            glyphName: "X",
            size: CGSize(width: 40, height: 40),
            fill: UIColor(white: 0.18, alpha: 1.0),
            edge: ChromaticMythos.ivory
        )
        closeRune.position = CGPoint(
            x: modal.cardSize.width * 0.5 - 30,
            y: modal.cardSize.height * 0.5 - 30
        )
        closeRune.zPosition = 3
        closeRune.onInvoke = action
        modal.addChild(closeRune)
    }

    // MARK: Utility

    func clamp(_ minV: CGFloat, _ val: CGFloat, _ maxV: CGFloat) -> CGFloat {
        return max(minV, min(val, maxV))
    }

    // MARK: Touch Handling

    func traverseRune(from node: SKNode) -> LiminalRuneButton? {
        var probe: SKNode? = node
        while probe != nil {
            if let rune = probe as? LiminalRuneButton { return rune }
            probe = probe?.parent
        }
        return nil
    }
}
