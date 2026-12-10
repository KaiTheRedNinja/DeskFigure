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

        defer { updateRects() }

        // update obstacle rects at 10Hz. Any faster and we will start to face issues.
        timeSinceLastAccessibilityUpdate += dt
        if timeSinceLastAccessibilityUpdate > 0.1 {
            timeSinceLastAccessibilityUpdate = 0
            Task {
                await showRects(intersecting: NSScreen.screenToAccessibility(rect: player.searchRegion))
            }
        }

        let horizontalAcceleration: CGFloat = 5000
        let jumpVelocity: CGFloat = 750
        let maxHorizontalVelocity: CGFloat = 750
        let deceleration: CGFloat = 8000
        let gravityUp: CGFloat = 2800
        let gravityDown: CGFloat = gravityUp * 1.5
        let snapTolerance: CGFloat = 10

        // 1. Apply player input
        // 2. Apply jump impulse and gravity
        // 3. Apply drag
        // 4. Determine new position
        // 5. Determine if, between the new position and the ground, there is a ground tile.
        // 6. If there is, set velocity to 0 and move the player to where the ground tile was.

        // Player input and jump impulse
        if pressedKeys.contains(.keyboardA) { player.velocity.width -= horizontalAcceleration*dt }
        if pressedKeys.contains(.keyboardD) { player.velocity.width += horizontalAcceleration*dt }
        if pressedKeys.contains(.keyboardW), player.isGrounded {
            player.velocity.height = jumpVelocity
            player.isGrounded = false
        }
        let fazeThroughGround = pressedKeys.contains(.keyboardS)
        player.velocity = .init( // cap horizontal velocity
            width: clip(min: -maxHorizontalVelocity, player.velocity.width, max: maxHorizontalVelocity),
            height: player.velocity.height
        )

        // gravity
        if player.velocity.height > 0 {
            player.velocity.height -= gravityUp*dt
        } else {
            player.velocity.height -= gravityDown*dt
        }

        // drag
        if pressedKeys.isEmpty, player.isGrounded {
            if player.velocity.width > 0 {
                // player moving to the right, decelerate to the left
                player.velocity.width = max(0, player.velocity.width - deceleration*dt)
            } else if player.velocity.width < 0 {
                player.velocity.width = min(0, player.velocity.width + deceleration*dt)
            }
        }

        // get new position
        let oldFrame = player.frame
        let newFrame = NSRect(
            origin: .init(
                x: oldFrame.origin.x + player.velocity.width*dt,
                y: oldFrame.origin.y + player.velocity.height*dt
            ),
            size: oldFrame.size
        )

        // if the player is not moving down, there are no checks to do. Update frame and exit.
        // the only exception is if its grounded, but the user wants to faze through the ground
        guard (player.velocity.height <= 0) || (player.isGrounded && fazeThroughGround) else {
            player.frame = newFrame
            return
        }

        // player is moving down. Check the "smear frame", which is the area covered by the bottom of the player
        let smearRect = NSRect(
            minX: min(newFrame.minX, oldFrame.minX),
            minY: newFrame.minY,
            maxX: max(newFrame.maxX, oldFrame.maxX),
            maxY: oldFrame.minY + (player.isGrounded ? snapTolerance : 0)
        )
        var highestIntersectingYLevel: CGFloat?
        if smearRect.minY < 0 {
            highestIntersectingYLevel = 0 // ensure it doesn't fall below the ground
        }
        if !fazeThroughGround {
            for obstacle in elements where obstacle.frame.intersects(smearRect) {
                // the obstacle intersects! Determine if the floor is squeezed between the two layers
                let floorYLevels = [obstacle.frame.maxY, obstacle.frame.minY]
                for floorYLevel in floorYLevels where smearRect.minY <= floorYLevel && floorYLevel <= smearRect.maxY {
                    highestIntersectingYLevel = max(highestIntersectingYLevel ?? -.infinity, floorYLevel)
                }
            }
        }
        guard let highestIntersectingYLevel else {
            // did not intersect with anything, not grounded
            player.isGrounded = false
            player.frame = newFrame
            return
        }

        // player did intersect something, move them to that y-level and mark as grounded
        let adjustedFrame = NSRect(
            origin: .init(x: newFrame.minX, y: highestIntersectingYLevel),
            size: newFrame.size
        )
        player.isGrounded = true
        player.velocity.height = 0
        player.frame = adjustedFrame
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
//                print("App \(appName ?? "UNKNOWN")")
                if isHidden == true {
//                    print("    Skipping, hidden")
                    continue
                }
                for window in app.windows {
                    guard let windowFrame = window.frame else {
//                        print("    Window has no frame")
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

//        print("------<STA>------")
        for (_, window, _) in accessibilityWindows {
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

//                print("Window from \(appName ?? "UNKNOWN") at \(windowFrame) has \(elementsInWindow.count) fragments")
            } catch {
                print("Errors getting window: \(error)")
            }
        }
//        print("------<END>------")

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
            var renderedRects: [RenderRect] = elements.filter { $0.frame.intersects(window.frame) }.map {
                RenderRect(rect: $0.frame, color: .green.withAlphaComponent(0.2))
            }

            if player.frame.intersects(window.frame) {
                renderedRects.append(RenderRect(rect: player.frame, color: player.isGrounded ? .blue : .red))
                renderedRects.append(RenderRect(rect: player.searchRegion, color: .purple))
            }

            // render them
            window.overlayContentView.rects = renderedRects
            window.overlayContentView.setNeedsDisplay(window.frame)
        }
    }
}
