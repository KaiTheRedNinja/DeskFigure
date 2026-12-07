import SwiftUI
import Combine
import Element
import Access

struct ContentView: View {
    @State var access: Access?
    @State var overlayManager: OverlayManager!
    @State var checkTimer = Timer.publish(every: 5, on: .main, in: .default).autoconnect()

    @State var lastUpdate: Date = .distantPast

    var body: some View {
        if access != nil {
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
                overlayManager = .init()
                overlayManager.createOverlays()
            }
    }

    func updateMousePosition() {
        print("Mouse at ", NSEvent.mouseLocation)

        let mousePoint = NSEvent.mouseLocation
        // NOTE: accessibility corners are measured from the top-left corner of the main screen, right-down positive
        //       but the mouse (and the screen) measures from the bottom-left corner of the main screen, right-up positive
        let mouseHitbox = NSScreen.screenToAccessibility(rect: .init(
            x: mousePoint.x - 10,
            y: mousePoint.y - 10,
            width: 20,
            height: 20
        ))

        let now = Date.now
        guard now.timeIntervalSince(lastUpdate) > 0.1 else { return } // 10 Hz
        lastUpdate = now

        Task { @ElementActor in
            let elements = await access!.elementsIntersecting(rect: mouseHitbox)

            @ElementActor
            func allRects(node: ElementNode) -> [NSRect] {
                var results: [NSRect] = []
                if let frame = node.frame { results.append(frame) }
                for child in node.children {
                    results.append(contentsOf: allRects(node: child))
                }
                return results
            }

            var rects: [NSRect] = []
            print("-----<START>-----")
            for app in elements.apps {
                do {
                    let appName = try app.appElement.getAttribute(.title) as? String
                    print("App \(appName ?? "UNKNOWN")")
                    for window in app.windows {
                        let windowTitle = try window.element.getAttribute(.title) as? String
                        print("    Window \(windowTitle ?? "UNKNOWN")")

                        rects.append(contentsOf: allRects(node: window))
                    }
                } catch {
                    print("Error element details: \(error)")
                }
            }

            // convert back to screen coordinates
            await overlayManager.showRects(rects.map { NSScreen.screenToAccessibility(rect: $0) })
            print("------<END>------")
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
        .onReceive(checkTimer) { _ in
            checkAccess()
        }
    }

    func checkAccess() {
        Task {
            print("Checking status...")
            access = await Access()
            print("Status: \(access == nil)")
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
}
