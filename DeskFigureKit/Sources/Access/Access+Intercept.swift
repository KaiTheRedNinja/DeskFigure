//
//  Access+Intercept.swift
//  StickmacKit
//
//  Created by Kai Quan Tay on 17/9/24.
//

import Foundation
import Element
import Cocoa

extension Access {
    /// Finds all accessibility elements that intersect with a rect. This includes subsets and supersets.
    public func elementsIntersecting(rect: CGRect) async -> IntersectionReport {
        // get the process IDs of running applications which have UIs
        let visibleAppPIDs = NSWorkspace.shared.runningApplications
            .filter {
                $0.activationPolicy == .regular
            }
            .map {
                $0.processIdentifier
            }

        var apps: [IntersectingApp] = []

        // iterate over each app
        for appPID in visibleAppPIDs where appPID != -1 {
            // get its accessibility element
            let appElement = await Element(processIdentifier: appPID)

            do {
                // get its windows
                guard let appComponents = try await appElement.getAttribute(.windows) as? [Element] else {
                    continue
                }

                // get the intersecting elements for each window
                var matchingNodes: [ElementNode] = []
                for component in appComponents {
                    guard let matchingNode = try? await component.elementsIntersecting(rect: rect) else {
                        continue
                    }
                    matchingNodes.append(matchingNode)
                }

                // if theres no matching nodes, continue
                guard !matchingNodes.isEmpty else {
                    continue
                }

                // append the matching nodes
                apps.append(.init(appPID: appPID, appElement: appElement, windows: matchingNodes))
            } catch {
                print("Could not get elements for \(appPID) - \(error)")
            }
        }

        return .init(apps: apps)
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
