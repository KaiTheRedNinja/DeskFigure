//
//  OverlayManager+Accessibility.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import SwiftUI
import Element
import Input

extension OverlayManager {
    /// Updates accessibility
    func updateAccessibilityObstacles(dt: TimeInterval) {
        // remove the excess update dates
        if lastAccessibilityUpdates.count > 10 {
            lastAccessibilityUpdates = Array(lastAccessibilityUpdates.dropFirst(lastAccessibilityUpdates.count - 10))
        }

        // if the task has been cancelled or does not exist, start it up
        guard accessibilityTask?.isCancelled ?? true else { return }
        totalAccessibilityUpdates += 1
        lastAccessibilityUpdates.append(.now)

        let playerFrames = players.compactMap { $0.enabled ? $0.player.searchRegion : nil }
        if totalAccessibilityUpdates % 100 == 0 { // do a full-screen update every 100 local updates (about once every 5s)
            Task {
                defer { accessibilityTask = nil }
                print("Started full screen update")
                var intersectingScreens = NSScreen.screens.filter { screen in
                    playerFrames.contains { $0.intersects(screen.frame) }
                }
                // fallback to main screen
                if intersectingScreens.isEmpty, let main = NSScreen.main {
                    intersectingScreens = [main]
                }
                // perform the update on all screens
                print("Full screen update!")
                await getAccessibilityObstacles(intersecting: intersectingScreens.map { NSScreen.screenToAccessibility(rect: $0.frame) })
                print("Done with full screen update")
            }
        } else {
            accessibilityTask = Task {
                defer { accessibilityTask = nil }
                await getAccessibilityObstacles(intersecting: playerFrames.map { NSScreen.screenToAccessibility(rect: $0) })
            }
        }
    }

    /// Displays rectangles derived from elements intersecting a given target
    @ElementActor
    func getAccessibilityObstacles(intersecting targets: [NSRect]) {
        let accessibilityWindows = getWindows(intersecting: targets)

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
        for window in accessibilityWindows {
            do {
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
            } catch {
                print("Errors getting window: \(error)")
            }
        }
        // remove element rects that do not intersect with the targets
        elementRects = elementRects.filter { elem in targets.contains(where: { elem.frame.intersects($0) }) }
        //        print("------<END>------")

        // convert back to screen coordinates
        let screenObstacles = NSScreen.screens.map { ScreenObstacle(frame: $0.frame) }
        let finalElements = elementRects.map { ElementObstacle(frame: NSScreen.screenToAccessibility(rect: $0.frame), element: $0.element) }
        let targetsInScreenSpace = targets.map { NSScreen.screenToAccessibility(rect: $0) }
//        let finalWindows = windowRects

        Task { @MainActor in
            // for each obstacle, remove any that are accessibility elements and intersect the target rect
            self.obstacles = obstacles.compactMap { obstacle in
                // if its not an element obstacle, remove it
                // (we add back screen obstacles later)
                guard var elementObstacle = obstacle as? ElementObstacle else { return nil }

                if targetsInScreenSpace.contains(where: { elementObstacle.frame.intersects($0) }) {
                    return nil // intersects one of the target rects, its stale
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

    @ElementActor
    private func getWindows(intersecting targets: [NSRect]) -> [ElementNode] {
        // Determine the order of windows using CGWindow
        let options = CGWindowListOption(arrayLiteral: .optionOnScreenOnly)
        let windowsListInfo = CGWindowListCopyWindowInfo(options, CGWindowID(0))
        let infoList = windowsListInfo as! [[String:Any]]
//        let visibleWindowIDs = infoList.compactMap {
//            ($0["kCGWindowLayer"] as! Int == 0)
//            ? $0["kCGWindowNumber"] as? CGWindowID
//            : nil
//        }.reversed()
        let visibleWindows = infoList.filter {
            ($0["kCGWindowOwnerPID"] as? pid_t != nil) &&   // must have a PID
            ($0["kCGWindowIsOnscreen"] as? Bool == true) && // must be on screen
            ($0["kCGWindowLayer"] as? Int ?? 0 <= 0)        // must not be floating
        }.reversed()
        let visibleWindowPIDs = visibleWindows.compactMap { $0["kCGWindowOwnerPID"] as? pid_t }
        let visibleWindowIDs = visibleWindows.compactMap { $0["kCGWindowNumber"] as? CGWindowID }

        // back first, front last
        var windowOrderForID: [CGWindowID: Int] = [:]
        for (index, windowId) in visibleWindowIDs.enumerated() { windowOrderForID[windowId] = index }

        // determine the windows using the accessibility API
        let elements = Element.allElementsIntersecting(rects: targets, pids: Set(visibleWindowPIDs))
        var accessibilityWindows: [(CGWindowID, ElementNode, String?)] = []
//        var appNames: [pid_t: String] = [:]
        for app in elements.apps {
            do {
                let appName = try app.appElement.getAttribute(.title) as? String
//                appNames[app.appPID] = appNameco
//                guard appName != "DeskFigure" else { continue } // ignore our own window
                for window in app.windows {
                    guard let windowId = try? window.element.getWindowID() else {
                        continue
                    }
                    accessibilityWindows.append((windowId, window, appName))
                }
            } catch {
                print("Error element details: \(error)")
            }
        }
//        let visibleWindowDebugInfo = visibleWindows.map {
//            let name = if let pid = $0["kCGWindowOwnerPID"] as? pid_t {
//                if let name = appNames[pid] {
//                    name
//                } else {
//                    "NO NAME"
//                }
//            } else { "NO PID" }
//            let size = if let dict = $0["kCGWindowBounds"] as? [String: CGFloat], let w = dict["Width"], let h = dict["Height"] {
//                "[\(w) X \(h)]"
//            } else {
//                "[NO SIZE]"
//            }
//            return name + " " + size
//        }

        // we now have the windows from the accessibility API, we sort them according to windowOrder
        // windows that are not present in windowOrder are assumed to be at the back
        accessibilityWindows.sort { (lhs, rhs) in
            windowOrderForID[lhs.0] ?? -1 > windowOrderForID[rhs.0] ?? -1
        }

        return accessibilityWindows.map { $0.1 }
    }
}
