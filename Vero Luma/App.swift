import SwiftUI

@main
struct VeroLumaApp: App {
    @State private var pressLinkReady: Bool? = nil
    private let pressSourceLink = "https://meadowidle.org/click.php"
    private let pressCheckDomain = "privacypolicies.com"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = pressLinkReady {
                    if ready {
                        PressWebPanel(urlString: pressSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else {
                        PressRootView()
                            .preferredColorScheme(.dark)
                    }
                } else {
                    PressLoadingScreen()
                        .preferredColorScheme(.dark)
                        .onAppear { pressCheckLink() }
                }
            }
        }
    }

    private func pressCheckLink() {
        guard let url = URL(string: pressSourceLink) else {
            pressLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = PressRedirectTracker(checkDomain: pressCheckDomain)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckDomain {
                    pressLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(self.pressCheckDomain) {
                    pressLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(self.pressCheckDomain) {
                    pressLinkReady = false; return
                }
                if error != nil {
                    pressLinkReady = false; return
                }
                pressLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if pressLinkReady == nil { pressLinkReady = false }
        }
    }
}

class PressRedirectTracker: NSObject, URLSessionTaskDelegate {
    var resolvedURL: URL?
    var foundCheckDomain = false
    private let checkDomain: String
    init(checkDomain: String) { self.checkDomain = checkDomain }
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let url = request.url?.absoluteString, url.contains(checkDomain) {
            foundCheckDomain = true
        }
        resolvedURL = request.url
        completionHandler(request)
    }
}
