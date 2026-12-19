//
//  Element+Intersecting.swift
//  DeskFigureKit
//
//  Created by Kai Quan Tay on 14/12/26.
//

import Cocoa

extension Element {
    /// Finds all accessibility elements on screen that intersect with a rect. This includes subsets and supersets.
    public static func allElementsIntersecting(rect: CGRect) -> IntersectionReport {
        let allApps = NSWorkspace.shared.runningApplications

        // get the process IDs of running applications which have UIs
        let visibleAppPIDs = allApps
            .filter { $0.activationPolicy != .prohibited && !$0.isHidden && !$0.isTerminated }
            .map { $0.processIdentifier }

        var apps: [IntersectingApp] = []

        // iterate over each app
        for appPID in visibleAppPIDs where appPID != -1 {
            // get its accessibility element
            let appElement = Element(processIdentifier: appPID)

            do {
                let isHidden = try appElement.getAttribute(.hidden) as? Bool
                let appWindows = try appElement.getAttribute(.windows) as? [Element]

                // get its windows, app must not be hidden
                guard let appWindows, isHidden != true else { continue }

                // get the intersecting elements for each window
                var matchingNodes: [ElementNode] = []
                for windowElement in appWindows {
                    let isMinimised = try windowElement.getAttribute(.isMinimized) as? Bool // window must not be minimised
                    guard isMinimised != true,
                          let matchingNode = try? windowElement.elementsIntersecting(rect: rect)
                    else { continue }
                    matchingNodes.append(matchingNode)
                }

                // if theres no matching nodes, continue
                guard !matchingNodes.isEmpty else {
                    continue
                }

                // append the matching nodes
                apps.append(.init(appPID: appPID, appElement: appElement, windows: matchingNodes))
            } catch {
                if let error = error as? ElementError, error == ElementError.timeout {
                    // ignore timeout errors, they are actually permission errors
                    continue
                }
                print("Could not get elements for \(appPID) - \(error)")
            }
        }

        return .init(apps: apps)
    }

    /// Determines the elements from this node that intersect with the given rect. If this node does not intersect with the rect, or does
    /// not have a frame, it returns nil. If it does. it returns an ``ElementNode`` representing this element, containing all child elements
    /// that intersect.
    ///
    /// "Intersect" includes both subsets and supersets.
    public func elementsIntersecting(rect: CGRect) throws -> ElementNode? {
        // get the frame, ensure it intersects
        guard let frame = try? self.getAttribute(.frame) as? CGRect,
              frame.intersects(rect)
                else {
            return nil
        }

        // if it does, get its actions and children
        let actions = try self.listActions()
        var children: [ElementNode] = []
        if let childElements = try? self.getAttribute(.childElements) as? [Element] {
            children = try childElements.compactMap {
                try $0.elementsIntersecting(rect: rect)
            }
        }

        // return the node
        return ElementNode(
            element: self,
            frame: frame,
            actions: actions,
            children: children
        )
    }

    /// Finds all accessibility elements on screen that intersect with a collection of rects. This includes subsets and supersets.
    public static func allElementsIntersecting(
        rects: any Collection<CGRect>,
        pids: any Collection<pid_t>? = nil
    ) -> IntersectionReport {
        let allApps = NSWorkspace.shared.runningApplications

        // get the process IDs of running applications which have UIs
        let visibleAppPIDs = pids ?? allApps
            .filter { $0.activationPolicy != .prohibited && !$0.isHidden && !$0.isTerminated }
            .map { $0.processIdentifier }

        var apps: [IntersectingApp] = []

        // iterate over each app
        for appPID in visibleAppPIDs where appPID != -1 {
            // get its accessibility element
            let appElement = Element(processIdentifier: appPID)

            do {
                let isHidden = try appElement.getAttribute(.hidden) as? Bool
                let appWindows = try appElement.getAttribute(.windows) as? [Element]

                // get its windows, app must not be hidden
                guard let appWindows, isHidden != true else { continue }

                // get the intersecting elements for each window
                var matchingNodes: [ElementNode] = []
                for windowElement in appWindows {
                    let isMinimised = try windowElement.getAttribute(.isMinimized) as? Bool // window must not be minimised
                    guard isMinimised != true,
                          let matchingNode = try? windowElement.elementsIntersecting(rects: rects)
                            else { continue }
                    matchingNodes.append(matchingNode)
                }

                // if theres no matching nodes, continue
                guard !matchingNodes.isEmpty else {
                    continue
                }

                // append the matching nodes
                apps.append(.init(appPID: appPID, appElement: appElement, windows: matchingNodes))
            } catch {
                if let error = error as? ElementError, error == ElementError.timeout {
                    // ignore timeout errors, they are actually permission errors
                    continue
                }
                print("Could not get elements for \(appPID) - \(error)")
            }
        }

        return .init(apps: apps)
    }

    /// Determines the elements from this node that intersect with the collection of rects. If this node does not intersect with the any of the rects,
    /// or does not have a frame, it returns nil. If it does. it returns an ``ElementNode`` representing this element, containing all child elements
    /// that intersect.
    ///
    /// Recursively calls itself, though only with rects that intersect, under the assumption that child elements are within this element's frame.
    ///
    /// "Intersect" includes both subsets and supersets.
    public func elementsIntersecting(rects: any Collection<CGRect>) throws -> ElementNode? {
        // get the frame
        guard let frame = try? self.getAttribute(.frame) as? CGRect else { return nil }
        // ensure at least one intersects
        let intersectingRects = rects.filter { frame.intersects($0) }
        guard !intersectingRects.isEmpty else { return nil }

        // if it does, get its actions and children
        let actions = try self.listActions()
        var children: [ElementNode] = []
        if let childElements = try? self.getAttribute(.childElements) as? [Element] {
            children = try childElements.compactMap {
                try $0.elementsIntersecting(rects: intersectingRects)
            }
        }

        // return the node
        return ElementNode(
            element: self,
            frame: frame,
            actions: actions,
            children: children
        )
    }
}

public struct IntersectionReport {
    public var apps: [IntersectingApp]
}

public struct IntersectingApp {
    public var appPID: pid_t
    public var appElement: Element
    public var windows: [ElementNode] // each node is the root Window element
}
