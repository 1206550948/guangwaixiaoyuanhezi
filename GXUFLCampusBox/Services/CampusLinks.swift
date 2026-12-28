import UIKit

enum CampusLinks {
    static let pddDeepLink = URL(string: "pinduoduo://com.xunmeng.pinduoduo/mdkd/package?tab=ID_CODE&entry_source=11")!
    static let pddWeb = URL(string: "https://m.pinduoduo.net/mdkd/identificationCode")!
    static let taobaoDeepLink = URL(
        string: "taobao://m.taobao.com/tbopen/index.html?h5Url=https://pages-fast.m.taobao.com/wow/z/uniapp/1011717/last-mile-fe/end-collect-platform/identity-code"
    )!
    static let taobaoWeb = URL(
        string: "https://pages-fast.m.taobao.com/wow/z/uniapp/1011717/last-mile-fe/end-collect-platform/identity-code"
    )!

    static let jwxtWeb = URL(string: "https://jwxt.gxufl.com")!
    static let schoolWeb = URL(string: "https://www.gxufl.edu.cn/")!

    static func openPdd() {
        open(deep: pddDeepLink, fallback: pddWeb)
    }

    static func openTaobao() {
        open(deep: taobaoDeepLink, fallback: taobaoWeb)
    }

    static func handle(_ url: URL) {
        guard url.scheme?.lowercased() == "gxuflcampus" else { return }
        let action = ((url.host ?? "") + url.path).lowercased()
        if action.contains("pdd") {
            openPdd()
        } else if action.contains("taobao") {
            openTaobao()
        }
    }

    private static func open(deep: URL, fallback: URL) {
        DispatchQueue.main.async {
            UIApplication.shared.open(deep, options: [:]) { success in
                guard !success else { return }
                DispatchQueue.main.async {
                    UIApplication.shared.open(fallback, options: [:], completionHandler: nil)
                }
            }
        }
    }
}
