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
    var showHitboxes: Bool = false

    @ObservationIgnored var obstacles: [Obstacle] = []
    @ObservationIgnored var player: Player = .zero
    @ObservationIgnored var playerAnimator: ProceduralStickmanAnimator = .init(
        upperArmLength: 14.0,
        lowerArmLength: 14.0,
        upperLegLength: 18.0,
        lowerLegLength: 18.0
    )
    @ObservationIgnored var pressedKeys: Set<InputKeyCode> = []
    @ObservationIgnored var windows: [OverlayWindow] = []
    @ObservationIgnored var timeSinceLastAccessibilityUpdate: TimeInterval = 0

    init() {
        self.access = nil
        self.windows = []
        self.obstacles = []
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

        for screen in NSScreen.screens {
            let frame = screen.frame
            let overlay = OverlayWindow()
            overlay.setFrame(frame, display: true)
            overlay.makeKeyAndOrderFront(nil)
            windows.append(overlay)
        }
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
        var elementRects: [ElementObstacle] = []
        var windowRects: [NSRect] = []

        func allRects(node: ElementNode) -> [ElementObstacle] {
            var results: [ElementObstacle] = []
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
        let screenObstacles = NSScreen.screens.map { ScreenObstacle(frame: $0.frame) }
        let finalElements = elementRects.map { ElementObstacle(frame: NSScreen.screenToAccessibility(rect: $0.frame), element: $0.element) }
        Task { @MainActor in
            self.obstacles = finalElements + screenObstacles
            updateRects()
        }
    }

    /// Shows rectangles on all windows
    func updateRects() {
        for window in windows {
            // determine which rects to show
            var renderedRects: [RenderRect] = []
            if showHitboxes {
                renderedRects += obstacles.filter { $0.frame.intersects(window.frame) }.map {
                    RenderRect(rect: $0.frame, color: $0.renderColor.withAlphaComponent(0.2))
                }
            }

            if player.frame.intersects(window.frame) {
                renderedRects.append(RenderRect(rect: player.frame, color: player.isGrounded ? .blue : .red))
                if showHitboxes {
                    renderedRects.append(RenderRect(rect: player.searchRegion, color: .purple))
                }
            }

            // map to the overlay's coordinate space by subtracting the origin
            renderedRects = renderedRects.map { rect in
                .init(rect: .init(
                        origin: .init(
                            x: rect.rect.minX - window.frame.minX,
                            y: rect.rect.minY - window.frame.minY
                        ),
                        size: rect.rect.size
                    ),
                    color: rect.color
                )
            }

            // render them
            window.overlayContentView.rects = renderedRects
            window.overlayContentView.setNeedsDisplay(window.overlayContentView.bounds)
        }
    }
}
