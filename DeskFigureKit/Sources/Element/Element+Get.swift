//
//  Element+Get.swift
//  
//
//  Created by Kai Quan Tay on 7/12/26.
//

import ApplicationServices

public extension Element {
    /// Creates the element corresponding to the application of the specified element.
    /// - Returns: Application element.
    func getApplication() throws -> Element {
        let processIdentifier = try getProcessIdentifier()
        return Element(processIdentifier: processIdentifier)
    }

    /// Reads the process identifier of this element.
    /// - Returns: Process identifier.
    func getProcessIdentifier() throws -> pid_t {
        var processIdentifier = pid_t(0)
        let result = AXUIElementGetPid(element, &processIdentifier)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error reading an accessibility element's process identifier: \(error)")
        }
        return processIdentifier
    }

    /// Determines the elements from this node that intersect with the given rect. If this node does not intersect with the rect, or does
    /// not have a frame, it returns nil. If it does. it returns an ``ElementNode`` representing this element, containing all child elements
    /// that intersect.
    ///
    /// "Intersect" includes both subsets and supersets.
    func elementsIntersecting(rect: CGRect) throws -> ElementNode? {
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

    /// Returns the CoreGraphics Window ID of a window element
    func getWindowID() throws -> CGWindowID {
        var id: CGWindowID = 0
        let result = _AXUIElementGetWindow(element, &id)
        let error = ElementError(from: result)
        switch error {
        case .success, .systemFailure, .attributeUnsupported, .illegalArgument:
            break
        case .apiDisabled, .invalidElement, .notEnoughPrecision, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error getting window ID: \(error)")
        }
        return id
    }
}

@_silgen_name("_AXUIElementGetWindow")
private func _AXUIElementGetWindow(
    _ element: AXUIElement,
    _ id: UnsafeMutablePointer<CGWindowID>
) -> AXError
