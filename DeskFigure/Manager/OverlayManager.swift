//
//  OverlayManager.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 7/12/26.
//

import SwiftUI
import Access
import Element
import Input

/// Manages overlays over several screens
@Observable
@MainActor
class OverlayManager {
    var access: Access?
    @ObservationIgnored var elements: [RenderedElementNode] = []
    @ObservationIgnored var player: Player = .zero
    @ObservationIgnored var pressedKeys: Set<InputKeyCode> = []
    @ObservationIgnored var windows: [OverlayWindow] = []
    @ObservationIgnored var timeSinceLastAccessibilityUpdate: TimeInterval = 0

    init() {
        self.access = nil
        self.windows = []
        self.elements = []
        self.pressedKeys = []
        self.player = .init(frame: .init(origin: .zero, size: .init(width: 30, height: 50)), velocity: .zero)
    }

    func teardown() {
        for window in windows {
            window.close()
        }
        windows = []
    }

    /// Creates one overlay per screen. We need one per screen because a window can only be in one screen at a time.
    func createOverlays() {
        teardown()

        // creates an overlay for the main screen ONLY
        if let screen = NSScreen.main {
        // for screen in NSScreen.screens {
            let frame = screen.frame
            let overlay = OverlayWindow()
            overlay.setFrame(frame, display: true)
            overlay.makeKeyAndOrderFront(nil)
            windows.append(overlay)
        }
    }

    /// Updates player movement
    func updatePlayerMovement(dt: TimeInterval) {
        print("Currently pressed buttons: \(pressedKeys)")

        let horizontalAcceleration: CGFloat = 5000
        let jumpVelocity: CGFloat = 1200
        let maxHorizontalVelocity: CGFloat = 750
        let deceleration: CGFloat = 8000
        let gravityUp: CGFloat = 2800
        let gravityDown: CGFloat = gravityUp * 1.5

        if player.frame.origin.y > 0 {
            if player.velocity.height > 0 {
                player.velocity.height -= gravityUp*dt
            } else {
                player.velocity.height -= gravityDown*dt
            }
        } else {
            player.frame.origin.y = 0
            player.velocity.height = 0
        }

        if pressedKeys.contains(.keyboardA) { player.velocity.width -= horizontalAcceleration*dt }
        if pressedKeys.contains(.keyboardD) { player.velocity.width += horizontalAcceleration*dt }
        if pressedKeys.contains(.keyboardW), player.velocity.height == 0 { player.velocity.height = jumpVelocity }
//        if pressedKeys.contains(.keyboardS) { player.velocity.height = 0 }
        player.velocity = .init(
            width: clip(min: -maxHorizontalVelocity, player.velocity.width, max: maxHorizontalVelocity),
            height: player.velocity.height
        )

        // drag
        if pressedKeys.isEmpty, player.velocity.height == 0 { // TODO: instead of checking if vertical velocity == 0, check if on the ground
            if player.velocity.width > 0 {
                // player moving to the right, decelerate to the left
                player.velocity.width = max(0, player.velocity.width - deceleration*dt)
            } else if player.velocity.width < 0 {
                player.velocity.width = min(0, player.velocity.width + deceleration*dt)
            }
        }

        // update position
        player.frame.origin = .init(
            x: player.frame.origin.x + player.velocity.width*dt,
            y: player.frame.origin.y + player.velocity.height*dt
        )

        timeSinceLastAccessibilityUpdate += dt
        if timeSinceLastAccessibilityUpdate > 0.1 {
            timeSinceLastAccessibilityUpdate = 0
            Task {
                print("Checking accessibility")
                await showRects(intersecting: NSScreen.screenToAccessibility(rect: player.frame))
            }
        }
        // update UI anyway
        updateRects()
    }

    /// Displays rectangles derived from elements intersecting a given target
    @ElementActor
    func showRects(intersecting target: NSRect) async {
        // Determine the order of windows using CGWindow
        let options = CGWindowListOption(arrayLiteral: .optionOnScreenOnly)
        let windowsListInfo = CGWindowListCopyWindowInfo(options, CGWindowID(0))
        let infoList = windowsListInfo as! [[String:Any]]
        let visibleWindows = infoList.filter{ $0["kCGWindowLayer"] as! Int == 0 }

        struct WindowID: Hashable {
            var appPID: pid_t
            var bounds: NSRect

            init(appPID: pid_t, bounds: NSRect) {
                self.appPID = appPID
                self.bounds = bounds
            }

            init?(details: [String: Any]) {
                guard let pid = details["kCGWindowOwnerPID"] as? pid_t,
                      let bounds = details["kCGWindowBounds"] as? [String: CGFloat],
                      let x = bounds["X"],
                      let y = bounds["Y"],
                      let width = bounds["Width"],
                      let height = bounds["Height"]
                else { return nil }
                self.appPID = pid
                self.bounds = .init(x: x, y: y, width: width, height: height)
            }
        }
        // back first, front last
        let windowOrder = visibleWindows.compactMap { WindowID(details: $0) }
        var windowOrderForID: [WindowID: Int] = [:]
        for (index, windowId) in windowOrder.enumerated() { windowOrderForID[windowId] = index }

        // determine the windows using the accessibility API
        let elements = await access!.elementsIntersecting(rect: target)
        var accessibilityWindows: [(WindowID, ElementNode, String?)] = []
        for app in elements.apps {
            do {
                let appName = try app.appElement.getAttribute(.title) as? String
                guard appName != "DeskFigure" else { continue } // ignore our own window
                let isHidden = try app.appElement.getAttribute(.hidden) as? Bool
                print("App \(appName ?? "UNKNOWN")")
                if isHidden == true {
                    print("    Skipping, hidden")
                    continue
                }
                for window in app.windows {
                    guard let windowFrame = window.frame else {
                        print("    Window has no frame")
                        continue
                    }
                    accessibilityWindows.append((WindowID(appPID: app.appPID, bounds: NSScreen.screenToAccessibility(rect: windowFrame)), window, appName))
                }
            } catch {
                print("Error element details: \(error)")
            }
        }

        // we now have the windows from the accessibility API, we sort them according to windowOrder
        // windows that are not present in windowOrder are assumed to be at the back
        accessibilityWindows.sort { (lhs, rhs) in
            windowOrderForID[lhs.0] ?? -1 < windowOrderForID[rhs.0] ?? -1
        }

        // add the rects in each window to an array of rects
        var elementRects: [RenderedElementNode] = []
        var windowRects: [NSRect] = []

        func allRects(node: ElementNode) -> [RenderedElementNode] {
            var results: [RenderedElementNode] = []
            if let frame = node.frame { results.append(.init(frame: frame, element: node.element)) }
            for child in node.children {
                guard let childFrame = child.frame,
                      !windowRects.contains(where: { $0.contains(childFrame) })
                else { continue }
                results.append(contentsOf: allRects(node: child))
            }
            return results
        }

        print("------<STA>------")
        for (_, window, appName) in accessibilityWindows {
            do {
//                guard let title = try window.element.getAttribute(.title) as? String else { continue }
                guard let windowFrame = try window.element.getAttribute(.frame) as? NSRect else { continue }

                // get all the rects
                var elementsInWindow = allRects(node: window)
                // remove ones that are occluded
                for windowRect in windowRects {
                    elementsInWindow = elementsInWindow.flatMap { $0.subtracting(tool: windowRect, ignoreIfToolEnclosed: true) }
                }
                // ensure that any element frames do not exceed the window's frame
                elementsInWindow = elementsInWindow.compactMap { $0.masking(using: windowFrame) }

                // add the window's elements and frame
                elementRects.append(contentsOf: elementsInWindow)
                windowRects.append(windowFrame)

                print("Window from \(appName ?? "UNKNOWN") at \(windowFrame) has \(elementsInWindow.count) fragments")
            } catch {
                print("Errors getting window: \(error)")
            }
        }
        print("------<END>------")

        // convert back to screen coordinates
//        elementRects.append(contentsOf: NSScreen.screens.map { $0.frame })
        let finalElements = elementRects.map { RenderedElementNode(frame: NSScreen.screenToAccessibility(rect: $0.frame), element: $0.element) }
        Task { @MainActor in
            self.elements = finalElements
            updateRects()
        }
    }

    /// Shows rectangles on all windows
    func updateRects() {
        for window in windows {
            // determine which rects to show
            var renderedRects = elements.filter { $0.frame.intersects(window.frame) }.map {
                RenderRect(rect: $0.frame, color: .green)
            }

            if player.frame.intersects(window.frame) {
                renderedRects.append(RenderRect(rect: player.frame, color: .red))
            }

            // render them
            window.overlayContentView.rects = renderedRects
            window.overlayContentView.setNeedsDisplay(window.frame)
        }
    }
}
