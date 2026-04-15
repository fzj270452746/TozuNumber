import Foundation

struct VesperRoundDigest {
    let targumDigits: [Int]
    let rolledDigits: [Int]
    let riftDelta: Int
    let emberScore: Int
    let modeSigil: String
}

struct ZenithDeltaLaurel: Codable {
    let delta: Int
    let epochStamp: TimeInterval
    let modeSigil: String

    private enum LedgerCodex: String, CodingKey {
        case delta
        case epochStamp
        case modeSigil
    }

    init(delta: Int, epochStamp: TimeInterval, modeSigil: String) {
        self.delta = delta
        self.epochStamp = epochStamp
        self.modeSigil = modeSigil
    }

    init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: LedgerCodex.self)
        delta = try box.decode(Int.self, forKey: .delta)
        epochStamp = try box.decode(TimeInterval.self, forKey: .epochStamp)
        modeSigil = try box.decodeIfPresent(String.self, forKey: .modeSigil) ?? "random"
    }

    func encode(to encoder: Encoder) throws {
        var box = encoder.container(keyedBy: LedgerCodex.self)
        try box.encode(delta, forKey: .delta)
        try box.encode(epochStamp, forKey: .epochStamp)
        try box.encode(modeSigil, forKey: .modeSigil)
    }
}

final class VesperLedger {
    private let zenithVaultKey = "tozu.zenith.vault.best"
    private let roundsVaultKey = "tozu.zenith.vault.rounds"
    private let laurelVaultKey = "tozu.zenith.vault.deltaLaurels"

    private(set) var cumulativeGleam: Int = 0
    private(set) var streakGimbal: Int = 0
    private(set) var roundTally: Int = 0
    private(set) var apexGleam: Int
    private(set) var deltaLaurels: [ZenithDeltaLaurel] = []

    init() {
        apexGleam = UserDefaults.standard.integer(forKey: zenithVaultKey)
        roundTally = UserDefaults.standard.integer(forKey: roundsVaultKey)
        if
            let blob = UserDefaults.standard.data(forKey: laurelVaultKey),
            let decoded = try? JSONDecoder().decode([ZenithDeltaLaurel].self, from: blob)
        {
            deltaLaurels = decoded
        }
    }

    func siphonDigest(_ digest: VesperRoundDigest) {
        cumulativeGleam += digest.emberScore
        roundTally += 1
        deltaLaurels.append(
            ZenithDeltaLaurel(
                delta: digest.riftDelta,
                epochStamp: Date().timeIntervalSince1970,
                modeSigil: digest.modeSigil
            )
        )
        deltaLaurels.sort {
            if $0.delta == $1.delta {
                return $0.epochStamp > $1.epochStamp
            }
            return $0.delta < $1.delta
        }
        if deltaLaurels.count > 30 {
            deltaLaurels = Array(deltaLaurels.prefix(30))
        }
        if digest.riftDelta <= 1 {
            streakGimbal += 1
        } else {
            streakGimbal = 0
        }
        if cumulativeGleam > apexGleam {
            apexGleam = cumulativeGleam
            UserDefaults.standard.set(apexGleam, forKey: zenithVaultKey)
        }
        UserDefaults.standard.set(roundTally, forKey: roundsVaultKey)
        if let blob = try? JSONEncoder().encode(deltaLaurels) {
            UserDefaults.standard.set(blob, forKey: laurelVaultKey)
        }
    }

    func cleaveSession() {
        cumulativeGleam = 0
        streakGimbal = 0
    }

    func summonTopLaurels(limit: Int, modeSigil: String? = nil) -> [ZenithDeltaLaurel] {
        let scoped: [ZenithDeltaLaurel]
        if let modeSigil {
            scoped = deltaLaurels.filter { $0.modeSigil == modeSigil }
        } else {
            scoped = deltaLaurels
        }
        return Array(scoped.prefix(max(0, limit)))
    }
}
