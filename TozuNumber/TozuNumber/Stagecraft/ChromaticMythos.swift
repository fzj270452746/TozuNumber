import UIKit

enum ChromaticMythos {
    static let nocturneA = UIColor(red: 0.09, green: 0.10, blue: 0.27, alpha: 1.0)
    static let nocturneB = UIColor(red: 0.22, green: 0.05, blue: 0.33, alpha: 1.0)
    static let solaris = UIColor(red: 1.00, green: 0.76, blue: 0.26, alpha: 1.0)
    static let mintflare = UIColor(red: 0.36, green: 0.93, blue: 0.77, alpha: 1.0)
    static let ember = UIColor(red: 1.00, green: 0.41, blue: 0.33, alpha: 1.0)
    static let ivory = UIColor(red: 0.98, green: 0.97, blue: 0.93, alpha: 1.0)

    static let galaFont = "AvenirNext-Heavy"
    static let glyphFont = "AvenirNext-DemiBold"

    static func mysticGradientLayer(frame: CGRect) -> CAGradientLayer {
        let layer = CAGradientLayer()
        layer.frame = frame
        layer.colors = [
            nocturneA.cgColor,
            nocturneB.cgColor,
            UIColor(red: 0.03, green: 0.16, blue: 0.31, alpha: 1.0).cgColor
        ]
        layer.startPoint = CGPoint(x: 0.1, y: 0.1)
        layer.endPoint = CGPoint(x: 0.9, y: 0.95)
        return layer
    }
}
