import SwiftUI
import Combine
import Element
import Access
import Input

struct ContentView: View {
    @State var overlayManager: OverlayManager = .init()
    @State var movementTimer = Timer.publish(every: 1/60, on: .main, in: .default).autoconnect()

    @State var lastUpdate: Date = .distantPast

    var body: some View {
        if overlayManager.access != nil {
            accessGrantedScreen
        } else {
            checkAccessScreen
        }
    }

    var accessGrantedScreen: some View {
        Text("Access granted!")
            .onAppear {
//                NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved]) {
//                    updateMousePosition()
//                    return $0
//                }
//                NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { _ in
//                    updateMousePosition()
//                }
                NSEvent.addGlobalMonitorForEvents(matching: [.keyDown, .keyUp]) { event in
                    if let cgEvent = event.cgEvent,
                       let keyCode = InputKeyCode(rawValue: cgEvent.getIntegerValueField(.keyboardEventKeycode)) {
                        if event.type == .keyDown {
                            overlayManager.pressedKeys.insert(keyCode)
                        } else {
                            overlayManager.pressedKeys.remove(keyCode)
                        }
                    }
                }
                NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp]) { event in
                    if let cgEvent = event.cgEvent,
                       let keyCode = InputKeyCode(rawValue: cgEvent.getIntegerValueField(.keyboardEventKeycode)) {
                        if event.type == .keyDown {
                            overlayManager.pressedKeys.insert(keyCode)
                        } else {
                            overlayManager.pressedKeys.remove(keyCode)
                        }
                    }
                    return nil
                }
                overlayManager.createOverlays()
            }
            .onReceive(movementTimer) { movement in
                let now = Date.now
                let dt = now.timeIntervalSince(lastUpdate)
                lastUpdate = now
                overlayManager.updatePlayerMovement(dt: dt)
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

            Button("Check Access") {
                checkAccess()
            }
        }
        .onAppear {
            checkAccess()
        }
        .onReceive(movementTimer) { _ in
            let now = Date.now
            if now.timeIntervalSince(lastUpdate) < 5 { return }
            lastUpdate = now
            checkAccess()
        }
    }

    func checkAccess() {
        guard overlayManager.access == nil else { return }
        Task {
            print("Checking status...")
            let access = await Access()
            print("Status: \(access == nil)")
            overlayManager.access = access
        }
    }
}
