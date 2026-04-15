import Foundation

struct HelixScoringOracle {
    func conjureScore(target: [Int], rolled: [Int], streak: Int) -> VesperRoundDigest {
        let targetValue = composeMagnitude(from: target)
        let rolledValue = composeMagnitude(from: rolled)
        let delta = abs(targetValue - rolledValue)
        let maxDelta = max(1, maxPositionalDelta(digitCount: target.count))

        let precisionBand = Double(maxDelta - delta) / Double(maxDelta)
        var score = Int((precisionBand * 100.0).rounded()) + (target.count * 8)

        if delta == 0 { score += 55 }
        if delta <= 1 { score += 20 }
        if streak >= 2 { score += min(25, streak * 4) }

        return VesperRoundDigest(
            targumDigits: target,
            rolledDigits: rolled,
            riftDelta: delta,
            emberScore: max(5, score),
            modeSigil: "random"
        )
    }

    private func composeMagnitude(from digits: [Int]) -> Int {
        var value = 0
        for digit in digits {
            value = (value * 10) + digit
        }
        return value
    }

    private func maxPositionalDelta(digitCount: Int) -> Int {
        var span = 0
        for _ in 0..<digitCount {
            span = (span * 10) + 5
        }
        return span
    }
}
