//
//  Element+Actions.swift
//  DeskFigureKit
//
//  Created by Kai Quan Tay on 14/12/26.
//

@preconcurrency import ApplicationServices

extension Element {
    /// Creates a list of all the actions supported by this element.
    /// - Returns: List of actions.
    public func listActions() throws -> [String] {
        var actions: CFArray?
        let result = AXUIElementCopyActionNames(element, &actions)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .systemFailure, .illegalArgument:
            return []
        case .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error reading an accessibility elenet's action names: \(error)")
        }
        guard let actions = [Sendable?](legacyValue: actions as CFTypeRef) else {
            return []
        }
        return actions.compactMap({$0 as? String})
    }

    /// Queries for a localized description of the specified action.
    /// - Parameter action: Action to query.
    /// - Returns: Description of the action.
    public func describeAction(_ action: String) throws -> String? {
        var description: CFString?
        let result = AXUIElementCopyActionDescription(element, action as CFString, &description)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .actionUnsupported, .illegalArgument, .systemFailure:
            return nil
        case .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error reading an accessibility element's description for action \(action)")
        }
        guard let description = description else {
            return nil
        }
        return description as String
    }

    /// Performs the specified action on this element.
    /// - Parameter action: Action to perform.
    public func performAction(_ action: String) throws {
        let result = AXUIElementPerformAction(element, action as CFString)
        let error = ElementError(from: result)
        switch error {
        case .success, .systemFailure, .illegalArgument, .attributeUnsupported:
            break
        case .actionUnsupported, .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error performing accessibility element action \(action): \(error.localizedDescription)")
        }
    }

    /// Returns the descriptions of the actions that this element supports
    public func getActionDescriptions() throws -> [String] {
        let actions = try self.listActions()
        return try actions.compactMap {
            try self.describeAction($0)
        }
    }
}
