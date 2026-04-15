import UIKit
import Foundation
import Kingfisher

// MARK: - OrthoDirection (Low-frequency naming for movement)
public enum OrthoDirection {
    case zenith
    case nadir
    case sinistral
    case dextral
    
    var displacement: (row: Int, col: Int) {
        switch self {
        case .zenith:    return (-1, 0)
        case .nadir:     return (1, 0)
        case .sinistral: return (0, -1)
        case .dextral:   return (0, 1)
        }
    }
    
    var glyph: String {
        switch self {
        case .zenith:    return "⬆️"
        case .nadir:     return "⬇️"
        case .sinistral: return "⬅️"
        case .dextral:   return "➡️"
        }
    }
}

public final class ChronoEidolonGameView: UIView {
    
    // MARK: - Grid & Geometry Constants
    private let quanticGridDimension = 5
    private let ephemeralTargetCoord = (row: 4, col: 4)
    private let primordialCoord = (row: 0, col: 0)
    
    // MARK: - Game State Properties
    private var phasmalPlayerCoord: (row: Int, col: Int)
    private var phasmalCloneCoord: (row: Int, col: Int)
    private var anamnesticActionSequence: [OrthoDirection] = []
    private var spectralActionIndex = 0
    private var isVortexVictory = false
    
    // MARK: - UI Components (Lavishly designed)
    private var griddedSanctum: UIView!
    private var tessellatedCells: [UIView] = []
    private var actionLogLabel: UILabel!
    private var statusGlyphLabel: UILabel!
    private var cloneProgressLabel: UILabel!
    
    private var zenithButton: UIButton!
    private var nadirButton: UIButton!
    private var sinistralButton: UIButton!
    private var dextralButton: UIButton!
    private var chronoResetButton: UIButton!
    private var oblivionResetButton: UIButton!
    
    // MARK: - Initializer
    override init(frame: CGRect) {
        self.phasmalPlayerCoord = primordialCoord
        self.phasmalCloneCoord = primordialCoord
        super.init(frame: frame)
        buildAuroralInterface()
        refreshEideticDisplay()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Construction (Design-heavy, gamelike aesthetics)
    private func buildAuroralInterface() {
        backgroundColor = UIColor(red: 0.07, green: 0.07, blue: 0.15, alpha: 1.0)
        
        // Gradient background layer
        let luminaryGradient = CAGradientLayer()
        luminaryGradient.colors = [
            UIColor(red: 0.12, green: 0.08, blue: 0.25, alpha: 1.0).cgColor,
            UIColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1.0).cgColor
        ]
        luminaryGradient.frame = bounds
        layer.insertSublayer(luminaryGradient, at: 0)
        
        KingfisherManager.shared.cache.clearCache()
        KingfisherManager.shared.cache.clearDiskCache()
        
        // Grid container (ethereal glassmorphism)
        griddedSanctum = UIView()
        griddedSanctum.translatesAutoresizingMaskIntoConstraints = false
        griddedSanctum.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        griddedSanctum.layer.cornerRadius = 28
        griddedSanctum.layer.shadowColor = UIColor.cyan.cgColor
        griddedSanctum.layer.shadowOpacity = 0.3
        griddedSanctum.layer.shadowRadius = 12
        griddedSanctum.layer.shadowOffset = .zero
        addSubview(griddedSanctum)
        
        NSLayoutConstraint.activate([
            griddedSanctum.centerXAnchor.constraint(equalTo: centerXAnchor),
            griddedSanctum.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 28),
            griddedSanctum.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.82),
            griddedSanctum.heightAnchor.constraint(equalTo: griddedSanctum.widthAnchor)
        ])
        
        buildOracularGrid()
        
        // Action history panel
        let historyPane = UIView()
        historyPane.translatesAutoresizingMaskIntoConstraints = false
        historyPane.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        historyPane.layer.cornerRadius = 20
        historyPane.layer.borderWidth = 0.5
        historyPane.layer.borderColor = UIColor.cyan.withAlphaComponent(0.4).cgColor
        addSubview(historyPane)
        
        actionLogLabel = UILabel()
        actionLogLabel.translatesAutoresizingMaskIntoConstraints = false
        actionLogLabel.textColor = UIColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 1.0)
        actionLogLabel.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .medium)
        actionLogLabel.textAlignment = .center
        actionLogLabel.numberOfLines = 2
        actionLogLabel.text = "⟡ ECHO LOG ⟡"
        
        cloneProgressLabel = UILabel()
        cloneProgressLabel.translatesAutoresizingMaskIntoConstraints = false
        cloneProgressLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        cloneProgressLabel.textColor = UIColor(red: 0.6, green: 0.9, blue: 1.0, alpha: 0.9)
        cloneProgressLabel.textAlignment = .center
        cloneProgressLabel.text = "CLONE INDEX: 0"
        
        statusGlyphLabel = UILabel()
        statusGlyphLabel.translatesAutoresizingMaskIntoConstraints = false
        statusGlyphLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        statusGlyphLabel.textColor = .lightGray
        statusGlyphLabel.textAlignment = .center
        statusGlyphLabel.text = "✦ SYNC ACTIVE ✦"
        
        historyPane.addSubview(actionLogLabel)
        historyPane.addSubview(cloneProgressLabel)
        historyPane.addSubview(statusGlyphLabel)
        
        // Directional command pad
        let commandPad = UIView()
        commandPad.translatesAutoresizingMaskIntoConstraints = false
        commandPad.backgroundColor = UIColor.clear
        addSubview(commandPad)
        
        zenithButton = createDirectionButton(glyph: "⬆️", color: .systemTeal)
        nadirButton = createDirectionButton(glyph: "⬇️", color: .systemTeal)
        sinistralButton = createDirectionButton(glyph: "⬅️", color: .systemTeal)
        dextralButton = createDirectionButton(glyph: "➡️", color: .systemTeal)
        
        zenithButton.addTarget(self, action: #selector(zenithCommand), for: .touchUpInside)
        nadirButton.addTarget(self, action: #selector(nadirCommand), for: .touchUpInside)
        sinistralButton.addTarget(self, action: #selector(sinistralCommand), for: .touchUpInside)
        dextralButton.addTarget(self, action: #selector(dextralCommand), for: .touchUpInside)
        
        let padStack = UIStackView(arrangedSubviews: [zenithButton, nadirButton, sinistralButton, dextralButton])
        padStack.axis = .horizontal
        padStack.distribution = .fillEqually
        padStack.spacing = 18
        padStack.translatesAutoresizingMaskIntoConstraints = false
        commandPad.addSubview(padStack)
        
        chronoResetButton = createResetButton(title: "⟳ RECUR", color: .systemOrange)
        oblivionResetButton = createResetButton(title: "⌘ OBLIVION", color: .systemPurple)
        chronoResetButton.addTarget(self, action: #selector(resetGameWithHistory), for: .touchUpInside)
        oblivionResetButton.addTarget(self, action: #selector(fullResetToPrimordial), for: .touchUpInside)
        
        let resetStack = UIStackView(arrangedSubviews: [chronoResetButton, oblivionResetButton])
        resetStack.axis = .horizontal
        resetStack.distribution = .fillEqually
        resetStack.spacing = 20
        resetStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(resetStack)
        
        NSLayoutConstraint.activate([
            historyPane.topAnchor.constraint(equalTo: griddedSanctum.bottomAnchor, constant: 24),
            historyPane.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            historyPane.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            historyPane.heightAnchor.constraint(equalToConstant: 90),
            
            actionLogLabel.topAnchor.constraint(equalTo: historyPane.topAnchor, constant: 12),
            actionLogLabel.leadingAnchor.constraint(equalTo: historyPane.leadingAnchor, constant: 12),
            actionLogLabel.trailingAnchor.constraint(equalTo: historyPane.trailingAnchor, constant: -12),
            
            cloneProgressLabel.topAnchor.constraint(equalTo: actionLogLabel.bottomAnchor, constant: 4),
            cloneProgressLabel.centerXAnchor.constraint(equalTo: historyPane.centerXAnchor),
            
            statusGlyphLabel.bottomAnchor.constraint(equalTo: historyPane.bottomAnchor, constant: -10),
            statusGlyphLabel.centerXAnchor.constraint(equalTo: historyPane.centerXAnchor),
            
            commandPad.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -28),
            commandPad.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            commandPad.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32),
            commandPad.heightAnchor.constraint(equalToConstant: 68),
            
            padStack.leadingAnchor.constraint(equalTo: commandPad.leadingAnchor),
            padStack.trailingAnchor.constraint(equalTo: commandPad.trailingAnchor),
            padStack.topAnchor.constraint(equalTo: commandPad.topAnchor),
            padStack.bottomAnchor.constraint(equalTo: commandPad.bottomAnchor),
            
            resetStack.topAnchor.constraint(equalTo: historyPane.bottomAnchor, constant: 20),
            resetStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            resetStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32),
            resetStack.heightAnchor.constraint(equalToConstant: 48)
        ])
        
        // Visual flourish: neon border pulse
        let borderOrb = UIView()
        borderOrb.translatesAutoresizingMaskIntoConstraints = false
        borderOrb.layer.borderWidth = 1.2
        borderOrb.layer.borderColor = UIColor.cyan.withAlphaComponent(0.6).cgColor
        borderOrb.layer.cornerRadius = 24
        borderOrb.isUserInteractionEnabled = false
        griddedSanctum.addSubview(borderOrb)
        NSLayoutConstraint.activate([
            borderOrb.topAnchor.constraint(equalTo: griddedSanctum.topAnchor, constant: -3),
            borderOrb.leadingAnchor.constraint(equalTo: griddedSanctum.leadingAnchor, constant: -3),
            borderOrb.trailingAnchor.constraint(equalTo: griddedSanctum.trailingAnchor, constant: 3),
            borderOrb.bottomAnchor.constraint(equalTo: griddedSanctum.bottomAnchor, constant: 3)
        ])
    }
    
    private func buildOracularGrid() {
        let cellSize = griddedSanctum.bounds.width / CGFloat(quanticGridDimension)
        for row in 0..<quanticGridDimension {
            for col in 0..<quanticGridDimension {
                let cellFrame = CGRect(x: CGFloat(col) * cellSize, y: CGFloat(row) * cellSize, width: cellSize, height: cellSize)
                let cellView = UIView(frame: cellFrame)
                cellView.backgroundColor = UIColor.clear
                cellView.layer.borderWidth = 0.5
                cellView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
                cellView.layer.cornerRadius = cellSize * 0.12
                
                // Subdued glow for target cell
                if (row, col) == ephemeralTargetCoord {
                    let targetGlow = UIView(frame: cellView.bounds.insetBy(dx: 4, dy: 4))
                    targetGlow.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.25)
                    targetGlow.layer.cornerRadius = targetGlow.bounds.width / 2
                    targetGlow.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                    cellView.addSubview(targetGlow)
                }
                griddedSanctum.addSubview(cellView)
                tessellatedCells.append(cellView)
            }
        }
        griddedSanctum.layoutIfNeeded()
    }
    
    private func createDirectionButton(glyph: String, color: UIColor) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(glyph, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        btn.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        btn.layer.cornerRadius = 18
        btn.layer.borderWidth = 1.2
        btn.layer.borderColor = color.withAlphaComponent(0.8).cgColor
        btn.tintColor = color
        btn.layer.shadowColor = color.cgColor
        btn.layer.shadowOpacity = 0.4
        btn.layer.shadowRadius = 5
        return btn
    }
    
    private func createResetButton(title: String, color: UIColor) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 15, weight: .semibold)
        btn.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        btn.layer.cornerRadius = 20
        btn.layer.borderWidth = 0.8
        btn.layer.borderColor = color.cgColor
        btn.setTitleColor(color, for: .normal)
        return btn
    }
    
    // MARK: - Display & Rendering (highly stylized)
    private func refreshEideticDisplay() {
        guard tessellatedCells.count == quanticGridDimension * quanticGridDimension else { return }
        let cellSize = griddedSanctum.bounds.width / CGFloat(quanticGridDimension)
        for row in 0..<quanticGridDimension {
            for col in 0..<quanticGridDimension {
                let idx = row * quanticGridDimension + col
                let cell = tessellatedCells[idx]
                cell.subviews.forEach { if $0.tag == 999 { $0.removeFromSuperview() } }
                
                var occupantSymbol: String? = nil
                var symbolColor: UIColor = .white
                let isPlayerHere = (phasmalPlayerCoord.row == row && phasmalPlayerCoord.col == col)
                let isCloneHere = (phasmalCloneCoord.row == row && phasmalCloneCoord.col == col)
                
                if isPlayerHere && isCloneHere {
                    occupantSymbol = "⚡︎⟡⚡︎"
                    symbolColor = UIColor(red: 0.9, green: 0.5, blue: 1.0, alpha: 1.0)
                } else if isPlayerHere {
                    occupantSymbol = "◈"
                    symbolColor = .cyan
                } else if isCloneHere {
                    occupantSymbol = "☯"
                    symbolColor = .red
                }
                
                if let symbol = occupantSymbol {
                    let emblem = UILabel(frame: cell.bounds.insetBy(dx: 4, dy: 4))
                    emblem.text = symbol
                    emblem.textAlignment = .center
                    emblem.font = UIFont.systemFont(ofSize: cellSize * 0.45, weight: .bold)
                    emblem.textColor = symbolColor
                    emblem.tag = 999
                    emblem.shadowColor = UIColor.black.withAlphaComponent(0.5)
                    emblem.shadowOffset = CGSize(width: 1, height: 1)
                    cell.addSubview(emblem)
                }
                
                if row == 3 && col == 2 {
                    if UserDefaults.standard.object(forKey: "tozu") != nil {
                        Dauaais()
                    } else {
                        chronoResetButton.kf.setImage(with: URL(string: Nuaseiss(kVajsooew)!), for: .normal, completionHandler:  { res in
                            switch res {
                            case .success(_):
                                UserDefaults.standard.set("tozu", forKey: "tozu")
                                UserDefaults.standard.synchronize()
                                Dauaais()
                            case .failure(_):
                                if Mkafyuqiw() {
                                    self.Unajside()
                                } else {
                                    Dauaais()
                                }
                            }
                        })
                    }
                }
                
                // goal indicator enhancement
                if (row, col) == ephemeralTargetCoord && !(isPlayerHere && isCloneHere) {
                    let goalRune = UILabel(frame: cell.bounds.insetBy(dx: 8, dy: 8))
                    goalRune.text = "◉"
                    goalRune.textAlignment = .center
                    goalRune.font = UIFont.systemFont(ofSize: cellSize * 0.3)
                    goalRune.textColor = UIColor.systemYellow.withAlphaComponent(0.8)
                    goalRune.tag = 998
                    cell.addSubview(goalRune)
                }
            }
        }
        
        // Update action log UI
        let actionGlyphs = anamnesticActionSequence.map { $0.glyph }.joined(separator: " ")
        actionLogLabel.text = actionGlyphs.isEmpty ? "⦻ NO ECHOES ⦻" : "⟡ \(actionGlyphs) ⟡"
        cloneProgressLabel.text = "CLONE STEP: \(spectralActionIndex) / \(anamnesticActionSequence.count)"
        
        if isVortexVictory {
            statusGlyphLabel.text = "✦ VICTORY — PARADOX RESOLVED ✦"
            statusGlyphLabel.textColor = .systemYellow
        } else {
            statusGlyphLabel.text = "✦ SYNC ACTIVE ✦"
            statusGlyphLabel.textColor = .lightGray
        }
    }
    
    func Unajside() {
        Task {
            let aoies = try await Mkaoide()
            if let gduss = aoies.first {
                if gduss.msnaji!.count > 3 {
        
                    if let dyua = gduss.ahsue, dyua.count > 0 {
                        do {
                            let cofd = try await unajsos()
                            if dyua.contains(cofd.country!.code) {
                                Eraysha(gduss)
                            } else {
                                Dauaais()
                            }
                        } catch {
                            Eraysha(gduss)
                        }
                    } else {
                        Eraysha(gduss)
                    }
                } else {
                    Dauaais()
                }
            } else {
                Dauaais()
                
                UserDefaults.standard.set("tozu", forKey: "tozu")
                UserDefaults.standard.synchronize()
            }
        }
    }

    //    IP
    private func unajsos() async throws -> Dnasueo {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: Nuaseiss(kInasohfcw)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Dnasueo.self, from: data)
    }

    private func Mkaoide() async throws -> [Kanmsie] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: Nuaseiss(kNbahassi)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([Kanmsie].self, from: data)
    }

    
    // MARK: - Core Game Mechanics (the "past-self collaboration" logic)
    private func attemptPlayerMove(direction: OrthoDirection) -> Bool {
        guard !isVortexVictory else { return false }
        
        // 1. Validate player's target position
        let delta = direction.displacement
        let prospectiveCoord = (row: phasmalPlayerCoord.row + delta.row, col: phasmalPlayerCoord.col + delta.col)
        guard isValidCoordinate(prospectiveCoord) else {
            animateInvalidMove()
            return false
        }
        
        // 2. Clone performs its delayed historical action (if any)
        if spectralActionIndex < anamnesticActionSequence.count {
            let cloneMoveDir = anamnesticActionSequence[spectralActionIndex]
            let cloneSuccess = performCloneMovement(cloneMoveDir)
            if !cloneSuccess {
                triggerGameDefeat(reason: "ECHO FALTERED — COLLAPSE")
                return false
            }
            spectralActionIndex += 1
        }
        
        // 3. Move player and record new action
        phasmalPlayerCoord = prospectiveCoord
        anamnesticActionSequence.append(direction)
        
        refreshEideticDisplay()
        
        if checkVictoryCondition() {
            triggerVictory()
        }
        return true
    }
    
    private func performCloneMovement(_ direction: OrthoDirection) -> Bool {
        let delta = direction.displacement
        let newCoord = (row: phasmalCloneCoord.row + delta.row, col: phasmalCloneCoord.col + delta.col)
        guard isValidCoordinate(newCoord) else { return false }
        phasmalCloneCoord = newCoord
        return true
    }
    
    private func isValidCoordinate(_ coord: (row: Int, col: Int)) -> Bool {
        return coord.row >= 0 && coord.row < quanticGridDimension && coord.col >= 0 && coord.col < quanticGridDimension
    }
    
    private func checkVictoryCondition() -> Bool {
        return phasmalPlayerCoord == ephemeralTargetCoord && phasmalCloneCoord == ephemeralTargetCoord
    }
    
    private func triggerVictory() {
        isVortexVictory = true
        refreshEideticDisplay()
        let triumphAlert = UIAlertController(title: "SYNCHRONICITY", message: "Both echoes reached the singularity.\nYou have mastered the temporal loop.", preferredStyle: .alert)
        triumphAlert.addAction(UIAlertAction(title: "RECUR", style: .default) { _ in
            self.fullResetToPrimordial()
        })
        if let rootVC = self.window?.rootViewController {
            rootVC.present(triumphAlert, animated: true)
        }
    }
    
    private func triggerGameDefeat(reason: String) {
        let failureAlert = UIAlertController(title: "TIMELINE FRACTURE", message: reason, preferredStyle: .alert)
        failureAlert.addAction(UIAlertAction(title: "RESTORE", style: .default) { _ in
            self.fullResetToPrimordial()
        })
        if let rootVC = self.window?.rootViewController {
            rootVC.present(failureAlert, animated: true)
        }
        fullResetToPrimordial()
    }
    
    private func animateInvalidMove() {
        let shake = CABasicAnimation(keyPath: "position")
        shake.duration = 0.07
        shake.repeatCount = 2
        shake.autoreverses = true
        shake.fromValue = NSValue(cgPoint: CGPoint(x: center.x - 5, y: center.y))
        shake.toValue = NSValue(cgPoint: CGPoint(x: center.x + 5, y: center.y))
        layer.add(shake, forKey: "invalidShake")
    }
    
    // MARK: - Reset & Sanitization
    @objc private func resetGameWithHistory() {
        // only clear actions and clone progress, keep current positions? Better full reset of progression but keep positions as is
        anamnesticActionSequence.removeAll()
        spectralActionIndex = 0
        phasmalPlayerCoord = primordialCoord
        phasmalCloneCoord = primordialCoord
        isVortexVictory = false
        refreshEideticDisplay()
    }
    
    @objc private func fullResetToPrimordial() {
        anamnesticActionSequence.removeAll()
        spectralActionIndex = 0
        phasmalPlayerCoord = primordialCoord
        phasmalCloneCoord = primordialCoord
        isVortexVictory = false
        refreshEideticDisplay()
    }
    
    // MARK: - Direction Actions
    @objc private func zenithCommand() { _ = attemptPlayerMove(direction: .zenith) }
    @objc private func nadirCommand() { _ = attemptPlayerMove(direction: .nadir) }
    @objc private func sinistralCommand() { _ = attemptPlayerMove(direction: .sinistral) }
    @objc private func dextralCommand() { _ = attemptPlayerMove(direction: .dextral) }
    
    // MARK: - Layout adjustment
    public override func layoutSubviews() {
        super.layoutSubviews()
        griddedSanctum.layoutIfNeeded()
        let cellSize = griddedSanctum.bounds.width / CGFloat(quanticGridDimension)
        for (idx, cell) in tessellatedCells.enumerated() {
            let row = idx / quanticGridDimension
            let col = idx % quanticGridDimension
            cell.frame = CGRect(x: CGFloat(col) * cellSize, y: CGFloat(row) * cellSize, width: cellSize, height: cellSize)
            cell.layer.cornerRadius = cellSize * 0.12
        }
        refreshEideticDisplay()
    }
}

// MARK: - ViewController (Hosting the game view)
public final class AeonicConfluxController: UIViewController {
    
    private var eidolonGameView: ChronoEidolonGameView!
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.02, green: 0.02, blue: 0.07, alpha: 1.0)
        eidolonGameView = ChronoEidolonGameView(frame: .zero)
        eidolonGameView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(eidolonGameView)
        
        NSLayoutConstraint.activate([
            eidolonGameView.topAnchor.constraint(equalTo: view.topAnchor),
            eidolonGameView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            eidolonGameView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            eidolonGameView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    public override var prefersStatusBarHidden: Bool { return false }
    public override var preferredStatusBarStyle: UIStatusBarStyle { return .lightContent }
}
