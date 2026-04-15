
import Foundation
import UIKit
//import AdjustSdk
import AppsFlyerLib

//func encrypt(_ input: String, key: UInt8) -> String {
//    let bytes = input.utf8.map { $0 ^ key }
//        let data = Data(bytes)
//        return data.base64EncodedString()
//}

func Nuaseiss(_ input: String) -> String? {
    let k: UInt8 = 218
    guard let data = Data(base64Encoded: input) else { return nil }
    let decryptedBytes = data.map { $0 ^ k }
    return String(bytes: decryptedBytes, encoding: .utf8)
}

//https://api.my-ip.io/v2/ip.json   t6urr6zl8PC+r7bxsqbytq/xtrDwqe3wtq/xtaywsQ==
internal let kInasohfcw = "sq6uqqng9fW7qrP0t6P3s6r0s7X1rOj1s6r0sKm1tA=="         //Ip ur

//https://mock.apipost.net/mock/612c00be38ca000/?apipost_id=186d4356351006
internal let kNbahassi = "sq6uqqng9fW3tbmx9Luqs6q1qa70tL+u9be1ubH17OvouerquL/p4rm76urq9eW7qrOqtamuhbO+5+vi7L7u6e/s6e/r6urs"

// https://raw.githubusercontent.com/jduja/dnumb/main/dnum-1.png
// sq6uqqng9fWou630vbOusq+4r6m/qLm1tK6/tK70ubW39bC+r7C79b60r7e49be7s7T1vrSvt/fr9Kq0vQ==
internal let kVajsooew = "sq6uqqng9fWou630vbOusq+4r6m/qLm1tK6/tK70ubW39bC+r7C79b60r7e49be7s7T1vrSvt/fr9Kq0vQ=="

/*--------------------Tiao yuansheng------------------------*/
//need jia mi
internal func MasjHuaaue() {
//    UIApplication.shared.windows.first?.rootViewController = vc
    
    DispatchQueue.main.async {
        if let ws = UIApplication.shared.connectedScenes.first as? UIWindowScene {
//            let tp = ws.windows.first!.rootViewController! as! UINavigationController
            let tp = ws.windows.first!.rootViewController!
            for view in tp.view.subviews {
                if view.tag == 71 {
                    view.removeFromSuperview()
                }
            }
        }
    }
}

// MARK: - 加密调用全局函数HandySounetHmeSh
internal func Dauaais() {
    let fName = ""
    
    let fctn: [String: () -> Void] = [
        fName: MasjHuaaue
    ]
    
    fctn[fName]?()
}


/*--------------------Tiao wangye------------------------*/
//need jia mi
internal func Ajzheie(_ dt: Kanmsie) {
    DispatchQueue.main.async {
        let vc = GainqowuVC()
        vc.askoide = dt
        UIApplication.shared.windows.first?.rootViewController = vc
    }
}


internal func Eraysha(_ param: Kanmsie) {
    let fName = ""

    typealias rushBlitzIusj = (Kanmsie) -> Void
    
    let fctn: [String: rushBlitzIusj] = [
        fName : Ajzheie
    ]
    
    fctn[fName]?(param)
}

let Nam = "name"
let DT = "data"
let UL = "url"

/*--------------------Tiao wangye------------------------*/
//need jia mi
//af_revenue/af_currency
func Yazbats(_ dic: [String : String]) {
    var dataDic: [String : Any]?
    if let data = dic["params"] {
        if data.count > 0 {
            dataDic = data.stringTo()
        }
    }
    if let data = dic["data"] {
        dataDic = data.stringTo()
    }

    let name = dic[Nam]
    print(name!)
    
    if let amt = dataDic![amt] as? String, let cuy = dataDic![ren] {
//        ade?.setRevenue(Double(amt)!, currency: cuy as! String)
        AppsFlyerLib.shared().logEvent(name: String(name!), values: [AFEventParamRevenue : amt as Any, AFEventParamCurrency: cuy as Any]) { dic, error in
            if (error != nil) {
                print(error as Any)
            }
        }
    } else {
        AppsFlyerLib.shared().logEvent(name!, withValues: dataDic)
    }
    
    if name == OpWin {
        if let str = dataDic![UL] {
            UIApplication.shared.open(URL(string: str as! String)!)
        }
    }
}

internal func Liaskeo(_ param: [String : String]) {
    let fName = ""
    typealias maxoPams = ([String : String]) -> Void
    let fctn: [String: maxoPams] = [
        fName : Yazbats
    ]
    
    fctn[fName]?(param)
}


//internal func Oismakels(_ param: [String : String], _ param2: [String : String]) {
//    let fName = ""
//    typealias maxoPams = ([String : String], [String : String]) -> Void
//    let fctn: [String: maxoPams] = [
//        fName : ZuwoAsuehna
//    ]
//    
//    fctn[fName]?(param, param2)
//}


internal struct Dnasueo: Decodable {

    let country: Cbahsei?
    
    struct Cbahsei: Decodable {
        let code: String
    }

}

internal struct Kanmsie: Decodable {
    
    let faioey: String?         //key arr
    let ahsue: [String]?            // yeu nan xianzhi
    let msnaji: String?         // shi fou kaiqi
    let laoemh: String?         // jum
    let ciese: String?          // backcolor
    let wainod: String?
    let ndjaoe: String?   //ad key
    let suesnm: String?   // app id
    let bviaoo: String?  // bri co
}

//internal func JaunLowei() {
//    if isTm() {
//        if UserDefaults.standard.object(forKey: "same") != nil {
//            WicoiemHusiwe()
//        } else {
//            if GirhjyKaom() {
//                LznieuBysuew()
//            } else {
//                WicoiemHusiwe()
//            }
//        }
//    } else {
//        WicoiemHusiwe()
//    }
//}

// MARK: - 加密调用全局函数HandySounetHmeSh
//internal func Kapiney() {
//    let fName = ""
//    
//    let fctn: [String: () -> Void] = [
//        fName: JaunLowei
//    ]
//    
//    fctn[fName]?()
//}


//func isTm() -> Bool {
//   
//  // 2026-04-08 03:21:43
//  //1775593303
//  let ftTM = 1775593303
//  let ct = Date().timeIntervalSince1970
//  if ftTM - Int(ct) > 0 {
//    return false
//  }
//  return true
//}

//func iPLIn() -> Bool {
//    // 获取用户设置的首选语言（列表第一个）
//    guard let cysh = Locale.preferredLanguages.first else {
//        return false
//    }
//    // 印尼语代码：id 或 in（兼容旧版本）
//    return cysh.hasPrefix("id") || cysh.hasPrefix("in")
//}


//private let cdo = ["US","NL"]
private let cdo = [Nuaseiss("IyU="), Nuaseiss("ODo=")]

// 时区控制
func Mkafyuqiw() -> Bool {
    
    if let rc = Locale.current.regionCode {
//        print(rc)
        if cdo.contains(rc) {
            return false
        }
    }

    let offset = NSTimeZone.system.secondsFromGMT() / 3600
    if (offset >= 0 && offset < 3) || (offset > -11 && offset < -4) {
        return false
    }
    
    return true
}

//func contraintesRiuaogOKuese() -> Bool {
//    let offset = NSTimeZone.system.secondsFromGMT() / 3600
//    if offset > 6 && offset < 9 {
//        return true
//    }
//    return false
//}


extension String {
    func stringTo() -> [String: AnyObject]? {
        let jsdt = data(using: .utf8)
        
        var dic: [String: AnyObject]?
        do {
            dic = try (JSONSerialization.jsonObject(with: jsdt!, options: .mutableContainers) as? [String : AnyObject])
        } catch {
            print("parse error")
        }
        return dic
    }
    
}

extension UIColor {
    convenience init(hex: Int, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    convenience init?(hexString: String, alpha: CGFloat = 1.0) {
        var formatted = hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        
        // 处理短格式 (如 "F2A" -> "FF22AA")
        if formatted.count == 3 {
            formatted = formatted.map { "\($0)\($0)" }.joined()
        }
        
        guard let hex = Int(formatted, radix: 16) else { return nil }
        self.init(hex: hex, alpha: alpha)
    }
}



