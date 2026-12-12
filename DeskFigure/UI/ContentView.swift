import SwiftUI
import Combine
import Element
import Access
import Input

struct ContentView: View {
    @State var overlayManager: OverlayManager

    var body: some View {
        if overlayManager.access != nil {
            accessGrantedScreen
        } else {
            checkAccessScreen
        }
    }

    var accessGrantedScreen: some View {
        VStack {
            Text("Access granted!")
            Toggle("Show Hitboxes", isOn: $overlayManager.showHitboxes)
        }
    }

    func checkScreenPositions() {
        let screens = NSScreen.screens
        for (index, screen) in screens.enumerated() {
            print("Screen \(index): \(screen.frame)")
        }
    }

    var checkAccessScreen: some View {
        VStack {
            Button("Grant Access to DeskFigure") {
                Task {
                    // trigger macOS to show the accessibility permissions modal
                    CGEvent(
                        keyboardEventSource: nil,
                        virtualKey: .max,
                        keyDown: false
                    )?.post(tap: .cghidEventTap)

                    try? await Task.sleep(nanoseconds: 500_000_000)

                    // check if its open
                    let options: CGWindowListOption = [
                        .excludeDesktopElements,
                        .optionOnScreenOnly
                    ]
                    let windowsListInfo = CGWindowListCopyWindowInfo(
                        options,
                        CGWindowID(0)
                    )
                    let infoList = windowsListInfo as! [[String: Any]]
                    let accessRequestWindowVisible = infoList.contains {
                        $0["kCGWindowOwnerName"] as? String == "universalAccessAuthWarn"
                    }

                    // if not open, then open the window directly
                    if !accessRequestWindowVisible {
                        NSWorkspace.shared.open(URL(
                            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
                        )!)
                    }
                }
            }
        }
    }
}
