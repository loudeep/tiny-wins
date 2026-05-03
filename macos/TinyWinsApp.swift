import AppKit
import WebKit

final class AppDelegate: NSObject, NSApplicationDelegate, WKNavigationDelegate {
    private var window: NSWindow!
    private var webView: WKWebView!

    func applicationDidFinishLaunching(_ notification: Notification) {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()

        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.setValue(false, forKey: "drawsBackground")

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 760),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Tiny Wins"
        window.center()
        window.minSize = NSSize(width: 390, height: 560)
        window.titlebarAppearsTransparent = true
        window.contentView = webView
        window.makeKeyAndOrderFront(nil)

        loadApp()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    private func loadApp() {
        guard let resourcesURL = Bundle.main.resourceURL else {
            showError("Could not find bundled resources.")
            return
        }

        let indexURL = resourcesURL.appendingPathComponent("index.html")
        webView.loadFileURL(indexURL, allowingReadAccessTo: resourcesURL)
    }

    private func showError(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "Tiny Wins could not start"
        alert.informativeText = message
        alert.alertStyle = .critical
        alert.runModal()
    }
}

private func makeMainMenu() {
    let mainMenu = NSMenu()
    let appMenuItem = NSMenuItem()
    let appMenu = NSMenu()

    appMenu.addItem(
        withTitle: "Quit Tiny Wins",
        action: #selector(NSApplication.terminate(_:)),
        keyEquivalent: "q"
    )

    appMenuItem.submenu = appMenu
    mainMenu.addItem(appMenuItem)
    NSApplication.shared.mainMenu = mainMenu
}

let app = NSApplication.shared
let delegate = AppDelegate()

app.setActivationPolicy(.regular)
makeMainMenu()
app.delegate = delegate
app.run()
