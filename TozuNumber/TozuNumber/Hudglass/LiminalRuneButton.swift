import SpriteKit

final class LiminalRuneButton: SKNode {
    private let plateNode: SKShapeNode
    private let runeLabel: SKLabelNode
    private let glyphName: String
    private let runeSize: CGSize
    private var vividFill: UIColor
    private var vividEdge: UIColor

    var onInvoke: (() -> Void)?

    init(glyphName: String, size: CGSize, fill: UIColor, edge: UIColor) {
        self.glyphName = glyphName
        runeSize = size
        vividFill = fill
        vividEdge = edge
        plateNode = SKShapeNode(rectOf: size, cornerRadius: min(size.height * 0.35, 24))
        runeLabel = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
        super.init()
        isUserInteractionEnabled = false

        plateNode.fillColor = fill
        plateNode.strokeColor = edge
        plateNode.lineWidth = 2.0
        plateNode.glowWidth = 6.0
        plateNode.name = "plate_\(glyphName.replacingOccurrences(of: " ", with: "_"))"
        addChild(plateNode)

        runeLabel.text = glyphName
        runeLabel.fontSize = max(14, size.height * 0.34)
        runeLabel.fontColor = ChromaticMythos.ivory
        runeLabel.verticalAlignmentMode = .center
        runeLabel.horizontalAlignmentMode = .center
        runeLabel.position = CGPoint(x: 0, y: -2)
        runeLabel.name = "glyph_\(glyphName.replacingOccurrences(of: " ", with: "_"))"
        addChild(runeLabel)

        name = "liminal_\(glyphName.replacingOccurrences(of: " ", with: "_"))"
        harmonizeGlyphSize()
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }

    private func harmonizeGlyphSize() {
        guard runeLabel.text != nil else { return }
        let maxWidth = runeSize.width * 0.78
        var fsize = max(13, runeSize.height * 0.34)
        runeLabel.fontSize = fsize

        while runeLabel.frame.width > maxWidth && fsize > 10 {
            fsize -= 1
            runeLabel.fontSize = fsize
        }
    }

    func setDormant(_ dormant: Bool) {
        alpha = dormant ? 0.45 : 1.0
        plateNode.fillColor = dormant ? UIColor.darkGray : vividFill
        plateNode.strokeColor = dormant ? UIColor.gray : vividEdge
    }

    func repaint(fill: UIColor, edge: UIColor, text: UIColor = ChromaticMythos.ivory) {
        vividFill = fill
        vividEdge = edge
        plateNode.fillColor = fill
        plateNode.strokeColor = edge
        runeLabel.fontColor = text
    }

    func reactPulse() {
        let pulse = SKAction.sequence([
            SKAction.scale(to: 0.95, duration: 0.06),
            SKAction.scale(to: 1.0, duration: 0.08)
        ])
        run(pulse)
        onInvoke?()
    }
}
