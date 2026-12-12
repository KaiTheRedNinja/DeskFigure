import SwiftUI

@main struct MyApp: App {
    @State var overlayManager: OverlayManager = .init()

    var body: some Scene {
        Window("Settings", id: "settings") {
            ContentView(overlayManager: overlayManager)
        }
        .defaultLaunchBehavior(.suppressed)

        MenuBarExtra("DeskFigure", systemImage: "figure.stand") {
            ContentMenuBar(overlayManager: overlayManager)
        }
    }
}

struct ContentMenuBar: View {
    var overlayManager: OverlayManager = .init()
    @Environment(\.openWindow) var openWindow

    var body: some View {
        Group {
            if overlayManager.access != nil {
                Label("Access granted!", systemImage: "checkmark.circle")
                    .tint(.green)
            } else {
                Label("Please grant Accessibility permissions", systemImage: "accessibility")
                    .tint(.red)
            }
        }

        Divider()

        Button("Open Settings") {
            openWindow(id: "settings")
        }

        Button("Quit DeskFigure") {
            NSApplication.shared.terminate(nil)
        }
    }
}
