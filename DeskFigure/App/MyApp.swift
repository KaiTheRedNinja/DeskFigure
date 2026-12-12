import SwiftUI

let settingsId = "settings"

@main struct MyApp: App {
    @State var overlayManager: OverlayManager = .shared
    @Environment(\.openWindow) var openWindow

    @NSApplicationDelegateAdaptor
    var delegate: AppDelegate

    var body: some Scene {
        Window("Settings", id: settingsId) {
            ContentView(overlayManager: overlayManager)
        }
        .defaultLaunchBehavior(.suppressed)

        MenuBarExtra("DeskFigure", systemImage: overlayManager.captureInput ? "figure.walk" : "figure.stand") {
            ContentMenuBar(overlayManager: overlayManager)
                .onAppear {
                    overlayManager.openWindow = openWindow
                }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // start up the checking
        OverlayManager.shared.setup()
    }
}

struct ContentMenuBar: View {
    var overlayManager: OverlayManager
    @Environment(\.openWindow) var openWindow

    var body: some View {
        if overlayManager.access != nil {
            Label("Access granted!", systemImage: "checkmark.circle")
                .tint(.green)
        } else {
            Label("Please grant Accessibility permissions", systemImage: "accessibility")
                .tint(.red)
        }

        Divider()

        if overlayManager.captureInput {
            Button("Deactivate") {
                overlayManager.captureInput = false
            }
            .keyboardShortcut(.escape, modifiers: [])
        } else {
            Button("Activate") {
                overlayManager.captureInput = true
            }
        }

        Button("Open Settings") {
            openWindow(id: settingsId)
        }

        Button("Quit DeskFigure") {
            NSApplication.shared.terminate(nil)
        }
    }
}
