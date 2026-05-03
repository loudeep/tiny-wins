import SwiftUI

@main
struct TinyWinsNativeApp: App {
    @StateObject private var store = WinStore()

    var body: some Scene {
        mainScene
    }

    private var mainScene: some Scene {
        #if os(macOS)
        return WindowGroup {
            ContentView()
                .environmentObject(store)
        }
        .windowStyle(.titleBar)
        #else
        return WindowGroup {
            ContentView()
                .environmentObject(store)
        }
        #endif
    }
}
