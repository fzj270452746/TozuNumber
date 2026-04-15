import SpriteKit
import StoreKit
import UIKit

// MARK: - State & Mode Enums

enum RunicFluxState {
    case home
    case leaderboard
    case settings
    case howTo
    case rate
    case modePicker
    case digitPicker
    case omenAnimating
    case primed
    case tumbling
    case verdict
    case siegeGuessing
    case siegeRolling
    case siegeVerdict
    case blitzActive
    case blitzTumbling
    case blitzVerdict
}

enum AetherDiceMode {
    case randomDigits
    case pokerForge
    case towerAscend
    case oddEvenSiege
    case blitzCountdown
}

// MARK: - Scene Declarations (implemented in companion files)

protocol SceneDeclarations: AnyObject {
    var size: CGSize { get }
    var view: SKView? { get }

    // --- Vesper ---
    var vesperLedger: VesperLedger { get }
    var helixOracle: HelixScoringOracle { get }

    // --- Nodes ---
    var backdropNode: SKNode { get }
    var panelNode: SKNode { get }
    var arenaNode: SKNode { get }
    var duelHudPlate: SKShapeNode { get }
    var duelHudWidth: CGFloat { get set }
    var arenaOmenY: CGFloat { get set }
    var arenaDiceY: CGFloat { get set }
    var arenaSpanWidth: CGFloat { get set }

    var mastheadGlyph: SKLabelNode { get }
    var subheadGlyph: SKLabelNode { get }
    var guidanceGlyph: SKLabelNode { get }

    var tallyGlyph: SKLabelNode { get }
    var apexGlyph: SKLabelNode { get }
    var streakGlyph: SKLabelNode { get }
    var roundsGlyph: SKLabelNode { get }

    var playRune: LiminalRuneButton? { get set }
    var dailyRune: LiminalRuneButton? { get set }
    var settingsRune: LiminalRuneButton? { get set }
    var leaderboardRune: LiminalRuneButton? { get set }
    var homeRune: LiminalRuneButton? { get set }
    var rollRune: LiminalRuneButton? { get set }

    var modalNode: ObsidianModalNode? { get set }
    var leaderboardPageRoot: SKNode? { get set }
    var leaderboardPageIndex: Int { get set }
    var leaderboardModeSigil: String? { get set }
    var howToPageRoot: SKNode? { get set }
    var howToPageIndex: Int { get set }

    var runicFluxState: RunicFluxState { get set }
    var aetherMode: AetherDiceMode { get set }
    var selectedMagnitude: Int { get set }
    var targumDigits: [Int] { get set }
    var omenGlyphs: [SKLabelNode] { get set }
    var diceGlyphs: [SKSpriteNode] { get set }
    var zenithTier: Int { get set }
    var zenithNeed: Int { get set }

    var chromaPulseEnabled: Bool { get set }
    var kineticPulseEnabled: Bool { get set }
    var firstGuideShown: Bool { get set }

    // Odd Even Siege
    var siegeParityRule: Int { get set }
    var siegeGuess: Int { get set }
    var siegeRolledDigits: [Int] { get set }
    var siegeTargetDigits: [Int] { get set }

    // Blitz Countdown
    var blitzTarget: Int { get set }
    var blitzRolledDigits: [Int] { get set }
    var blitzTimerNode: SKLabelNode? { get set }
    var blitzTimeLeft: TimeInterval { get set }
    var blitzSequenceCount: Int { get set }
    var blitzCurDigits: [Int] { get set }
    var blitzRoundActive: Bool { get set }
    var blitzTimerStarted: Bool { get set }
    var blitzTotalSpan: TimeInterval { get }
    var blitzPerRollSpan: TimeInterval { get }

    var tumbleSpan: TimeInterval { get }
    var tutorialVaultKey: String { get }

    // --- Methods ---
    func showHome()
    func showGameEntry()
    func showModePicker()
    func showDigitPicker()
    func showHowTo()
    func showSettings()
    func showLeaderboardPage()
    func showRatePanel()
    func showTextModal(title: String, body: String, includeBottomClose: Bool)
    func installModalCloseGlyph(on modal: ObsidianModalNode, action: @escaping () -> Void)
    func refreshScoreboard()
    func applyGameChrome(homeVisible: Bool, rollVisible: Bool, rollDormant: Bool)
    func isGameplayState() -> Bool
    func hideModal()
    func clearRoundBoard()
    func clearLeaderboardPage()
    func clearHowToPage()
    func buildArena(for digitCount: Int)
    func layoutArena()
    func setMenuVisible(_ visible: Bool)
    func forgeRune(title: String, width: CGFloat, fill: UIColor, action: @escaping () -> Void) -> LiminalRuneButton
    func clamp(_ minV: CGFloat, _ val: CGFloat, _ maxV: CGFloat) -> CGFloat
    func commenceTumble()
    func igniteRound(with digitCount: Int)
    func ignitePokerForge()
    func beginTowerFloor()
    func igniteOddEvenSiege()
    func igniteBlitzCountdown()
    func runTargetAnimation()
    func commenceBlitzRoll()
    func startBlitzCountdown()
    func concludeBlitzRoll(digits: [Int])
    func concludeBlitzRound()
    func showBlitzVerdict(summary: String, total: Int, won: Bool)
    func startSiegeRoll()
    func concludeSiegeRoll()
    func showSiegeVerdict(summary: String, won: Bool)
    func showVerdict(summary: String)
    func clearBlitzTimer()
    func createBlitzTimer()
    func startDailyChallenge()
    func maybeShowFirstGuide()
}
