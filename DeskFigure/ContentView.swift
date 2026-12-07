import SwiftUI
import Element

struct ContentView: View {
    @State var accessGranted: Bool = false

    var body: some View {
        if accessGranted {
            Text("Access granted!")
        } else {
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

                Button("Check Access") {
                    Task {
                        print("Checking status...")
                        let status = await Element::Element.confirmProcessTrustedStatus()
                        print("Status: \(status)")
                        accessGranted = status
                    }
                }
            }
        }
    }
}
