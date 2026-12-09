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

    func updateMousePosition() {
        let now = Date.now
        guard now.timeIntervalSince(lastUpdate) > 0.1 else { return } // 10 Hz
        lastUpdate = now

        let mousePoint = NSEvent.mouseLocation
        // NOTE: accessibility corners are measured from the top-left corner of the main screen, right-down positive
        //       but the mouse (and the screen) measures from the bottom-left corner of the main screen, right-up positive
        let mouseHitbox = NSScreen.screenToAccessibility(rect: .init(
            x: mousePoint.x - 10,
            y: mousePoint.y - 10,
            width: 20,
            height: 20
        ))

        print("Mouse at ", mouseHitbox.center)

        Task {
            await overlayManager.showRects(intersecting: mouseHitbox)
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

extension NSScreen {
    // accessibility corners are measured from the top-left corner of the main screen, right-down positive
    // but the mouse (and the screen) measures from the bottom-left corner of the main screen, right-up positive

    /// Converts screen coordinates to accessibility coordinates, and vice versa (the same function should do both ways)
    static func screenToAccessibility(rect: NSRect) -> NSRect {
        guard let main = NSScreen.main else { return rect }
        // subtract screen height to center it at the bottom of the page
        return .init(center: .init(x: rect.midX, y: main.frame.height - rect.midY), size: rect.size)
    }
}

extension NSRect {
    var center: CGPoint {
        .init(x: midX, y: midY)
    }

    init(center: CGPoint, size: CGSize) {
        self.init(origin: .init(x: center.x - size.width/2, y: center.y - size.height/2), size: size)
    }

    init(minX: CGFloat, minY: CGFloat, maxX: CGFloat, maxY: CGFloat) {
        self.init(x: minX, y: minY, width: maxX-minX, height: maxY-minY)
    }
}
