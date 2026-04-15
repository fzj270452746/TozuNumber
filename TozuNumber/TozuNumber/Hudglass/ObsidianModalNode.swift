import SpriteKit

final class ObsidianModalNode: SKNode {
    private let mistVeil = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.62), size: .zero)
    private let cardNode: SKShapeNode
    private let titleNode = SKLabelNode(fontNamed: ChromaticMythos.galaFont)
    private let bodyNode = SKLabelNode(fontNamed: ChromaticMythos.glyphFont)

    let actionHost = SKNode()
    let cardSize: CGSize

    init(canvasSize: CGSize, title: String, body: String, preferredCardHeight: CGFloat? = nil, bodyOffsetY: CGFloat = 0) {
        let width = min(max(300, canvasSize.width * 0.86), 560)
        let baseHeight = min(max(230, canvasSize.height * 0.44), 460)
        let height = preferredCardHeight.map { min(max(230, $0), 620) } ?? baseHeight
        cardSize = CGSize(width: width, height: height)
        cardNode = SKShapeNode(rectOf: cardSize, cornerRadius: 24)
        super.init()

        mistVeil.size = canvasSize
        mistVeil.zPosition = 0
        addChild(mistVeil)

        cardNode.fillColor = UIColor(red: 0.10, green: 0.13, blue: 0.28, alpha: 0.96)
        cardNode.strokeColor = ChromaticMythos.solaris
        cardNode.glowWidth = 8
        cardNode.lineWidth = 2
        cardNode.zPosition = 1
        addChild(cardNode)

        titleNode.text = title
        titleNode.fontColor = ChromaticMythos.solaris
        titleNode.fontSize = min(26, max(20, cardSize.width * 0.055))
        titleNode.verticalAlignmentMode = .center
        titleNode.horizontalAlignmentMode = .center
        titleNode.position = CGPoint(x: 0, y: cardSize.height * 0.32)
        titleNode.zPosition = 2
        addChild(titleNode)

        bodyNode.text = body
        bodyNode.fontColor = ChromaticMythos.ivory
        bodyNode.fontSize = min(17, max(13, cardSize.width * 0.034))
        bodyNode.numberOfLines = 8
        bodyNode.preferredMaxLayoutWidth = cardSize.width * 0.82
        bodyNode.verticalAlignmentMode = .center
        bodyNode.horizontalAlignmentMode = .center
        bodyNode.position = CGPoint(x: 0, y: cardSize.height * 0.08 + bodyOffsetY)
        bodyNode.zPosition = 2
        addChild(bodyNode)

        actionHost.zPosition = 2
        addChild(actionHost)
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }

    func refreshBody(_ body: String) {
        bodyNode.text = body
    }

    func loomReveal() {
        setScale(0.82)
        alpha = 0
        run(SKAction.group([
            SKAction.fadeIn(withDuration: 0.18),
            SKAction.scale(to: 1.0, duration: 0.22)
        ]))
    }
}
