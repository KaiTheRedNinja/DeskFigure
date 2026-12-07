import SwiftUI
import Combine
import Element
import Access

struct ContentView: View {
    @State var accessGranted: Bool = false
    @State var checkTimer = Timer.publish(every: 5, on: .main, in: .default).autoconnect()

    var body: some View {
        if accessGranted {
            accessGrantedScreen
        } else {
            checkAccessScreen
        }
    }

    var accessGrantedScreen: some View {
        Text("Access granted!")
            .onAppear {
                NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved]) {
                    updateMousePosition()
                    return $0
                }
                NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { _ in
                    updateMousePosition()
                }
            }
    }

    func updateMousePosition() {
        print("Mouse at ", NSEvent.mouseLocation)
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

            Button("Check Access") {
                checkAccess()
            }
        }
        .onAppear {
            checkAccess()
        }
        .onReceive(checkTimer) { _ in
            checkAccess()
        }
    }

    func checkAccess() {
        Task {
            print("Checking status...")
            let status = await Element::Element.confirmProcessTrustedStatus()
            print("Status: \(status)")
            accessGranted = status
        }
    }
}
