//
//  OverlayManager+Accessibility.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import SwiftUI
import Access
import Element
import Input

extension OverlayManager {
    /// Updates accessibility
    func updateAccessibilityObstacles(dt: TimeInterval) {
        // update obstacle rects at 10Hz
        timeSinceLastAccessibilityUpdate += dt
        timeSinceLastFullAccessibilityUpdate += dt
        if timeSinceLastFullAccessibilityUpdate > 10 { // do a full-screen update every 10s
            timeSinceLastFullAccessibilityUpdate = 0
            Task {
                print("Started full screen update")
                var intersectingScreens = NSScreen.screens.filter { player.frame.intersects($0.frame) }
                if intersectingScreens.isEmpty, let main = NSScreen.main {
                    intersectingScreens = [main]
                }
                for screen in intersectingScreens {
                    // if the player is currently inside that screen, do a full screen update
                    print("Full screen update!")
                    await getAccessibilityObstacles(intersecting: NSScreen.screenToAccessibility(rect: screen.frame))
                }
                print("Done with full screen update")
            }
        } else if timeSinceLastAccessibilityUpdate > 0.1 { // do a narrow update every 0.1s, except when it would intersect with the full screen check
            timeSinceLastAccessibilityUpdate = 0
            Task {
                await getAccessibilityObstacles(intersecting: NSScreen.screenToAccessibility(rect: player.searchRegion))
            }
        }
    }

    /// Displays rectangles derived from elements intersecting a given target
    @ElementActor
    func getAccessibilityObstacles(intersecting target: NSRect) async {
        // Determine the order of windows using CGWindow
        let options = CGWindowListOption(arrayLiteral: .optionOnScreenOnly)
        let windowsListInfo = CGWindowListCopyWindowInfo(options, CGWindowID(0))
        let infoList = windowsListInfo as! [[String:Any]]
        let visibleWindowIDs = infoList.compactMap {
            ($0["kCGWindowLayer"] as! Int == 0)
                ? $0["kCGWindowNumber"] as? CGWindowID
                : nil
        }.reversed()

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
        var windowOrderForID: [CGWindowID: Int] = [:]
        for (index, windowId) in visibleWindowIDs.enumerated() { windowOrderForID[windowId] = index }

        // determine the windows using the accessibility API
        let elements = await access!.elementsIntersecting(rect: target)
        var accessibilityWindows: [(CGWindowID, ElementNode, String?)] = []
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
                    guard let windowId = try? window.element.getWindowID()
                    else {
                        //                        print("    Window has no frame")
                        continue
                    }
                    accessibilityWindows.append((windowId, window, appName))
                }
            } catch {
                print("Error element details: \(error)")
            }
        }

        // we now have the windows from the accessibility API, we sort them according to windowOrder
        // windows that are not present in windowOrder are assumed to be at the back
        accessibilityWindows.sort { (lhs, rhs) in
            windowOrderForID[lhs.0] ?? -1 > windowOrderForID[rhs.0] ?? -1
        }

        // add the rects in each window to an array of rects
        var elementRects: [ElementObstacle] = []
        var windowRects: [NSRect] = []

        func allRects(node: ElementNode) -> [ElementObstacle] {
            var results: [ElementObstacle] = []
            if let frame = node.frame,
               (try? node.element.getAttribute(.role)) as? ElementRole != .group { // groups are ignored
                results.append(.init(frame: frame, element: node.element))
            }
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
        let targetInScreenSpace = NSScreen.screenToAccessibility(rect: target)

        Task { @MainActor in
            // for each obstacle, remove any that are accessibility elements and intersect the target rect
            self.obstacles = obstacles.compactMap { obstacle in
                // if its not an element obstacle, remove it
                // (we add back screen obstacles later)
                guard var elementObstacle = obstacle as? ElementObstacle else { return nil }

                if elementObstacle.frame.intersects(targetInScreenSpace) {
                    return nil // intersects the target rect, its stale
                } else {
                    elementObstacle.isFresh = false // no longer fresh
                    return elementObstacle          // but still valid
                }
            }

            if self.obstacles.count > 1_000 {
                // for performance reasons, we trim all prior obstacles if they exceed 1_000.
                // Something must have gone very wrong for this to happen.
                self.obstacles = []
            }

            self.obstacles += finalElements + screenObstacles
            updateRects()
        }
    }
}
