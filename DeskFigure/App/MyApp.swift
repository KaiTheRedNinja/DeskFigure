import SwiftUI

let settingsId = "settings"

@main struct MyApp: App {
    @State var overlayManager: OverlayManager = .shared
    @Environment(\.openWindow) var openWindow

    var body: some Scene {
        Window("Settings", id: settingsId) {
            ContentView(overlayManager: overlayManager)
        }
        .defaultLaunchBehavior(.suppressed)

        MenuBarExtra {
            ContentMenuBar(overlayManager: overlayManager)
        } label: {
            Image(systemName: overlayManager.captureInput ? "figure.walk" : "figure.stand")
                .onAppear {
                    #if !targetEnvironment(simulator)
                        overlayManager.openWindow = openWindow
                        overlayManager.setup()
                    #endif
                }
        }
    }
}

