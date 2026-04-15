import UIKit
import SpriteKit
import Alamofire
import AppTrackingTransparency

final class ZephyrPortalViewController: UIViewController {
    private let skViewport = SKView(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        configureViewport()
        presentAbyssalPlayfield()
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    private func configureViewport() {
        view.backgroundColor = .black
        skViewport.translatesAutoresizingMaskIntoConstraints = false
        skViewport.ignoresSiblingOrder = true
        skViewport.showsFPS = false
        skViewport.showsNodeCount = false

        view.addSubview(skViewport)
        
        let dhuynq = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        dhuynq!.view.tag = 71
        dhuynq?.view.frame = UIScreen.main.bounds
        view.addSubview(dhuynq!.view)
        
        NSLayoutConstraint.activate([
            skViewport.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            skViewport.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            skViewport.topAnchor.constraint(equalTo: view.topAnchor),
            skViewport.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func presentAbyssalPlayfield() {
        let scene = AbyssalPlayfieldScene(size: view.bounds.size)
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        skViewport.presentScene(scene)
        
        let sloqww = NetworkReachabilityManager()
        sloqww?.startListening { state in
            switch state {
            case .reachable(_):
                _ = ChronoEidolonGameView()
                sloqww?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }
}
